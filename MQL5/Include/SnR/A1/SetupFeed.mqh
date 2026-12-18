#ifndef SNR_A1_SETUP_FEED
#define SNR_A1_SETUP_FEED
#include "Entry.mqh"
#include <SnR/TesterFeed.mqh>

bool A1CalendarAt(string symbol,datetime at,const SnrOffsetInterval &uk[],const SnrOffsetInterval &ny[],
                  const SnrTesterWindow &schedule[],SnrSessionResult &result,datetime &day)
{
   datetime local;
   if(SnrConvertTime(ny,at,false,local)!=SNR_TIME_OK) return false;
   datetime date=local-local%86400;
   day=date+17*3600;
   if(local<day) day-=86400;
   int lo=0,hi=ArraySize(schedule);
   while(lo<hi)
   {
      int mid=(lo+hi)/2;
      if(schedule[mid].date<date) lo=mid+1;
      else hi=mid;
   }
   if(lo>=ArraySize(schedule) || schedule[lo].date!=date) return false;
   SnrTesterWindow w=schedule[lo];
   SnrSessionDay session={};
   session.symbol=symbol; session.ny_date=date; session.holiday=w.end==0;
   session.broker_close_utc=w.end; session.entry_cutoff_utc=w.cutoff;
   SnrBrokerWindow windows[];
   if(!session.holiday)
   {
      if(ArrayResize(windows,1)!=1) return false;
      windows[0].open_utc=w.open; windows[0].close_utc=w.end;
   }
   return SnrSessionAt(symbol,at,session,uk,ny,windows,result);
}
bool A1VersionActive(const A1Candidate &c,const A1Level &active[])
{
   if(c.family==BREAKOUT_RETEST) return true;
   for(int i=0;i<ArraySize(active);i++) if(active[i].id==c.zone.id) return true;
   return false;
}
void A1JournalCandidate(const A1Candidate &c)
{
   PrintFormat("strategy=A1 event=setup id=%s family=%s class=%s direction=%d decision=%I64d reason=%s zone=%s lower=%.17g upper=%.17g invalidation=%.17g atr=%.17g contact=%I64d break_open=%I64d pre_break_regime=%s h4=%s h1=%s patterns=%s break_patterns=%s",
      c.id,EnumToString(c.family),c.classification,c.direction,(long)c.signal.m15.closed,c.reason,c.zone.id,
      c.zone.lower,c.zone.upper,c.invalidation,c.frozenATR,(long)c.contact,(long)c.breakout.time,
      EnumToString(c.breakoutContext.regime),EnumToString(c.signal.h4.regime),EnumToString(c.signal.h1.regime),c.patterns,c.breakPatterns);
}

string A1QuoteDelays(long closeMs,long firstMs,long latestMs,long receiptDelay,int ticks)
{
   return StringFormat("%I64d,%I64d,%I64d,%d",firstMs-closeMs,latestMs-closeMs,receiptDelay,ticks);
}

// Fetch the first recorded post-close tick. A missed executable price cannot be chased.
bool A1FirstQuote(string mapped,datetime now,const SnrOffsetInterval &offset[],CA1Entry &entry,A1Quote &q)
{
   datetime serverClose,utcTick;
   MqlTick latest;
   if(!SymbolInfoTick(mapped,latest) || SnrConvertTime(offset,entry.selected.signal.m15.closed,false,serverClose)!=SNR_TIME_OK)
      return false;
   long start=(long)serverClose*1000+1;
   if(latest.time_msc<start) return false;
   MqlTick ticks[];
   int n=CopyTicksRange(mapped,ticks,COPY_TICKS_ALL,(ulong)start,(ulong)latest.time_msc);
   if(n<1) return false;
   int first=0;
   while(first<n && (!SnrPositive(ticks[first].bid) || ticks[first].ask<ticks[first].bid)) first++;
   if(first==n || SnrConvertTime(offset,ticks[first].time,true,utcTick)!=SNR_TIME_OK) return false;
   MqlTick tick=ticks[first];
   q.tick_ms=(long)utcTick*1000+tick.time_msc%1000;
   q.receipt_ms=(long)now*1000;
   q.bid=tick.bid; q.ask=tick.ask;
   long trade,orders;
   q.gate="";
   if(tick.time_msc!=latest.time_msc || tick.bid!=latest.bid || tick.ask!=latest.ask)
   {
      q.gate="FIRST_QUOTE_SUPERSEDED";
      q.diagnostics=A1QuoteDelays(start-1,tick.time_msc,latest.time_msc,
         q.receipt_ms-(long)entry.selected.signal.m15.closed*1000,n);
   }
   else if(PositionSelect(mapped)) q.gate="POSITION_EXISTS";
   else if(!SymbolInfoDouble(mapped,SYMBOL_POINT,q.point)) q.gate="POINT_UNAVAILABLE";
   else if(!SymbolInfoDouble(mapped,SYMBOL_TRADE_TICK_SIZE,q.tick)) q.gate="TICK_SIZE_UNAVAILABLE";
   else if(!SymbolInfoInteger(mapped,SYMBOL_TRADE_STOPS_LEVEL,q.stops)) q.gate="STOPS_UNAVAILABLE";
   else if(!SymbolInfoInteger(mapped,SYMBOL_TRADE_FREEZE_LEVEL,q.freeze)) q.gate="FREEZE_UNAVAILABLE";
   else if(!SymbolInfoInteger(mapped,SYMBOL_TRADE_MODE,trade)) q.gate="TRADE_MODE_UNAVAILABLE";
   else if(!SymbolInfoInteger(mapped,SYMBOL_ORDER_MODE,orders)) q.gate="ORDER_MODE_UNAVAILABLE";
   else if(trade!=SYMBOL_TRADE_MODE_FULL && trade!=(entry.selected.direction>0 ? SYMBOL_TRADE_MODE_LONGONLY : SYMBOL_TRADE_MODE_SHORTONLY)) q.gate="SIDE_DISABLED";
   else if((orders & (entry.mode==A1_STOP_CONFIRMATION ? SYMBOL_ORDER_STOP : SYMBOL_ORDER_MARKET))==0) q.gate="ORDER_TYPE_DISABLED";
   for(int i=OrdersTotal()-1;i>=0 && !StringLen(q.gate);i--)
      if(!OrderGetTicket(i)) q.gate="ORDER_LOOKUP_FAILED";
      else if(OrderGetString(ORDER_SYMBOL)==mapped) q.gate="ORDER_EXISTS";
   double point=SymbolInfoDouble(mapped,SYMBOL_POINT);
   q.quoteFields=StringFormat("%I64d,%I64d,%I64d,%I64d",start-1,tick.time_msc,latest.time_msc,
      start-1+q.receipt_ms-(long)entry.selected.signal.m15.closed*1000);
   q.quoteFields+=","+IntegerToString(n-first)+","+(point>0 ? DoubleToString((latest.bid-tick.bid)/point,0) : "")+
      ","+(point>0 ? DoubleToString((latest.ask-tick.ask)/point,0) : "");
   q.available=!StringLen(q.gate);
   return true;
}
#endif
