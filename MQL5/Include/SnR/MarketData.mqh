#ifndef SNR_MARKET_DATA_MQH
#define SNR_MARKET_DATA_MQH
#include "Clock.mqh"

// Dated schedule of expected UTC bid-bar opens. Rows and gap flags are supplied
// by the verified calendar, independently of the observations being checked.
struct SnrExpectedBar
{
   datetime open_utc;
   bool verified_gap_before;
};

class CSnrMarketSeries
{
private:
   string canonical,broker;
   ENUM_TIMEFRAMES frame;
   int period;
   SnrExpectedBar plan[];
   SnrOffsetInterval offsets[];
   bool Fail(string &reason,const string code) const { reason=code; return false; }
   bool ServerOpen(const int index,datetime &server) const
   {
      datetime roundtrip;
      return SnrConvertTime(offsets,plan[index].open_utc,false,server)==SNR_TIME_OK &&
             SnrConvertTime(offsets,server,true,roundtrip)==SNR_TIME_OK &&
             roundtrip==plan[index].open_utc;
   }
   bool Eligible(const int first,const int count,const datetime as_of,string &reason) const
   {
      if(period<=0 || count<1 || count>512 || first<0 || count>ArraySize(plan) ||
         first>ArraySize(plan)-count || as_of>SNR_MAX_DATETIME)
         return Fail(reason,"INVALID_READ_RANGE");
      if(plan[first+count-1].open_utc+period>as_of) return Fail(reason,"FORMING_BAR");
      return true;
   }
public:
   CSnrMarketSeries(void) { period=0; }
   string SymbolKey(void) const { return canonical; }
   ENUM_TIMEFRAMES Timeframe(void) const { return frame; }
   // The index is the number of previously consumed bars in this frame.
   // A request beyond the next scheduled close would skip a required record.
   bool NextDue(const int index,const datetime end,bool &due,bool &gap) const
   {
      due=false; gap=false;
      if(period>0 && index==ArraySize(plan) && index>0)
         return end>=plan[index-1].open_utc+period;
      if(period<=0 || index<0 || index>=ArraySize(plan) || end<=plan[0].open_utc ||
         end>plan[index].open_utc+period) return false;
      due=end==plan[index].open_utc+period;
      if(due) gap=plan[index].verified_gap_before;
      return true;
   }
   bool Init(const string pair,const string mapped_symbol,const ENUM_TIMEFRAMES tf,
             const SnrExpectedBar &rows[],const SnrOffsetInterval &map[],string &reason)
   {
      period=0; reason="";
      const int n=ArraySize(rows);
      if(pair=="" || mapped_symbol=="" || n==0 || (tf!=PERIOD_M15 && tf!=PERIOD_H1 && tf!=PERIOD_H4) ||
         !SnrValidIntervals(map)) return Fail(reason,"UNVERIFIED_SERIES_PROFILE");
      int seconds=PeriodSeconds(tf);
      for(int i=0;i<n;i++)
      {
         if(rows[i].open_utc<0 || rows[i].open_utc>SNR_MAX_DATETIME-seconds)
            return Fail(reason,"INVALID_SCHEDULE_TIME");
         if(i==0 && rows[i].verified_gap_before) return Fail(reason,"UNKNOWN_ORIGIN");
         if(i>0)
         {
            datetime expected=rows[i-1].open_utc+seconds;
            if(rows[i].open_utc<expected || (rows[i].open_utc>expected)!=rows[i].verified_gap_before)
               return Fail(reason,"UNVERIFIED_OR_OVERLAPPING_GAP");
         }
      }
      if(ArrayCopy(plan,rows)!=n || ArrayResize(plan,n)!=n ||
         ArrayCopy(offsets,map)!=ArraySize(map) || ArrayResize(offsets,ArraySize(map))!=ArraySize(map))
         return Fail(reason,"PROFILE_COPY_FAILED");
      frame=tf; period=seconds; canonical=pair; broker=mapped_symbol;
      return true;
   }
   // Allows the coordinator to distinguish an absent higher-timeframe close
   // from missing data at a close that the verified calendar required.
   bool Due(const datetime end,bool &due,bool &gap) const
   {
      due=false; gap=false;
      int n=ArraySize(plan);
      if(period<=0 || end<=plan[0].open_utc || end>plan[n-1].open_utc+period) return false;
      int lo=0,hi=n-1;
      while(lo<=hi)
      {
         int mid=lo+(hi-lo)/2;
         datetime close=plan[mid].open_utc+period;
         if(close<end) lo=mid+1;
         else if(close>end) hi=mid-1;
         else { due=true; gap=plan[mid].verified_gap_before; return true; }
      }
      return true;
   }

