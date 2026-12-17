#ifndef SNR_ANALYTICS_MQH
#define SNR_ANALYTICS_MQH
#include "SignalA0.mqh"
#include "MarketData.mqh"

// Continuous, synchronized synthetic bid series with a common verified origin.
// A broker adapter must establish actual session boundaries before using a bar.
class CSnrAnalytics
{
private:
   SnrFrame m15,h1,h4;
   CSnrZoneBook hourly,context;
   SnrFrameClose h1_close,h4_close;
   SnrZoneView opening[],opening_h4[];
   datetime origin,next_open;
   double previous;
   bool ready;
   string symbol;

   bool AdvanceBook(SnrFrame &frame,CSnrZoneBook &book,const MqlRates &bar,
                    const datetime end,const bool gap,SnrFrameClose &out)
   {
      if(!frame.Advance(bar,end,gap,out) || !out.advanced) return false;
      double lowest=0,highest=0;
      if(out.atr_valid && (out.pivot_high || out.pivot_low) &&
         !frame.RecentRange(out.pivot_index,out.index,lowest,highest)) return false;
      return book.ApplyClose(out,bar.close,lowest,highest);
   }

public:
   SnrTrendAlignment alignment;
   CSnrAnalytics(void) { ready=false; alignment=SNR_ALIGN_STRICT; }
   bool Init(const string pair,const datetime start,const double predecessor)
   {
      ready=false;
      origin=start; next_open=start; previous=predecessor; symbol=pair;
      ArrayFree(opening); ArrayFree(opening_h4);
      ZeroMemory(h1_close); ZeroMemory(h4_close);
      if(!m15.Init(pair,PERIOD_M15,start,predecessor) ||
         !h1.Init(pair,PERIOD_H1,start,predecessor) ||
         !h4.Init(pair,PERIOD_H4,start,predecessor)) return false;
      if(!hourly.Init(pair,PERIOD_H1) || !context.Init(pair,PERIOD_H4)) return false;
      ready=true;
      return true;
   }

   bool ConfirmFilledLineage(const string id,const long day) { return ready && hourly.Lock(id,day); }
   string VersionAtSubmission(const string id,const int version) const
   { return ready ? hourly.Status(id,version) : "REPLAY_REQUIRED"; }

   bool Advance(const MqlRates &bar,const datetime as_of,const long day,
                const bool has_h1,const MqlRates &hour,const bool has_h4,
                const MqlRates &four,SnrSignal &decision)
   {
      long elapsed=(long)(bar.time-origin)+900;
      return AdvanceBoundary(bar,as_of,day,has_h1,hour,has_h4,four,
                             elapsed%3600==0,elapsed%14400==0,false,false,false,decision);
   }

   // Delivered UTC bars must have passed the corresponding series' Normalize or ReadClosed.
   bool AdvanceScheduled(const CSnrMarketSeries &quarters,const CSnrMarketSeries &hours,
                         const CSnrMarketSeries &fours,const MqlRates &bar,const datetime as_of,const long day,
                         const bool has_h1,const MqlRates &hour,const bool has_h4,
                         const MqlRates &four,SnrSignal &decision)
   {
      bool due15,due1,due4,gap15,gap1,gap4;
      const datetime end=bar.time+900;
      if(quarters.Timeframe()!=PERIOD_M15 || hours.Timeframe()!=PERIOD_H1 || fours.Timeframe()!=PERIOD_H4 ||
         quarters.SymbolKey()!=symbol || hours.SymbolKey()!=symbol || fours.SymbolKey()!=symbol ||
         !quarters.NextDue(m15.Count(),end,due15,gap15) || !due15 ||
         !hours.NextDue(h1.Count(),end,due1,gap1) || !fours.NextDue(h4.Count(),end,due4,gap4))
      {
         ZeroMemory(decision); decision.symbol=symbol; decision.scheduled_close=end;
         decision.reason="SCHEDULE_MISMATCH"; return false;
      }
      return AdvanceBoundary(bar,as_of,day,has_h1,hour,has_h4,four,due1,due4,gap15,gap1,gap4,decision);
   }

