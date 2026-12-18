#ifndef SNR_A1_STRUCTURE_REGIME
#define SNR_A1_STRUCTURE_REGIME
#include <SnR/Sizing.mqh>

enum A1SwingSeed { CLOSE_LEGACY, EXTREME };
enum A1GateVersion { OFF_LEGACY, ON };
enum A1LockMode { LINEAGE_LEGACY, LINEAGE_AND_AREA };
#ifdef SNR_A1_PEAK_RESEARCH
input A1SwingSeed InpA1SwingSeed=EXTREME;
input A1GateVersion InpA1PatternGateV2=ON;
input A1LockMode InpA1LockMode=LINEAGE_AND_AREA;
#else
A1SwingSeed InpA1SwingSeed=EXTREME;
A1GateVersion InpA1PatternGateV2=ON;
A1LockMode InpA1LockMode=LINEAGE_AND_AREA;
#endif

enum A1Direction { A1_UNKNOWN, A1_NEUTRAL, A1_BULLISH, A1_BEARISH };
enum A1Regime { REG_UNKNOWN, REG_COMPRESSION, REG_BULLISH_TREND, REG_BEARISH_TREND, REG_RANGE, REG_TRANSITIONAL };
struct A1Thresholds { double reversal,compression,trend_adx,range_adx,slope; };
bool A1ThresholdsValid(const A1Thresholds &t)
{
   return t.reversal!=EMPTY_VALUE && t.compression!=EMPTY_VALUE && t.slope!=EMPTY_VALUE &&
          SnrPositive(t.reversal) && SnrPositive(t.compression) &&
          SnrPositive(t.slope) && SnrNonnegative(t.range_adx) &&
          SnrPositive(t.trend_adx) && t.range_adx<t.trend_adx && t.trend_adx<=100;
}

bool A1Measured(double x) { return x!=EMPTY_VALUE && MathIsValidNumber(x); }
A1Direction A1Sign(double x)
{
   if(!A1Measured(x)) return A1_UNKNOWN;
   if(x>0) return A1_BULLISH;
   return x<0 ? A1_BEARISH : A1_NEUTRAL;
}
A1Regime A1Classify(double ratio,double adx,double slope,const A1Thresholds &t)
{
   if(!A1Measured(ratio) || ratio<=0 || !A1Measured(adx) || adx<0 || adx>100 ||
      !A1Measured(slope)) return REG_UNKNOWN;
   if(ratio<=t.compression) return REG_COMPRESSION;
   if(adx>=t.trend_adx && slope>=t.slope) return REG_BULLISH_TREND;
   if(adx>=t.trend_adx && slope<=-t.slope) return REG_BEARISH_TREND;
   if(adx<t.range_adx && MathAbs(slope)<t.slope) return REG_RANGE;
   return REG_TRANSITIONAL;
}
struct A1Swing
{
   bool high;
   int index;
   datetime extreme_open,confirmed;
   double price,threshold,counter_price;
   int counter_index;
   datetime counter_time;
};
struct A1SwingBar { int index; datetime stamp; double high,low,threshold; };
class CA1Swings
{
private:
   bool started,failed;
   int best;
   A1SwingBar counterAfter;
   A1SwingBar tail[];
   A1Swing candidate,oldHigh,newHigh,oldLow,newLow;
   void Seed(bool high,int i,datetime stamp,double price,double threshold)
   {
      candidate.high=high; candidate.index=i; candidate.extreme_open=stamp;
      best=-1; ZeroMemory(counterAfter);
      candidate.counter_price=0; candidate.counter_index=-1; candidate.counter_time=0;
      candidate.price=price; candidate.threshold=threshold; candidate.confirmed=0;
   }
   void Track(int j)
   {
      A1SwingBar bar=tail[j];
      double price=candidate.high ? bar.low : bar.high;
      if(best<0 || (candidate.high ? price<candidate.counter_price : price>candidate.counter_price))
      {
         best=j; candidate.counter_price=price; candidate.counter_index=bar.index;
         candidate.counter_time=bar.stamp; ZeroMemory(counterAfter);
      }
      else if(!counterAfter.stamp || (candidate.high ? bar.high>counterAfter.high : bar.low<counterAfter.low))
         counterAfter=bar;
   }
public:
   CA1Swings()
   {
      started=false; failed=false;
      ZeroMemory(oldHigh); ZeroMemory(newHigh); ZeroMemory(oldLow); ZeroMemory(newLow);
   }
   bool Failed() const { return failed; }
   bool Advance(int i,const MqlRates &b,datetime end,double threshold,A1Swing &event)
   {
      if(!SnrPositive(threshold)) return false;
      if(!started)
      {
         bool high=b.close>=b.open;
         Seed(high,i,b.time,high ? b.high : b.low,threshold);
         started=true;
      }
      if(candidate.high && b.high>candidate.price) Seed(true,i,b.time,b.high,threshold);
      else if(!candidate.high && b.low<candidate.price) Seed(false,i,b.time,b.low,threshold);
      if(i==candidate.index) ArrayResize(tail,0);
      else
      {
         int n=ArraySize(tail);
         if(ArrayResize(tail,n+1,16)!=n+1) { failed=true; return false; }
         tail[n].index=i; tail[n].stamp=b.time; tail[n].threshold=threshold;
         tail[n].high=b.high; tail[n].low=b.low;
         Track(n);
      }
      if(candidate.high ? b.close>candidate.price-candidate.threshold :
                          b.close<candidate.price+candidate.threshold) return false;
      event=candidate; event.confirmed=end;
      if(event.high) { oldHigh=newHigh; newHigh=event; }
      else { oldLow=newLow; newLow=event; }
      if(InpA1SwingSeed==CLOSE_LEGACY || best<0)
      {
         Seed(!event.high,i,b.time,b.close,threshold);
         ArrayResize(tail,0);
      }
      else
      {
         // Preserve the origin ATR and suffix for subsequent, overlapping legs.
         A1SwingBar origin=tail[best],next=counterAfter;
         if(!ArrayRemove(tail,0,best+1)) { failed=true; return false; }
         Seed(!event.high,origin.index,origin.stamp,event.counter_price,origin.threshold);
         if(next.stamp)
            for(int j=0;j<ArraySize(tail);j++)
               if(tail[j].index>=next.index) Track(j);
      }
      return true;
   }
   A1Direction Direction(int i) const
   {
      if(!oldHigh.confirmed || !oldLow.confirmed || oldHigh.index<=i-100 || oldLow.index<=i-100)
         return A1_UNKNOWN;
      if(newHigh.price>oldHigh.price && newLow.price>oldLow.price) return A1_BULLISH;
      if(newHigh.price<oldHigh.price && newLow.price<oldLow.price) return A1_BEARISH;
      return A1_NEUTRAL;
   }
};

