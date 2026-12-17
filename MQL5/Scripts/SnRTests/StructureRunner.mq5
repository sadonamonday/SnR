#property strict
#include <SnR/Structure.mqh>

const datetime ORIGIN=D'2024.01.01 00:00:00';

void Check(const string label,const bool ok,int &failures)
{
   if(!ok) failures++;
   PrintFormat("%s %s",ok ? "PASS" : "FAIL",label);
}

void TestBar(const ENUM_TIMEFRAMES frame,const int index,const bool mirror,MqlRates &bar)
{
   ZeroMemory(bar);
   bar.time=ORIGIN+(index-1)*PeriodSeconds(frame);
   bar.open=100; bar.close=100; bar.high=101; bar.low=99;
   if(index==260) { bar.high=104; bar.low=97; }
   if(index==270) { bar.high=105; bar.low=98; }
   if(index==280) { bar.high=107; bar.low=96; }
   if(index==281) bar.high=107;
   if(mirror)
   {
      const double high=bar.high;
      bar.high=200-bar.low;
      bar.low=200-high;
   }
}

bool Same(const SnrFrameClose &a,const SnrFrameClose &b)
{
   return a.advanced==b.advanced && a.reason==b.reason && a.index==b.index &&
          a.close_time==b.close_time && a.atr_valid==b.atr_valid && a.atr==b.atr &&
          a.warm==b.warm && a.trend==b.trend && a.pivot_high==b.pivot_high &&
          a.pivot_low==b.pivot_low && a.pivot_index==b.pivot_index && a.pivot_time==b.pivot_time &&
          a.pivot_high_price==b.pivot_high_price && a.pivot_low_price==b.pivot_low_price;
}

bool Feed(SnrFrame &stream,const MqlRates &bar,SnrFrameClose &out)
{
   return stream.Advance(bar,bar.time+PeriodSeconds(stream.Timeframe()),false,out) && out.advanced;
}

// Serialize the complete synthetic input prefix (integral OHLC) for restart.
// Recovery uses the declared origin and predecessor, never an empty trailing window.
string EncodeBar(const MqlRates &bar)
{
   return StringFormat("%I64d,%d,%d,%d,%d",(long)bar.time,(int)bar.open,(int)bar.high,(int)bar.low,(int)bar.close);
}

bool ReplayPrefix(const string &saved[],SnrFrame &restored)
{
   for(int i=0;i<ArraySize(saved);i++)
   {
      string fields[];
      if(StringSplit(saved[i],',',fields)!=5) return false;
      MqlRates bar={};
      bar.time=(datetime)StringToInteger(fields[0]);
      bar.open=StringToDouble(fields[1]); bar.high=StringToDouble(fields[2]);
      bar.low=StringToDouble(fields[3]); bar.close=StringToDouble(fields[4]);
      SnrFrameClose out;
      if(!Feed(restored,bar,out)) return false;
   }
   return true;
}

void PivotFixtures(const ENUM_TIMEFRAMES frame,const bool mirror,int &failures)
{
   SnrFrame stream;
   const string name=EnumToString(frame)+(mirror ? " mirrored" : " original");
   const int r=(frame==PERIOD_H4 ? 3 : 2);
   bool pivots=stream.Init("A",frame,ORIGIN,100),trend_ok=true,index_ok=true,range_ok=true;
   SnrFrameClose reference[365];
   string prefix[261];
   for(int n=1;n<=365;n++)
   {
      MqlRates bar;
      TestBar(frame,n,mirror,bar);
      if(n<=261) prefix[n-1]=EncodeBar(bar);
      if(!Feed(stream,bar,reference[n-1])) { pivots=false; break; }
      SnrFrameClose out=reference[n-1];
      const int p=n-r;
      const bool dual=p==260 || p==270;
      const bool high=dual || (p==280 && mirror),low=dual || (p==280 && !mirror);
      if(out.pivot_high!=high || out.pivot_low!=low) pivots=false;
      if(high || low)
      {
         MqlRates expected;
         TestBar(frame,p,mirror,expected);
         if(out.pivot_index!=p || out.pivot_time!=expected.time ||
            (high && out.pivot_high_price!=expected.high) ||
            (low && out.pivot_low_price!=expected.low)) pivots=false;
         double min_close,max_close;
         if(!stream.RecentRange(p,n,min_close,max_close) || min_close!=100 || max_close!=100) range_ok=false;
      }
      SnrTrend want=SNR_TREND_UNKNOWN;
      if(n>=270+r && n<280+r) want=(mirror ? SNR_TREND_BEAR : SNR_TREND_BULL);
      if(n>=280+r && n<360) want=SNR_TREND_NEUTRAL;
      if(out.trend!=want) trend_ok=false;
      if(out.index!=n || out.close_time!=bar.time+PeriodSeconds(frame) ||
         out.warm!=(n>250) || out.atr_valid!=(n>=14)) index_ok=false;
   }
   Check(name+" complete pivot stream",pivots,failures);
   Check(name+" structure and expiry",trend_ok,failures);
   Check(name+" availability and warmup",index_ok,failures);
   Check(name+" confirmation close range",range_ok,failures);

   int cuts[]={259,260+r-1,260+r,270+r-1,270+r,280+r-1,280+r,359,360};
   bool prefix_ok=true;
   for(int k=0;k<ArraySize(cuts);k++)
   {
      SnrFrame short_run,long_run;
      if(!short_run.Init("A",frame,ORIGIN,100) || !long_run.Init("A",frame,ORIGIN,100)) prefix_ok=false;
      for(int n=1;n<=365;n++)
      {
         MqlRates bar;
         TestBar(frame,n,mirror,bar);
         SnrFrameClose out;
         if(n<=cuts[k] && (!Feed(short_run,bar,out) || !Same(out,reference[n-1]))) prefix_ok=false;
         if(n>cuts[k]) { bar.high=130; bar.low=70; }
         if(!Feed(long_run,bar,out) || (n<=cuts[k] && !Same(out,reference[n-1]))) prefix_ok=false;
      }
      if(short_run.Count()!=cuts[k]) prefix_ok=false;
   }
   Check(name+" truncated and future-mutated prefixes",prefix_ok,failures);

   SnrFrame restored;
   bool recovery=restored.Init("A",frame,ORIGIN,100) && ReplayPrefix(prefix,restored);
   for(int n=262;n<=365;n++)
   {
      MqlRates bar;
      TestBar(frame,n,mirror,bar);
      SnrFrameClose out;
      if(!Feed(restored,bar,out) || !Same(out,reference[n-1])) recovery=false;
   }
   Check(name+" full-origin recovery at 261",recovery,failures);
}

