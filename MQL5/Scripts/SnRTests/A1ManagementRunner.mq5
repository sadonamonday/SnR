#property strict
#define SNR_A1_PEAK_RESEARCH
#include <SnR/A1/Broker.mqh>
int failures=0;
void Check6(bool pass,string label)
{
   Print(pass ? "PASS " : "FAIL ",label);
   if(!pass) failures++;
}
A1Policy Policy6()
{
   A1Policy p={A1_TARGET_FIXED_R,M0_FIXED,.50,.10,2,2,1,3};
   return p;
}
SnrSizingInput Grid6(bool buy)
{
   SnrSizingInput g={};
   g.buy=buy; g.point=.01; g.tick_points=5; g.bid_points=buy ? 9995 : 10000; g.ask_points=g.bid_points+5;
   g.volume_unit=.01; g.min_units=1; g.max_units=1000; g.step_units=1; g.equity=10000;
   g.commission_per_lot=3; g.adverse_slippage_per_lot=2; g.free_margin=5000; g.margin_per_lot=100;
   return g;
}
A1Candidate Signal6(int d)
{
   A1Candidate c={}; c.direction=d; c.family=REVERSAL; c.zone.symbol="EURUSD";
   c.signal.m15.atr=1; c.signal.m15.closed=100000; c.signal.h1.atr=2;
   c.frozenATR=8; c.invalidation=100-d*.48;
   return c;
}
A1Level Opposite6(int d,double edge)
{
   A1Level z={}; z.symbol="EURUSD"; z.frame=PERIOD_H1; z.confirmed=99000;
   z.support=d<0; z.id="near"; z.lower=d>0 ? edge : edge-1; z.upper=z.lower+1;
   z.centre=(z.lower+z.upper)/2;
   return z;
}
void Plans6(int d)
{
   A1Policy policy=Policy6();
   A1Candidate c=Signal6(d);
   SnrSizingInput g=Grid6(d>0);
   A1Level zones[];
   A1Plan p;
   bool ok=A1Size(c,zones,100001,policy,g,10000,95,p);
   Check6(ok && p.terms.stop_points==10000-d*100 && p.target==10000+d*200,
      "structural stop outward with frozen signal ATR and no extra spread");
   Check6(ok && p.loss==50 && p.terms.requested_units==50,"cost-inclusive 0.5 percent equity and no double spread");
   long target;
   Check6(A1FillTarget(p,10000+d*5,target) && target==10000+d*215,"fixed R recalculated from actual fill");
   policy.buffer=1;
   Check6(A1Size(c,zones,100001,policy,g,10000,95,p) && p.terms.stop_points==10000-d*150,"configured buffer");
   policy.buffer=.5; g.stops_level_points=96;
   Check6(!A1Size(c,zones,100001,policy,g,10000,95,p) && p.reason=="INVALID_STOP","invalid clearance rejected without widening");
   g=Grid6(d>0); g.equity=199;
   Check6(!A1Size(c,zones,100001,policy,g,10000,95,p) && p.reason=="BELOW_MIN_VOLUME","over-budget minimum rejected");
   g=Grid6(d>0); g.equity=9999; policy.management=M1_PARTIAL_FIXED;
   Check6(A1Size(c,zones,100001,policy,g,10000,95,p) && p.terms.requested_units==49 &&
      p.partialFallback && p.model==M0_FIXED && p.target==10000+d*200,"odd volume floors and falls back before entry");
   g=Grid6(d>0); g.min_units=26;
   Check6(A1Size(c,zones,100001,policy,g,10000,95,p) && p.partialFallback,"both halves must meet minimum");
   g=Grid6(d>0);
   Check6(A1Size(c,zones,100001,policy,g,10000,95,p) && p.half==25 && p.target==10000+d*300,"M1 sole target is 3R");
   if(d>0) g.bid_points=9985; else g.ask_points=10015;
   Check6(!A1Size(c,zones,100001,policy,g,10000,95,p) && p.reason=="SPREAD_LIMIT","spread cap uses executable distance");
   g=Grid6(d>0); policy=Policy6(); policy.target=A1_TARGET_STRUCTURAL; policy.fallback=2.5;
   Check6(A1Size(c,zones,100001,policy,g,10000,95,p) && p.fallback && p.target==10000+d*250,"missing structural zone fallback");
   ArrayResize(zones,3);
   zones[0]=Opposite6(d,100+d*4); zones[0].frame=PERIOD_H4; zones[0].id="far";
   zones[1]=Opposite6(d,100+d*2.4);
   zones[2]=Opposite6(d,100+d*.8); zones[2].confirmed=100002;
   Check6(A1Size(c,zones,100001,policy,g,10000,95,p) && !p.fallback && p.zone=="near" &&
      p.target==10000+d*200,"nearest known opposing edge and H1 ATR offset");
   zones[1].frame=PERIOD_M15;
   Check6(A1Size(c,zones,100001,policy,g,10000,95,p) && p.zone=="far","ordinary M15 excluded");
   for(int kind=L3_LONDON;kind<=L3_NEW_YORK;kind++)
   {
      zones[1].kind=(A1LevelKind)kind;
      Check6(A1Size(c,zones,100001,policy,g,10000,95,p) && !p.fallback && p.target==10000+d*200,
             "previous session structural target");
   }
   zones[1].kind=L3_FX_DAY;
   Check6(A1Size(c,zones,100001,policy,g,10000,95,p) && p.zone=="near" &&
      p.target==10000+d*200,"previous FX day eligible despite M15 origin");
   zones[1].lower=0;
   Check6(A1FillTarget(p,10000+d*10,target) && target==10000+d*200,"structural target frozen across fill and level changes");
   Check6(A1RewardOK(p,125,95) && !A1RewardOK(p,124.99,95),"net reward boundary includes costs");
   zones[1]=Opposite6(d,100+d*.2);
   Check6(!A1Size(c,zones,100001,policy,g,10000,95,p) && p.reason=="TARGET_SIDE","invalid nearby structure never falls through");
   policy.target=A1_TARGET_MEASURED_MOVE;
   Check6(!A1Size(c,zones,100001,policy,g,10000,95,p),"reversal has no measured move");
   c.family=BREAKOUT_RETEST; c.zone.centre=100; c.zone.support=d<0; c.breakout.time=99500;
   Check6(!A1Size(c,zones,100001,policy,g,10000,95,p),"missing breakout height rejected");
   c.originOpposite=Opposite6(-d,100-d*2.5);
   ArrayResize(zones,0);
   Check6(A1Size(c,zones,100001,policy,g,10000,95,p) && p.target==10000+d*300,"frozen breakout height");
   c.family=TREND_CONTINUATION; c.a.price=100; c.b.price=100+d*4;
   c.a.confirmed=90000; c.b.confirmed=95000; c.invalidation=100-d;
   Check6(A1Size(c,zones,100001,policy,g,10000,95,p) && p.target==10000+d*300,"impulse projected from pullback extreme");
   ArrayResize(zones,1); zones[0]=Opposite6(d,100+d*2.4);
   Check6(A1Size(c,zones,100001,policy,g,10000,95,p) && p.target==10000+d*200,"measured target capped by nearer structure");
}
bool Fill6(A1Plan &p,SnrExecutionLedger &ledger,A1Management &m,int d)
{
   p.terms.fingerprint="A1fixture";
   SnrExecDeal a={11,true,20,10000,0,-1},b={12,true,30,10000,0,-1};
   return ledger.Reserve(p.terms) && ledger.MarkSendAttempt() &&
          ledger.Deal(a) && ledger.Deal(a) && ledger.Deal(b) && ledger.TerminalEvidence(50) &&
          m.Bind(123,987,100000500,ledger,p) && m.initialUnits==50 && m.priceR==100 && m.moneyR==50;
}
void Manage6(int d)
{
   A1Policy policy=Policy6();
   A1Candidate c=Signal6(d);
   SnrSizingInput g=Grid6(d>0);
   A1Level zones[];
   for(int model=0;model<=3;model++)
   {
      policy.management=(A1PositionMode)model;
      A1Plan p;
      SnrExecutionLedger ledger;
      A1Management m={};
      bool ok=A1Size(c,zones,100001,policy,g,10000,95,p) && Fill6(p,ledger,m,d);
      Check6(ok,"unique fill IDs, actual position identity and separate monetary/price R");
      A1TrailData data={}; long amount;
      long bid=d>0 ? 10095 : 9900,ask=bid+5;
      Check6(m.Decide(p,data,bid,ask,0,0,0,false,amount)==A1_HOLD && !m.activated,"exit side must reach trigger");
      bid=d>0 ? 10100 : 9895; ask=bid+5;
      Check6(m.Decide(p,data,bid,ask,0,0,0,true,amount)==A1_FLATTEN,"EOD and emergency override management");
      if(model==0)
      {
         Check6(m.Decide(p,data,bid,ask,0,0,0,false,amount)==A1_HOLD,"M0 fixed bracket");
         continue;
      }
      if(model==1 || model==2)
      {
         Check6(m.Decide(p,data,bid,ask,0,0,0,false,amount)==A1_CLOSE_HALF && amount==25,"exact 50 percent trigger");
         m.partialOrder=456;
         Check6(m.Decide(p,data,bid,ask,0,0,0,false,amount)==A1_HOLD &&
            !m.ConfirmPartial(999,456,25,25,true) && !m.ConfirmPartial(123,999,25,25,true),"duplicate command and foreign evidence blocked");
         Check6(m.ConfirmPartial(123,456,0,50,true) && !m.partialConfirmed && m.stop==p.terms.stop_points,
            "failed partial does not advance management");
         Check6(m.Decide(p,data,bid-d*5,ask-d*5,0,0,0,false,amount)==A1_HOLD,
            "failed partial cannot retry below executable trigger");
         m.partialOrder=457;
         SnrExecDeal exitDeal={13,false,25,10000+d*100,20,-1};
         Check6(ledger.Deal(exitDeal) && ledger.Deal(exitDeal) && ledger.OpenUnits()==25 &&
            m.ConfirmPartial(123,457,25,ledger.OpenUnits(),true) && m.partialConfirmed,"transaction-backed partial confirmed once");
         if(model==1)
         {
            Check6(m.Decide(p,data,bid,ask,0,0,0,false,amount)==A1_HOLD && m.stop==p.terms.stop_points,
               "M1 unchanged original stop");
            continue;
         }
         Check6(p.target==0 && m.Decide(p,data,bid,ask,0,0,0,false,amount)==A1_TIGHTEN && amount==10000,"M2 BE follows confirmed partial without TP");
         m.requestedStop=amount; m.beRequested=true; m.Refused();
         Check6(!m.beConfirmed && m.stop==p.terms.stop_points,"refused stop never marked successful");
         m.requestedStop=10000; m.beRequested=true;
         Check6(m.ConfirmStop(123,p.terms.stop_points,100100) && !m.beConfirmed &&
            m.ConfirmStop(123,10000,100101) && m.beConfirmed,"broker stop evidence required for BE");
         for(int j=0;j<3;j++)
         {
            MqlRates bar={}; bar.low=100.50+j*.05; bar.high=99.50-j*.05;
            if(d>0) bar.high=101; else bar.low=99;
            A1FrameView v={}; v.closed=100900+j*900; v.atr=1;
            data.Observe(bar,v);
         }
         Check6(m.Decide(p,data,bid,ask,0,0,0,false,amount)==A1_TIGHTEN && amount==10000+d*30,"M2 three-bar extreme minus mirrored ATR buffer");
      }
      else
      {
         data.closed=100900; data.atr=1;
         data.low.confirmed=100000; data.high.confirmed=100000;
         data.low.price=100.8; data.high.price=99.2;
         Check6(!p.target && m.Decide(p,data,bid,ask,0,0,0,false,amount)==A1_HOLD,"M3 ignores pre-entry confirmed swing");
         data.low.confirmed=100900; data.high.confirmed=100900;
         Check6(m.Decide(p,data,bid,ask,0,0,0,false,amount)==A1_TIGHTEN && amount==10000+d*30,"M3 post-entry confirmed swing only");
      }
      m.requestedStop=amount;
      Check6(m.ConfirmStop(123,amount,103000) && m.Decide(p,data,bid,ask,0,0,0,false,amount)==A1_HOLD,
         "monotonic tightening rejects repeated candidate");
      data.closed+=900; data.lowest=99; data.highest=101; data.low.price=99; data.high.price=101;
      Check6(m.Decide(p,data,bid,ask,0,0,0,false,amount)==A1_HOLD,"never loosen after retracement");
   }
}
void Safety6()
{
   A1Config c={}; c.levels=A1_LEVEL_SWING; c.target=A1_TARGET_MEASURED_MOVE; c.reversal=true;
   Check6(A1ConfigError(c)=="MEASURED_REQUIRES_BREAKOUT_OR_CONTINUATION","no measured reversal-only configuration");
   c.breakout_retest=true;
   Check6(A1ConfigError(c)=="","measured geometry available for breakout");
   A1Owned book[7],restored[7];
   ZeroMemory(book); ZeroMemory(restored);
   CSnrPortfolioRisk risk,restart;
   string reason;
   book[0].id=SnrHash("intent6"); book[0].order=451; book[0].position=981; book[0].exitOrder=711;
   bool ok=risk.StartNew("fixture6",10000) && risk.Observe(100000,100000,10000,true,true,false,false) &&
           risk.Reserve("EURUSD",true,book[0].id,50,reason) && risk.Observe(101000,100000,9000,true,false,false,false);
   string state=A1Checkpoint(risk.ExportState(),book);
   Check6(ok && A1Restore("fixture6",state,restart,restored) && restart.PeakLatched() &&
          restart.ReservedRisk()==50 && restored[0].id==book[0].id && restored[0].order==451 &&
          restored[0].position==981 && restored[0].exitOrder==711 && !restart.Ready(),
          "restart preserves peak latch, pending exposure and ticket identities");
   CSnrClosure closure;
   SnrSessionResult session={}; session.eligible=true; session.flatten_utc=200; session.boundary_utc=300;
   Check6(closure.Arm(session) && !closure.Observe(199,false,true,false) && closure.Observe(200,false,true,false) &&
          !closure.Observe(201,false,true,true) && closure.Overdue(201) && !closure.Observe(202,true,true,false) &&
          closure.FlatAt()==202 && !closure.Overdue(203),"EOD waits for verified flat without duplicate close");
   A1Plan plan;
   SnrExecutionLedger ledger;
   A1Level zones[];
   SnrExecDeal fill={21,true,50,10010,0,-1};
   ok=A1Size(Signal6(1),zones,100001,Policy6(),Grid6(true),10000,95,plan);
   plan.terms.fingerprint="adverse6";
   Check6(ok && ledger.Reserve(plan.terms) && ledger.MarkSendAttempt() && ledger.Deal(fill) &&
          ledger.TerminalEvidence(50) && ledger.OpenRisk()>plan.cap &&
          ledger.ReductionUnits(plan.cap,plan.minimum,plan.step)==5,"adverse fill cuts risk downward on broker grid");
}
int OnStart()
{
   Safety6();
   Plans6(1); Plans6(-1); Manage6(1); Manage6(-1);
   PrintFormat("fixture failures: %d",failures);
   return failures;
}
