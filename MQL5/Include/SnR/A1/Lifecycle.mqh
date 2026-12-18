#ifndef SNR_A1_LIFECYCLE
#define SNR_A1_LIFECYCLE
#include "ContextFeed.mqh"

// Replay bounded, disjoint slices only after terminal flat evidence. No post-exit path.
bool A1Path(string symbol,long first,long end,int side,double fill,double risk,A1Excursion &path)
{
   MqlTick ticks[];
   for(long start=first;start<end;start+=900000)
   {
      long until=(long)MathMin(end-1,start+899999);
      ResetLastError();
      int n=CopyTicksRange(symbol,ticks,COPY_TICKS_ALL,(ulong)start,(ulong)until);
      if(n<0 || GetLastError()!=0) { ZeroMemory(path); return false; }
      for(int i=0;i<n;i++) path.Observe(first,end,ticks[i],side,fill,risk);
   }
   return true;
}
struct A1Record
{
   string sid,request,confirmedAligned;
   A1Life life;
   int mask,aligned,dev,conf;
   long announced;
   ulong partialOrder;
   ulong partialTickets[];
   bool cancelled,written;
   string cancellation;
   void Entry(CA1ContextFeed &feed,long first,datetime flatten,ulong position,ulong order,
              const SnrExecutionLedger &ledger,const A1Plan &p)
   {
      if(!life.first)
      {
         life.first=first;
         datetime utc=(datetime)(first/1000);
         life.session=feed.SessionTag(utc);
         life.minutesToFlatten=((long)flatten*1000-first)/60000.0;
         life.remaining=(int)((flatten-utc)/60);
         A1FrameView h4,h1;
         feed.Snapshot(h4,h1);
         A1Candidate c=feed.entry.selected;
         life.regime=EnumToString(h1.closed<=utc ? h1.regime : c.signal.h1.regime);
         A1Pattern patterns[];
         if(feed.trail.closed<=utc && feed.Patterns(patterns))
         {
            c.signal.m15.closed=utc;
            A1PatternGate(c,patterns,feed.setups.Filter(),feed.setups.Tolerance());
         }
         confirmedAligned=c.confirmedAligned; mask=c.mask; aligned=c.alignedMask; dev=c.developing; conf=c.confirmedMask;
      }
      if(ledger.FilledUnits()>announced)
      {
         research.Event(sid,position,feed.entry.mode==A1_STOP_CONFIRMATION ? "PENDING_FILL" : "FILL","",
            JN(ledger.VWAP()*p.point),(ledger.FilledUnits()-announced)*p.terms.volume_unit,"DEAL",0,order,
            announced ? research.now : first/1000);
         announced=ledger.FilledUnits();
      }
   }
   bool Complete(CA1ContextFeed &feed,const SnrOffsetInterval &offset[],ulong position,ulong order,
                 const SnrExecutionLedger &ledger,const A1Plan &p)
   {
      if(written) return true;
      if(!HistorySelectByPosition(position)) return false;
      life.gross=0; life.commission=0; life.swap=0; life.partLots=0; life.part=0;
      long begin=0,end=0;
      ulong lastOrder=0;
      double closedLots=0,exitPrice=0;
      for(int i=0;i<HistoryDealsTotal();i++)
      {
         ulong d=HistoryDealGetTicket(i);
         if(!d) return false;
         long ms=HistoryDealGetInteger(d,DEAL_TIME_MSC);
         double gross=HistoryDealGetDouble(d,DEAL_PROFIT);
         double fees=HistoryDealGetDouble(d,DEAL_COMMISSION)+HistoryDealGetDouble(d,DEAL_FEE);
         double swap=HistoryDealGetDouble(d,DEAL_SWAP);
         life.gross+=gross; life.commission+=fees; life.swap+=swap;
         if(HistoryDealGetInteger(d,DEAL_ENTRY)==DEAL_ENTRY_IN)
         {
            if(!begin) begin=ms;
            continue;
         }
         end=ms; exitPrice=HistoryDealGetDouble(d,DEAL_PRICE);
         lastOrder=(ulong)HistoryDealGetInteger(d,DEAL_ORDER);
         double lots=HistoryDealGetDouble(d,DEAL_VOLUME);
         bool partial=lastOrder==partialOrder || HistoryDealGetString(d,DEAL_COMMENT)=="A1partial";
         for(int k=0;k<ArraySize(partialTickets);k++) if(partialTickets[k]==lastOrder) partial=true;
         if(partial)
         { life.partLots+=lots; life.part+=gross+fees+swap; }
         ENUM_DEAL_REASON why=(ENUM_DEAL_REASON)HistoryDealGetInteger(d,DEAL_REASON);
         life.exitWhy=why==DEAL_REASON_EXPERT && StringLen(request) ? request : EnumToString(why);
         closedLots=lots;
      }
      datetime utc;
      if(!begin || end<begin || SnrConvertTime(offset,(datetime)(end/1000),true,utc)!=SNR_TIME_OK) return false;
      life.last=(long)utc*1000+end%1000;
      A1Candidate c=feed.entry.selected;
      c.confirmedAligned=confirmedAligned; c.mask=mask; c.alignedMask=aligned; c.developing=dev; c.confirmedMask=conf;
      double fill=ledger.VWAP()*p.point,pr=MathAbs(fill-p.terms.stop_points*p.point);
      if(A1Path(feed.mapped,begin,end,c.direction,fill,pr,life.path) && SnrPositive(exitPrice))
         life.path.Exit(begin,end,exitPrice,c.direction,fill,pr);
      else { ZeroMemory(life.path); research.Count("path.unavailable"); }
      life.fillSpread=life.path.samples ? life.path.firstSpread : -1;
      long tp=0;
      if(!A1FillTarget(p,ledger.VWAP(),tp)) research.Error("FINAL_TARGET "+sid);
      research.Event(sid,position,"FINAL_EXIT","","",closedLots,life.exitWhy,0,lastOrder,utc);
      research.Trade(c,p,life,position,order,fill,ledger.FilledUnits()*p.terms.volume_unit,ledger.ExecutedBasis(),
                     feed.entry.quote.ask-feed.entry.quote.bid,tp);
      written=true;
      return MathAbs(life.gross+life.commission+life.swap-ledger.NetCash())<.005;
   }
};
#endif
