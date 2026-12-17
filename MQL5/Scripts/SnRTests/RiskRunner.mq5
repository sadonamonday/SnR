#property strict
#include <SnR/Risk.mqh>
#include <SnR/Journal.mqh>

const long DAY0=1000000;
const long DAY1=87400000;

void RiskCheck(const string name,const bool pass,int &failures)
{
   if(!pass) failures++;
   PrintFormat("%s %s",pass ? "PASS" : "FAIL",name);
}

bool Fresh(CSnrPortfolioRisk &risk)
{
   bool started=risk.StartNew("SYNTHETIC",10000);
   bool observed=started && risk.Observe(DAY0,DAY0,10000,true,true,false,false);
   if(!observed || !risk.Ready())
      PrintFormat("Initial risk state started=%d observed=%d slots=%d day=%.2f peak=%.2f state=%s",
                  (int)started,(int)observed,risk.Slots(),risk.DayReference(),risk.Peak(),risk.ExportState());
   return observed && risk.Ready();
}

void RLedger(int &failures)
{
   CSnrPortfolioRisk risk;
   string reason;
   bool ok=Fresh(risk);
   RiskCheck("U08 single trade ceiling binds above 50",ok &&
             !risk.Reserve("USDJPY",true,"a",51,reason) && reason=="TRADE_RISK",failures);
   bool a=risk.Reserve("USDJPY",true,"a",50,reason) &&
          risk.Reserve("USDCHF",true,"b",50,reason);
   RiskCheck("U08 two long USD allocations hit exact bucket cap",a &&
             risk.BucketRisk("USD",true)==100 && risk.Slots()==2,failures);
   RiskCheck("U08 one above long USD rejected",!risk.Reserve("USDCAD",true,"c",1,reason) &&
             reason=="CURRENCY_RISK",failures);
   RiskCheck("U08 opposing currency bucket remains independent",
             risk.Reserve("EURUSD",true,"d",50,reason) && risk.BucketRisk("USD",false)==50 &&
             risk.ReservedRisk()==150 && risk.Slots()==3,failures);
   RiskCheck("U08 fourth simultaneous slot blocked",!risk.Reserve("NZDUSD",true,"e",1,reason) &&
             reason=="SLOT_LIMIT",failures);
   RiskCheck("U08 duplicate symbol blocked",!risk.Reserve("USDJPY",false,"f",1,reason) &&
             reason=="SYMBOL_OCCUPIED",failures);
   RiskCheck("U08 drift detected independently of floating gains",
             risk.Observe(DAY0+1000,DAY0,9950,true,false,false,false) && risk.Drifted(),failures);

   CSnrPortfolioRisk mixed;
   bool partial=Fresh(mixed) && mixed.Reserve("EURUSD",true,"entry",44,reason) &&
                mixed.Reconcile("EURUSD","entry",22,22,18,false);
   RiskCheck("U08 D09 open and residual occupy one slot",partial && mixed.Slots()==1 &&
             mixed.OpenRisk()==22 && mixed.ReservedRisk()==22,failures);
   RiskCheck("U08 foreign intent cannot release reservation",
             !mixed.Reconcile("EURUSD","other",0,0,0,true) && mixed.Slots()==1,failures);
   RiskCheck("U08 failed valuation blocks admission",!mixed.Reconcile("EURUSD","entry",22,22,-1,false) &&
             !mixed.Reserve("AUDUSD",true,"next",1,reason) && reason=="RECONCILIATION_REQUIRED",failures);
   RiskCheck("U08 updated fills and final disposition preserve slot until flat",
             mixed.Reconcile("EURUSD","entry",52,0,44,false) && mixed.OpenRisk()==52 &&
             mixed.Reconcile("EURUSD","entry",39,0,38,false) && mixed.OpenRisk()==39 &&
             !mixed.Reconcile("EURUSD","entry",0,0,0,false) && mixed.Slots()==1 &&
             mixed.Reconcile("EURUSD","entry",0,0,0,true) && mixed.Slots()==0,failures);

   CSnrPortfolioRisk cap;
   bool excess=Fresh(cap) && cap.Reserve("USDJPY",true,"a",50,reason) &&
               cap.Reserve("EURUSD",true,"b",50,reason) && cap.Reconcile("EURUSD","b",51,0,40,false);
   RiskCheck("U08 aggregate one above ceiling rejected",excess &&
             !cap.Reserve("GBPUSD",true,"c",50,reason) && reason=="PORTFOLIO_RISK",failures);
}

