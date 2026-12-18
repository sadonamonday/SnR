#ifndef SNR_A1_BROKER
#define SNR_A1_BROKER
#include "Lifecycle.mqh"
#include <SnR/Journal.mqh>

struct A1Owned
{
   string id;
   ulong order,exitOrder,position;
   bool uncertain,cancel,liquidate;
   datetime flatten,boundary;
   long amendmentMs,validatedUnits;
   double downside;
   A1Plan plan;
   A1Management manage;
   A1Record record;
};

string A1Checkpoint(string state,const A1Owned &owned[])
{
   for(int i=0;i<7;i++)
      state+="\n"+owned[i].id+","+IntegerToString(owned[i].order)+","+IntegerToString(owned[i].position)+
          ","+IntegerToString(owned[i].exitOrder);
   return state;
}
bool A1Restore(string run,string payload,CSnrPortfolioRisk &risk,A1Owned &owned[])
{
   string rows[];
   if(ArraySize(owned)!=7 || StringSplit(payload,'\n',rows)!=8) return false;
   for(int i=0;i<7;i++)
   {
      string fields[];
      if(StringSplit(rows[i+1],',',fields)!=4 || (StringLen(fields[0]) && !SnrDigest(fields[0]))) return false;
      owned[i].id=fields[0];
      owned[i].order=(ulong)StringToInteger(fields[1]);
      owned[i].position=(ulong)StringToInteger(fields[2]);
      owned[i].exitOrder=(ulong)StringToInteger(fields[3]);
   }
   return A1Checkpoint(rows[0],owned)==payload && risk.Restore(run,rows[0]);
}

bool A1Terminal(ulong ticket)
{
   if(!ticket || !HistoryOrderSelect(ticket)) return false;
   ENUM_ORDER_STATE state=(ENUM_ORDER_STATE)HistoryOrderGetInteger(ticket,ORDER_STATE);
   return state==ORDER_STATE_FILLED || state==ORDER_STATE_CANCELED ||
          state==ORDER_STATE_EXPIRED || state==ORDER_STATE_REJECTED;
}
// Terminal status alone cannot prove that all fills have reached deal history.
bool A1TerminalUnits(ulong order,double step,long &units)
{
   double initial,left;
   units=0;
   if(!A1Terminal(order) || !HistoryOrderGetDouble(order,ORDER_VOLUME_INITIAL,initial) ||
      !HistoryOrderGetDouble(order,ORDER_VOLUME_CURRENT,left) || left<0 || initial<=0 || left>initial) return false;
   if(HistoryOrderGetInteger(order,ORDER_STATE)==ORDER_STATE_FILLED) return A1Grid(initial,step,units);
   return initial==left || A1Grid(initial-left,step,units);
}
bool A1Filling(string symbol,ENUM_ORDER_TYPE_FILLING &mode)
{
   long flags;
   if(!SymbolInfoInteger(symbol,SYMBOL_FILLING_MODE,flags)) return false;
   if((flags&SYMBOL_FILLING_FOK)!=0) { mode=ORDER_FILLING_FOK; return true; }
   if((flags&SYMBOL_FILLING_IOC)!=0) { mode=ORDER_FILLING_IOC; return true; }
   return false;
}
bool A1BuildPlan(CA1ContextFeed &feed,const A1Policy &policy,datetime now,A1Plan &p)
{
   string symbol=feed.mapped;
   A1Quote q=feed.entry.quote;
   A1Candidate c=feed.entry.selected;
   SnrSizingInput g={};
   g.point=q.point; g.buy=c.direction>0;
   if(!SymbolInfoInteger(symbol,SYMBOL_TRADE_STOPS_LEVEL,g.stops_level_points)) return A1Fail(p,"STOP_RULES");
   long entry;
   if(!A1Grid(q.bid,g.point,g.bid_points) || !A1Grid(q.ask,g.point,g.ask_points) ||
      !A1Grid(q.tick,g.point,g.tick_points) || !A1Grid(feed.entry.price,g.point,entry))
      return A1Fail(p,"PRICE_GRID");
   g.volume_unit=SymbolInfoDouble(symbol,SYMBOL_VOLUME_STEP);
   if(!SnrPositive(g.volume_unit)) return A1Fail(p,"VOLUME_GRID");
   g.step_units=1;
   g.min_units=(long)MathCeil(SymbolInfoDouble(symbol,SYMBOL_VOLUME_MIN)/g.volume_unit-1e-9);
   g.max_units=(long)MathFloor(SymbolInfoDouble(symbol,SYMBOL_VOLUME_MAX)/g.volume_unit+1e-9);
   g.commission_per_lot=feed.fee; g.adverse_slippage_per_lot=feed.slippage;
   g.equity=AccountInfoDouble(ACCOUNT_EQUITY); g.free_margin=AccountInfoDouble(ACCOUNT_MARGIN_FREE);
   long stop;
   if(!A1Stop(c,policy,g,entry,stop)) return A1Fail(p,"STOP_DISTANCE");
   ENUM_ORDER_TYPE side=g.buy ? ORDER_TYPE_BUY : ORDER_TYPE_SELL;
   double pnl;
   if(!OrderCalcProfit(side,symbol,1,feed.entry.price,stop*g.point,pnl) || pnl>=0 ||
      !OrderCalcMargin(side,symbol,1,feed.entry.price,g.margin_per_lot)) return A1Fail(p,"VALUATION");
   A1Level zones[];
   if(!feed.levels.Active(zones)) return A1Fail(p,"LEVEL_SNAPSHOT");
   if(!A1Size(c,zones,now,policy,g,entry,-pnl,p)) return false;
   p.terms.fingerprint=feed.entry.Intent();
   double gross;
   if(!OrderCalcProfit(side,symbol,1,feed.entry.price,p.reference*g.point,gross) ||
      !A1RewardOK(p,gross,-pnl)) return A1Fail(p,"NET_REWARD_BELOW_1_2");
   return true;
}

