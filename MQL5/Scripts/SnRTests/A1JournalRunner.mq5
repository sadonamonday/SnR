#property strict
#define SNR_A1_PEAK_RESEARCH
#include <SnR/A1/Lifecycle.mqh>
int failures=0;
void Verify7(bool ok,string name)
{
   Print(ok ? "PASS " : "FAIL ",name);
   if(!ok) failures++;
}
int Lines7(string path)
{
   int h=FileOpen(path,FILE_READ|FILE_TXT|FILE_ANSI,0,CP_UTF8);
   if(h==INVALID_HANDLE) return -1;
   int n=0;
   while(!FileIsEnding(h)) { FileReadString(h); n++; }
   FileClose(h); return n;
}
void Example(CA1Research &j,int d)
{
   bool buy=d>0;
   ulong id=buy ? 101 : 201;
   A1Candidate c={}; c.id=buy ? "s1" : "s2"; c.direction=d;
   c.family=buy ? BREAKOUT_RETEST : REVERSAL; c.classification=buy ? "RETEST" : "BOUNCE";
   c.zone.symbol=buy ? "EURUSD" : "GBPUSD"; c.zone.lineage="Z"+JI(id); c.zone.kind=L1_SWING;
   c.zone.frame=PERIOD_H1; c.zone.age=buy ? 8 : 32; c.zone.bounces=buy ? 0 : 2; c.zone.version=1;
   c.zone.lower=1.099; c.zone.upper=1.101; c.invalidation=1.1-d*.0005;
   c.signal.m15.closed=buy ? 1704873600 : 1704978000;
   c.signal.m15.atr=.001; c.signal.h1.regime=buy ? REG_TRANSITIONAL : REG_RANGE;
   c.signal.bar.open=1.1; c.signal.bar.high=1.101; c.signal.bar.low=1.099; c.signal.bar.close=1.1+d*.0008;
   c.mask=buy ? 18 : 1; c.alignedMask=buy ? 2 : 0; c.developing=buy ? 0 : 1; c.confirmedMask=buy ? 18 : 0;
   A1Life life={}; life.first=(long)c.signal.m15.closed*1000+1000; life.last=life.first+120000;
   c.signal.cutoff=c.signal.m15.closed+1+(buy ? 315 : 10)*60; life.fillSpread=.0001;
   life.session=buy ? "LONDON" : "NY"; life.remaining=buy ? 360 : 55; life.regime=EnumToString(c.signal.h1.regime);
   life.gross=buy ? 75 : -50; life.commission=-2; life.trail=buy;
   life.exitWhy=buy ? "EOD" : "DEAL_REASON_SL";
   A1Plan p={}; p.point=.00001; p.entry=110000; p.terms.stop_points=110000-d*100;
   p.model=buy ? M2_PARTIAL_BE_TRAIL : M0_FIXED; p.target=buy ? 0 : 109800; p.reference=110000+d*200;
   j.now=c.signal.m15.closed;
   j.Signal(c,A1_MARKET_CONFIRMATION,life.session,JI(life.remaining),buy ? "s3|" : "","ADMITTED","MARKET",1.1,.0001,p.terms.stop_points*p.point,p.target*p.point,id);
   j.Event(c.id,id,"FILL","","1.1",.5,"DEAL",0,id,life.first/1000);
   MqlTick q={};
   q.time_msc=life.first+500; q.bid=buy ? 1.0998 : 1.1004; q.ask=q.bid+.0001;
   life.path.Observe(life.first,life.last,q,d,1.1,.001);
   q.time_msc=life.first+60000; q.bid=buy ? 1.101 : 1.0994; q.ask=q.bid+.0001;
   life.path.Observe(life.first,life.last,q,d,1.1,.001);
   q.time_msc=life.last; q.bid=buy ? 1.105 : 1.094; q.ask=q.bid+.0001;
   life.path.Observe(life.first,life.last,q,d,1.1,.001);
   Verify7(life.path.samples==2 && !life.path.hits[2] && life.path.hits[0]==life.first+60000 &&
      MathAbs(life.path.mae-(buy ? .2 : .5))<1e-8,"executable path stops before exit "+JI(d));
   life.path.Exit(life.first,life.last,buy ? 1.102 : 1.101,d,1.1,.001);
   q.time_msc=life.last+1;
   life.path.Observe(life.first,life.last,q,d,1.1,.001);
   Verify7(life.path.samples==3 && (buy ? life.path.hits[3]==life.last && !life.path.hits[4] :
      MathAbs(life.path.mae-1)<1e-8),"terminal deal only, no later quote "+JI(d));
   j.Deal(id,id,id,c.zone.symbol,d,"DEAL_ENTRY_IN",.5,1.1,0,-1,0,life.first);
   if(buy)
   {
      life.part=24.5; life.partLots=.25;
      j.Deal(id+1,id,id+1,c.zone.symbol,-d,"DEAL_ENTRY_OUT",.25,1.101,25,-.5,0,life.first+60000);
      j.Event(c.id,id,"PARTIAL_RESULT","","",.25,"CONFIRMED",0,id+1,life.first/1000+60);
      j.Event(c.id,id,"TRAIL_ACTIVE","","",.25,"M2",0,0,life.first/1000+61);
   }
   j.Deal(id+2,id,id+2,c.zone.symbol,-d,"DEAL_ENTRY_OUT",buy ? .25 : .5,buy ? 1.102 : 1.101,buy ? 50 : -50,buy ? -.5 : -1,0,life.last);
   j.Event(c.id,id,"FINAL_EXIT","","",buy ? .25 : .5,life.exitWhy,0,id+2,life.last/1000);
   j.Trade(c,p,life,id,id,1.1,.5,50,.0001,p.target);
   if(buy)
   {
      c.id="s3"; c.family=TREND_CONTINUATION; c.classification="PULLBACK";
      j.Signal(c,A1_MARKET_CONFIRMATION,life.session,"360","","REJECTED","SUPPRESSED",0,-1,0,0,0);
   }
}
int OnStart()
{
   CSnrPortfolioRisk restricted;
   Verify7(restricted.StartNew("researchGuard",100000) && !restricted.EnablePeakResearch() &&
           restricted.Observe(1000,1000,90000,true,true,false,false) && restricted.PeakBlocks() &&
           restricted.NeedsLiquidation() && !restricted.Ready(),"script cannot override at exactly ten percent");
   CSnrPortfolioRisk old,fresh,recovered;
   long day=1682024400000;
   Verify7(old.StartNew("prior2023",100261.56) && old.Observe(day,day,90693.45,true,true,false,false) &&
           old.Observe(1682080276000,day,90231.66,true,false,false,false) && old.PeakLatched() &&
           !old.DailyLatched(),"April 2023 latch from recorded values");
   string state=old.ExportState();
   Verify7(recovered.Restore("prior2023",state) && recovered.PeakLatched() && !recovered.Ready(),
           "explicit restore retains peak latch");
   Verify7(fresh.StartNew("independent2024",100000) && fresh.Peak()==100000 && !fresh.PeakLatched() &&
           !fresh.DailyLatched() && fresh.Slots()==0 && fresh.ReservedRisk()==0 && old.PeakLatched(),
           "independent capital, prior latch intact");
   A1Candidate c={}; c.direction=1; c.family=REVERSAL; c.signal.h4.swing=A1_BEARISH;
   A1Pattern list[2]={};
   list[0].family=P5_CANDLE; list[0].direction=1; list[0].pin=true; list[0].state=CONFIRMED; list[0].id="yes"; list[0].seconds=900;
   list[1]=list[0]; list[1].state=DEVELOPING; list[1].id="no";
   A1PatternGate(c,list,A1_PATTERN_OFF,.5);
   Verify7(JContext(c)=="OPPOSED,yes=P5_CANDLE/PIN|,","confirmed instance only, H4 relative side");
   c.family=BREAKOUT_RETEST; c.breakoutContext.regime=REG_RANGE;
   Verify7(StringFind(JContext(c),",REG_RANGE")>0,"pre-break context");

   A1Excursion april={};
   MqlTick tick={}; tick.time_msc=1712751303500; tick.bid=1.101; tick.ask=1.1011;
   april.Observe(1712751303000,1712751304000,tick,1,1.1,.001);
   Verify7(StringFind(april.Fields(),",0.5,0.5,,,")>=0,"milestones use elapsed broker time independently of UTC offset");
   long price,tp;
   Verify7(A1Grid(.66238,.00001,price) && SnrTargetPoints(false,(double)price,66520,1,tp,2) &&
           tp==65674,"executable five-digit price does not add a phantom tick to 2R");
   for(int i=0;i<3;i++)
   {
      CA1Research j;
      Verify7(j.Open("fixture"+JI(i),(A1JournalLevel)i),"unique output "+JI(i));
      j.Meta("run",j.run); j.Meta("deposit","10000"); j.Meta("currency","ZAR"); j.Meta("synthetic","true");
      j.Meta("limitations","Synthetic, no actual orders"); j.Meta("balance_change","21"); j.Meta("reconciliation","TOTAL_MATCH");
      Example(j,1); Example(j,-1);
      j.Capital(1700000000,true,90000,100000,90000,"EURUSD/position=1|");
      j.completed=true; j.Close();
      Verify7(j.peakStop==1700000000 && Lines7(j.dir+"capital.csv")==2,"one breaker observation "+JI(i));
      Verify7(!j.failed && Lines7(j.dir+"trades.csv")==3 && Lines7(j.dir+"deals.csv")==6,"one trade per lifecycle "+JI(i));
      Verify7(i ? Lines7(j.dir+"signals.csv")==4 && Lines7(j.dir+"management.csv")==7 :
         !FileIsExist(j.dir+"signals.csv") && !FileIsExist(j.dir+"management.csv"),"mode selection "+JI(i));
      Verify7(i==2 ? Lines7(j.dir+"debug.csv")==4 : !FileIsExist(j.dir+"debug.csv"),"debug isolation "+JI(i));
   }
   PrintFormat("fixture failures: %d",failures);
   return failures;
}
