#ifndef SNR_SIZING_MQH
#define SNR_SIZING_MQH

// All currency amounts are account-currency amounts. Valuation and fee terms
// must be supplied from the same snapshot as the quote; these profiles model
// linear stop valuation and an optional minimum round-turn charge.
struct SnrSizingInput
{
   bool buy;
   long bid_points,ask_points,tick_points,stops_level_points;
   double zone_low_points,zone_high_points,atr_points,point;
   double equity,cash_per_price_unit_per_lot,adverse_slippage_per_lot;
   double commission_per_lot,minimum_commission;
   double volume_unit;                     // e.g. 0.01 lots per integer unit
   long min_units,max_units,step_units;   // legal volumes = min + k * step
   double free_margin,margin_per_lot;
};

struct SnrSizedTrade
{
   string reason;
   long entry_points,stop_points,target_points,volume_units;
   double lots,planned_loss,margin;
};

bool SnrPositive(const double n) { return MathIsValidNumber(n) && n>0; }
bool SnrNonnegative(const double n) { return MathIsValidNumber(n) && n>=0; }

// Keep arithmetic on price points exact for integer feed values; intermediates
// for stop and target may include a fractional ATR or a volume-weighted fill.
const long SNR_MAX_POINTS=1000000000000;

bool SnrOutwardPoints(const double raw,const long tick,const bool up,long &points)
{
   points=0;
   if(tick<1 || tick>SNR_MAX_POINTS || !SnrPositive(raw) || raw>SNR_MAX_POINTS) return false;
   const double ticks=raw/(double)tick;
   points=(long)(up ? MathCeil(ticks) : MathFloor(ticks))*tick;
   return points>0 && points<=SNR_MAX_POINTS;
}

bool SnrTargetPoints(const bool buy,const double fill_points,const long stop_points,
                     const long tick_points,long &target,const double reward=2.0)
{
   target=0;
   if(!SnrPositive(reward) || !SnrPositive(fill_points) || fill_points>SNR_MAX_POINTS || tick_points<1 ||
      stop_points<1 || stop_points>SNR_MAX_POINTS || stop_points%tick_points!=0) return false;
   const double distance=buy ? fill_points-stop_points : stop_points-fill_points;
   if(distance<=0) return false;
   return SnrOutwardPoints(fill_points+(buy ? reward : -reward)*distance,tick_points,buy,target);
}

double SnrLossAtVolume(const double loss_per_lot,const double lots,const SnrSizingInput &p)
{
   return loss_per_lot*lots+MathMax(p.minimum_commission,p.commission_per_lot*lots);
}

bool SnrSizePlan(const SnrSizingInput &p,SnrSizedTrade &out,
                 const double reward=2.0,const double spread_ratio=0.10,const double atr_buffer=0.50)
{
   ZeroMemory(out);
   out.reason="INVALID_TERMS";
   if(!SnrPositive(reward) || !SnrNonnegative(spread_ratio) || !SnrNonnegative(atr_buffer) || p.bid_points<1 || p.ask_points<p.bid_points || p.ask_points>SNR_MAX_POINTS ||
      p.tick_points<1 || p.tick_points>SNR_MAX_POINTS || p.bid_points%p.tick_points!=0 ||
      p.ask_points%p.tick_points!=0 || p.stops_level_points<0 ||
      !SnrPositive(p.zone_low_points) || !SnrPositive(p.zone_high_points) ||
      p.zone_low_points>p.zone_high_points || p.zone_high_points>SNR_MAX_POINTS ||
      !SnrNonnegative(p.atr_points) || !SnrPositive(p.point) || !SnrPositive(p.equity) ||
      !SnrPositive(p.cash_per_price_unit_per_lot) || !SnrNonnegative(p.adverse_slippage_per_lot) ||
      !SnrNonnegative(p.commission_per_lot) || !SnrNonnegative(p.minimum_commission) ||
      !SnrPositive(p.volume_unit) || p.min_units<1 || p.step_units<1 ||
      p.max_units<p.min_units || p.max_units>SNR_MAX_POINTS || !SnrNonnegative(p.free_margin) ||
      !SnrNonnegative(p.margin_per_lot)) return false;
   const long entry=p.buy ? p.ask_points : p.bid_points;
   if((p.buy && entry<=p.zone_high_points) || (!p.buy && entry>=p.zone_low_points))
   { out.reason="ZONE_SIDE"; return false; }
   const long spread=p.ask_points-p.bid_points;
   const double buffer=atr_buffer*p.atr_points;
   const double raw=p.buy ? p.zone_low_points-buffer : p.zone_high_points+buffer+spread;
   long stop,target;
   if(!SnrOutwardPoints(raw,p.tick_points,!p.buy,stop) ||
      !SnrTargetPoints(p.buy,entry,stop,p.tick_points,target,reward))
   { out.reason="INVALID_BRACKET"; return false; }
   const long distance=p.buy ? entry-stop : stop-entry;
   if(spread_ratio==0.10 ? 10*spread>distance : spread>spread_ratio*distance) { out.reason="SPREAD_LIMIT"; return false; }
   const long stop_clearance=p.buy ? p.bid_points-stop : stop-p.ask_points;
   const long tp_clearance=p.buy ? target-p.bid_points : p.ask_points-target;
   if(stop_clearance<=0 || tp_clearance<=0 || stop_clearance<p.stops_level_points ||
      tp_clearance<p.stops_level_points) { out.reason="BROKER_STOPS"; return false; }

   const double per_lot=(double)distance*p.point*p.cash_per_price_unit_per_lot+p.adverse_slippage_per_lot;
   const double budget=0.005*p.equity;
   if(!SnrPositive(per_lot) || !SnrPositive(budget)) return false;
   // The quote already contains spread. Find the greatest legal grid volume
   // whose full monetary loss, including a volume-dependent fee, fits the cap.
   long lo=0,hi=(p.max_units-p.min_units)/p.step_units,best=-1;
   while(lo<=hi)
   {
      const long middle=lo+(hi-lo)/2;
      const long units=p.min_units+middle*p.step_units;
      const double lots=units*p.volume_unit;
      const double loss=SnrLossAtVolume(per_lot,lots,p);
      if(SnrPositive(lots) && SnrPositive(loss) && loss<=budget)
      { best=units; lo=middle+1; }
      else hi=middle-1;
   }
   if(best<0) { out.reason="BELOW_MIN_VOLUME"; return false; }
   const double lots=best*p.volume_unit;
   const double margin=lots*p.margin_per_lot;
   if(!SnrNonnegative(margin) || margin>p.free_margin) { out.reason="MARGIN"; return false; }
   out.entry_points=entry;
   out.stop_points=stop;
   out.target_points=target;
   out.volume_units=best;
   out.lots=lots;
   out.planned_loss=SnrLossAtVolume(per_lot,lots,p);
   out.margin=margin;
   out.reason="SIZED";
   return true;
}

// Upstream admission owns time, zone version and quote freshness. This is
// the final price/risk recomputation on the refreshed broker snapshot.
bool SnrPreflightSize(const long accepted_bid,const long accepted_ask,const SnrSizingInput &current,
                      SnrSizedTrade &out)
{
   if(current.bid_points!=accepted_bid || current.ask_points!=accepted_ask)
   {
      ZeroMemory(out);
      out.reason="PREFLIGHT_REPRICED";
      return false;
   }
   return SnrSizePlan(current,out);
}
#endif