void REquity(int &failures)
{
   double remaining;
   RiskCheck("U09 liquidation bid or ask plus only outstanding fees and slippage",
             SnrRemainingDownside(true,105,107,100,2,1,1,1,remaining) && remaining==12 &&
             SnrRemainingDownside(false,105,107,112,2,1,1,1,remaining) && remaining==12 &&
             SnrRemainingDownside(true,96,98,100,2,1,1,1,remaining) && remaining==0 &&
             !SnrRemainingDownside(true,96,98,0,2,1,1,1,remaining),failures);
   CSnrPortfolioRisk p;
   string reason;
   bool active=Fresh(p) && p.Reserve("EURUSD",true,"i",20,reason) &&
               p.Reconcile("EURUSD","i",20,0,12,false) &&
               p.Observe(DAY0+90000,DAY0,9900,true,false,false,false);
   RiskCheck("U09 stale liquidation mark blocks preflight",active &&
             !p.Reserve("GBPUSD",true,"j",38,reason) && reason=="MISSING_DOWNSIDE_MARK",failures);
   bool marked=p.Reconcile("EURUSD","i",20,0,12,false);
   RiskCheck("U09 equity 9900 downside 51 fails",marked &&
             !p.Reserve("GBPUSD",true,"j",39,reason) && reason=="DAILY_HEADROOM",failures);
   RiskCheck("U09 equity 9900 downside 50 passes exact floor",
             p.Reserve("GBPUSD",true,"j",38,reason),failures);
   RiskCheck("U09 daily floor equality latches liquidation",
             p.Observe(DAY0+91000,DAY0,9850,true,false,false,false) &&
             p.DailyLatched() && p.NeedsLiquidation() && !p.Ready(),failures);
   RiskCheck("U09 recovery above day floor does not release daily latch",
             p.Observe(DAY0+92000,DAY0,9900,true,false,false,false) && p.DailyLatched(),failures);
   bool flat=p.Reconcile("EURUSD","i",0,0,0,true) && p.Reconcile("GBPUSD","j",0,0,0,true);
   RiskCheck("U09 reliable new day flat clears daily latch",
             flat && p.Observe(DAY1,DAY1,9900,true,true,false,false) &&
             !p.DailyLatched() && p.DayReference()==9900 && p.Ready(),failures);

   CSnrPortfolioRisk drawdown;
   bool crossed=Fresh(drawdown) && drawdown.Observe(DAY0+1,DAY0,11000,true,true,false,false) &&
                drawdown.Observe(DAY0+2,DAY0,9900,true,true,false,false);
   RiskCheck("U09 peak equality 11000 to 9900 triggers ahead of daily floor",
             crossed && drawdown.PeakLatched() && !drawdown.DailyLatched() &&
             drawdown.NeedsLiquidation() && drawdown.Peak()==11000,failures);
   CSnrPortfolioRisk restarted;
   string saved=drawdown.ExportState();
   RiskCheck("U09 restart and rollover cannot release peak latch",saved!="" &&
             restarted.Restore("SYNTHETIC",saved) && restarted.PeakLatched() &&
             restarted.Observe(DAY1,DAY1,10300,true,true,false,false) &&
             restarted.PeakLatched() && !restarted.Ready() && !restarted.StartNew("OTHER",10300),failures);
}