void AtrFixtures(int &failures)
{
   SnrFrame a,b,alone,other_frame,a_reversed,b_outlier;
   bool ok=a.Init("A",PERIOD_M15,ORIGIN,100) && b.Init("B",PERIOD_M15,ORIGIN,200) &&
           alone.Init("A",PERIOD_M15,ORIGIN,100) && other_frame.Init("A",PERIOD_H4,ORIGIN,200) &&
           a_reversed.Init("A",PERIOD_M15,ORIGIN,100) && b_outlier.Init("B",PERIOD_M15,ORIGIN,200);
   bool values=true,isolated=true;
   SnrFrameClose out,ref,other;
   for(int n=1;n<=16;n++)
   {
      MqlRates bar,second;
      TestBar(PERIOD_M15,n,false,bar);
      if(n>=15) { bar.open=115; bar.high=116; bar.low=114; bar.close=115; }
      second=bar;
      second.open=200; second.high=201; second.low=199; second.close=200;
      if(n==15)
      {
         MqlRates forming=bar;
         forming.high=130;
         if(a.Advance(forming,bar.time+899,false,out) || out.reason!="FORMING_BAR" || a.Count()!=14) ok=false;
      }
      if(!Feed(b,second,other)) ok=false;
      if(!Feed(a,bar,out) || !Feed(alone,bar,ref) || !Same(out,ref)) isolated=false;
      if(other.atr_valid!=(n>=14) || (n>=14 && other.atr!=2)) values=false;
      SnrFrameClose reversed;
      if(!Feed(a_reversed,bar,reversed) || !Same(reversed,ref)) isolated=false;
      if(n==15) second.high=300;
      if(!Feed(b_outlier,second,other) || (n==15 && other.atr<=2)) isolated=false;
      second.time=ORIGIN+(n-1)*14400;
      if(!Feed(other_frame,second,other)) ok=false;
      if(out.atr_valid!=(n>=14) || out.pivot_high || out.pivot_low) values=false;
      if(n==14 && out.atr!=2) values=false;
      if(n==15 && out.atr!=3) values=false;
      if(n==16 && MathAbs(out.atr-41.0/14.0)>1e-12) values=false;
   }
   Check("ATR seed, true-range gap and Wilder recurrence",values,failures);
   Check("forming bar excluded; independent timeframe initialized",ok,failures);
   Check("interleaved symbols and frames preserve A",isolated,failures);
}

void IngestionFixtures(int &failures)
{
   SnrFrame a;
   SnrFrameClose out;
   MqlRates bar;
   TestBar(PERIOD_H1,1,false,bar);
   bool ok=a.Init("A",PERIOD_H1,ORIGIN,100) && Feed(a,bar,out);
   Check("first chronological close",ok && out.index==1,failures);
   Check("last bar duplicate is idempotent",a.Advance(bar,bar.time+3600,false,out) && !out.advanced &&
         out.reason=="ALREADY_CLOSED" && a.Count()==1,failures);
   bar.high=111;
   Check("revision requires replay",!a.Advance(bar,bar.time+3600,false,out) && out.reason=="REVISED_BAR",failures);
   TestBar(PERIOD_H1,3,false,bar);
   Check("unverified gap blocks advance",!a.Advance(bar,bar.time+3600,false,out) &&
         out.reason=="MISSING_BARS" && a.Count()==1,failures);
   Check("verified market closure counts only one actual bar",a.Advance(bar,bar.time+3600,true,out) &&
         out.index==2,failures);
   TestBar(PERIOD_H1,2,false,bar);
   Check("late bar requires replay",!a.Advance(bar,bar.time+3600,true,out) && out.reason=="OUT_OF_ORDER",failures);
   TestBar(PERIOD_H1,4,false,bar);
   bar.low=101;
   Check("invalid bid OHLC rejected",!a.Advance(bar,bar.time+3600,false,out) &&
         out.reason=="INVALID_BID_BAR" && a.Count()==2,failures);
   TestBar(PERIOD_H1,4,false,bar);
   bar.close=101;
   double lo,hi;
   Check("inclusive close range",Feed(a,bar,out) && a.RecentRange(1,3,lo,hi) && lo==100 && hi==101,failures);
   Check("invalid close range",!a.RecentRange(0,2,lo,hi) && !a.RecentRange(3,4,lo,hi),failures);
}

int OnStart(void)
{
   int failures=0;
   PivotFixtures(PERIOD_H1,false,failures);
   PivotFixtures(PERIOD_H4,false,failures);
   PivotFixtures(PERIOD_H1,true,failures);
   PivotFixtures(PERIOD_H4,true,failures);
   AtrFixtures(failures);
   IngestionFixtures(failures);
   PrintFormat("Structure fixture failures: %d",failures);
   return failures;
}