   // A higher-frame close need not coincide with an observed M15 candle.
   // Advance only scheduled, normalized closed bars; generate no entry signal.
   bool AdvanceHigherScheduled(const CSnrMarketSeries &hours,const CSnrMarketSeries &fours,
                               const datetime end,const bool has_h1,const MqlRates &hour,
                               const bool has_h4,const MqlRates &four,string &reason)
   {
      bool due1,due4,gap1,gap4;
      if(!ready || end<next_open || hours.SymbolKey()!=symbol || fours.SymbolKey()!=symbol ||
         !hours.NextDue(h1.Count(),end,due1,gap1) || !fours.NextDue(h4.Count(),end,due4,gap4) ||
         has_h1!=due1 || has_h4!=due4 || (!due1 && !due4) ||
         (has_h1 && hour.time+3600!=end) || (has_h4 && four.time+14400!=end))
      { reason="HIGHER_SCHEDULE_MISMATCH"; return false; }
      ready=false;
      if((has_h4 && !AdvanceBook(h4,context,four,end,gap4,h4_close)) ||
         (has_h1 && !AdvanceBook(h1,hourly,hour,end,gap1,h1_close)) ||
         !hourly.Snapshot(opening) || !context.Snapshot(opening_h4))
      { reason="HIGHER_BOUNDARY_REPLAY_REQUIRED"; return false; }
      ready=true; return true;
   }

private:
   bool AdvanceBoundary(const MqlRates &bar,const datetime as_of,const long day,
                const bool has_h1,const MqlRates &hour,const bool has_h4,const MqlRates &four,
                const bool due1,const bool due4,const bool gap15,const bool gap1,const bool gap4,
                SnrSignal &decision)
   {
      ZeroMemory(decision);
      decision.symbol=symbol;
      if(!ready) { decision.reason="REPLAY_REQUIRED"; return false; }
      if(bar.time<next_open) { decision.reason="ALREADY_PROCESSED"; return false; }
      if((bar.time>next_open)!=gap15 || bar.time>SNR_MAX_DATETIME-900)
      { decision.reason="MISSING_OR_INVALID_TIME"; return false; }
      datetime end=bar.time+900;
      decision.scheduled_close=end;
      if(as_of<end) { decision.reason="FORMING_BAR"; return false; }
      if(has_h1!=due1 || has_h4!=due4 ||
         (has_h1 && hour.time!=end-3600) || (has_h4 && four.time!=end-14400))
      { decision.reason="UNVERIFIED_HTF_BOUNDARY"; return false; }
      // Partial internal advancement requires a clean replay before another call.
      ready=false;
      SnrFrameClose current;
      if(!m15.Advance(bar,end,gap15,current) || !current.advanced)
      { decision.reason=current.reason; return false; }
      if(!hourly.Observe(end,previous,bar.high,bar.low,bar.close) ||
         !context.Observe(end,previous,bar.high,bar.low,bar.close) ||
         (has_h4 && !AdvanceBook(h4,context,four,end,gap4,h4_close)) ||
         (has_h1 && !AdvanceBook(h1,hourly,hour,end,gap1,h1_close)))
      { decision.reason="BOUNDARY_REPLAY_REQUIRED"; return false; }
      decision.confirmation_atr=current.atr;
      decision.trend_h4=h4_close.trend; decision.trend_h1=h1_close.trend;
      if(!current.warm || !h4_close.warm || !h1_close.warm)
         decision.reason="WARMUP";
      else
         SnrEvaluateSignal(h4_close.trend,h1_close.trend,bar,previous,opening,hourly,day,decision,alignment);
      SnrH4Context(opening_h4,bar.close,decision);
      if(!hourly.Snapshot(opening) || !context.Snapshot(opening_h4))
      { decision.reason="SNAPSHOT_FAILED"; return false; }
      previous=bar.close; next_open=end; ready=true;
      return true;
   }
};
#endif
