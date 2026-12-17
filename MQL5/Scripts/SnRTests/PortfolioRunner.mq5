#property strict
#define SNR_JOURNAL_FIXTURES
#include <SnR/Portfolio.mqh>
#undef SNR_JOURNAL_FIXTURES

void Check(const string name,const bool ok,int &failures)
{
   if(!ok) failures++;
   PrintFormat("%s %s",ok ? "PASS" : "FAIL",name);
}

void Inputs(SnrSizingInput &p,SnrOwnerProof &owner)
{
   ZeroMemory(p);
   p.buy=true; p.bid_points=110090; p.ask_points=110100; p.tick_points=1; p.stops_level_points=20;
   p.zone_low_points=110005; p.zone_high_points=110010; p.atr_points=10;
   p.point=0.00001; p.equity=10000; p.cash_per_price_unit_per_lot=100000;
   p.adverse_slippage_per_lot=4; p.commission_per_lot=6; p.volume_unit=0.1;
   p.min_units=1; p.step_units=1; p.max_units=10; p.free_margin=2000; p.margin_per_lot=1000;
   owner.account="qa"; owner.symbol="EURUSD"; owner.intent="decision01";
   owner.magic=1234; owner.dedicated=true; owner.mixed=false; owner.complete=true;
}

void EndToEnd(int &failures)
{
   const string id="port-"+IntegerToString(ChartID())+"-"+IntegerToString((long)GetTickCount64());
   const string manifest=SnrHash("fixed-portfolio-profile");
   string reason;
   SnrSizingInput p;
   SnrOwnerProof owner;
   Inputs(p,owner);
   CSnrSyntheticPortfolio first;
   bool created=first.Open(id,manifest,"qa",1234,true,10000,reason);
   Check("fresh dedicated portfolio journal",created,failures);
   if(!created) return;
   Check("bootstrap reliable flat capital",first.Observe(1000,1000,10000,true,true,false,false,reason) &&
         first.Ready(),failures);
   owner.mixed=true;
   Check("mixed ownership blocks all entry commands",!first.Submit(owner,"EURUSD/16385/000001234567/L","day1",110090,110100,p,reason) &&
         reason=="OWNERSHIP" && first.Commands()==0 && first.Slots()==0,failures);
   owner.mixed=false;
   Check("preflight price change prevents reservation",!first.Submit(owner,"EURUSD/16385/000001234567/L","day1",110089,110100,p,reason) &&
         reason=="PREFLIGHT_REPRICED" && first.Slots()==0,failures);
   Check("durable A7 reserve consumes one synthetic send permit",first.Submit(owner,"EURUSD/16385/000001234567/L","day1",110090,110100,p,reason) &&
         first.Commands()==1 && first.Slots()==1 && MathAbs(first.ReservedRisk()-44)<1e-8,failures);
   Check("duplicate decision cannot send",!first.Submit(owner,"EURUSD/16385/000001234567/L","day1",110090,110100,p,reason) &&
         reason=="DUPLICATE_INTENT" && first.Commands()==1,failures);
   first.Close();
   CSnrSyntheticPortfolio wrong;
   Check("different account cannot restore intent journal",!wrong.Open(id,manifest,"other",1234,false,0,reason),failures);
   CSnrSyntheticPortfolio recovered;
   Check("ambiguous restart holds capacity and never invokes command",recovered.Open(id,manifest,"qa",1234,false,0,reason) &&
         !recovered.Ready() && recovered.Slots()==1 && recovered.Commands()==0 &&
         MathAbs(recovered.ReservedRisk()-44)<1e-8,failures);
   Check("fresh account alone cannot reconcile an ambiguous intent",recovered.Observe(1100,1000,10000,true,false,false,false,reason) &&
         !recovered.Ready(),failures);
   SnrExecDeal deal;
   deal.id=5555; deal.entry=true; deal.units=2; deal.price_points=110100; deal.gross=0; deal.fees=-0.6;
   owner.magic=7;
   Check("unowned fill ignored without changing exposure",!recovered.OnDeal(owner,deal,"day1",21,reason) &&
         recovered.OpenRisk()==0 && recovered.Slots()==1,failures);
   owner.magic=1234;
   Check("first owned partial atomically updates risk, lock and remaining capacity",recovered.OnDeal(owner,deal,"day1",21,reason) &&
         MathAbs(recovered.OpenRisk()-22)<1e-8 && MathAbs(recovered.ReservedRisk()-22)<1e-8 &&
         recovered.Locked("EURUSD","EURUSD/16385/000001234567/L","day1") && recovered.Slots()==1,failures);
   Check("repeat deal callback has no second effect",recovered.OnDeal(owner,deal,"day1",21,reason) &&
         reason=="ALREADY_RECONCILED" && MathAbs(recovered.OpenRisk()-22)<1e-8,failures);
   Check("terminal partial cancel releases only unfilled residual",recovered.OnTerminal(owner,2,false,21,reason) &&
         recovered.ReservedRisk()==0 && recovered.Slots()==1,failures);
   deal.id=5556; deal.entry=false; deal.price_points=110300; deal.gross=40; deal.fees=-0.6;
   Check("exit before flat proof retains slot, blocks admission",recovered.OnDeal(owner,deal,"day1",0,reason) &&
         recovered.Slots()==1 && !recovered.Ready(),failures);
   Check("flat proof releases slot and preserves day lock",recovered.OnTerminal(owner,2,true,0,reason) &&
         recovered.Slots()==0 && recovered.Locked("EURUSD","EURUSD/16385/000001234567/L","day1"),failures);
   recovered.Close();
   CSnrSyntheticPortfolio after;
   Check("second restart reconstructs completed lineage and no position",after.Open(id,manifest,"qa",1234,false,0,reason) &&
         after.Locked("EURUSD","EURUSD/16385/000001234567/L","day1") && after.Commands()==0 && after.Slots()==0,failures);
   Check("post-flat duplicate exit remains idempotent",after.OnDeal(owner,deal,"day1",0,reason) &&
         reason=="ALREADY_RECONCILED",failures);
   owner.intent="decision02";
   Check("same-day rejection after flat and restart",after.Observe(1300,1000,10000,true,true,false,false,reason) &&
         !after.Submit(owner,"EURUSD/16385/000001234567/L","day1",110090,110100,p,reason) && reason=="LINEAGE_LOCKED",failures);
   Check("next verified day permits a distinct decision",after.Observe(2000,2000,10000,true,true,false,false,reason) &&
         after.Submit(owner,"EURUSD/16385/000001234567/L","day2",110090,110100,p,reason) && after.Commands()==1,failures);
   owner.intent="unmatched"; deal.id=8888; deal.entry=true;
   Check("unknown owned fill quarantines admission",!after.OnDeal(owner,deal,"day2",12,reason) && reason=="UNMATCHED_INTENT" && !after.Ready(),failures);
   after.Close();
   Check("isolated portfolio scratch removed",FileDelete("SnR-foundation-"+id+".bin"),failures);
}

