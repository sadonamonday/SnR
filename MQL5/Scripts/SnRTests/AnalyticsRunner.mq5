#property strict
#include <SnR/Analytics.mqh>

void Check(const string name,const bool passed,int &failures)
{
   PrintFormat("%s %s",passed ? "PASS" : "FAIL",name);
   if(!passed) failures++;
}

#include "AnalyticalBars.mqh"
string Observation(const SnrSignal &s)
{
   return IntegerToString(s.scheduled_close)+"|"+s.reason+"|"+EnumToString(s.trend_h1)+"|"+
          EnumToString(s.trend_h4)+"|"+DoubleToString(s.confirmation_atr,15)+"|"+s.zone.id+
          "|"+IntegerToString(s.zone.version)+"|"+IntegerToString(s.zone.visits)+"|"+
          IntegerToString(s.opening_h4_count)+"|"+s.nearest_opposing_h4.id;
}
void PredicateCases(const bool support,int &failures)
{
   CSnrZoneBook book;
   book.Init("EURUSD",PERIOD_H1);
   SnrFrameClose event={};
   event.advanced=true; event.index=1; event.close_time=3600;
   book.ApplyClose(event,101,0,0);
   event.index=2; event.close_time=7200; event.pivot_index=1; event.pivot_time=1;
   event.atr_valid=true; event.atr=10./3; event.pivot_low=support; event.pivot_high=!support;
   event.pivot_low_price=101; event.pivot_high_price=101;
   book.ApplyClose(event,101,101,101);
   SnrZoneView views[];
   if(!book.Snapshot(views) || ArraySize(views)!=1) { Check("predicate fixture setup",false,failures); return; }
   double prior=support ? 103 : 99;
   SnrTrend trend=support ? SNR_TREND_BULL : SNR_TREND_BEAR;
   MqlRates bar={};
   bar.low=support ? 100 : 98; bar.high=support ? 104 : 102; bar.close=prior;
   SnrSignal s={};
   SnrEvaluateSignal(trend,trend,bar,prior,views,book,1,s);
   Check("inclusive far boundary qualifies",s.selected && s.reason=="A0_CANDIDATE",failures);
   SnrEvaluateSignal(trend,SNR_TREND_NEUTRAL,bar,prior,views,book,1,s);
   Check("unaligned trends suppressed",!s.selected && s.reason=="TREND_UNALIGNED",failures);
   bar.close=support ? 102 : 100;
   SnrEvaluateSignal(trend,trend,bar,prior,views,book,1,s);
   Check("boundary close fails",!s.selected && s.reason=="NO_REJECTION",failures);
   bar.close=prior;
   if(support) bar.low=99; else bar.high=103;
   SnrEvaluateSignal(trend,trend,bar,prior,views,book,1,s);
   Check("far-side pierce fails",!s.selected && s.reason=="NO_REJECTION",failures);
   if(support) bar.low=101; else bar.high=101;
   book.Lock(views[0].id,1);
   SnrEvaluateSignal(trend,trend,bar,prior,views,book,1,s);
   Check("post-opening fill lock observed",s.selected && s.reason=="LINEAGE_LOCKED",failures);
   ArrayResize(views,2); views[1]=views[0];
   views[1].version++; views[1].lower+=support ? .25 : -.25;
   views[1].upper+=support ? .25 : -.25;
   SnrEvaluateSignal(trend,trend,bar,prior,views,book,2,s);
   Check("nearest stale winner rejects once",s.selected && s.reason=="VERSION_CHANGED",failures);
}
int OnStart()
{
   int failures=0;
   PredicateCases(true,failures); PredicateCases(false,failures);
   const int prefix=4400;
   string reference[]; ArrayResize(reference,prefix);
   bool ok=true,match=true,missing=false,duplicate=false,forming=false;
   int candidates=0,warm=0;
   for(int run=0;run<3;run++)
   {
      CSnrAnalytics state;
      MqlRates hour={},four={};
      ok=ok && state.Init("EURUSD",D'2024.01.01',100);
      int length=run==0 ? prefix : prefix+160;
      for(int i=0;i<length && ok;i++)
      {
         MqlRates bar=Bar(i,run==2 && i>=prefix);
         Aggregate(hour,bar,i%4==0); Aggregate(four,bar,i%16==0);
         SnrSignal s;
         bool h=i%4==3,f=i%16==15;
         datetime end=bar.time+900;
         if(i==15) missing=!state.Advance(bar,end,1,h,hour,false,four,s) && s.reason=="UNVERIFIED_HTF_BOUNDARY";
         if(i==16) forming=!state.Advance(bar,end-1,1,h,hour,f,four,s) && s.reason=="FORMING_BAR";
         ok=state.Advance(bar,end,1,h,hour,f,four,s);
         if(!ok) { PrintFormat("failed at %d: %s",i,s.reason); break; }
         if(i<prefix)
         {
            if(run==0) { reference[i]=Observation(s); if(s.reason=="A0_CANDIDATE") candidates++; if(s.reason=="WARMUP") warm++; }
            else if(reference[i]!=Observation(s)) match=false;
         }
         if(i==18) duplicate=!state.Advance(bar,end,1,h,hour,f,four,s) && s.reason=="ALREADY_PROCESSED";
      }
   }
   Check("forming, duplicate and missing HTF boundary",forming && duplicate && missing,failures);
   Check("prefix equals longer replay and mutated future",ok && match,failures);
   Check("all three frames warm before first decision",warm==4015,failures);
   PrintFormat("Synthetic prefix contains %d candidates",candidates);
   Check("replay exercises qualifying decisions",candidates>0,failures);
   PrintFormat("Analytics fixture failures: %d",failures);
   return failures;
}
