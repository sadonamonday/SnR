#ifndef SNR_SIGNAL_A0_MQH
#define SNR_SIGNAL_A0_MQH
#include "Zones.mqh"

enum SnrTrendAlignment { SNR_ALIGN_STRICT=0, SNR_ALIGN_H1_ONLY=1, SNR_ALIGN_H4_ONLY=2 };

bool SnrAlignedDirection(SnrTrend h4,SnrTrend h1,SnrTrendAlignment mode,SnrTrend &direction)
{
   direction=mode==SNR_ALIGN_H4_ONLY ? h4 : h1;
   return (mode==SNR_ALIGN_STRICT || mode==SNR_ALIGN_H1_ONLY || mode==SNR_ALIGN_H4_ONLY) &&
      (mode!=SNR_ALIGN_STRICT || h4==h1) &&
      (direction==SNR_TREND_BULL || direction==SNR_TREND_BEAR);
}

struct SnrSignal
{
   string symbol;
   datetime scheduled_close;
   string reason;
   bool selected;
   SnrZoneView zone;
   double confirmation_atr;
   SnrTrend trend_h1,trend_h4;
   int opening_h4_count;
   bool overlaps_h4,has_opposing_h4;
   SnrZoneView nearest_opposing_h4;
};

void SnrH4Context(const SnrZoneView &zones[],const double close,SnrSignal &decision)
{
   decision.opening_h4_count=ArraySize(zones);
   if(!decision.selected) return;
   double best=0;
   for(int i=0;i<ArraySize(zones);i++)
   {
      if(zones[i].lower<=decision.zone.upper && zones[i].upper>=decision.zone.lower)
         decision.overlaps_h4=true;
      if(zones[i].support==decision.zone.support) continue;
      double distance=MathMax(0,MathMax(zones[i].lower-close,close-zones[i].upper));
      if(decision.has_opposing_h4 && (distance>best || (distance==best &&
         StringCompare(zones[i].id,decision.nearest_opposing_h4.id)>=0))) continue;
      decision.nearest_opposing_h4=zones[i];
      decision.has_opposing_h4=true;
      best=distance;
   }
}

// The caller supplies the book as it stood at the signal candle's open.
// Rank using the frozen geometry before checking the winning version or lock.
void SnrEvaluateSignal(const SnrTrend h4,const SnrTrend h1,const MqlRates &bar,
                       const double previous,const SnrZoneView &opening[],
                       CSnrZoneBook &current,const long day,SnrSignal &decision,
                       const SnrTrendAlignment mode=SNR_ALIGN_STRICT)
{
   decision.selected=false;
   SnrTrend direction;
   if(!SnrAlignedDirection(h4,h1,mode,direction))
   { decision.reason="TREND_UNALIGNED"; return; }
   bool support=direction==SNR_TREND_BULL;
   int best=-1;
   double best_distance=0;
   for(int i=0;i<ArraySize(opening);i++)
   {
      if(opening[i].support!=support) continue;
      double a=opening[i].lower,b=opening[i].upper;
      bool qualifies=support ? previous>b && a<=bar.low && bar.low<=b && bar.close>b :
                               previous<a && a<=bar.high && bar.high<=b && bar.close<a;
      if(!qualifies) continue;
      double distance=MathAbs(bar.close-(a+(b-a)/2));
      if(best>=0 && distance>best_distance) continue;
      if(best>=0 && distance==best_distance &&
         (opening[i].created>opening[best].created ||
          (opening[i].created==opening[best].created &&
           StringCompare(opening[i].id,opening[best].id)>=0))) continue;
      best=i;
      best_distance=distance;
   }
   if(best<0) { decision.reason="NO_REJECTION"; return; }
   decision.zone=opening[best];
   decision.selected=true;
   decision.reason=current.Status(decision.zone.id,decision.zone.version);
   if(decision.reason!="ACTIVE") return;
   if(current.Locked(decision.zone.id,day)) { decision.reason="LINEAGE_LOCKED"; return; }
   decision.reason="A0_CANDIDATE";
}
#endif
