#ifndef SNR_A1_TRADE_PLAN
#define SNR_A1_TRADE_PLAN
#include "Entry.mqh"
#include <SnR/Execution.mqh>

struct A1Policy
{
   A1TargetMode target;
   A1PositionMode management;
   double buffer,spreadLimit,reward,fallback,partialTrigger,partialFinal;
};
bool A1ValidPolicy(const A1Policy &p)
{
   return SnrNonnegative(p.buffer) && p.buffer!=EMPTY_VALUE && SnrNonnegative(p.spreadLimit) &&
      p.spreadLimit<=1 && SnrPositive(p.reward) && p.reward!=EMPTY_VALUE &&
      SnrPositive(p.fallback) && p.fallback!=EMPTY_VALUE && SnrPositive(p.partialTrigger) &&
      p.partialFinal>p.partialTrigger && A1Measured(p.partialFinal) &&
      p.target>=A1_TARGET_FIXED_R && p.target<=A1_TARGET_MEASURED_MOVE &&
      p.management>=M0_FIXED && p.management<=M3_STRUCTURE_TRAIL;
}
struct A1Plan
{
   SnrExecTerms terms;
   A1Policy policy;
   A1PositionMode model;
   long entry,target,reference,minimum,step,half;
   double point,loss,cap;
   string zone,reason;
   bool fallback,partialFallback;
};
bool A1Fail(A1Plan &p,string why) { p.reason=why; return false; }
bool A1Grid(double price,double point,long &units)
{
   if(!SnrPositive(point) || !SnrPositive(price) || price/point>SNR_MAX_POINTS) return false;
   units=(long)MathRound(price/point);
   return units>0 && MathAbs(price-units*point)<=point*1e-6;
}
bool A1Stop(const A1Candidate &c,const A1Policy &policy,const SnrSizingInput &grid,long entry,long &stop)
{
   double atr=c.signal.m15.atr;
   if(!A1Measured(atr) || !SnrPositive(atr) || !SnrPositive(c.invalidation) ||
      !SnrPositive(grid.point) || !A1ValidPolicy(policy) || c.direction!=(grid.buy ? 1 : -1) ||
      grid.tick_points<=0 || grid.stops_level_points<0 || entry<=0 || entry%grid.tick_points!=0 ||
      grid.bid_points<=0 || grid.ask_points<grid.bid_points || grid.ask_points>SNR_MAX_POINTS ||
      grid.bid_points%grid.tick_points!=0 || grid.ask_points%grid.tick_points!=0) return false;
   double raw=(c.invalidation-c.direction*policy.buffer*atr)/grid.point;
   if(!SnrOutwardPoints(raw,grid.tick_points,!grid.buy,stop)) return false;
   long gap=c.direction*(entry-stop);
   long clearance=grid.buy ? grid.bid_points-stop : stop-grid.ask_points;
   return gap>0 && clearance>0 && clearance>=grid.stops_level_points;
}
bool A1Half(long units,long minimum,long step)
{
   return minimum>0 && step>0 && units%2==0 && units/2>=minimum && (units/2-minimum)%step==0;
}
// Targets are in native points. The trade retains the selected geometry even after the zone retires.
bool A1Target(const A1Candidate &c,const A1Level &zones[],datetime at,A1Plan &p)
{
   int d=c.direction;
   bool buy=p.terms.buy;
   long tick=p.terms.tick_points;
   double entry=p.entry*p.point;
   A1Level nearest={};
   if(p.policy.target!=A1_TARGET_FIXED_R)
   {
      for(int i=0;i<ArraySize(zones);i++)
      {
         A1Level z=zones[i];
         if(z.symbol!=c.zone.symbol || z.confirmed<=0 || z.confirmed>at || z.support==buy ||
            (z.frame!=PERIOD_H1 && z.frame!=PERIOD_H4 && !(z.frame==PERIOD_M15 && z.kind==L3_FX_DAY)) || d*(z.centre-entry)<=0) continue;
         double edge=buy ? z.lower : z.upper;
         double best=buy ? nearest.lower : nearest.upper;
         if(!nearest.confirmed || d*(edge-best)<0 ||
            (edge==best && A1Nearer(z,nearest,entry))) nearest=z;
      }
   }
   double structural=0;
   if(nearest.confirmed)
   {
      if(!A1Measured(c.signal.h1.atr) || !SnrPositive(c.signal.h1.atr)) return A1Fail(p,"H1_ATR_MISSING");
      structural=(buy ? nearest.lower : nearest.upper)-d*.20*c.signal.h1.atr;
      p.zone=nearest.id;
   }
   p.fallback=p.policy.target==A1_TARGET_STRUCTURAL && !nearest.confirmed;
   if(p.policy.target==A1_TARGET_FIXED_R || p.fallback)
   {
      double multiple=p.fallback ? p.policy.fallback : p.policy.reward;
      if(!SnrTargetPoints(buy,p.entry,p.terms.stop_points,tick,p.reference,multiple)) return A1Fail(p,"FIXED_TARGET");
   }
   else
   {
      double target=structural;
      if(p.policy.target==A1_TARGET_MEASURED_MOVE)
      {
         if(c.family==BREAKOUT_RETEST && c.originOpposite.confirmed>0 &&
            c.originOpposite.confirmed<=c.breakout.time && c.originOpposite.support!=c.zone.support &&
            d*(c.zone.centre-c.originOpposite.centre)>0)
            target=2*c.zone.centre-c.originOpposite.centre;
         else if(c.family==TREND_CONTINUATION && c.a.confirmed>0 && c.b.confirmed>c.a.confirmed &&
                 c.b.confirmed<=c.signal.m15.closed && d*(c.b.price-c.a.price)>0)
            target=c.invalidation+c.b.price-c.a.price;
         else return A1Fail(p,"MEASURED_GEOMETRY");
         if(nearest.confirmed && d*(structural-entry)>0 && d*(target-structural)>0) target=structural;
      }
      // Round toward the entry so a protective offset or structural cap is never exceeded.
      if(!SnrOutwardPoints(target/p.point,tick,!buy,p.reference)) return A1Fail(p,"TARGET_GRID");
   }
   if(d*(p.reference-p.entry)<=0) return A1Fail(p,"TARGET_SIDE");
   p.target=p.reference;
   if(p.model==M1_PARTIAL_FIXED &&
      !SnrTargetPoints(buy,p.entry,p.terms.stop_points,tick,p.target,p.policy.partialFinal))
      return A1Fail(p,"PARTIAL_TARGET");
   if(p.model==M2_PARTIAL_BE_TRAIL || p.model==M3_STRUCTURE_TRAIL) p.target=0;
   // The shared cash ledger validates a positive reference even for a stop-only bracket.
   p.terms.provisional_tp=p.target>0 ? p.target : p.reference;
   return true;
}
bool A1RewardOK(const A1Plan &p,double grossProfit,double grossLoss)
{
   if(p.policy.target==A1_TARGET_FIXED_R) return true;
   double costs=p.terms.fill_cost_per_lot;
   return SnrPositive(grossProfit) && SnrPositive(grossLoss) &&
          grossProfit-costs>=1.2*(grossLoss+costs);
}
bool A1Size(const A1Candidate &c,const A1Level &zones[],datetime at,const A1Policy &policy,
            const SnrSizingInput &g,long entry,double lossPerLot,A1Plan &p)
{
   ZeroMemory(p);
   p.policy=policy; p.model=policy.management; p.entry=entry; p.point=g.point;
   p.terms.buy=g.buy; p.terms.tick_points=g.tick_points;
   if(!A1Stop(c,policy,g,entry,p.terms.stop_points)) return A1Fail(p,"INVALID_STOP");
   long distance=c.direction*(entry-p.terms.stop_points);
   if(g.ask_points-g.bid_points>policy.spreadLimit*distance) return A1Fail(p,"SPREAD_LIMIT");
   if(!SnrPositive(lossPerLot) || !SnrPositive(g.equity) || !SnrPositive(g.volume_unit) ||
      g.min_units<=0 || g.max_units<g.min_units || g.max_units>SNR_MAX_POINTS || g.step_units<=0 ||
      !SnrNonnegative(g.commission_per_lot) || !SnrNonnegative(g.adverse_slippage_per_lot) ||
      !SnrNonnegative(g.minimum_commission) || !SnrNonnegative(g.margin_per_lot) ||
      !SnrNonnegative(g.free_margin)) return A1Fail(p,"INVALID_TERMS");
   p.cap=.005*g.equity; p.minimum=g.min_units; p.step=g.step_units;
   double adverse=lossPerLot+g.adverse_slippage_per_lot;
   long lo=0,hi=(g.max_units-g.min_units)/g.step_units,best=0;
   while(lo<=hi)
   {
      long mid=lo+(hi-lo)/2,units=g.min_units+mid*g.step_units;
      double loss=SnrLossAtVolume(adverse,units*g.volume_unit,g);
      if(SnrPositive(loss) && loss<=p.cap) { best=units; lo=mid+1; }
      else hi=mid-1;
   }
   if(!best) return A1Fail(p,"BELOW_MIN_VOLUME");
   double lots=best*g.volume_unit;
   if(lots*g.margin_per_lot>g.free_margin) return A1Fail(p,"MARGIN");
   p.loss=SnrLossAtVolume(adverse,lots,g);
   p.terms.requested_units=best; p.terms.volume_unit=g.volume_unit;
   p.terms.planned_loss_per_lot=p.loss/lots;
   p.terms.point_cash_per_lot=lossPerLot/distance;
   p.terms.fill_cost_per_lot=g.adverse_slippage_per_lot+MathMax(g.commission_per_lot,g.minimum_commission/lots);
   if(p.model==M1_PARTIAL_FIXED || p.model==M2_PARTIAL_BE_TRAIL)
   {
      if(A1Half(best,p.minimum,p.step)) p.half=best/2;
      else { p.model=M0_FIXED; p.partialFallback=true; }
   }
   if(!A1Target(c,zones,at,p)) return false;
   if(p.target>0 && c.direction*(p.target-(g.buy ? g.bid_points : g.ask_points))<g.stops_level_points)
      return A1Fail(p,"BROKER_TARGET_DISTANCE");
   p.reason="SIZED";
   return true;
}
bool A1FillTarget(const A1Plan &p,double fill,long &target)
{
   target=p.target;
   if(p.model==M2_PARTIAL_BE_TRAIL || p.model==M3_STRUCTURE_TRAIL) return target==0;
   if(p.model==M0_FIXED && p.policy.target!=A1_TARGET_FIXED_R && !p.fallback)
      return p.terms.buy ? fill<target : fill>target;
   double multiple=p.model==M1_PARTIAL_FIXED ? p.policy.partialFinal : (p.fallback ? p.policy.fallback : p.policy.reward);
   return SnrTargetPoints(p.terms.buy,fill,p.terms.stop_points,p.terms.tick_points,target,multiple);
}
#endif
