#property strict
#include <SnR/Execution.mqh>
#include <SnR/Journal.mqh>

void Check(const string label,const bool ok,int &failures)
{
   if(!ok) failures++;
   PrintFormat("%s %s",ok ? "PASS" : "FAIL",label);
}

void Terms(SnrExecTerms &t)
{
   t.fingerprint="A7-EURUSD-owned-account-01";
   t.buy=true; t.requested_units=4; t.stop_points=110000; t.tick_points=1; t.provisional_tp=110300;
   t.volume_unit=0.1; t.planned_loss_per_lot=110; t.point_cash_per_lot=1; t.fill_cost_per_lot=10;
}

void MakeDeal(SnrExecDeal &d,const ulong id,const bool entry,const long units,const double price,
              const double gross,const double fees)
{
   d.id=id; d.entry=entry; d.units=units; d.price_points=price; d.gross=gross; d.fees=fees;
}

void FillTests(int &failures)
{
   SnrExecTerms t; Terms(t);
   SnrExecutionLedger ledger;
   Check("reserve one slot before any send",ledger.Reserve(t) && ledger.OccupiesSlot() &&
         MathAbs(ledger.ReservedRisk()-44)<1e-9 && ledger.OpenRisk()==0,failures);
   Check("one write-ahead send permit",ledger.MarkSendAttempt() && !ledger.MarkSendAttempt(),failures);
   SnrExecDeal d;
   MakeDeal(d,5001,true,2,110100,0,-0.6);
   Check("partial locks lineage; fill and residual each risk 22",ledger.Deal(d) && ledger.Locked() &&
         ledger.OccupiesSlot() && MathAbs(ledger.OpenRisk()-22)<1e-9 &&
         MathAbs(ledger.ReservedRisk()-22)<1e-9,failures);
   Check("duplicate fill counted once",ledger.Deal(d) && ledger.FilledUnits()==2 &&
         MathAbs(ledger.ExecutedBasis()-22)<1e-9,failures);
   Check("residual floors at original and rises with adverse evidence",ledger.UpdateResidualRate(90) &&
         MathAbs(ledger.ReservedRisk()-22)<1e-9 && ledger.UpdateResidualRate(140) &&
         MathAbs(ledger.ReservedRisk()-28)<1e-9,failures);
   Check("reordered terminal evidence holds residual awaiting deal",ledger.TerminalEvidence(4) &&
         ledger.ResidualUnits()==2,failures);
   MakeDeal(d,5002,true,2,110140,0,-0.6);
   Check("late fill in cancel race: VWAP, 2R and risk 52",ledger.Deal(d) && ledger.ResidualUnits()==0 &&
         ledger.OpenUnits()==4 && ledger.VWAP()==110120 && ledger.Target()==110360 &&
         MathAbs(ledger.OpenRisk()-52)<1e-9 && MathAbs(ledger.ExecutedBasis()-44)<1e-9,failures);
   Check("over-cap requires one legal step; small cap requires closing",ledger.ReductionUnits(50,1,1)==1 &&
         ledger.ReductionUnits(10,1,1)==4,failures);
   MakeDeal(d,5003,false,1,110110,-1,-0.3);
   Check("forced reduction leaves 39 without changing original denominator",ledger.Deal(d) &&
         ledger.OpenUnits()==3 && MathAbs(ledger.OpenRisk()-39)<1e-9 &&
         MathAbs(ledger.ExecutedBasis()-44)<1e-9 && ledger.ReductionUnits(50,1,1)==0,failures);
   double r;
   Check("net R unavailable before flat",!ledger.NetR(r),failures);
   MakeDeal(d,5004,false,3,110360,72,-0.9);
   Check("flat releases slot, retains daily lock; net 68.60 / 44",ledger.Deal(d) && ledger.NetR(r) &&
         !ledger.OccupiesSlot() && ledger.Locked() && MathAbs(ledger.NetCash()-68.60)<1e-8 &&
         MathAbs(r-68.60/44)<1e-12,failures);
   d.gross=73;
   Check("conflicting duplicate quarantines capacity and accounting",!ledger.Deal(d) &&
         ledger.HasConflict() && ledger.OccupiesSlot() && !ledger.NetR(r),failures);
}

