#ifndef SNR_STRUCTURE_MQH
#define SNR_STRUCTURE_MQH
#include "Types.mqh"

enum SnrTrend { SNR_TREND_UNKNOWN, SNR_TREND_NEUTRAL, SNR_TREND_BULL, SNR_TREND_BEAR };

struct SnrFrameClose
{
   bool advanced;
   string reason;
   int index;
   datetime close_time;
   double atr;
   bool atr_valid;
   bool warm;               // This bar had at least 250 predecessors at the origin.
   SnrTrend trend;
   bool pivot_high,pivot_low;
   datetime pivot_time;     // Bid bar open, independent of its later availability.
   int pivot_index;
   double pivot_high_price,pivot_low_price;
};

// All timestamps are verified UTC, open inclusive and close exclusive.
// The caller supplies closed bid OHLC and explicit evidence for a session gap.
class SnrFrame
{
private:
   MqlRates m_bars[100];
   bool m_highs[100],m_lows[100];
   int m_count,m_period,m_left,m_right;
   datetime m_next_open;
   double m_previous_close,m_atr;
   string m_symbol;
   ENUM_TIMEFRAMES m_frame;

   int Slot(const int index) const { return (index-1)%100; }

   void ConfirmPivot(SnrFrameClose &out)
   {
      const int pivot=m_count-m_right;
      if(m_left==0 || pivot<=m_left) return;
      const int slot=Slot(pivot);
      const double high=m_bars[slot].high,low=m_bars[slot].low;
      bool is_high=true,is_low=true;
      for(int i=pivot-m_left;i<=m_count;i++)
      {
         if(i==pivot) continue;
         const int other=Slot(i);
         if(high<=m_bars[other].high) is_high=false;
         if(low>=m_bars[other].low) is_low=false;
      }
      if(!is_high && !is_low) return;
      m_highs[slot]=is_high;
      m_lows[slot]=is_low;
      out.pivot_time=m_bars[slot].time;
      out.pivot_index=pivot;
      out.pivot_high=is_high;
      out.pivot_low=is_low;
      if(is_high) out.pivot_high_price=high;
      if(is_low) out.pivot_low_price=low;
   }

   SnrTrend Trend() const
   {
      if(m_left==0) return SNR_TREND_UNKNOWN;
      double highs[2],lows[2];
      int nh=0,nl=0;
      for(int i=m_count;i>0 && i>m_count-100;i--)
      {
         const int slot=Slot(i);
         if(nh<2 && m_highs[slot]) highs[nh++]=m_bars[slot].high;
         if(nl<2 && m_lows[slot]) lows[nl++]=m_bars[slot].low;
         if(nh==2 && nl==2) break;
      }
      if(nh<2 || nl<2) return SNR_TREND_UNKNOWN;
      if(highs[0]>highs[1] && lows[0]>lows[1]) return SNR_TREND_BULL;
      if(highs[0]<highs[1] && lows[0]<lows[1]) return SNR_TREND_BEAR;
      return SNR_TREND_NEUTRAL;
   }

public:
   SnrFrame(void) { m_period=0; }
   string SymbolKey() const { return m_symbol; }
   ENUM_TIMEFRAMES Timeframe() const { return m_frame; }
   int Count() const { return m_count; }

   bool Init(const string symbol,const ENUM_TIMEFRAMES frame,const datetime origin,
             const double predecessor_close)
   {
      m_period=0;
      m_count=0;
      if(symbol=="" || origin<0 || origin>SNR_MAX_DATETIME ||
         !MathIsValidNumber(predecessor_close) || predecessor_close<=0 ||
         (frame!=PERIOD_M15 && frame!=PERIOD_H1 && frame!=PERIOD_H4)) return false;
      m_symbol=symbol;
      m_frame=frame;
      m_period=PeriodSeconds(frame);
      m_left=(frame==PERIOD_H4 ? 5 : (frame==PERIOD_H1 ? 3 : 0));
      m_right=(frame==PERIOD_H4 ? 3 : (frame==PERIOD_H1 ? 2 : 0));
      m_next_open=origin;
      m_previous_close=predecessor_close;
      m_atr=0;
      return true;
   }

   bool RecentRange(const int first_index,const int last_index,
                    double &min_close,double &max_close) const
   {
      min_close=0;
      max_close=0;
      if(m_period<=0 || first_index<1 || last_index<first_index || last_index>m_count ||
         first_index<=m_count-100) return false;
      min_close=m_bars[Slot(first_index)].close;
      max_close=min_close;
      for(int i=first_index+1;i<=last_index;i++)
      {
         const double value=m_bars[Slot(i)].close;
         min_close=MathMin(min_close,value);
         max_close=MathMax(max_close,value);
      }
      return true;
   }

   bool Advance(const MqlRates &bar,const datetime as_of,const bool verified_gap,SnrFrameClose &out)
   {
      ZeroMemory(out);
      if(m_period<=0) { out.reason="UNINITIALIZED"; return false; }
      if(as_of<0 || as_of>SNR_MAX_DATETIME || bar.time<0 ||
         bar.time>(datetime)((long)SNR_MAX_DATETIME-m_period))
      { out.reason="INVALID_TIME"; return false; }
      const datetime end=bar.time+m_period;
      if(as_of<end) { out.reason="FORMING_BAR"; return false; }
      if(!MathIsValidNumber(bar.open) || !MathIsValidNumber(bar.high) ||
         !MathIsValidNumber(bar.low) || !MathIsValidNumber(bar.close) ||
         bar.low<=0 || bar.high<MathMax(bar.open,bar.close) ||
         bar.low>MathMin(bar.open,bar.close))
      { out.reason="INVALID_BID_BAR"; return false; }
      if(m_count>0 && bar.time==m_bars[Slot(m_count)].time)
      {
         const int last=Slot(m_count);
         if(m_bars[last].high!=bar.high || m_bars[last].low!=bar.low ||
            m_bars[last].open!=bar.open || m_bars[last].close!=bar.close)
         { out.reason="REVISED_BAR"; return false; }
         out.reason="ALREADY_CLOSED";
         return true;
      }
      if(bar.time<m_next_open) { out.reason="OUT_OF_ORDER"; return false; }
      if(bar.time>m_next_open && (m_count==0 || !verified_gap))
      { out.reason="MISSING_BARS"; return false; }
      if(m_count==2147483647) { out.reason="SEQUENCE_EXHAUSTED"; return false; }

      const double tr=MathMax(bar.high-bar.low,
                              MathMax(MathAbs(bar.high-m_previous_close),MathAbs(bar.low-m_previous_close)));
      const int index=m_count+1;
      // Incremental mean for the first 14 valid TRs; then Wilder's 1/14 update.
      m_atr+=(tr-m_atr)/(index<14 ? index : 14);
      m_count=index;
      const int slot=Slot(index);
      m_bars[slot]=bar;
      m_highs[slot]=false;
      m_lows[slot]=false;
      m_previous_close=bar.close;
      m_next_open=end;
      out.advanced=true;
      out.reason="CLOSED";
      out.index=index;
      out.close_time=end;
      out.atr_valid=index>=14;
      if(out.atr_valid) out.atr=m_atr;
      out.warm=index>250;
      ConfirmPivot(out);
      out.trend=Trend();
      return true;
   }
};
#endif
