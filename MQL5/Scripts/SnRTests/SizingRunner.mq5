#property strict
#include <SnR/Sizing.mqh>

void Check(const string label,const bool ok,int &failures)
{
   if(!ok) failures++;
   PrintFormat("%s %s",ok ? "PASS" : "FAIL",label);
}

void Terms(SnrSizingInput &p)
{
   ZeroMemory(p);
   p.buy=true;
   p.bid_points=110090; p.ask_points=110100; p.tick_points=1; p.stops_level_points=90;
   p.zone_low_points=110005; p.zone_high_points=110025; p.atr_points=10; p.point=0.00001;
   p.equity=10000; p.cash_per_price_unit_per_lot=300000; p.adverse_slippage_per_lot=10;
   p.commission_per_lot=10; p.minimum_commission=0;
   p.volume_unit=0.01; p.min_units=1; p.max_units=100; p.step_units=1;
   p.free_margin=1000; p.margin_per_lot=1000;
}

int OnStart(void)
{
   int failures=0;
   SnrSizingInput p;
   SnrSizedTrade out;
   Terms(p);
   Check("buy bracket at inclusive spread and stop thresholds",SnrSizePlan(p,out) &&
         out.entry_points==110100 && out.stop_points==110000 && out.target_points==110300,failures);
   Check("320 per lot floors to 0.15 for 48 account currency",out.volume_units==15 &&
         MathAbs(out.lots-0.15)<1e-12 && MathAbs(out.planned_loss-48)<1e-10 &&
         MathAbs(out.margin-150)<1e-10,failures);
   p.bid_points--;
   Check("spread one point beyond bound",!SnrSizePlan(p,out) && out.reason=="SPREAD_LIMIT" && out.lots==0,failures);
   Terms(p); p.stops_level_points++;
   Check("broker stop distance rejected without widening",!SnrSizePlan(p,out) && out.reason=="BROKER_STOPS",failures);
   Terms(p); p.free_margin=149;
   Check("margin shortfall",!SnrSizePlan(p,out) && out.reason=="MARGIN",failures);
   Terms(p); p.min_units=20;
   Check("minimum 0.20 exceeds budget",!SnrSizePlan(p,out) && out.reason=="BELOW_MIN_VOLUME",failures);
   Terms(p); p.max_units=9;
   Check("broker maximum clips volume",SnrSizePlan(p,out) && out.volume_units==9,failures);
   Terms(p); p.minimum_commission=20;
   Check("minimum round-turn fee repriced at executed volume",SnrSizePlan(p,out) && out.volume_units==9 &&
         MathAbs(out.planned_loss-47.9)<1e-9,failures);
   Terms(p); p.cash_per_price_unit_per_lot=0;
   Check("unavailable monetary conversion",!SnrSizePlan(p,out) && out.reason=="INVALID_TERMS",failures);
   Terms(p); p.zone_high_points=(double)p.ask_points;
   Check("quote touching unfavorable zone edge",!SnrSizePlan(p,out) && out.reason=="ZONE_SIDE",failures);
   Terms(p); p.buy=false; p.bid_points=110000; p.ask_points=110010;
   p.zone_low_points=110020; p.zone_high_points=110085;
   Check("short adds entry spread to ask-triggered stop",SnrSizePlan(p,out) &&
         out.entry_points==110000 && out.stop_points==110100 && out.target_points==109800 &&
         out.volume_units==15,failures);
   p.zone_high_points=110084.125; p.stops_level_points=0;
   Check("short stop rounds upward",SnrSizePlan(p,out) && out.stop_points==110100,failures);
   long tp;
   Check("actual long fill recomputes 2R with outward rounding",SnrTargetPoints(true,110102.25,110000,5,tp) &&
         tp==110310,failures);
   Check("actual short fill recomputes 2R with outward rounding",SnrTargetPoints(false,110001.75,110100,5,tp) &&
         tp==109805,failures);
   Check("fill across initial SL rejects target",!SnrTargetPoints(true,109999,110000,1,tp) && tp==0,failures);
   Terms(p); p.bid_points=p.ask_points; p.tick_points=25; p.zone_low_points=110016;
   p.min_units=25; p.step_units=25; p.equity=20000;
   Check("nondecimal price and lot grids",SnrSizePlan(p,out) && out.stop_points==110000 &&
         out.volume_units==25 && out.lots==0.25,failures);
   p.bid_points--;
   Check("off-grid executable quote",!SnrSizePlan(p,out) && out.reason=="INVALID_TERMS",failures);
   Terms(p); p.equity=5000;
   Check("unchanged price reprices equity before reservation",SnrPreflightSize(110090,110100,p,out) &&
         out.volume_units==7 && out.planned_loss<=25,failures);
   Check("changed quote rejected even if improved",!SnrPreflightSize(110091,110101,p,out) &&
         out.reason=="PREFLIGHT_REPRICED" && out.volume_units==0,failures);
   Terms(p); p.point=1; p.cash_per_price_unit_per_lot=1; p.volume_unit=1;
   p.adverse_slippage_per_lot=0; p.commission_per_lot=0; p.equity=20000;
   Check("exact 0.5 percent cap",SnrSizePlan(p,out) && out.volume_units==1 && out.planned_loss==100,failures);
   p.minimum_commission=0.001;
   Check("fraction over cap fails without rounding up",!SnrSizePlan(p,out) && out.reason=="BELOW_MIN_VOLUME",failures);
   PrintFormat("Sizing fixture failures: %d",failures);
   return failures;
}
