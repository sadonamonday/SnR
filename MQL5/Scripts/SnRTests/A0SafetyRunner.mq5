#property strict
#include <SnR/Execution.mqh>
#include <SnR/Risk.mqh>
#include <SnR/Sessions.mqh>
void Check(string name,bool ok,int &f) { Print((ok?"PASS ":"FAIL ")+name); if(!ok) f++; }
int OnStart()
{
   int f=0;
   SnrExecTerms t={}; t.fingerprint="A0-safety"; t.buy=true;
   t.requested_units=100; t.volume_unit=.001; t.stop_points=10000;
   t.tick_points=1; t.provisional_tp=11500; t.planned_loss_per_lot=5000;
   t.point_cash_per_lot=10; t.fill_cost_per_lot=0;
   SnrExecutionLedger ledger;
   SnrExecDeal d={}; d.id=1; d.entry=true; d.units=100; d.price_points=10500;
   Check("fixed admission risk",ledger.Reserve(t) && ledger.MarkSendAttempt() && ledger.Deal(d) &&
      ledger.TerminalEvidence(100) && MathAbs(ledger.OpenRisk()-500)<1e-8,f);
   CSnrPortfolioRisk risk; long boundary=(long)D'2024.01.02 22:00'*1000;
   string reason;
   Check("reserve at 0.5 percent",risk.StartNew("safety",100000) &&
      risk.Observe(boundary,boundary,100000,true,true,false,false) && risk.Reserve("EURUSD",true,"test",500,reason),f);
   risk.Observe(boundary+1000,boundary,99000,true,false,false,false);
   risk.Reconcile("EURUSD","test",ledger.OpenRisk(),0,600,false);
   Check("later equity and downside change do not liquidate",ledger.ReductionUnits(500,10,1)==0 && !risk.NeedsLiquidation(),f);
   SnrExecutionLedger adverse; d.price_points=10600;
   Check("adverse fill reduced on broker grid",adverse.Reserve(t) && adverse.MarkSendAttempt() && adverse.Deal(d) &&
      adverse.TerminalEvidence(100) && adverse.ReductionUnits(500,10,1)==17,f);
   d.id=2; d.entry=false; d.units=17; d.price_points=10590; d.gross=-1.7;
   Check("reduction retains original R basis",adverse.Deal(d) && adverse.ReductionUnits(500,10,1)==0 && adverse.ExecutedBasis()==500,f);
   double net_r=0;
   Check("nonflat cannot finalize",!adverse.NetR(net_r) && adverse.OccupiesSlot(),f);
   d.id=3; d.units=83; d.gross=20;
   Check("final deal reconciles including reduction",adverse.Deal(d) && adverse.NetR(net_r) &&
      MathAbs(adverse.NetCash()-18.3)<1e-8 && MathAbs(net_r-.0366)<1e-8,f);
   Check("duplicate final deal cannot double count",adverse.Deal(d) && MathAbs(adverse.NetCash()-18.3)<1e-8,f);
   Check("SL distinguished from earlier reduction",SnrExitReason(DEAL_REASON_SL,3,2,"ADVERSE_FILL_RISK",true)=="SL",f);
   Check("TP distinguished",SnrExitReason(DEAL_REASON_TP,3,2,"ADVERSE_FILL_RISK",true)=="TP",f);
   Check("delayed EOD callback remains EOD",SnrExitReason(DEAL_REASON_EXPERT,3,3,"EOD",true)=="EOD",f);
   Check("forced tester close not hidden by earlier reduction",SnrExitReason(DEAL_REASON_EXPERT,3,2,"ADVERSE_FILL_RISK",true)=="TEST_END_FORCED",f);
   SnrSessionResult day={}; day.eligible=true; day.flatten_utc=D'2024.01.02 21:45'; day.boundary_utc=D'2024.01.02 22:00';
   CSnrClosure closure; closure.Arm(day);
   Check("deadline requires liquidation",closure.Observe(day.flatten_utc,false,true,false),f);
   Check("overnight persists after verified closure",closure.Observe(day.boundary_utc,false,true,false) &&
      !closure.Observe(day.boundary_utc+120,true,true,false) && closure.Overnight()==day.boundary_utc,f);
   closure.Reset();
   Check("next independent trade can arm closure",closure.Arm(day) && closure.Overnight()==0,f);
   risk.Observe(boundary+2000,boundary,98000,true,false,false,false);
   Check("approved daily emergency retained",risk.DailyLatched() && risk.NeedsLiquidation(),f);
   CSnrPortfolioRisk portfolio;
   bool reserved=portfolio.StartNew("drift",100000) && portfolio.Observe(boundary,boundary,100000,true,true,false,false);
   reserved=reserved && portfolio.Reserve("EURUSD",true,"a",500,reason) && portfolio.Reconcile("EURUSD","a",500,0,500,false);
   reserved=reserved && portfolio.Reserve("GBPUSD",true,"b",500,reason) && portfolio.Reconcile("GBPUSD","b",500,0,500,false);
   reserved=reserved && portfolio.Reserve("USDJPY",true,"c",500,reason) && portfolio.Reconcile("USDJPY","c",500,0,500,false);
   portfolio.Observe(boundary+1000,boundary,99500,true,false,false,false);
   Check("portfolio drift is observable without new liquidation",reserved && portfolio.Drifted() && !portfolio.NeedsLiquidation(),f);
   PrintFormat("A0 safety fixture failures: %d",f); return f;
}
