#ifndef SNR_A1_ENTRY
#define SNR_A1_ENTRY
#include "Setups.mqh"
#include <SnR/Risk.mqh>

enum A1EntryState { ENTRY_IDLE, WAITING_QUOTE, PRICED_INTENT, RISK_RESERVED, CANCEL_REQUIRED, OWNED_FILL };
struct A1Quote
{
   long tick_ms,receipt_ms;
   double bid,ask,point,tick;
   long stops,freeze;
   bool eligible,available,version_ok;
   string gate,diagnostics,quoteFields;
};
struct A1DailyFill { string lineage,symbol; datetime day; int direction; double lower,upper; };

class CA1Entry
{
private:
   datetime watermark;
   A1DailyFill fills[];
   string key;
   bool filled;
   bool Reject(string code)
   {
      reason=code; state=ENTRY_IDLE; return false;
   }
public:
   A1Candidate selected;
   A1EntryMode mode;
   A1EntryState state;
   double price;
   string reason;
   A1Quote quote;
   CA1Entry() { state=ENTRY_IDLE; watermark=0; filled=false; price=0; }
   bool Offer(const A1Candidate &c,A1EntryMode style)
   {
      if(c.signal.m15.closed<=watermark) { reason="CONSUMED"; return false; }
      watermark=c.signal.m15.closed;
      if(state!=ENTRY_IDLE) { reason="SYMBOL_OCCUPIED"; return false; }
      if(c.reason!="SELECTED" || c.signal.day<=0 || !c.signal.session || !c.signal.warm ||
         c.signal.m15.closed>=c.signal.cutoff) return Reject("NOT_ELIGIBLE");
      for(int i=ArraySize(fills)-1;i>=0;i--)
      {
         if(fills[i].day<c.signal.day) ArrayRemove(fills,i,1);
         else if(fills[i].lineage==c.lineage) return Reject("DAILY_LINEAGE_LOCK");
      }
      if(InpA1LockMode==LINEAGE_AND_AREA)
      {
         double pad=.25*c.signal.m15.atr;
         for(int i=0;i<ArraySize(fills);i++)
            if(fills[i].symbol==c.zone.symbol && fills[i].day==c.signal.day && fills[i].direction==c.direction &&
               c.zone.lower<=fills[i].upper+pad && c.zone.upper>=fills[i].lower-pad)
               return Reject("DAILY_AREA_LOCK");
      }
      selected=c; mode=style; filled=false; price=0; ZeroMemory(quote);
      key=SnrHash(c.id);
      if(key=="") return Reject("NO_INTENT_ID");
      state=WAITING_QUOTE; reason="WAITING_QUOTE"; return true;
   }
   bool Price(const A1Quote &q,long freshness)
   {
      if(state!=WAITING_QUOTE) return false;
      long close=(long)selected.signal.m15.closed*1000;
      if(q.receipt_ms>close+60000 || q.receipt_ms>=(long)selected.signal.cutoff*1000) return Reject("DEADLINE");
      if(q.tick_ms<=close) return false;
      if(q.receipt_ms<close) return Reject("QUOTE_ORDER_UNKNOWN");
      if(freshness<=0 || q.tick_ms>q.receipt_ms+999 || q.receipt_ms-q.tick_ms>freshness ||
         q.tick_ms>close+60000 || q.tick_ms>=(long)selected.signal.cutoff*1000)
         return Reject("STALE_OR_UNVERIFIED_QUOTE");
      if(!q.eligible || !q.available || !q.version_ok) return Reject(StringLen(q.gate) ? q.gate : !q.eligible ? "SESSION_INELIGIBLE" : !q.available ? "QUOTE_UNAVAILABLE" : "VERSION_INACTIVE");
      if(!SnrPositive(q.bid) || !SnrPositive(q.ask) || q.ask<q.bid ||
         !SnrPositive(q.tick) || !SnrPositive(q.point) || q.stops<0 || q.freeze<0) return Reject("INVALID_QUOTE");
      bool buy=selected.direction>0;
      price=buy ? q.ask : q.bid;
      if(buy ? q.bid<=selected.invalidation : q.ask>=selected.invalidation) return Reject("INVALIDATED");
      if(mode==A1_STOP_CONFIRMATION)
      {
         double tip=buy ? selected.signal.bar.high : selected.signal.bar.low;
         double units=MathRound(tip/q.tick);
         if(MathAbs(tip-units*q.tick)>q.point*1e-6) return Reject("OFF_TICK_TRIGGER");
         double stop=(units+selected.direction)*q.tick;
         double gap=selected.direction*(stop-price);
         if(!SnrPositive(stop) || gap<=0 || gap+q.point*1e-6<q.stops*q.point ||
            gap<=q.freeze*q.point+q.point*1e-6) return Reject("INVALID_STOP_PRICE");
         price=stop;
      }
      quote=q; state=PRICED_INTENT; reason="AWAITING_RISK";
      return true;
   }
   void Decline(string why)
   {
      if(state==PRICED_INTENT) Reject(why);
   }
   // Only the portfolio coordinator supplies costed, volume-rounded planned loss.
   bool Reserve(CSnrPortfolioRisk &risk,double planned_loss)
   {
      if(state!=PRICED_INTENT) return false;
      string why;
      if(!risk.Reserve(selected.zone.symbol,selected.direction>0,key,planned_loss,why)) return Reject(why);
      state=RISK_RESERVED; reason="RESERVED"; return true;
   }
   void Service(datetime now,int completed,bool invalid)
   {
      if(state==ENTRY_IDLE || state==CANCEL_REQUIRED || state==OWNED_FILL) return;
      string code="";
      if(now>=selected.signal.cutoff) code="ENTRY_CUTOFF";
      else if(invalid) code="SETUP_INVALIDATED";
      else if(mode==A1_STOP_CONFIRMATION && completed>=selected.signal.m15.bars+2) code="STOP_EXPIRED";
      else if((state==WAITING_QUOTE || (mode==A1_MARKET_CONFIRMATION && state==PRICED_INTENT)) &&
               now>selected.signal.m15.closed+60) code="DEADLINE";
      if(code=="") return;
      reason=code;
      state=state==RISK_RESERVED ? CANCEL_REQUIRED : ENTRY_IDLE;
   }
   bool RecordFill(const string intent,datetime fillDay=0)
   {
      if(intent!=key || (state!=RISK_RESERVED && state!=CANCEL_REQUIRED && state!=OWNED_FILL)) return false;
      if(!filled)
      {
         int n=ArraySize(fills);
         if(ArrayResize(fills,n+1,16)!=n+1) return false;
         fills[n].lineage=selected.lineage; fills[n].day=fillDay ? fillDay : selected.signal.day;
         fills[n].symbol=selected.zone.symbol; fills[n].direction=selected.direction;
         fills[n].lower=selected.zone.lower; fills[n].upper=selected.zone.upper;
         filled=true;
      }
      return true;
   }
   bool HasFill() const { return filled; }
   string Intent() const { return key; }
   bool Reconcile(CSnrPortfolioRisk &risk,double initial,double residual,double downside,bool terminalFlat)
   {
      if(state!=RISK_RESERVED && state!=CANCEL_REQUIRED && state!=OWNED_FILL) return false;
      if(initial>0 && !RecordFill(key)) return false;
      if(!risk.Reconcile(selected.zone.symbol,key,initial,residual,downside,terminalFlat)) return false;
      if(terminalFlat) { state=ENTRY_IDLE; reason="RECONCILED_FLAT"; }
      else if(filled && residual==0) { state=OWNED_FILL; reason="FILLED"; }
      return true;
   }
};
#endif
