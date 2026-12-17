#ifndef SNR_A1_MANAGEMENT
#define SNR_A1_MANAGEMENT
#include "TradePlan.mqh"

struct A1TrailData
{
   datetime closed;
   double atr,lowest,highest;
   A1Swing low,high;
   MqlRates bars[3];
   int count;
   void Observe(const MqlRates &bar,const A1FrameView &v)
   {
      if(v.closed<=closed) return;
      closed=v.closed; atr=v.atr;
      bars[count%3]=bar; count++;
      lowest=bar.low; highest=bar.high;
      if(count>=3)
         for(int i=0;i<3;i++)
         {
            lowest=MathMin(lowest,bars[i].low);
            highest=MathMax(highest,bars[i].high);
         }
      if(v.confirmed)
      {
         if(v.event.high) high=v.event;
         else low=v.event;
      }
   }
};
enum A1ExitAction { A1_HOLD, A1_CLOSE_HALF, A1_TIGHTEN, A1_FLATTEN };
struct A1Management
{
   ulong ticket,position,partialOrder;
   long entryMs,initialUnits,stop,requestedStop,partialClosed;
   double fill,priceR,moneyR;
   bool activated,partialConfirmed,beConfirmed,beRequested;
   datetime beTime,lastTrail;
   bool Bind(ulong ownedTicket,ulong identifier,long timeMs,const SnrExecutionLedger &ledger,const A1Plan &p)
   {
      if(!ownedTicket || !identifier || timeMs<=0 || !ledger.Locked() || ledger.HasConflict() ||
         (position && position!=identifier)) return false;
      if(!position)
      {
         position=identifier; ticket=ownedTicket; entryMs=timeMs; stop=p.terms.stop_points;
      }
      if(ticket!=ownedTicket) return false;
      fill=ledger.VWAP(); initialUnits=ledger.FilledUnits();
      priceR=(p.terms.buy ? fill-p.terms.stop_points : p.terms.stop_points-fill);
      moneyR=ledger.ExecutedBasis();
      return SnrPositive(priceR) && SnrPositive(moneyR);
   }
   bool ConfirmStop(ulong ownedTicket,long verified,datetime now)
   {
      if(ownedTicket!=ticket || !verified) return false;
      if(requestedStop && verified==requestedStop)
      {
         stop=verified; requestedStop=0;
         if(beRequested) { beConfirmed=true; beRequested=false; beTime=now; }
      }
      return verified==stop;
   }
   void Refused()
   {
      requestedStop=0; beRequested=false;
   }
   bool ConfirmPartial(ulong ownedTicket,ulong order,long cumulative,long openUnits,bool terminal)
   {
      if(ticket!=ownedTicket || !partialOrder || partialOrder!=order || cumulative<partialClosed ||
         cumulative>initialUnits/2 || openUnits!=initialUnits-cumulative) return false;
      partialClosed=cumulative;
      if(terminal)
      {
         partialOrder=0;
         partialConfirmed=partialClosed==initialUnits/2;
      }
      return true;
   }
   A1ExitAction Decide(const A1Plan &p,const A1TrailData &data,long bid,long ask,long stops,long freeze,
                       double remainingPoints,bool emergency,long &amount)
   {
      amount=0;
      if(emergency) return A1_FLATTEN;
      if(!position || requestedStop || partialOrder || p.model==M0_FIXED) return A1_HOLD;
      int d=p.terms.buy ? 1 : -1;
      long exitPrice=p.terms.buy ? bid : ask;
      double trigger=p.model==M3_STRUCTURE_TRAIL ? 1.0 : p.policy.partialTrigger;
      if(d*(exitPrice-fill)>=trigger*priceR) activated=true;
      if(!activated) return A1_HOLD;
      if(p.model!=M3_STRUCTURE_TRAIL && !partialConfirmed)
      {
         // A rejected close does not authorize a later exit below the trigger.
         if(d*(exitPrice-fill)<trigger*priceR) return A1_HOLD;
         amount=initialUnits/2-partialClosed;
         if(amount<p.minimum || (amount-p.minimum)%p.step!=0) return A1_FLATTEN;
         return A1_CLOSE_HALF;
      }
      if(p.model==M1_PARTIAL_FIXED) return A1_HOLD;
      long tick=p.terms.tick_points;
      bool be=p.model==M2_PARTIAL_BE_TRAIL && !beConfirmed;
      double raw;
      if(be)
      {
         if(!SnrNonnegative(remainingPoints)) return A1_HOLD;
         raw=fill+d*remainingPoints;
      }
      else
      {
         if(data.closed<=lastTrail || data.closed<=beTime || !A1Measured(data.atr) || data.atr<=0) return A1_HOLD;
         if(p.model==M2_PARTIAL_BE_TRAIL)
         {
            if(data.count<3) return A1_HOLD;
            raw=((d>0 ? data.lowest : data.highest)-d*.20*data.atr)/p.point;
         }
         else
         {
            A1Swing pivot;
            if(d>0) pivot=data.low;
            else pivot=data.high;
            if((long)pivot.confirmed*1000<=entryMs || pivot.confirmed>data.closed) return A1_HOLD;
            raw=(pivot.price-d*.50*data.atr)/p.point;
         }
      }
      long proposed;
      if(!SnrOutwardPoints(raw,tick,be ? d>0 : d<0,proposed) || d*(proposed-stop)<=0) return A1_HOLD;
      long clearance=d*(exitPrice-proposed);
      if(clearance<stops || clearance<=freeze) return A1_HOLD;
      amount=proposed;
      return A1_TIGHTEN;
   }
};
#endif