   // Both captured synthetic observations and CopyRates pass through this path.
   bool Normalize(const int first,const int count,const datetime as_of,const MqlRates &server_bars[],
                  MqlRates &closed_utc[],string &reason) const
   {
      ArrayFree(closed_utc); reason="";
      if(!Eligible(first,count,as_of,reason)) return false;
      if(ArraySize(server_bars)!=count || ArrayGetAsSeries(server_bars))
         return Fail(reason,"SHORT_OR_REVERSED_HISTORY");
      for(int i=0;i<count;i++)
      {
         MqlRates r=server_bars[i];
         datetime server,utc;
         if(!ServerOpen(first+i,server) || SnrConvertTime(offsets,r.time,true,utc)!=SNR_TIME_OK)
            return Fail(reason,"UNVERIFIED_SERVER_UTC");
         if(r.time!=server || utc!=plan[first+i].open_utc)
            return Fail(reason,"UNEXPECTED_BAR_TIME");
         // The analytical frame requires a complete elapsed-period bid bar.
         // Reject an offset transition or uncovered instant inside this bar.
         bool covered=false;
         for(int j=0;j<ArraySize(offsets);j++)
            if(utc>=offsets[j].from_utc && utc+period<=offsets[j].until_utc) { covered=true; break; }
         if(!covered) return Fail(reason,"NONUNIFORM_BAR_CLOCK");
         if(!MathIsValidNumber(r.open) || !MathIsValidNumber(r.high) || !MathIsValidNumber(r.low) ||
            !MathIsValidNumber(r.close) || r.low<=0 || r.low>MathMin(r.open,r.close) ||
            r.high<MathMax(r.open,r.close)) return Fail(reason,"INVALID_BID_OHLC");
      }
      if(ArrayResize(closed_utc,count)!=count || !ArraySetAsSeries(closed_utc,false))
         return Fail(reason,"OUTPUT_ALLOCATION_FAILED");
      for(int i=0;i<count;i++) { closed_utc[i]=server_bars[i]; closed_utc[i].time=plan[first+i].open_utc; }
      return true;
   }
   bool ReadClosed(const int first,const int count,const datetime as_of,MqlRates &closed_utc[],
                   string &reason) const
   {
      ArrayFree(closed_utc); reason="";
      if(!Eligible(first,count,as_of,reason)) return false;
      long synchronized=0,chart_mode=-1;
      if(!SeriesInfoInteger(broker,frame,SERIES_SYNCHRONIZED,synchronized) || synchronized==0 ||
         !SymbolInfoInteger(broker,SYMBOL_CHART_MODE,chart_mode) || chart_mode!=SYMBOL_CHART_MODE_BID)
         return Fail(reason,"UNSYNCHRONIZED_OR_NONBID");
      MqlRates raw[];
      if(ArrayResize(raw,count)!=count) return Fail(reason,"OUTPUT_ALLOCATION_FAILED");
      // Bound each query to one contiguous scheduled interval. A long closure
      // never turns a bounded read into an unbounded history request.
      for(int i=0;i<count;)
      {
         int last=i;
         while(last+1<count && !plan[first+last+1].verified_gap_before) last++;
         datetime start,stop;
         if(!ServerOpen(first+i,start) || !ServerOpen(first+last,stop) ||
            (long)stop-(long)start!=(long)(last-i)*period) return Fail(reason,"UNVERIFIED_SERVER_RANGE");
         MqlRates part[];
         int needed=last-i+1;
         if(CopyRates(broker,frame,start,stop,part)!=needed || ArrayCopy(raw,part,i,0,needed)!=needed)
            return Fail(reason,"MISSING_CLOSED_BARS");
         i=last+1;
      }
      return Normalize(first,count,as_of,raw,closed_utc,reason);
   }
};
#endif