class CA1Broker
{
private:
   CSnrPortfolioRisk risk;
   CSnrJournal journal;
   CSnrClosure closure[7];
   SnrProtection protection[7];
   A1Owned owned[7];
   A1Policy policy;
   long magic,deviation,sequence;
   bool fault,ready,recovering;
   double savedPeak,savedDay;
   bool savedDaily,savedBreaker;
   datetime lastUTC;
   void Fault(string why)
   {
      research.Error(why);
      fault=true;
   }
   bool Save()
   {
      string state=risk.ExportState(),error;
      if(state=="") { Fault("EMPTY_RISK_STATE"); return false; }
      state=A1Checkpoint(state,owned);
      if(!journal.Append(sequence+1,true,state,error))
      { Fault("RISK_CHECKPOINT "+error); return false; }
      sequence++;
      savedPeak=risk.Peak(); savedDay=risk.DayReference();
      savedDaily=risk.DailyLatched(); savedBreaker=risk.PeakLatched();
      return true;
   }
   bool Send(MqlTradeRequest &r,MqlTradeResult &z,string why)
   {
      if(!MQLInfoInteger(MQL_TESTER) || MQLInfoInteger(MQL_OPTIMIZATION)) return false;
      r.magic=(ulong)magic; r.deviation=(ulong)deviation;
      bool sent=OrderSend(r,z);

      return sent && (z.retcode==TRADE_RETCODE_DONE || z.retcode==TRADE_RETCODE_DONE_PARTIAL || z.retcode==TRADE_RETCODE_PLACED);
   }
   bool Ambiguous(const MqlTradeResult &z)
   { return !z.retcode || z.retcode==TRADE_RETCODE_TIMEOUT || z.retcode==TRADE_RETCODE_CONNECTION; }