void RBoundary(int &failures)
{
   CSnrPortfolioRisk inclusive,late,cash,overdue;
   bool at=inclusive.StartNew("SYNTHETIC",10000) &&
           !inclusive.Observe(DAY0+1000,DAY0,10000,false,true,false,false) &&
           inclusive.Observe(DAY0+60000,DAY0,10000,true,true,false,false);
   RiskCheck("D08 reliable timer +60000 accepted",at && inclusive.Ready(),failures);
   bool after=late.StartNew("SYNTHETIC",10000) &&
              late.Observe(DAY0+60001,DAY0,10000,true,true,false,false);
   RiskCheck("D08 delayed first observation blocks through next boundary",after && !late.Ready() &&
             late.DayReference()==0 && late.Observe(DAY1+1,DAY1,10005,true,true,false,false) &&
             late.DayReference()==10005 && late.Ready(),failures);
   RiskCheck("D08 cash flow quarantine persists across rollover",Fresh(cash) &&
             cash.Observe(DAY0+1,DAY0,10500,true,true,false,true) &&
             cash.Observe(DAY1,DAY1,10500,true,true,false,false) && !cash.Ready(),failures);
   RiskCheck("D08 overdue exposure crossing boundary prevents later same-day baseline",
             overdue.StartNew("SYNTHETIC",10000) &&
             overdue.Observe(DAY0+1,DAY0,10000,true,false,true,false) &&
             overdue.NeedsLiquidation() &&
             !overdue.Observe(DAY0+2,DAY0,10000,false,true,false,false) && overdue.NeedsLiquidation() &&
             overdue.Observe(DAY0+3,DAY0,10000,true,true,false,false) && !overdue.Ready(),failures);
}

void RRestart(int &failures)
{
   CSnrPortfolioRisk before,after,foreign,damaged;
   CSnrJournal journal;
   string reason,error;
   string id="risk-"+IntegerToString(ChartID())+"-"+IntegerToString((long)GetTickCount64());
   string manifest=SnrHash("SYNTHETIC RISK FIXTURE");
   bool setup=Fresh(before) && before.Reserve("GBPUSD",false,"pending",44,reason);
   bool created=journal.Open(id,manifest,true,error);
   RiskCheck("U09 checkpoint fixture setup",setup && created,failures);
   if(!created) return;
   string state=before.ExportState();
   bool saved=journal.Append(1,true,state,error);
   journal.Close();
   SnrJournalRecord record;
   bool available=false;
   bool loaded=saved && journal.Open(id,manifest,false,error) &&
               journal.Next(record,available,error) && available && record.checkpoint &&
               after.Restore("SYNTHETIC",record.payload);
   RiskCheck("U09 journal restart preserves unresolved risk and blocks admission",loaded &&
             after.Slots()==1 && after.ReservedRisk()==44 && !after.Ready(),failures);
   bool observed=after.Observe(DAY0+2500,DAY0,10000,true,false,false,false);
   RiskCheck("U09 restart requires inventory and refuses ambiguous duplicate",
             observed && !after.Reserve("EURUSD",true,"second",10,reason) &&
             reason=="RECONCILIATION_REQUIRED" && after.Reconcile("GBPUSD","pending",0,44,0,false) &&
             !after.Reserve("GBPUSD",false,"pending",44,reason) && reason=="SYMBOL_OCCUPIED",failures);
   RiskCheck("U09 wrong run or damaged state fails closed",!foreign.Restore("OTHER",state) &&
             !damaged.Restore("SYNTHETIC",state+"bad") && !damaged.Ready(),failures);
   journal.Close();
   RiskCheck("U09 journal fixture cleanup",FileDelete("SnR-foundation-"+id+".bin"),failures);
}

int OnStart(void)
{
   int failures=0;
   RLedger(failures);
   REquity(failures);
   RBoundary(failures);
   RRestart(failures);
   PrintFormat("Risk fixture failures: %d",failures);
   return failures;
}