void ProtectionTests(int &failures)
{
   SnrExecTerms t; Terms(t);
   SnrProtection repair;
   Check("first bracket discrepancy begins five-second repair",repair.Observe(10000,true,true,false,t,
         110120,110360,110000,110300)==SNR_PROTECT_AMEND && repair.Deadline()==15000 && repair.Attempts()==1,failures);
   Check("unknown amendment cannot be duplicated",repair.Observe(10001,true,true,false,t,
         110120,110360,110000,110300)==SNR_PROTECT_HOLD && repair.Attempts()==1,failures);
   repair.Refused(1,false);
   Check("second attempt on later observation; fresh VWAP keeps deadline",repair.Observe(10002,true,true,false,t,
         110130,110390,110000,110300)==SNR_PROTECT_AMEND && repair.Deadline()==15000 && repair.Attempts()==2,failures);
   repair.Refused(1,false);
   Check("late refusal from first attempt ignored",!repair.Fault(),failures);
   repair.Refused(2,false);
   Check("second definitive refusal liquidates",repair.Observe(10003,true,true,false,t,
         110130,110390,110000,110300)==SNR_PROTECT_LIQUIDATE && repair.Fault(),failures);
   SnrProtection timeout;
   bool started=timeout.Observe(0,true,true,false,t,110120,110360,110000,110300)==SNR_PROTECT_AMEND;
   Check("unknown request expires at exact deadline",started && timeout.Observe(4999,true,true,false,t,
         110120,110360,110000,110300)==SNR_PROTECT_HOLD && timeout.Observe(5000,true,true,false,t,
         110120,110360,110000,110300)==SNR_PROTECT_LIQUIDATE,failures);
   SnrProtection no_sl,wrong_tp,unowned,success,due;
   Check("missing SL immediately liquidates",no_sl.Observe(0,true,true,false,t,110120,110360,0,110300)==
         SNR_PROTECT_LIQUIDATE && no_sl.Attempts()==0,failures);
   Check("unconfirmed TP immediately liquidates",wrong_tp.Observe(0,true,true,false,t,110120,110360,110000,0)==
         SNR_PROTECT_LIQUIDATE,failures);
   Check("ambiguous ownership allows reconciliation only",unowned.Observe(0,false,true,true,t,110120,110360,0,0)==
         SNR_PROTECT_RECONCILE,failures);
   Check("verified corrected TP completes repair",success.Observe(1,true,true,false,t,110120,110360,110000,110300)==
         SNR_PROTECT_AMEND && success.Observe(2,true,true,false,t,110120,110360,110000,110360)==SNR_PROTECT_HOLD &&
         !success.Fault(),failures);
   Check("due liquidation outranks amendment",due.Observe(0,true,true,true,t,110120,110360,110000,110300)==
         SNR_PROTECT_LIQUIDATE && due.Attempts()==0 && !due.Fault(),failures);
}

void RestartTests(int &failures)
{
   SnrExecTerms t; Terms(t);
   const string run="exec-"+IntegerToString(ChartID())+"-"+IntegerToString((long)GetTickCount64());
   const string path="SnR-foundation-"+run+".bin";
   CSnrJournal journal;
   string error;
   const string identity=SnrHash(t.fingerprint);
   const bool created=journal.Open(run,identity,true,error);
   Check("isolated bound journal created",created,failures);
   if(!created) return;
   bool saved=journal.Append(1,false,"A7 reserve 4",error) && journal.Append(2,false,"attempt 1",error);
   journal.Close();
   SnrExecutionLedger recovered;
   SnrJournalRecord rec;
   bool available;
   bool replay=saved && journal.Open(run,identity,false,error) && journal.Next(rec,available,error) && available &&
               rec.payload=="A7 reserve 4" && recovered.Reserve(t) && journal.Next(rec,available,error) && available &&
               rec.payload=="attempt 1" && recovered.MarkSendAttempt() && journal.Next(rec,available,error) && !available;
   Check("restart preserves ambiguous send, refuses re-entry, keeps 44 reserved",replay &&
         !recovered.MarkSendAttempt() && recovered.OccupiesSlot() && MathAbs(recovered.ReservedRisk()-44)<1e-9,failures);
   SnrExecutionLedger zero;
   Check("terminal zero-fill proof releases reservation",zero.Reserve(t) && zero.MarkSendAttempt() &&
         zero.TerminalEvidence(0) && !zero.OccupiesSlot() && !zero.Locked(),failures);
   bool stored=journal.Append(3,false,"5001,2,110120,0,-0.6",error) &&
               journal.Append(4,false,"10000,110000,110300",error);
   journal.Close();
   SnrExecutionLedger restored;
   SnrProtection repair;
   bool restored_ok=stored && journal.Open(run,identity,false,error) &&
         journal.Next(rec,available,error) && available && rec.payload=="A7 reserve 4" && restored.Reserve(t) &&
         journal.Next(rec,available,error) && available && rec.payload=="attempt 1" && restored.MarkSendAttempt() &&
         journal.Next(rec,available,error) && available;
   string fields[];
   SnrExecDeal d={};
   if(restored_ok && StringSplit(rec.payload,',',fields)==5)
   {
      MakeDeal(d,(ulong)StringToInteger(fields[0]),true,StringToInteger(fields[1]),StringToDouble(fields[2]),
               StringToDouble(fields[3]),StringToDouble(fields[4]));
      restored_ok=restored.Deal(d) && journal.Next(rec,available,error) && available &&
                  StringSplit(rec.payload,',',fields)==3;
   }
   else restored_ok=false;
   if(restored_ok)
      restored_ok=repair.Observe(StringToInteger(fields[0]),true,true,false,t,restored.VWAP(),restored.Target(),
                  StringToInteger(fields[1]),StringToInteger(fields[2]))==SNR_PROTECT_AMEND;
   Check("restart deduplicates replayed broker deal and retains open plus residual",restored_ok &&
         restored.Deal(d) && restored.FilledUnits()==2 && restored.ResidualUnits()==2 &&
         MathAbs(restored.OpenRisk()-26)<1e-9 && MathAbs(restored.NetCash()+0.6)<1e-9,failures);
   Check("restart preserves in-flight amendment budget and original deadline",restored_ok &&
         repair.Observe(14999,true,true,false,t,restored.VWAP(),restored.Target(),110000,110300)==SNR_PROTECT_HOLD &&
         repair.Attempts()==1 && repair.Deadline()==15000 &&
         repair.Observe(15000,true,true,false,t,restored.VWAP(),restored.Target(),110000,110300)==SNR_PROTECT_LIQUIDATE,failures);
   journal.Close();
   Check("removed isolated execution fixture",FileDelete(path),failures);
}

int OnStart(void)
{
   int failures=0;
   FillTests(failures);
   ProtectionTests(failures);
   RestartTests(failures);
   PrintFormat("Execution fixture failures: %d",failures);
   return failures;
}