   bool FindPosition(string symbol,A1Owned &o,ulong &ticket)
   {
      ticket=0;
      for(int j=PositionsTotal()-1;j>=0;j--)
      {
         ulong t=PositionGetTicket(j);
         if(!t) return false;
         if(PositionGetString(POSITION_SYMBOL)!=symbol) continue;
         ulong id=(ulong)PositionGetInteger(POSITION_IDENTIFIER);
         if(ticket || !id || PositionGetInteger(POSITION_MAGIC)!=magic || !o.order ||
            (o.position && o.position!=id)) return false;
         if(!o.position)
         {
            bool linked=OrderSelect(o.order) && OrderGetInteger(ORDER_MAGIC)==magic &&
                        (ulong)OrderGetInteger(ORDER_POSITION_ID)==id;
            if(!linked && (!HistoryOrderSelect(o.order) || HistoryOrderGetInteger(o.order,ORDER_MAGIC)!=magic ||
               (ulong)HistoryOrderGetInteger(o.order,ORDER_POSITION_ID)!=id)) return false;
            o.position=id;
         }
         ticket=t;
      }
      return !ticket || PositionSelectByTicket(ticket);
   }
   void Cancel(string symbol,A1Owned &o)
   {
      if(!o.order || !OrderSelect(o.order)) return;
      if(OrderGetInteger(ORDER_MAGIC)!=magic || OrderGetString(ORDER_SYMBOL)!=symbol)
      { Fault("ORDER_OWNERSHIP"); return; }
      MqlTradeRequest r={}; MqlTradeResult result={};
      r.action=TRADE_ACTION_REMOVE; r.symbol=symbol; r.order=o.order;
      bool sent=Send(r,result,"CANCEL_RESIDUAL");
      research.Event(o.record.sid,o.position,"CANCEL_REQUEST","","",0,sent ? o.record.cancellation : "FAILED",result.retcode,o.order);
   }
   bool Close(string symbol,A1Owned &o,ulong ticket,long units,string why)
   {
      if(o.exitOrder && !A1Terminal(o.exitOrder)) return false;
      if(!PositionSelectByTicket(ticket) || PositionGetInteger(POSITION_MAGIC)!=magic ||
         (ulong)PositionGetInteger(POSITION_IDENTIFIER)!=o.position || PositionGetString(POSITION_SYMBOL)!=symbol ||
         (PositionGetInteger(POSITION_TYPE)==POSITION_TYPE_BUY)!=o.plan.terms.buy)
      { Fault("EXIT_OWNERSHIP"); return false; }
      if(!HistorySelectByPosition(o.position) || HistoryDealsTotal()==0) { Fault("EXIT_HISTORY"); return false; }
      for(int j=0;j<HistoryDealsTotal();j++)
      {
         ulong deal=HistoryDealGetTicket(j);
         if(!deal || HistoryDealGetInteger(deal,DEAL_MAGIC)!=magic ||
            (HistoryDealGetInteger(deal,DEAL_ENTRY)==DEAL_ENTRY_IN &&
             (ulong)HistoryDealGetInteger(deal,DEAL_ORDER)!=o.order)) { Fault("MIXED_OWNERSHIP"); return false; }
      }
      if(!PositionSelectByTicket(ticket)) return false;
      double lots=units*o.plan.terms.volume_unit;
      if(units<=0 || lots>PositionGetDouble(POSITION_VOLUME)+1e-9) return false;
      MqlTick tick;
      MqlTradeRequest r={}; MqlTradeResult result={};
      if(!SymbolInfoTick(symbol,tick) || !A1Filling(symbol,r.type_filling)) { Fault("EXIT_QUOTE"); return false; }
      r.action=TRADE_ACTION_DEAL; r.symbol=symbol; r.position=ticket; r.volume=lots;
      r.type=o.plan.terms.buy ? ORDER_TYPE_SELL : ORDER_TYPE_BUY;
      r.price=o.plan.terms.buy ? tick.bid : tick.ask;
      bool partial=why=="PARTIAL";
      if(!partial) research.Event(o.record.sid,o.position,"SAFETY","","",lots,why,0,o.order);
      if(partial) r.comment="A1partial";
      else o.record.request=why;
      bool ok=Send(r,result,why);
      research.Event(o.record.sid,o.position,partial ? "PARTIAL_REQUEST" : "EXIT_REQUEST","","",lots,why,result.retcode,result.order);
      if(!ok) research.Event(o.record.sid,o.position,partial ? "PARTIAL_FAILED" : "EXIT_FAILED","","",lots,why,result.retcode,result.order);
      if(partial && ok)
      {
         o.record.partialOrder=result.order;
         int n=ArraySize(o.record.partialTickets);
         if(ArrayResize(o.record.partialTickets,n+1)==n+1) o.record.partialTickets[n]=result.order;
         else research.Error("PARTIAL_TICKET_MEMORY");
      }
      if(ok && result.order) { o.exitOrder=result.order; Save(); return true; }
      if(ok || Ambiguous(result))
      {
         o.exitOrder=result.order ? result.order : ULONG_MAX;
         Fault("AMBIGUOUS_EXIT"); Save();
      }
      return false;
   }
   bool ReadLedger(string symbol,A1Owned &o,SnrExecutionLedger &ledger,long &partial,long &firstMs,
                   const SnrOffsetInterval &offset[])
   {
      partial=0; firstMs=0;
      bool terminal=A1Terminal(o.order);
      if(!o.position || !HistorySelectByPosition(o.position) ||
         !ledger.Reserve(o.plan.terms) || !ledger.MarkSendAttempt()) return false;
      for(int j=0;j<HistoryDealsTotal();j++)
      {
         ulong deal=HistoryDealGetTicket(j);
         if(!deal || HistoryDealGetInteger(deal,DEAL_MAGIC)!=magic || HistoryDealGetString(deal,DEAL_SYMBOL)!=symbol)
            return false;
         long kind=HistoryDealGetInteger(deal,DEAL_ENTRY);
         if(kind!=DEAL_ENTRY_IN && kind!=DEAL_ENTRY_OUT) return false;
         ulong order=(ulong)HistoryDealGetInteger(deal,DEAL_ORDER);
         SnrExecDeal d={}; d.id=deal; d.entry=kind==DEAL_ENTRY_IN;
         if(d.entry && order!=o.order) return false;
         long ms=HistoryDealGetInteger(deal,DEAL_TIME_MSC);
         datetime utc;
         if(SnrConvertTime(offset,(datetime)(ms/1000),true,utc)!=SNR_TIME_OK) return false;
         if(d.entry && !firstMs) firstMs=(long)utc*1000+ms%1000;
         if(utc>=o.boundary) Fault("OVERNIGHT");
         if(!A1Grid(HistoryDealGetDouble(deal,DEAL_VOLUME),o.plan.terms.volume_unit,d.units)) return false;
         // Convert each executable tick before calculating a potentially fractional VWAP.
         long points;
         if(!A1Grid(HistoryDealGetDouble(deal,DEAL_PRICE),o.plan.point,points) ||
            points%o.plan.terms.tick_points!=0) return false;
         d.price_points=(double)points;
         d.gross=HistoryDealGetDouble(deal,DEAL_PROFIT);
         d.fees=HistoryDealGetDouble(deal,DEAL_FEE)+HistoryDealGetDouble(deal,DEAL_COMMISSION)+HistoryDealGetDouble(deal,DEAL_SWAP);
         if(!ledger.Deal(d)) return false;
         if(!d.entry && order==o.manage.partialOrder) partial+=d.units;
      }
      long expected;
      return !ledger.HasConflict() && (!terminal || (A1TerminalUnits(o.order,o.plan.terms.volume_unit,expected) &&
             ledger.TerminalEvidence(expected) && expected==ledger.FilledUnits()));
   }
   void Finish(CA1ContextFeed &feed,A1Owned &o,int k,const SnrOffsetInterval &offset[],datetime now)
   {
      if(!A1Terminal(o.order)) return;
      if(HistoryOrderGetInteger(o.order,ORDER_MAGIC)!=magic || HistoryOrderGetString(o.order,ORDER_SYMBOL)!=feed.mapped)
      { Fault("HISTORY_OWNERSHIP"); return; }
      if(!o.position) o.position=(ulong)HistoryOrderGetInteger(o.order,ORDER_POSITION_ID);
      if(o.position)
      {
         SnrExecutionLedger ledger;
         long partial,first;
         if(!ReadLedger(feed.mapped,o,ledger,partial,first,offset) || !ledger.Locked() || ledger.OccupiesSlot()) return;
         if(!feed.LockFill(o.id,(datetime)(first/1000))) { Fault("FILL_LOCK"); return; }
         if(!o.validatedUnits && ledger.FilledUnits()>0)
         {
            double initial=ledger.FilledUnits()*o.plan.terms.volume_unit*
               (MathAbs(ledger.VWAP()-o.plan.terms.stop_points)*o.plan.terms.point_cash_per_lot+o.plan.terms.fill_cost_per_lot);
            if(initial>o.plan.cap)
               research.Event(o.record.sid,o.position,"SAFETY",JN(initial),JN(o.plan.cap),0,"ADVERSE_ALREADY_FLAT",0,o.order);
         }
         o.record.Entry(feed,first,o.flatten,o.position,o.order,ledger,o.plan);
         if(!o.record.Complete(feed,offset,o.position,o.order,ledger,o.plan)) Fault("TRADE_HISTORY_MISMATCH");
         double charges=0;
         for(int j=0;j<HistoryDealsTotal();j++)
         {
            ulong d=HistoryDealGetTicket(j);
            charges-=HistoryDealGetDouble(d,DEAL_FEE)+HistoryDealGetDouble(d,DEAL_COMMISSION);
         }
         if(MathAbs(charges-ledger.FilledUnits()*o.plan.terms.volume_unit*feed.fee)>.011*HistoryDealsTotal())
            Fault("COMMISSION_PROFILE_MISMATCH");
         double net;
         if(!ledger.NetR(net)) { Fault("NET_R"); return; }
      }
      else
      {
         long filled;
         if(!A1TerminalUnits(o.order,o.plan.terms.volume_unit,filled) || filled!=0)
         { Fault("MISSING_DEALS"); return; }
      }
      if(!o.position) research.Event(o.record.sid,0,feed.entry.mode==A1_STOP_CONFIRMATION ? "PENDING_CANCEL" : "NO_FILL",
         "","",0,o.record.cancellation+" "+EnumToString((ENUM_ORDER_STATE)HistoryOrderGetInteger(o.order,ORDER_STATE)),0,o.order);
      if(!feed.entry.Reconcile(risk,0,0,0,true)) { Fault("FLAT_RECONCILIATION"); return; }
      closure[k].Observe(now,true,true,false);
      ZeroMemory(o); Save();
   }
   void Amend(string symbol,A1Owned &o,ulong ticket,long stop,long target,datetime now,bool be,int k)
   {
      if(!PositionSelectByTicket(ticket) || PositionGetInteger(POSITION_MAGIC)!=magic ||
         (ulong)PositionGetInteger(POSITION_IDENTIFIER)!=o.position) { Fault("AMEND_OWNERSHIP"); return; }
      long current=(long)MathRound(PositionGetDouble(POSITION_SL)/o.plan.point);
      if(!current || (o.plan.terms.buy ? stop<current : stop>current)) { Fault("STOP_WIDENING"); return; }
      MqlTradeRequest r={}; MqlTradeResult result={};
      r.action=TRADE_ACTION_SLTP; r.symbol=symbol; r.position=ticket;
      r.sl=stop*o.plan.point; r.tp=target*o.plan.point;
      bool trailing=stop!=current;
      bool sent=Send(r,result,trailing ? "TIGHTEN" : "FILL_TP");
      research.Event(o.record.sid,o.position,trailing ? (sent ? "SL_REQUEST" : "SL_FAILED") : (sent ? "TP_REQUEST" : "TP_FAILED"),
         JN(trailing ? current*o.plan.point : PositionGetDouble(POSITION_TP)),JN(trailing ? r.sl : r.tp),
         PositionGetDouble(POSITION_VOLUME),be ? "BE" : (trailing ? "TRAIL" : "FILL_TP"),result.retcode,result.order);
      if(sent)
      {
         if(trailing)
         {
            o.manage.requestedStop=stop; o.manage.beRequested=be;
            o.amendmentMs=(long)now*1000;
         }
         return;
      }
      if(Ambiguous(result)) { Fault("AMBIGUOUS_MODIFICATION"); return; }
      if(trailing) o.manage.Refused();
      else protection[k].Refused(protection[k].Attempts(),result.retcode!=TRADE_RETCODE_REQUOTE &&
                                result.retcode!=TRADE_RETCODE_PRICE_CHANGED);
   }
   void Service(int k,CA1ContextFeed &feed,A1Owned &o,datetime now,const SnrOffsetInterval &offset[])
   {
      if(StringLen(o.id)==0) return;
      string symbol=feed.mapped;
      if(o.uncertain && !o.order)
      {
         // A late accepted entry can be identified by its original intent comment.
         for(int j=OrdersTotal()-1;j>=0;j--)
         {
            ulong ticket=OrderGetTicket(j);
            if(ticket && OrderGetInteger(ORDER_MAGIC)==magic && OrderGetString(ORDER_SYMBOL)==symbol &&
               OrderGetString(ORDER_COMMENT)==StringSubstr(o.id,0,24)) o.order=ticket;
         }
         if(!o.order && PositionSelect(symbol) && PositionGetInteger(POSITION_MAGIC)==magic &&
            PositionGetString(POSITION_COMMENT)==StringSubstr(o.id,0,24))
            o.order=(ulong)PositionGetInteger(POSITION_IDENTIFIER);
      }
      if(!o.order) { Fault("UNRESOLVED_INTENT"); return; }
      if(OrderSelect(o.order) && (OrderGetInteger(ORDER_MAGIC)!=magic || OrderGetString(ORDER_SYMBOL)!=symbol ||
         MathAbs(OrderGetDouble(ORDER_SL)-o.plan.terms.stop_points*o.plan.point)>o.plan.point*.1 ||
         MathAbs(OrderGetDouble(ORDER_TP)-o.plan.target*o.plan.point)>o.plan.point*.1))
         Fault("PENDING_PROTECTION_OR_OWNERSHIP");
      if(now>=feed.entry.selected.signal.cutoff) o.cancel=true;
      ulong ticket;
      bool emergency=fault || risk.NeedsLiquidation() || now>=o.flatten || o.liquidate;
      if(feed.entry.state==CANCEL_REQUIRED || emergency) o.cancel=true;
      if(o.cancel && !StringLen(o.record.cancellation))
         o.record.cancellation=emergency ? "SAFETY" : feed.entry.reason;
      if(o.cancel && feed.entry.state!=OWNED_FILL) Cancel(symbol,o);
      if(!FindPosition(symbol,o,ticket)) { Fault("POSITION_OWNERSHIP"); return; }
      if(!ticket) { Finish(feed,o,k,offset,now); return; }
      datetime fillUTC;
      if(!feed.entry.HasFill() && (SnrConvertTime(offset,(datetime)PositionGetInteger(POSITION_TIME),true,fillUTC)!=SNR_TIME_OK ||
         !feed.LockFill(o.id,fillUTC))) Fault("FILL_ID");
      long units;
      if(!A1Grid(PositionGetDouble(POSITION_VOLUME),o.plan.terms.volume_unit,units))
      { Fault("POSITION_VOLUME"); return; }
      closure[k].Observe(now,false,true,o.exitOrder!=0 && !A1Terminal(o.exitOrder));
      if(closure[k].Overnight()) Fault("OVERNIGHT");
      if(emergency || fault)
      {
         Close(symbol,o,ticket,units,now>=o.flatten ? "EOD" : (risk.PeakBlocks() ? "PEAK_BREAKER" : (risk.DailyLatched() ? "DAILY_LOSS" : "EMERGENCY")));
         return;
      }
      long partial,first;
      SnrExecutionLedger ledger;
      MqlTick tick;
      if(!ReadLedger(symbol,o,ledger,partial,first,offset) || ledger.OpenUnits()!=units ||
         !o.manage.Bind(ticket,o.position,first,ledger,o.plan) || !SymbolInfoTick(symbol,tick))
      { Fault("DEAL_RECONCILIATION"); return; }
      o.record.Entry(feed,first,o.flatten,o.position,o.order,ledger,o.plan);
      if(!o.record.cancelled && ledger.FilledUnits()<o.plan.terms.requested_units && !ledger.ResidualUnits())
      {
         o.record.cancelled=true;
         research.Event(o.record.sid,o.position,"RESIDUAL_CANCEL","","",0,"TERMINAL",0,o.order);
      }
      if(ledger.ResidualUnits()>0 && !o.cancel) { o.cancel=true; Cancel(symbol,o); }
      if(!PositionSelectByTicket(ticket)) return;
      if(MathAbs(PositionGetDouble(POSITION_PRICE_OPEN)-ledger.VWAP()*o.plan.point)>o.plan.point*.51)
      { Fault("FILL_PRICE_CONFLICT"); return; }
      long sl=(long)MathRound(PositionGetDouble(POSITION_SL)/o.plan.point);
      long tp=(long)MathRound(PositionGetDouble(POSITION_TP)/o.plan.point);
      long requested=o.manage.requestedStop,oldSL=o.manage.stop;
      bool wasBE=o.manage.beRequested;
      if(!o.manage.ConfirmStop(ticket,sl,now) ||
         (o.manage.requestedStop && (long)now*1000-o.amendmentMs>=5000))
      {
         research.Event(o.record.sid,o.position,"SL_FAILED",JN(oldSL*o.plan.point),JP(requested*o.plan.point),units*o.plan.terms.volume_unit,"UNVERIFIED",0,0);
         Fault("STOP_UNVERIFIED"); Close(symbol,o,ticket,units,"PROTECTION"); return; }
      if(requested && !o.manage.requestedStop)
         research.Event(o.record.sid,o.position,"SL_CONFIRMED",JN(oldSL*o.plan.point),JN(sl*o.plan.point),units*o.plan.terms.volume_unit,wasBE ? "BE" : "TRAIL",0,0);
      if(!SnrPositive(tick.bid) || !SnrPositive(tick.ask) || tick.ask<tick.bid)
      { Fault("INVALID_MARK"); return; }
      double mark=o.plan.terms.buy ? tick.bid : tick.ask,pnl;
      ENUM_ORDER_TYPE side=o.plan.terms.buy ? ORDER_TYPE_BUY : ORDER_TYPE_SELL;
      double lots=units*o.plan.terms.volume_unit;
      if(!OrderCalcProfit(side,symbol,lots,mark,sl*o.plan.point,pnl)) { Fault("MARK_FAILED"); return; }
      double downside=MathMax(0,-pnl+lots*(feed.fee+feed.slippage));
      o.downside=downside;
      if(!feed.entry.Reconcile(risk,ledger.OpenRisk(),ledger.ReservedRisk(),downside,false))
      { Fault("RISK_RECONCILIATION"); return; }
      if(o.exitOrder && !A1Terminal(o.exitOrder)) return;
      if(o.manage.partialOrder)
      {
         long expectedPartial;
         if(!A1TerminalUnits(o.manage.partialOrder,o.plan.terms.volume_unit,expectedPartial) ||
            expectedPartial!=partial) return;
         long total=o.manage.initialUnits-units;
         if(partial!=total-o.manage.partialClosed ||
            !o.manage.ConfirmPartial(ticket,o.manage.partialOrder,total,units,true))
         { Fault("PARTIAL_EVIDENCE"); return; }
         research.Event(o.record.sid,o.position,partial ? "PARTIAL_RESULT" : "PARTIAL_FAILED","","",partial*o.plan.terms.volume_unit,
                        o.manage.partialConfirmed ? "CONFIRMED" : "INCOMPLETE",0,o.exitOrder);
      }
      long reduce=ledger.ReductionUnits(o.plan.cap,o.plan.minimum,o.plan.step);
      if(reduce>0)
      {
         research.Debug(o.record.sid,"risk="+JN(ledger.OpenRisk())+" reserved="+JN(ledger.ReservedRisk())+" cap="+JN(o.plan.cap));
         o.cancel=true;
         Close(symbol,o,ticket,reduce,"ADVERSE_FILL_RISK"); return;
      }
      if(ledger.ResidualUnits()>0) return;
      if(o.validatedUnits!=ledger.FilledUnits())
      {
         double fill=ledger.VWAP()*o.plan.point,loss,profit;
         long reference=o.plan.reference;
         if(o.plan.fallback && !SnrTargetPoints(o.plan.terms.buy,ledger.VWAP(),o.plan.terms.stop_points,
            o.plan.terms.tick_points,reference,o.plan.policy.fallback)) { Fault("FALLBACK_PRICE"); return; }
         if(!OrderCalcProfit(side,symbol,1,fill,o.plan.terms.stop_points*o.plan.point,loss) ||
            !OrderCalcProfit(side,symbol,1,fill,reference*o.plan.point,profit) ||
            !A1RewardOK(o.plan,profit,-loss))
         { o.liquidate=true; Close(symbol,o,ticket,units,"FILL_REWARD_INVALID"); return; }
         o.validatedUnits=ledger.FilledUnits();
         Save();
      }
      if((o.plan.model==M1_PARTIAL_FIXED || o.plan.model==M2_PARTIAL_BE_TRAIL) &&
         (!A1Half(ledger.FilledUnits(),o.plan.minimum,o.plan.step) ||
          (!o.manage.partialConfirmed && !o.manage.partialClosed && units!=ledger.FilledUnits())))
      { o.liquidate=true; Close(symbol,o,ticket,units,"UNSPLITTABLE_FILL"); return; }
      long expected;
      if(!A1FillTarget(o.plan,ledger.VWAP(),expected))
      { o.liquidate=true; Close(symbol,o,ticket,units,"FILL_TARGET_INVALID"); return; }
      if(expected)
      {
         SnrProtectionAction action=protection[k].Observe((long)now*1000,true,true,false,o.plan.terms,ledger.VWAP(),expected,sl,tp);
         if(action==SNR_PROTECT_LIQUIDATE || action==SNR_PROTECT_RECONCILE)
         { Fault("BRACKET_UNVERIFIED"); Close(symbol,o,ticket,units,"PROTECTION"); return; }
         if(action==SNR_PROTECT_AMEND) { Amend(symbol,o,ticket,sl,expected,now,false,k); return; }
         if(tp!=expected) return;
      }
      else if(tp!=0) { Fault("CONFLICTING_TP"); Close(symbol,o,ticket,units,"CONFLICTING_TP"); return; }
      long bid,ask,amount,stops,freeze;
      if(!A1Grid(tick.bid,o.plan.point,bid) || !A1Grid(tick.ask,o.plan.point,ask) || ask<bid ||
         !SymbolInfoInteger(symbol,SYMBOL_TRADE_STOPS_LEVEL,stops) ||
         !SymbolInfoInteger(symbol,SYMBOL_TRADE_FREEZE_LEVEL,freeze)) return;
      // No separate remaining per-lot charge is evidenced in the round-turn cost profile.
      A1ExitAction action=o.manage.Decide(o.plan,feed.trail,bid,ask,stops,freeze,0,false,amount);
      if(!o.record.life.trail && ((o.plan.model==M3_STRUCTURE_TRAIL && o.manage.activated) ||
         (o.plan.model==M2_PARTIAL_BE_TRAIL && o.manage.beConfirmed)))
      {
         o.record.life.trail=true;
         research.Event(o.record.sid,o.position,"TRAIL_ACTIVE","","",lots,EnumToString(o.plan.model),0,0);
      }
      if(action==A1_CLOSE_HALF)
      {
         if(Close(symbol,o,ticket,amount,"PARTIAL")) o.manage.partialOrder=o.exitOrder;
      }
      else if(action==A1_TIGHTEN)
      {
         bool be=o.plan.model==M2_PARTIAL_BE_TRAIL && !o.manage.beConfirmed;
         if(!be) o.manage.lastTrail=feed.trail.closed;
         Amend(symbol,o,ticket,amount,0,now,be,k);
      }
      else if(action==A1_FLATTEN) { o.liquidate=true; Close(symbol,o,ticket,units,"MANAGEMENT_GRID"); }
   }
   // Restart is liquidation-only. Match both journal identity and broker evidence.
   void Recover(string symbol,A1Owned &o)
   {
      if(StringLen(o.id)==0) return;
      for(int i=OrdersTotal()-1;i>=0;i--)
      {
         ulong id=OrderGetTicket(i);
         if(!id || OrderGetInteger(ORDER_MAGIC)!=magic || OrderGetString(ORDER_SYMBOL)!=symbol) continue;
         if(id!=o.order && (o.order || OrderGetString(ORDER_COMMENT)!=StringSubstr(o.id,0,24))) continue;
         o.order=id;
         Cancel(symbol,o);
      }
      if(!o.order && PositionSelect(symbol) && PositionGetInteger(POSITION_MAGIC)==magic &&
         PositionGetString(POSITION_COMMENT)==StringSubstr(o.id,0,24))
         o.order=(ulong)PositionGetInteger(POSITION_IDENTIFIER);
      ulong ticket;
      if(!FindPosition(symbol,o,ticket) || !ticket || !HistorySelectByPosition(o.position)) return;
      bool linked=false;
      for(int j=0;j<HistoryDealsTotal();j++)
      {
         ulong deal=HistoryDealGetTicket(j);
         if(!deal || HistoryDealGetInteger(deal,DEAL_MAGIC)!=magic) return;
         if(HistoryDealGetInteger(deal,DEAL_ENTRY)==DEAL_ENTRY_IN)
         {
            if((ulong)HistoryDealGetInteger(deal,DEAL_ORDER)!=o.order) return;
            linked=true;
         }
      }
      if(!linked || !PositionSelectByTicket(ticket)) return;
      o.plan.terms.buy=PositionGetInteger(POSITION_TYPE)==POSITION_TYPE_BUY;
      o.plan.terms.volume_unit=SymbolInfoDouble(symbol,SYMBOL_VOLUME_STEP);
      long units;
      if(A1Grid(PositionGetDouble(POSITION_VOLUME),o.plan.terms.volume_unit,units))
         Close(symbol,o,ticket,units,"RECOVERY_CLOSE");
   }
   bool Dedicated(CA1ContextFeed &feeds[])
   {
      for(int j=PositionsTotal()-1;j>=0;j--)
      {
         if(!PositionGetTicket(j) || PositionGetInteger(POSITION_MAGIC)!=magic) return false;
         bool found=false;
         for(int k=0;k<7;k++)
            if(feeds[k].mapped==PositionGetString(POSITION_SYMBOL) && StringLen(owned[k].id)>0)
               found=true;
         if(!found) return false;
      }
      for(int j=OrdersTotal()-1;j>=0;j--)
      {
         ulong order=OrderGetTicket(j);
         if(!order || OrderGetInteger(ORDER_MAGIC)!=magic) return false;
         bool found=false;
         for(int k=0;k<7;k++)
            if(feeds[k].mapped==OrderGetString(ORDER_SYMBOL) && (order==owned[k].order || order==owned[k].exitOrder))
               found=true;
         if(!found) return false;
      }
      return true;
   }
   void Reject(CA1ContextFeed &feed,string why)
   {
      feed.entry.Decline(why);
      feed.Verdict("REJECTED",why);
   }
   void Submit(int k,CA1ContextFeed &feed,datetime now)
   {
      if(feed.entry.state!=PRICED_INTENT) return;
      if(research.failed || fault || !risk.Ready() || StringLen(owned[k].id)>0 || PositionSelect(feed.mapped))
      { Reject(feed,research.failed ? "CSV_WRITE" : fault ? "EXECUTION_HALTED" :
         !risk.Ready() ? (risk.PeakBlocks() ? "PEAK_BREAKER" : risk.DailyLatched() ? "DAILY_LOSS" : "RISK_NOT_READY") :
         StringLen(owned[k].id)>0 ? "OWNED_SLOT" : "POSITION_EXISTS"); return; }
      SnrSessionResult session;
      datetime boundary;
      if(!feed.Session(now,session,boundary) || !session.eligible || now>feed.entry.selected.signal.m15.closed+60)
      { Reject(feed,"SESSION"); return; }
      A1Plan plan={};
      bool sized=A1BuildPlan(feed,policy,now,plan);
      feed.plannedSL=plan.terms.stop_points*plan.point;
      feed.plannedTP=plan.target*plan.point;
      // Sizing can reject before target construction. Price a diagnostic copy only.
      double diagnosticTP=feed.plannedTP;
      if(!sized && !plan.target && plan.terms.stop_points>0 && plan.entry>0 && plan.terms.tick_points>0)
      {
         A1Level snapshot[];
         A1Plan diagnostic=plan;
         if(feed.levels.Active(snapshot) && A1Target(feed.entry.selected,snapshot,now,diagnostic))
            diagnosticTP=diagnostic.target*diagnostic.point;
      }
      research.Feasibility(feed.entry.selected,"PLAN",feed.entry.price,feed.plannedSL,diagnosticTP,
                           (session.flatten_utc-now)/60.0);
      if(!sized) { Reject(feed,plan.reason); return; }
      MqlTradeRequest r={}; MqlTradeResult result={}; MqlTradeCheckResult check={};
      bool pending=feed.entry.mode==A1_STOP_CONFIRMATION;
      r.symbol=feed.mapped; r.magic=(ulong)magic; r.deviation=(ulong)deviation;
      r.price=feed.entry.price; r.sl=plan.terms.stop_points*plan.point; r.tp=plan.target*plan.point;
      r.volume=plan.terms.requested_units*plan.terms.volume_unit;
      r.comment=StringSubstr(feed.entry.Intent(),0,24);
      if(pending)
      {
         r.action=TRADE_ACTION_PENDING; r.type=plan.terms.buy ? ORDER_TYPE_BUY_STOP : ORDER_TYPE_SELL_STOP;
         r.type_filling=ORDER_FILLING_RETURN;
      }
      else
      {
         r.action=TRADE_ACTION_DEAL; r.type=plan.terms.buy ? ORDER_TYPE_BUY : ORDER_TYPE_SELL;
         if(!A1Filling(r.symbol,r.type_filling)) { Reject(feed,"FILL_POLICY"); return; }
      }
      long flags;
      if(!SymbolInfoInteger(r.symbol,SYMBOL_ORDER_MODE,flags) || !(flags & SYMBOL_ORDER_SL) ||
         (plan.target && !(flags & SYMBOL_ORDER_TP))) { Reject(feed,"PROTECTION_UNAVAILABLE"); return; }
      if(!OrderCheck(r,check) || (check.retcode!=0 && check.retcode!=TRADE_RETCODE_DONE))
      { Reject(feed,"ORDER_CHECK_"+IntegerToString(check.retcode)); return; }
      MqlTick fresh;
      if(!SymbolInfoTick(r.symbol,fresh) || fresh.bid!=feed.entry.quote.bid || fresh.ask!=feed.entry.quote.ask)
      { Reject(feed,"PREFLIGHT_REPRICED"); return; }
      closure[k].Reset();
      if(!closure[k].Arm(session)) { Reject(feed,"CLOSURE"); return; }
      double equity=AccountInfoDouble(ACCOUNT_EQUITY);
      string base=StringSubstr(feed.pair,0,3),quote=StringSubstr(feed.pair,3,3);
      plan.cap=MathMin(plan.cap,.015*equity-risk.OpenRisk()-risk.ReservedRisk());
      plan.cap=MathMin(plan.cap,.01*equity-risk.BucketRisk(base,plan.terms.buy));
      plan.cap=MathMin(plan.cap,.01*equity-risk.BucketRisk(quote,!plan.terms.buy));
      double daily=equity-.985*risk.DayReference()-risk.ReservedRisk();
      for(int j=0;j<7;j++) daily-=owned[j].downside;
      plan.cap=MathMin(plan.cap,daily);
      if(plan.loss>plan.cap) { Reject(feed,"ADMISSION_HEADROOM"); return; }
      if(!feed.entry.Reserve(risk,plan.loss)) { Reject(feed,feed.entry.reason); return; }
      ZeroMemory(owned[k]);
      SnrProtection freshProtection;
      protection[k]=freshProtection;
      owned[k].record.sid=feed.entry.selected.id;
      owned[k].id=feed.entry.Intent(); owned[k].plan=plan;
      owned[k].flatten=session.flatten_utc; owned[k].boundary=session.boundary_utc;
      owned[k].uncertain=true;
      if(plan.partialFallback || plan.fallback)
         research.Event(owned[k].record.sid,0,"FALLBACK","","",r.volume,
            (plan.partialFallback ? "PARTIAL_GRID " : "")+(plan.fallback ? "NO_ZONE" : ""),0,0);
      if(!Save())
      {
         feed.Verdict("REJECTED","CHECKPOINT_FAILED");
         if(!feed.entry.Reconcile(risk,0,0,0,true)) Fault("UNSENT_RELEASE");
         ZeroMemory(owned[k]); return;
      }
      bool sent=Send(r,result,"ENTRY");
      owned[k].order=result.order;
      if(sent && result.order)
      {
         feed.Verdict("ADMITTED",pending ? "PENDING" : "MARKET",result.order);
         research.Event(owned[k].record.sid,0,pending ? "PENDING_PLACE" : "ENTRY_REQUEST","",JN(r.price),r.volume,"ACCEPTED",result.retcode,result.order);
      }
      else if(!sent && !Ambiguous(result) && !result.order && !result.deal)
         feed.Verdict("REJECTED","BROKER_"+JI(result.retcode));
      else feed.Verdict("UNRESOLVED","AMBIGUOUS_"+JI(result.retcode),result.order);
      if(sent && result.order) { owned[k].uncertain=false; Save(); }
      else if(!sent && !Ambiguous(result) && !result.order && !result.deal)
      {
         if(!feed.entry.Reconcile(risk,0,0,0,true)) Fault("REJECTION_RELEASE");
         ZeroMemory(owned[k]); Save();
      }
      else { Fault("AMBIGUOUS_ENTRY"); Save(); }
   }
public:
   CA1Broker() { recovering=false; ready=false; fault=false; sequence=0; lastUTC=0; }
   bool Initialize(string run,bool create,long owner,long allowed,const A1Policy &settings,string profile,bool observePeak)
   {
      if(!MQLInfoInteger(MQL_TESTER) || MQLInfoInteger(MQL_OPTIMIZATION) ||
         !SnrId(run) || !A1ValidPolicy(settings) || owner<=0 || allowed<0 ||
         AccountInfoInteger(ACCOUNT_MARGIN_MODE)!=ACCOUNT_MARGIN_MODE_RETAIL_HEDGING ||
         AccountInfoString(ACCOUNT_SERVER)!="XMGlobal-MT5 2" || AccountInfoString(ACCOUNT_CURRENCY)!="ZAR") return false;
      if(observePeak && !create) return false;
      magic=owner; deviation=allowed; policy=settings;
      string error,manifest=SnrHash("A1/0.11/"+run+"/"+IntegerToString(owner)+"/"+profile+"/"+
         EnumToString(InpA1SwingSeed)+"/"+EnumToString(InpA1PatternGateV2)+"/"+EnumToString(InpA1LockMode)+"/"+JI(observePeak));
      string filename="SnR-foundation-"+run+".bin";
      bool legacy=FileIsExist(filename);
      bool persistent=FileIsExist("SnR_A1\\state\\"+filename,FILE_COMMON);
      if(legacy && persistent) { research.Error("AMBIGUOUS_CHECKPOINT "+run); return false; }
      if((legacy || persistent)==create)
      { research.Error(create ? "TESTER_RUN_ID_COLLISION "+run : "RECOVERY_NOT_FOUND "+run); return false; }
      research.Meta("checkpoint",legacy ? "agent/"+filename : "Common/Files/SnR_A1/state/"+filename);
      if(!journal.Open(run,manifest,create,error,-1,!legacy)) { research.Error("RISK_JOURNAL "+error); return false; }
      if(create)
      {
         if(OrdersTotal() || PositionsTotal() || !risk.StartNew(run,AccountInfoDouble(ACCOUNT_EQUITY)) || !Save()) return false;
         if(observePeak && !risk.EnablePeakResearch()) return false;
         research.observePeak=observePeak;
      }
      else
      {
         SnrJournalRecord record;
         bool available;
         if(!journal.Next(record,available,error) || !available || !record.checkpoint ||
            !A1Restore(run,record.payload,risk,owned)) return false;
         recovering=true;
         sequence=record.sequence;
         // Recovery cannot confer new trading capacity without replaying the ownership and daily locks.
         Fault("RECOVERED_RUN_REQUIRES_RECONCILIATION");
      }
      research.Meta("initial_peak",JN(risk.Peak()));
      research.Meta("initial_peak_latch",JI(risk.PeakLatched()));
      research.Meta("initial_daily_latch",JI(risk.DailyLatched()));
      research.Meta("initial_slots",JI(risk.Slots()));
      research.Meta("initial_reserved",JN(risk.ReservedRisk()));
      ready=true;
      return true;
   }
   void Halt(string reason) { if(ready) Fault(reason); }
   void Pump(CA1ContextFeed &feeds[],const SnrOffsetInterval &offset[],datetime now,bool allow)
   {
      if(!ready) return;
      if(research.failed) Fault("CSV_WRITE");
      datetime boundary;
      SnrSessionResult day;
      if(!Dedicated(feeds)) Fault("UNRECOGNIZED_INVENTORY");
      bool clockOK=now>=lastUTC && feeds[0].Session(now,day,boundary);
      if(!clockOK) Fault("CAPITAL_CLOCK");
      else
      {
         lastUTC=now;
         bool overdue=false;
         for(int k=0;k<7;k++) if(StringLen(owned[k].id)>0 && now>=owned[k].flatten) overdue=true;
         bool wasPeak=risk.PeakLatched(),wasDaily=risk.DailyLatched();
         double observed=AccountInfoDouble(ACCOUNT_EQUITY);
         if(!risk.Observe((long)now*1000,(long)boundary*1000,observed,true,
                          !PositionsTotal() && !OrdersTotal(),overdue,false)) Fault("EQUITY_OBSERVATION");
         bool breach=research.observePeak ? observed<=.90*risk.Peak() && research.peakDay!=boundary :
                     !wasPeak && risk.PeakLatched();
         if(breach || (!wasDaily && risk.DailyLatched()))
         {
            string affected="";
            for(int k=0;k<7;k++) if(StringLen(owned[k].id))
               affected+=feeds[k].mapped+"/position="+JI(owned[k].position)+"/order="+JI(owned[k].order)+"|";
            if(breach && !research.peakStop) research.Meta("breach_balance",JN(AccountInfoDouble(ACCOUNT_BALANCE)));
            if(breach) research.peakDay=boundary;
            if(breach) research.Capital(now,true,observed,risk.Peak(),.90*risk.Peak(),affected);
            if(!wasDaily && risk.DailyLatched()) research.Capital(now,false,observed,risk.Peak(),.985*risk.DayReference(),affected);
         }
         if(savedPeak!=risk.Peak() || savedDay!=risk.DayReference() ||
            savedDaily!=risk.DailyLatched() || savedBreaker!=risk.PeakLatched()) Save();
      }
      for(int i=0;i<7;i++)
      {
         if(recovering) Recover(feeds[i].mapped,owned[i]);
         else Service(i,feeds[i],owned[i],now,offset);
      }
      if(allow && !fault)
         for(int i=0;i<7;i++) Submit(i,feeds[i],now);
      if(fault) for(int i=0;i<7;i++) feeds[i].Verdict("REJECTED","EXECUTION_HALTED");
   }
   void FinishRun()
   {
      if(!ready) return;
      if(risk.Slots() || OrdersTotal() || PositionsTotal()) Fault("UNFINISHED_EXPOSURE");
      Save(); journal.Close(); ready=false;
   }
};
#endif

