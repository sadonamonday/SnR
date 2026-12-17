#property strict
#include <SnR/Analytics.mqh>

const datetime FIXTURE_FRIDAY=D'2024.03.08 16:00';
const datetime FIXTURE_MONDAY=D'2024.03.11 08:00';
void Check(const string name,const bool ok,int &failures)
{
   if(!ok) failures++;
   PrintFormat("%s %s",ok ? "PASS" : "FAIL",name);
}
void Schedule(const int period,SnrExpectedBar &rows[])
{
   int n=14400/period;
   ArrayResize(rows,2*n);
   for(int i=0;i<2*n;i++)
   {
      rows[i].open_utc=(i<n ? FIXTURE_FRIDAY : FIXTURE_MONDAY)+(i%n)*period;
      rows[i].verified_gap_before=i==n;
   }
}
MqlRates Bar(const datetime open)
{
   MqlRates bar={}; bar.time=open; bar.open=100; bar.low=99; bar.high=101; bar.close=100;
   return bar;
}
int OnStart()
{
   int f=0;
   SnrExpectedBar m[],h[],s[];
   Schedule(900,m); Schedule(3600,h); Schedule(14400,s);
   SnrOffsetInterval map[1];
   map[0].from_utc=FIXTURE_FRIDAY-86400; map[0].until_utc=FIXTURE_MONDAY+86400; map[0].offset_seconds=7200;
   CSnrMarketSeries quarters,hours,fours;
   string reason;
   bool initialized=quarters.Init("EURUSD","EURUSD.s",PERIOD_M15,m,map,reason) &&
                    hours.Init("EURUSD","EURUSD.s",PERIOD_H1,h,map,reason) &&
                    fours.Init("EURUSD","EURUSD.s",PERIOD_H4,s,map,reason);
   Check("verified dated series",initialized,f);
   if(!initialized) return f;
   MqlRates raw[],utc[];
   ArrayResize(raw,2);
   raw[0]=Bar(m[15].open_utc+7200); raw[1]=Bar(m[16].open_utc+7200);
   Check("server time round trip across weekend",quarters.Normalize(15,2,FIXTURE_MONDAY+900,raw,utc,reason) &&
         utc[0].time==m[15].open_utc && utc[1].time==FIXTURE_MONDAY,f);
   Check("future close blocks whole batch",!quarters.Normalize(15,2,FIXTURE_MONDAY+899,raw,utc,reason) &&
         reason=="FORMING_BAR" && ArraySize(utc)==0,f);
   raw[1].time++;
   Check("unexpected candle opens rejected",!quarters.Normalize(15,2,FIXTURE_MONDAY+900,raw,utc,reason) &&
         reason=="UNEXPECTED_BAR_TIME",f);
   raw[1].time--;
   raw[0].high=98;
   Check("invalid bid geometry rejected",!quarters.Normalize(15,2,FIXTURE_MONDAY+900,raw,utc,reason) &&
         reason=="INVALID_BID_OHLC",f);
   ArrayResize(raw,1);
   Check("missing candle rejected",!quarters.Normalize(15,2,FIXTURE_MONDAY+900,raw,utc,reason) &&
         reason=="SHORT_OR_REVERSED_HISTORY",f);
   CSnrMarketSeries damaged;
   m[16].verified_gap_before=false;
   Check("undeclared closure rejected at initialization",!damaged.Init("EURUSD","EURUSD.s",PERIOD_M15,m,map,reason),f);
   m[16].verified_gap_before=true;
   CSnrAnalytics engine;
   bool advanced=engine.Init("EURUSD",FIXTURE_FRIDAY,100);
   bool missing=false,skipped=false,duplicate=false;
   for(int i=0;i<32 && advanced;i++)
   {
      const datetime end=m[i].open_utc+900;
      MqlRates quarter=Bar(end-900),hour=Bar(end-3600),four=Bar(end-14400);
      SnrSignal d;
      bool due1=i%4==3,due4=i%16==15;
      if(i==15) missing=!engine.AdvanceScheduled(quarters,hours,fours,quarter,end,1,due1,hour,false,four,d) &&
                        d.reason=="UNVERIFIED_HTF_BOUNDARY";
      if(i==16)
      {
         MqlRates later=Bar(m[i+1].open_utc);
         skipped=!engine.AdvanceScheduled(quarters,hours,fours,later,end+900,1,false,hour,false,four,d) &&
                 d.reason=="SCHEDULE_MISMATCH";
      }
      advanced=engine.AdvanceScheduled(quarters,hours,fours,quarter,end,1,due1,hour,due4,four,d);
      if(!advanced) PrintFormat("advance %d: %s",i,d.reason);
      if(i==16) duplicate=!engine.AdvanceScheduled(quarters,hours,fours,quarter,end,1,due1,hour,due4,four,d);
   }
   Check("verified closure resumes all frame histories",advanced,f);
   Check("absent required H4 is retryable before mutation",missing,f);
   Check("reopening cannot skip first post-closure candle",skipped,f);
   Check("repeated post-closure candle suppressed",duplicate,f);
   SnrOffsetInterval fold[2];
   fold[0].from_utc=FIXTURE_FRIDAY-86400; fold[0].until_utc=FIXTURE_FRIDAY; fold[0].offset_seconds=10800;
   fold[1].from_utc=FIXTURE_FRIDAY; fold[1].until_utc=FIXTURE_MONDAY+86400; fold[1].offset_seconds=7200;
   raw[0]=Bar(FIXTURE_FRIDAY+7200);
   Check("ambiguous fall-back stamp quarantined",damaged.Init("EURUSD","EURUSD.s",PERIOD_M15,m,fold,reason) &&
         !damaged.Normalize(0,1,FIXTURE_FRIDAY+900,raw,utc,reason) && reason=="UNVERIFIED_SERVER_UTC",f);
   PrintFormat("Market data fixture failures: %d",f);
   return f;
}
