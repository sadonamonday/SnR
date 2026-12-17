#property strict
#include <SnR/TesterFeed.mqh>
#include <SnR/Risk.mqh>
void Check(string name,bool ok,int &f) { Print((ok?"PASS ":"FAIL ")+name); if(!ok) f++; }
int OnStart()
{
   int f=0;
   datetime dates[4]={D'2023.03.26 01:00',D'2023.10.29 01:00',D'2024.03.31 01:00',D'2024.10.27 01:00'};
   for(int n=0;n<4;n++)
   {
      datetime t=dates[n]; bool spring=n%2==0;
      SnrOffsetInterval rows[2],ny[1];
      rows[0].from_utc=t-86400; rows[0].until_utc=t; rows[0].offset_seconds=spring?7200:10800;
      rows[1].from_utc=t; rows[1].until_utc=t+86400; rows[1].offset_seconds=spring?10800:7200;
      ny[0].from_utc=t-86400; ny[0].until_utc=t+86400; ny[0].offset_seconds=-14400;
      datetime local=t+7200,lo,hi,now,previous=t-1,out;
      string label=TimeToString(t)+" ";
      Check(label+"strict conversion rejects uncertainty",SnrConvertTime(rows,local,true,out)==(spring?SNR_TIME_NO_COVERAGE:SNR_TIME_AMBIGUOUS),f);
      Check(label+"transition bounds",SnrTransitionBounds(rows,local,lo,hi) && lo==t-3600 && hi==t,f);
      CSnrTesterFeed feed;
      ArrayResize(feed.windows,1);
      datetime civil=t-14400;
      feed.windows[0].date=civil-civil%86400; feed.windows[0].end=0;
      Check(label+"explicit closure accepted",feed.ClosedBetween(lo,hi,ny),f);
      feed.windows[0].end=t+3600;
      Check(label+"open session rejected",!feed.ClosedBetween(lo,hi,ny),f);
      feed.windows[0].date-=86400;
      Check(label+"missing calendar rejected",!feed.ClosedBetween(lo,hi,ny),f);
      bool ordered=true;
      for(int s=0;s<3600;s+=60)
      {
         if(!SnrTransitionBounds(rows,local+s,lo,hi) || !SnrSafetyClock(lo,hi,previous,now) || now<previous || now>hi) ordered=false;
         previous=now;
      }
      Check(label+"safety time monotonic bounded",ordered,f);
      Check(label+"repeated autumn interval cannot rewind",SnrTransitionBounds(rows,local,lo,hi) && SnrSafetyClock(lo,hi,previous,now) && now==previous,f);
      Check(label+"unique mapping resumes",SnrConvertTime(rows,local+3600,true,out)==SNR_TIME_OK && out>=previous,f);
      Check(label+"unique time not treated as uncertainty",!SnrTransitionBounds(rows,local+3600,lo,hi),f);
      Check(label+"backward safety time rejected",!SnrSafetyClock(t-3600,t,t+1,now),f);
      SnrSessionResult day={}; day.eligible=true; day.flatten_utc=t-86400; day.boundary_utc=t-85000;
      CSnrClosure closure;
      Check(label+"overdue liquidation and overnight detection retained",closure.Arm(day) &&
         closure.Observe(previous,false,true,false) && closure.Overnight()>0,f);
      CSnrPortfolioRisk risk;
      long boundary=(long)day.boundary_utc*1000;
      Check(label+"capital protection during frozen clock",risk.StartNew("dst",100000) &&
         risk.Observe(boundary,boundary,100000,true,true,false,false) &&
         risk.Observe((long)previous*1000,boundary,100000,true,true,false,false) &&
         risk.Observe((long)previous*1000,boundary,97000,true,false,false,false) && risk.NeedsLiquidation(),f);
      rows[1].from_utc=t+1;
      Check(label+"UTC coverage hole rejected",!SnrTransitionBounds(rows,local,lo,hi),f);
   }
   PrintFormat("DST fixture failures: %d",f); return f;
}
