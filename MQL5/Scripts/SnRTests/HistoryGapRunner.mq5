#property strict
#include <SnR/Analytics.mqh>
void Check(string name,bool ok,int &f) { Print((ok ? "PASS " : "FAIL ")+name); if(!ok) f++; }
MqlRates Bar(datetime t) { MqlRates b={}; b.time=t; b.open=100; b.high=101; b.low=99; b.close=100; return b; }
int OnStart()
{
 int f=0; datetime origin=D'2022.12.26 20:00'; string why;
 SnrOffsetInterval map[1]; map[0].from_utc=origin-86400; map[0].until_utc=origin+86400; map[0].offset_seconds=0;
 SnrExpectedBar m[4],h[2],q[1];
 for(int i=0;i<4;i++) { m[i].open_utc=origin+(i<3 ? i : 4)*900; m[i].verified_gap_before=i==3; }
 for(int i=0;i<2;i++) { h[i].open_utc=origin+i*3600; h[i].verified_gap_before=false; }
 q[0].open_utc=origin; q[0].verified_gap_before=false;
 CSnrMarketSeries quarters,hours,fours;
 Check("independent schedules",quarters.Init("NZDUSD","NZDUSD",PERIOD_M15,m,map,why) && hours.Init("NZDUSD","NZDUSD",PERIOD_H1,h,map,why) && fours.Init("NZDUSD","NZDUSD",PERIOD_H4,q,map,why),f);
 CSnrAnalytics engine; engine.Init("NZDUSD",origin,100); SnrSignal signal; MqlRates empty={}; bool ok=true;
 for(int i=0;i<3;i++) { MqlRates b=Bar(m[i].open_utc); ok=ok && engine.AdvanceScheduled(quarters,hours,fours,b,b.time+900,1,false,empty,false,empty,signal); }
 Check("prefix before missing M15",ok,f);
 MqlRates hour=Bar(origin);
 Check("H1 closes without M15",engine.AdvanceHigherScheduled(hours,fours,origin+3600,true,hour,false,empty,why),f);
 Check("duplicate H1 rejected",!engine.AdvanceHigherScheduled(hours,fours,origin+3600,true,hour,false,empty,why),f);
 MqlRates b=Bar(m[3].open_utc);
 Check("next M15 resumes with declared gap",engine.AdvanceScheduled(quarters,hours,fours,b,b.time+900,1,false,empty,false,empty,signal),f);
 MqlRates raw[1],closed[]; raw[0]=hour;
 Check("forming higher bar still rejected",!hours.Normalize(0,1,origin+3599,raw,closed,why) && why=="FORMING_BAR",f);
 raw[0].time++;
 Check("wrong bar timestamp still rejected",!hours.Normalize(0,1,origin+3600,raw,closed,why) && why=="UNEXPECTED_BAR_TIME",f);
 bool due,gap;
 Check("consumed shorter schedule has no further close",quarters.NextDue(4,origin+7200,due,gap) && !due,f);
 PrintFormat("fixture failures: %d",f); return f;
}