struct A1FrameView
{
   datetime closed;
   int bars;
   double atr,ema,ema_slope,ols,ols_atr,adx,ratio;
   A1Direction swing,ema_dir,regression;
   A1Regime regime;
   bool confirmed;
   A1Swing event;
};

class CA1Frame
{
private:
   CA1Swings swings;
   double previous,high,low,atr,plus,minus,adx,ema;
   double recentATR[20],closes[20],emaLag[4];
   int count;
   // Arithmetic seed followed by Wilder smoothing, as in Phase 1.
   double Wilder(double prior,double value,int sample)
   { return prior+(value-prior)/MathMin(sample,14); }
public:
   A1FrameView view;
   CA1Frame()
   {
      count=0; previous=0; high=0; low=0; atr=0; plus=0; minus=0; adx=0; ema=0;
      ZeroMemory(view);
   }
   bool Seed(double predecessor)
   {
      if(count!=0 || !SnrPositive(predecessor)) return false;
      previous=predecessor; return true;
   }
   bool Advance(const MqlRates &b,int seconds,datetime asof,const A1Thresholds &t)
   {
      datetime end=b.time+seconds;
      if(previous<=0 || (seconds!=900 && seconds!=3600 && seconds!=14400) || end>asof ||
         b.time<view.closed || b.time<=0 || !SnrPositive(b.low) ||
         !SnrPositive(b.high) || !SnrPositive(b.open) || !SnrPositive(b.close) ||
         b.low>MathMin(b.open,b.close) || b.high<MathMax(b.open,b.close)) return false;
      int i=count++;
      double up=i==0 ? 0 : b.high-high, down=i==0 ? 0 : low-b.low;
      plus=Wilder(plus,up>down && up>0 ? up : 0,count);
      minus=Wilder(minus,down>up && down>0 ? down : 0,count);
      atr=Wilder(atr,MathMax(b.high,previous)-MathMin(b.low,previous),count);
      ema=i==0 ? b.close : ema+(2.0/21)*(b.close-ema);
      high=b.high; low=b.low; previous=b.close;
      view.closed=end; view.bars=count; view.ema=ema;
      view.atr=count>=14 ? atr : EMPTY_VALUE;
      view.ema_slope=count>=14 && atr>0 ? (ema-emaLag[i%4])/(4*atr) : EMPTY_VALUE;
      emaLag[i%4]=ema;
      view.ema_dir=A1Sign(view.ema_slope);
      if(count>=14)
      {
         double dx=plus+minus>0 ? 100*(MathAbs(plus-minus)/(plus+minus)) : 0;
         adx=Wilder(adx,dx,count-13);
      }
      view.adx=count>=27 ? adx : EMPTY_VALUE;
      view.ratio=EMPTY_VALUE;
      if(count>=34 && atr>0)
      {
         double total=0;
         for(int k=0;k<20;k++) total+=recentATR[k];
         if(total>0) view.ratio=atr/(total/20);
      }
      recentATR[i%20]=atr;
      closes[i%20]=b.close;
      view.ols=EMPTY_VALUE; view.ols_atr=EMPTY_VALUE;
      if(count>=20)
      {
         double sum=0,first=closes[count%20];
         for(int k=0;k<20;k++) sum+=(k-9.5)*(closes[(count+k)%20]-first);
         view.ols=sum/665;
         if(atr>0) view.ols_atr=view.ols/atr;
      }
      view.regression=A1Sign(view.ols_atr);
      view.confirmed=count>=14 && swings.Advance(i,b,end,t.reversal*atr,view.event);
      if(swings.Failed()) return false;
      view.swing=swings.Direction(i);
      view.regime=A1Classify(view.ratio,view.adx,view.ema_slope,t);
      return true;
   }
};
#endif