void LostAcknowledgment(int &failures)
{
   const string id="port-f-"+IntegerToString(ChartID())+"-"+IntegerToString((long)GetTickCount64());
   const string manifest=SnrHash("fault-profile");
   CSnrSyntheticPortfolio first,restored;
   SnrSizingInput p;
   SnrOwnerProof owner;
   string reason;
   Inputs(p,owner);
   bool created=first.Open(id,manifest,"qa",1234,true,10000,reason);
   Check("fresh interrupted-write fixture",created,failures);
   if(!created) return;
   bool good=first.Observe(1000,1000,10000,true,true,false,false,reason);
   first.LoseNextFlushAck();
   Check("unconfirmed reservation write never dispatches",good &&
         !first.Submit(owner,"EURUSD/16385/000001234567/L","day1",110090,110100,p,reason) && first.Commands()==0 && !first.Ready(),failures);
   first.Close();
   Check("recovered persisted intent conservatively occupies original slot",restored.Open(id,manifest,"qa",1234,false,0,reason) &&
         restored.Slots()==1 && restored.Commands()==0 && MathAbs(restored.ReservedRisk()-44)<1e-8,failures);
   Check("verified zero-fill terminal disposition releases held capacity",restored.OnTerminal(owner,0,true,0,reason) &&
         restored.Slots()==0 && !restored.Locked("EURUSD","EURUSD/16385/000001234567/L","day1"),failures);
   restored.Close();
   Check("isolated fault scratch removed",FileDelete("SnR-foundation-"+id+".bin"),failures);
}

int OnStart(void)
{
   int failures=0;
   EndToEnd(failures);
   LostAcknowledgment(failures);
   PrintFormat("Portfolio fixture failures: %d",failures);
   return failures;
}
