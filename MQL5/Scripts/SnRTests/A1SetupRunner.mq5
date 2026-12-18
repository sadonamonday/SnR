#property strict
#include <SnR/A1/ContextFeed.mqh>
int failures=0;
const datetime epoch5=D'2024.01.08 09:00';
void Check(bool pass,string name)
{
   if(!pass) failures++;
   Print(pass ? "PASS " : "FAIL ",name);
}
A1Config SetupConfig()
{
   A1Config cfg={};
   cfg.levels=A1_LEVEL_SWING; cfg.regime=A1_REGIME_SETUP_SPECIFIC;
   return cfg;
}
A1SetupFrame Frame(int i,double o,double h,double l,double close,int d=1)
{
   A1SetupFrame f={};
   f.bar.time=epoch5+i*900; f.previous.time=f.bar.time-900;
   f.bar.open=d>0 ? o : 220-o; f.bar.high=d>0 ? h : 220-l;
   f.bar.low=d>0 ? l : 220-h; f.bar.close=d>0 ? close : 220-close;
   f.previous.close=d>0 ? 105 : 115; f.previous.high=106; f.previous.low=114;
   if(d>0) f.previous.low=104; else f.previous.high=116;
   f.m15.closed=f.bar.time+900; f.m15.bars=300+i; f.priorATR=2; f.m15.atr=3;
   f.h1.regime=REG_RANGE; f.beforeH1.regime=REG_COMPRESSION; f.h4.regime=REG_BEARISH_TREND;
   f.h1.closed=f.bar.time; f.beforeH1.closed=f.bar.time; f.h4.closed=epoch5-3600;
   f.cutoff=epoch5+7*3600; f.day=epoch5-16*3600; f.warm=true; f.session=true;
   return f;
}
A1Level Zone5(int d,bool support=true)
{
   A1Level z={}; z.id="zone-v1"; z.lineage="zone"; z.symbol="EURUSD"; z.version=1;
   z.support=d>0 ? support : !support; z.confirmed=epoch5-3600; z.created=z.confirmed;
   z.lower=d>0 ? 100 : 118; z.upper=d>0 ? 102 : 120; z.centre=d>0 ? 101 : 119;
   return z;
}
void Reversals5(int d)
{
   CA1Setups engine;
   A1Config cfg=SetupConfig(); cfg.reversal=true;
   A1Pattern p[]; A1Level z[1]; z[0]=Zone5(d);
   engine.Init(cfg,.5);
   A1SetupFrame f=Frame(0,103,106,101,105,d);
   bool advanced=engine.Advance(f,z,p);
   if(ArraySize(engine.candidates)) A1JournalCandidate(engine.candidates[0]);
   Check(advanced && engine.chosen==0 && engine.candidates[0].direction==d &&
      engine.candidates[0].classification=="BOUNCE" && engine.candidates[0].invalidation==(d>0 ? 100 : 120),"A mirrored bounce and structural boundary");
   Check(!engine.Advance(f,z,p),"A duplicate close rejected");
   f=Frame(1,103,106,99,105,d);
   Check(engine.Advance(f,z,p) && engine.chosen==0 && engine.candidates[0].classification=="SPRING" &&
      engine.candidates[0].invalidation==(d>0 ? 99 : 121),"A spring at exact pre-signal penetration cap");
   f=Frame(2,103,106,98.99,105,d);
   Check(engine.Advance(f,z,p) && engine.chosen<0,"A excessive penetration rejected despite larger current ATR");
   f=Frame(3,103,110,101,103,d);
   Check(engine.Advance(f,z,p) && engine.chosen<0,"A weak close rejected");
   f=Frame(4,103,106,101,105,d); z[0].confirmed=f.bar.time+1;
   Check(engine.Advance(f,z,p) && engine.chosen<0,"A future zone unavailable");
   z[0]=Zone5(d); f=Frame(5,103,106,101,105,d); f.h1.regime=REG_TRANSITIONAL;
   Check(engine.Advance(f,z,p) && engine.chosen<0,"A setup-specific range gate");
   cfg.regime=A1_REGIME_OFF; engine.Init(cfg,.5);
   Check(engine.Advance(f,z,p) && engine.chosen==0,"regime off permits other known regimes");
   f=Frame(6,103,106,101,105,d); f.h1.regime=REG_UNKNOWN;
   Check(engine.Advance(f,z,p) && engine.chosen<0,"unknown regime fails closed");
   cfg.reversal=false; engine.Init(cfg,.5);
   f=Frame(7,103,106,101,105,d);
   Check(engine.Advance(f,z,p) && !ArraySize(engine.candidates),"disabled setup ignored");
}
void Retests5(int d)
{
   A1Config cfg=SetupConfig(); cfg.breakout_retest=true;
   CA1Setups engine;
   A1Pattern p[]; A1Level z[1],empty[];
   for(int scenario=0;scenario<7;scenario++)
   {
      engine.Init(cfg,.5); z[0]=Zone5(d,false);
      A1SetupFrame f=Frame(0,101,104,100,103.5,d);
      f.previous.close=d>0 ? 102 : 118;
      f.m15.atr=10; f.h1.regime=REG_RANGE;
      if(scenario==2) f.beforeH1.regime=REG_RANGE;
      if(scenario==3) f.cutoff=epoch5+1800;
      if(scenario==4) f.bar.open=d>0 ? 103 : 117;
      if(scenario==5) f.bar.close=d>0 ? 102.5 : 117.5;
      bool ok=engine.Advance(f,z,p) && engine.chosen<0;
      z[0].upper=200;
      if(scenario==1)
      {
         f=Frame(1,103,104,98,99,d);
         ok=ok && engine.Advance(f,empty,p);
      }
      int at=scenario==6 ? 17 : (scenario==1 ? 2 : 1);
      for(int i=1;i<at && scenario==6;i++)
      {
         f=Frame(i,105,106,104,105,d);
         ok=ok && engine.Advance(f,empty,p);
      }
      f=Frame(at,103,105,102.125,104.5,d);
      ok=ok && engine.Advance(f,empty,p);
      if(scenario==0)
      {
         Check(ok && engine.chosen==0 && engine.candidates[0].direction==d && engine.candidates[0].frozenATR==2 &&
            engine.candidates[0].breakout.time==epoch5 && engine.candidates[0].invalidation==(d>0 ? 100 : 120),
            "B later retest uses pre-break regime, ATR and frozen version");
         f=Frame(2,103,105,101,104.5,d);
         Check(engine.Advance(f,empty,p) && engine.chosen<0,"B consumed retest cannot repeat");
      }
      else Check(ok && engine.chosen<0,"B wrong edge, regime, cutoff, body, threshold or expiry "+IntegerToString(scenario));
   }
}
void Continuations5(int d)
{
   A1Config cfg=SetupConfig(); cfg.trend_continuation=true;
   CA1Setups engine;
   A1Pattern p[]; A1Level z[1],empty[];
   for(int scenario=0;scenario<6;scenario++)
   {
      engine.Init(cfg,.5); z[0]=Zone5(d);
      A1SetupFrame f=Frame(0,99,102,96,100,d);
      f.m15.confirmed=true; f.m15.event.high=d<0; f.m15.event.index=scenario==3 ? 286 : 295;
      f.m15.event.price=d>0 ? 96 : 124; f.m15.event.confirmed=f.m15.closed; f.m15.event.extreme_open=epoch5-3600;
      bool ok=engine.Advance(f,empty,p);
      f=Frame(1,105,106,104,104,d); f.m15.confirmed=true; f.m15.event.high=d>0;
      f.m15.event.index=300; f.m15.event.price=d>0 ? 106 : 114;
      f.m15.event.counter_price=0;
      f.m15.atr=scenario==4 ? 5.01 : 5;
      f.m15.event.confirmed=f.m15.closed; f.m15.event.extreme_open=f.bar.time;
      ok=ok && engine.Advance(f,empty,p);
      f=Frame(2,104,105,scenario==1 ? 95 : 101,103,d);
      if(scenario==2) ok=ok && engine.Advance(f,empty,p);
      else ok=ok && engine.Advance(f,z,p);
      int at=scenario==5 ? 14 : 3;
      for(int i=3;i<at;i++)
      {
         f=Frame(i,104,105,103,104,d);
         ok=ok && engine.Advance(f,empty,p);
      }
      f=Frame(at,104,108,103,107,d);
      f.h1.regime=d>0 ? REG_BULLISH_TREND : REG_BEARISH_TREND;
      ok=ok && engine.Advance(f,empty,p);
      if(scenario==0)
         Check(ok && engine.chosen==0 && engine.candidates[0].direction==d &&
            engine.candidates[0].invalidation==(d>0 ? 101 : 119) && engine.candidates[0].frozenATR==5,
            "C impulse at two ATR, prior contact, two-bar trigger, observed extreme");
      else Check(ok && engine.chosen<0,"C A-breach, missing contact, duration, size or expiry "+IntegerToString(scenario));
   }
}
void ConfirmationLow()
{
   CA1Setups engine;
   A1Config cfg=SetupConfig(); cfg.trend_continuation=true; engine.Init(cfg,.5);
   A1Pattern p[]; A1Level z[1]; z[0]=Zone5(1);
   z[0].lower=1.0016; z[0].upper=1.0018; z[0].centre=1.0017;
   A1SetupFrame f=Frame(0,1.0001,1.0015,1,1.0014);
   f.m15.atr=.001; f.m15.confirmed=true; f.m15.event.index=299;
   f.m15.event.price=1; f.m15.event.confirmed=f.m15.closed; f.m15.event.extreme_open=f.bar.time;
   bool ok=engine.Advance(f,z,p);
   CA1Swings swings;
   f=Frame(1,1.0023,1.003,1.0001,1.0029); f.m15.atr=.001;
   ok=ok && !swings.Advance(300,f.bar,f.m15.closed,.001,f.m15.event) && engine.Advance(f,z,p);
   f=Frame(2,1.0028,1.0029,1.001,1.002); f.m15.atr=.001;
   f.m15.confirmed=swings.Advance(301,f.bar,f.m15.closed,.001,f.m15.event);
   ok=ok && f.m15.confirmed && f.m15.event.counter_price==1.001 && engine.Advance(f,z,p);
   f=Frame(3,1.002,1.0022,1.0017,1.0019); f.m15.atr=.001;
   ok=ok && engine.Advance(f,z,p);
   f=Frame(4,1.0018,1.0027,1.0017,1.0026); f.m15.atr=.001;
   f.previous.high=1.0022; f.h1.regime=REG_BULLISH_TREND;
   Check(ok && engine.Advance(f,z,p) && !ArraySize(engine.candidates),"C rejects 67 percent confirmation retrace despite later 1.0017");
}
A1Candidate Sample5(int i,int d=1)
{
   A1Candidate c={};
   c.id="candidate"+IntegerToString(i); c.lineage="lineage"; c.reason="SELECTED"; c.family=REVERSAL;
   c.zone=Zone5(d); c.signal=Frame(i,103,106,101,105,d); c.direction=d;
   c.invalidation=d>0 ? 100 : 120;
   return c;
}
void Patterns5()
{
   A1Candidate c=Sample5(0);
   A1Pattern p[1]; ZeroMemory(p);
   p[0].known=epoch5; p[0].id="P1"; p[0].direction=1; p[0].family=P1_DOUBLE;
   p[0].state=DEVELOPING; p[0].extreme=103.5;
   Check(A1PatternGate(c,p,A1_PATTERN_GEOMETRIC_ONLY,.5) && c.geometric,"aligned developing P1 within exact proximity");
   p[0].seconds=3600; p[0].firstTurn=epoch5; c.zone.frame=PERIOD_H1; c.zone.origin=epoch5;
   Check(!A1PatternGate(c,p,A1_PATTERN_ALIGNED,.5),"self-origin developing P1 excluded");
   InpA1PatternGateV2=OFF_LEGACY;
   Check(A1PatternGate(c,p,A1_PATTERN_ALIGNED,.5),"legacy accepts same turn");
   InpA1PatternGateV2=ON;
   p[0].firstTurn=0; p[0].extreme=103.51;
   Check(!A1PatternGate(c,p,A1_PATTERN_ALIGNED,.5) && A1PatternGate(c,p,A1_PATTERN_OFF,.5),"far geometry excluded and pattern off bypasses gate");
   p[0].family=P5_CANDLE; p[0].pin=true; p[0].big_shadow=true; p[0].state=CONFIRMED;
   p[0].candleLow=101; p[0].candleHigh=104; p[0].candleClose=c.signal.m15.closed-1800;
   Check(A1PatternGate(c,p,A1_PATTERN_ALIGNED,.5),"H1 candle at 30 minutes");
   p[0].candleClose--;
   Check(!A1PatternGate(c,p,A1_PATTERN_ALIGNED,.5),"stale H1 candle");
   p[0].seconds=900; p[0].candleClose=c.signal.m15.closed; p[0].candleLow=103.51;
   Check(!A1PatternGate(c,p,A1_PATTERN_ALIGNED,.5),"distant candle");
   p[0].candleLow=101;
   A1Pattern conflict[2]; conflict[0]=p[0]; conflict[1]=p[0]; conflict[1].direction=-1;
   Check(!A1PatternGate(c,conflict,A1_PATTERN_ALIGNED,.5) && c.patternConflict,"confirmed opposition veto");
   conflict[1].state=DEVELOPING;
   Check(A1PatternGate(c,conflict,A1_PATTERN_ALIGNED,.5),"developing opposition ignored");
   Check(A1PatternGate(c,p,A1_PATTERN_CANDLE_ONLY,.5) && StringFind(c.patterns,"BIG_SHADOW")>=0 &&
      !A1PatternGate(c,p,A1_PATTERN_GEOMETRIC_ONLY,.5),"P5 candle-only and geometry-only modes");
   p[0].family=P6_INSIDE; p[0].state=BROKEN_OUT; p[0].breakout=epoch5+901;
   c.family=BREAKOUT_RETEST;
   Check(!A1PatternGate(c,p,A1_PATTERN_ALIGNED,.5),"future inside breakout unavailable");
   p[0].upper.price=101; p[0].breakout=epoch5-901;
   Check(!A1PatternGate(c,p,A1_PATTERN_ALIGNED,.5),"old inside breakout");
   p[0].breakout=epoch5+900;
   Check(A1PatternGate(c,p,A1_PATTERN_ALIGNED,.5),"B confirmed inside breakout available");
   p[0].direction=-1;
   Check(!A1PatternGate(c,p,A1_PATTERN_CANDLE_ONLY,.5),"opposing pattern rejected");
   p[0].direction=1; p[0].family=P3_FLAG; p[0].extreme=101;
   c.family=TREND_CONTINUATION;
   Check(A1PatternGate(c,p,A1_PATTERN_ALIGNED,.5),"C aligned flag");
}
void Arbitration5()
{
   A1Candidate list[3];
   for(int i=0;i<3;i++) { list[i]=Sample5(i); list[i].reason=""; }
   list[0].family=TREND_CONTINUATION; list[2].family=BREAKOUT_RETEST;
   string suppressed;
   Check(A1Arbitrate(list,suppressed)==2 && StringFind(suppressed,list[0].id)>=0 &&
      StringFind(suppressed,list[1].id)>=0,"B wins A and C with suppressed IDs");
   for(int i=0;i<3;i++) list[i].reason="";
   list[2].direction=-1;
   Check(A1Arbitrate(list,suppressed)<0 && list[0].reason=="OPPOSING_SETUPS" &&
      list[2].reason=="OPPOSING_SETUPS","opposite simultaneous signals reject all");
   list[0].reason=""; list[1].reason=""; list[2].reason="PATTERN";
   Check(A1Arbitrate(list,suppressed)==1,"A wins C");
}
A1Quote Quote5(const A1Candidate &c)
{
   A1Quote q={}; q.tick_ms=(long)c.signal.m15.closed*1000+1; q.receipt_ms=q.tick_ms+1;
   q.bid=c.direction>0 ? 104 : 115; q.ask=q.bid+1;
   q.tick=.25; q.point=.01; q.stops=25; q.freeze=10;
   q.available=true; q.eligible=true; q.version_ok=true;
   return q;
}
void AreaAudit()
{
   CA1Entry e;
   CSnrPortfolioRisk risk;
   A1Candidate c=Sample5(0);
   c.zone.lower=1.08; c.zone.upper=1.0812; c.zone.frame=PERIOD_H1;
   long day=(long)c.signal.day*1000;
   A1Quote q=Quote5(c);
   bool ok=risk.StartNew("area",10000) && risk.Observe(day,day,10000,true,true,false,false) &&
      e.Offer(c,A1_MARKET_CONFIRMATION) && e.Price(q,30) && e.Reserve(risk,45) &&
      e.Reconcile(risk,20,0,20,false) && e.Reconcile(risk,0,0,0,true);
   c=Sample5(1); c.lineage="other"; c.zone.frame=PERIOD_H4; c.signal.m15.atr=.001;
   c.zone.lower=1.0805; c.zone.upper=1.083;
   Check(ok && !e.Offer(c,A1_MARKET_CONFIRMATION) && e.reason=="DAILY_AREA_LOCK","Monday overlapping H4 long");
   c.signal.m15.closed+=900; c.direction=-1;
   Check(e.Offer(c,A1_MARKET_CONFIRMATION),"Monday opposite side");
   e.Service(c.signal.cutoff,0,false);
   c.signal.day+=86400; c.signal.m15.closed+=86400; c.signal.cutoff+=86400; c.direction=1;
   Check(e.Offer(c,A1_MARKET_CONFIRMATION),"Tuesday same area");
}
void Entry5(int d)
{
   CA1Entry e;
   A1Candidate c=Sample5(0,d);
   A1Quote q=Quote5(c);
   bool ok=e.Offer(c,A1_MARKET_CONFIRMATION);
   q.tick_ms--;
   Check(ok && !e.Price(q,30) && e.state==WAITING_QUOTE,"equal-time quote excluded");
   q.tick_ms++;
   Check(e.Price(q,30) && e.price==(d>0 ? q.ask : q.bid) && !e.Price(q,30),"first executable side consumed once");
   CSnrPortfolioRisk risk;
   long day=(long)c.signal.day*1000;
   ok=risk.StartNew("A1TEST",10000) && risk.Observe(day,day,10000,true,true,false,false);
   Check(ok && !e.Reserve(risk,50.01) && e.reason=="TRADE_RISK" && !e.Offer(c,A1_STOP_CONFIRMATION),
      "risk rejection consumes signal without fallback");
   c=Sample5(1,d); q=Quote5(c);
   Check(e.Offer(c,A1_STOP_CONFIRMATION) && e.Price(q,30) && e.price==(d>0 ? 106.25 : 113.75) &&
      e.Reserve(risk,50) && risk.Slots()==1,"native tick stop and risk reservation");
   e.Service(c.signal.m15.closed+900,c.signal.m15.bars+1,false);
   Check(e.state==RISK_RESERVED,"pending survives one completed M15");
   e.Service(c.signal.m15.closed+1800,c.signal.m15.bars+2,false);
   Check(e.state==CANCEL_REQUIRED && risk.Slots()==1 && e.Reconcile(risk,0,0,0,true) && risk.Slots()==0,
      "pending expiry holds risk until confirmed flat");
   c=Sample5(4,d); q=Quote5(c); q.freeze=125;
   Check(e.Offer(c,A1_STOP_CONFIRMATION) && !e.Price(q,30) && e.reason=="INVALID_STOP_PRICE","freeze boundary rejection");
   c=Sample5(5,d); q=Quote5(c); q.stops=126;
   Check(e.Offer(c,A1_STOP_CONFIRMATION) && !e.Price(q,30),"broker minimum distance rejection");
   c=Sample5(6,d); q=Quote5(c);
   if(d>0) q.ask=107; else q.bid=113;
   Check(e.Offer(c,A1_STOP_CONFIRMATION) && !e.Price(q,30) && e.state==ENTRY_IDLE,"missed stop never becomes market");
   c=Sample5(7,d); q=Quote5(c);
   ok=e.Offer(c,A1_STOP_CONFIRMATION) && e.Price(q,30);
   e.Service(c.signal.m15.closed+2,c.signal.m15.bars,true);
   Check(ok && e.state==ENTRY_IDLE && e.reason=="SETUP_INVALIDATED","pending invalidation");
   c=Sample5(8,d); q=Quote5(c);
   ok=e.Offer(c,A1_STOP_CONFIRMATION) && e.Price(q,30);
   e.Service(c.signal.cutoff,c.signal.m15.bars,false);
   Check(ok && e.state==ENTRY_IDLE && e.reason=="ENTRY_CUTOFF","pending cutoff");
   c=Sample5(9,d); q=Quote5(c);
   ok=e.Offer(c,A1_MARKET_CONFIRMATION) && e.Price(q,30) && e.Reserve(risk,45);
   A1Candidate another=Sample5(10,d);
   Check(ok && !e.Offer(another,A1_MARKET_CONFIRMATION) && e.reason=="SYMBOL_OCCUPIED","single symbol capacity");
   ok=e.Reconcile(risk,20,25,20,false) && e.Reconcile(risk,0,0,0,true);
   c=Sample5(11,d);
   Check(ok && !e.Offer(c,A1_MARKET_CONFIRMATION) && e.reason=="DAILY_LINEAGE_LOCK","partial fill locks lineage");
   c=Sample5(12,d); c.signal.day+=86400; c.signal.m15.closed+=86400; c.signal.cutoff+=86400;
   Check(e.Offer(c,A1_MARKET_CONFIRMATION),"new FX day releases flat lineage");
}
bool Feed5(int length,string &trace)
{
   CA1ContextFeed feed;
   feed.pair="EURUSD";
   SnrOffsetInterval civil[1];
   civil[0].from_utc=epoch5-86400; civil[0].until_utc=epoch5+3*86400; civil[0].offset_seconds=0;
   ArrayResize(feed.windows,2);
   for(int i=0;i<2;i++)
   {
      feed.windows[i].date=epoch5-9*3600+i*86400;
      feed.windows[i].open=feed.windows[i].date; feed.windows[i].end=feed.windows[i].date+86400;
      feed.windows[i].cutoff=0;
   }
   A1Config cfg=SetupConfig(); cfg.reversal=true; cfg.regime=A1_REGIME_OFF; cfg.levels=A1_LEVEL_ROLLING_24;
   A1PatternOptions opt={true,true,true,true,true,true,.5};
   A1Thresholds t={1,.8,25,20,.05};
   if(!feed.Configure(cfg.levels,civil,civil)) return false;
   feed.EnablePatterns(opt); feed.EnableSetups(cfg,500);
   if(!feed.SeedFrames(105,epoch5)) return false;
   trace="";
   for(int i=0;i<length;i++)
   {
      MqlRates bars[3]; datetime due[3]={};
      bars[0].time=epoch5+i*900; due[0]=bars[0].time+900;
      bars[0].open=105; bars[0].close=105; bars[0].low=104; bars[0].high=106;
      if(i%4==1) { bars[0].low=100; bars[0].high=110; }
      if(i==136) bars[0].low=101;
      if(i%4==3)
      {
         bars[1]=bars[0]; bars[1].time-=2700; bars[1].high=110; bars[1].low=100; due[1]=due[0];
      }
      string why;
      if(!feed.ApplyClosed(due[0],due,bars,t,false,why)) return false;
      if(i==136)
      {
         if(ArraySize(feed.setups.candidates)!=1 || feed.setups.chosen>=0) return false;
         A1Candidate c=feed.setups.candidates[0];
         if(c.reason!="WARMUP" || c.zone.confirmed>c.signal.bar.time || c.signal.priorATR<=0) return false;
         trace=c.id+"/"+c.zone.id+"/"+A1Number(c.invalidation)+"/"+c.reason;
      }
   }
   return true;
}
void LastRetest5()
{
   CA1Setups engine;
   A1Config cfg=SetupConfig(); cfg.breakout_retest=true;
   engine.Init(cfg,.5);
   A1Level z[1],empty[]; z[0]=Zone5(1,false);
   A1Pattern p[];
   A1SetupFrame f=Frame(0,101,104,100,103.5);
   f.previous.close=102;
   bool ok=engine.Advance(f,z,p);
   for(int i=1;i<16;i++)
   {
      f=Frame(i,105,106,104,105);
      ok=ok && engine.Advance(f,empty,p);
   }
   f=Frame(16,103,105,99,104.5);
   Check(ok && engine.Advance(f,empty,p) && engine.chosen==0 && engine.candidates[0].invalidation==99,
         "B sixteenth bar allowed and retest wick frozen");
}
void PullAudit(int d)
{
   for(int j=0;j<3;j++)
   {
      CA1Setups engine; A1Config cfg=SetupConfig(); cfg.trend_continuation=true; engine.Init(cfg,.5);
      A1Pattern p[]; A1Level z[1],empty[];
      z[0]=Zone5(d);
      double cp=j==0 ? 1.001 : j==1 ? 1.0019 : 1.0016;
      double later=j==1 ? 1.0017 : 1.0018;
      z[0].lower=d>0 ? 1.0016 : 2.01-1.0019;
      z[0].upper=d>0 ? 1.0019 : 2.01-1.0016;
      bool ok=true;
      for(int i=0;i<4;i++)
      {
         A1SetupFrame f=Frame(i,1.0019,1.0028,i==1 ? cp : later,i==3 ? 1.0027 : j==0 ? 1.0018 : 1.002);
         f.previous.high=1.0024; f.m15.atr=.001; f.m15.confirmed=i<2;
         f.m15.event.price=i==0 ? 1 : 1.003;
         f.m15.event.index=297+i; f.m15.event.confirmed=f.m15.closed;
         f.m15.event.extreme_open=f.bar.time-1800; f.m15.event.high=(i==1)==(d>0);
         f.h1.regime=d>0 ? REG_BULLISH_TREND : REG_BEARISH_TREND;
         if(d<0)
         {
            double low=f.bar.low;
            f.bar.low=2.01-f.bar.high; f.bar.high=2.01-low;
            f.bar.open=2.01-f.bar.open; f.bar.close=2.01-f.bar.close;
            f.previous.low=2.01-f.previous.high; f.m15.event.price=2.01-f.m15.event.price;
         }
         if(i==1) f.m15.event.counter_price=d>0 ? cp : 2.01-cp;
         ok=ok && (i==1 ? engine.Advance(f,z,p) : engine.Advance(f,empty,p));
      }
      double expected=MathMin(cp,later);
      Check(ok && (j==0 ? !ArraySize(engine.candidates) : engine.chosen==0 &&
         engine.candidates[0].invalidation==(d>0 ? expected : 2.01-expected)),"confirmation-only contact and mirrored retrace "+JI(j));
   }
}
int OnStart()
{
   Check(A1QuoteDelays(900000,900003,900578,1000,4)=="3,578,1000,4","superseded delays and inclusive tick count");
   AreaAudit(); PullAudit(1); PullAudit(-1); ConfirmationLow();
   for(int d=-1;d<=1;d+=2)
   {
      Reversals5(d); Retests5(d); Continuations5(d); Entry5(d);
   }
   Patterns5(); Arbitration5(); LastRetest5();
   string shortTrace,longTrace;
   Check(Feed5(137,shortTrace) && Feed5(144,longTrace) && StringLen(shortTrace)>0 && shortTrace==longTrace,
      "feed prefix preserves opening zone, prior ATR and warmup suppression");
   PrintFormat("fixture failures: %d",failures);
   return failures;
}

