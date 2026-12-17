#property strict
#include <SnR/TesterFeed.mqh>
#include <SnR/Risk.mqh>
#include <SnR/Execution.mqh>
#include <SnR/Admission.mqh>
#include <SnR/Exploratory.mqh>
input double RewardToRisk=2.0;
input double MaxSpreadToStopRatio=0.10;
input double StopLossATRBuffer=0.50;
input SnrTrendAlignment TrendAlignmentMode=SNR_ALIGN_STRICT;
input int FinalEntryCutoffNYMinutes=960; // minutes after NY midnight; capped by mandatory flatten
input bool ExploratoryMode=false;
input string ProfileFile="SnR_XM_ZAR.tsv";
input long Magic=511502;
input long FreshnessMs=-1;
input int DeviationPoints=-1;
input datetime ScoreFromUTC=0;
input datetime EndUTC=0; // exclusive; schedule includes the final flatten
const string ea_pairs[7]={"EURUSD","GBPUSD","USDJPY","USDCHF","USDCAD","AUDUSD","NZDUSD"};
CSnrTesterFeed feeds[7];
CSnrClosure closures[7];
CSnrPortfolioRisk ea_risk;
CSnrAdmission admission;
SnrOffsetInterval ea_server[],ea_london[],ea_ny[];
struct Tracked
{
   string id,lineage,exit_reason;
   SnrExecTerms terms;
   double admission_cap;
   datetime boundary;
   bool buy,uncertain;
   ulong order,position_id,exit_order;
   datetime flatten;
   long day;
   double stop,initial_tp,requested,risk_per_lot,filled;
   int amend_attempts;
   long mismatch_ms;
};
Tracked ea_owned[7];
long prior_tick[7];
bool fault=false,valid=true;
bool finalizing=false,drift_logged=false;
int completed=0;
double net_cash=0;
void Invalid(const string reason)
{
   if(valid) Print("A0 INVALID: ",reason);
   valid=false; fault=true;
}
int Rank(string symbol)
{ for(int i=0;i<7;i++) if(symbol==ea_pairs[i]) return i; return -1; }
bool Offset(SnrOffsetInterval &rows[],datetime a,datetime b,int seconds)
{
   int n=ArraySize(rows); if(ArrayResize(rows,n+1)!=n+1) return false;
   rows[n].from_utc=a; rows[n].until_utc=b; rows[n].offset_seconds=seconds; return true;
}
bool Load()
{
   int f=FileOpen(ProfileFile,FILE_COMMON|FILE_READ|FILE_TXT|FILE_ANSI,0,CP_UTF8);
   if(f==INVALID_HANDLE) { Print("Missing tester profile: ",ProfileFile); return false; }
   bool ok=true,exploratory_profile=false;
   while(ok && !FileIsEnding(f))
   {
      string line=FileReadString(f),x[];
      if(StringLen(line)==0 || StringSubstr(line,0,1)=="#") continue;
      int n=StringSplit(line,'\t',x);
      if(n<2) { ok=false; break; }
      int k=Rank(x[1]);
      if(x[0]=="X" && n==2 && x[1]=="EXPLORATORY_UNVERIFIED_V1" && !exploratory_profile)
      { exploratory_profile=true; ok=ExploratoryMode && MQLInfoInteger(MQL_TESTER); }
      else if(x[0]=="O" && n==7 && SnrCalendarReference(x[6],ExploratoryMode,MQLInfoInteger(MQL_TESTER)))
      {
         datetime a=(datetime)StringToInteger(x[1]),b=(datetime)StringToInteger(x[2]);
         ok=Offset(ea_server,a,b,(int)StringToInteger(x[3])) && Offset(ea_london,a,b,(int)StringToInteger(x[4])) &&
            Offset(ea_ny,a,b,(int)StringToInteger(x[5]));
      }
      else if(k>=0 && x[0]=="P" && n==5)
      {
         feeds[k].pair=ea_pairs[k]; feeds[k].mapped=x[2]; feeds[k].fee=StringToDouble(x[3]);
         feeds[k].slippage=StringToDouble(x[4]);
         ok=StringLen(x[2])>0 && SnrNonnegative(feeds[k].fee) && SnrNonnegative(feeds[k].slippage);
      }
      else if(k>=0 && x[0]=="B" && n==5)
      {
         int frame=(int)StringToInteger(x[2]),index=frame==900 ? 0 : (frame==3600 ? 1 : 2);
         ok=(frame==900 || frame==3600 || frame==14400) &&
            feeds[k].frames[index].Range((datetime)StringToInteger(x[3]),(int)StringToInteger(x[4]),frame);
      }
      else if(k>=0 && x[0]=="W" && n==7 && SnrCalendarReference(x[6],ExploratoryMode,MQLInfoInteger(MQL_TESTER)))
      {
         SnrTesterWindow w; w.date=(datetime)StringToInteger(x[2]); w.open=(datetime)StringToInteger(x[3]);
         w.end=(datetime)StringToInteger(x[4]); w.cutoff=(datetime)StringToInteger(x[5]);
         int at=ArraySize(feeds[k].windows);
         ok=ArrayResize(feeds[k].windows,at+1,128)==at+1;
         if(ok) feeds[k].windows[at]=w;
      }
      else { Print("A0 profile rejected: invalid row or missing dated calendar evidence: ",line); ok=false; }
   }
   FileClose(f);
   if(!SnrProfileMode(ExploratoryMode,exploratory_profile,MQLInfoInteger(MQL_TESTER),MQLInfoInteger(MQL_OPTIMIZATION)))
   { Print("A0 profile/mode mismatch: exploratory profile requires explicit tester-only ExploratoryMode"); return false; }
   if(!ok || !SnrValidIntervals(ea_server) || !SnrValidIntervals(ea_london) || !SnrValidIntervals(ea_ny)) return false;
   for(int i=0;i<7;i++) if(!feeds[i].Init(ea_server)) return false;
   return true;
}
int OnInit()
{
   if(!MQLInfoInteger(MQL_TESTER) || MQLInfoInteger(MQL_OPTIMIZATION) ||
      AccountInfoString(ACCOUNT_CURRENCY)!="ZAR" || AccountInfoString(ACCOUNT_SERVER)!="XMGlobal-MT5 2" ||
      Magic<=0 || FreshnessMs<=0 || DeviationPoints<0 || ScoreFromUTC<=0 || EndUTC<=ScoreFromUTC)
      return INIT_PARAMETERS_INCORRECT;
   if(!SnrPositive(RewardToRisk) || !SnrNonnegative(MaxSpreadToStopRatio) ||
      !SnrNonnegative(StopLossATRBuffer) || TrendAlignmentMode<SNR_ALIGN_STRICT ||
      TrendAlignmentMode>SNR_ALIGN_H4_ONLY || FinalEntryCutoffNYMinutes<0 || FinalEntryCutoffNYMinutes>1005)
      return INIT_PARAMETERS_INCORRECT;
   for(int k=0;k<7;k++)
   { feeds[k].analytics.alignment=TrendAlignmentMode; feeds[k].entry_cutoff_minutes=FinalEntryCutoffNYMinutes; }
   PrintFormat("A0 research inputs RR=%.8g spread_ratio=%.8g ATR_buffer=%.8g alignment=%d cutoff_NY_minutes=%d",
      RewardToRisk,MaxSpreadToStopRatio,StopLossATRBuffer,(int)TrendAlignmentMode,FinalEntryCutoffNYMinutes);
   if(!Load() || !ea_risk.StartNew("A0-XM-ZAR",AccountInfoDouble(ACCOUNT_EQUITY)) || !EventSetTimer(1))
      return INIT_FAILED;
   Print("A0 classification=",ExploratoryMode ? "EXPLORATORY_UNVERIFIED" : "STRICT",
      " profile=",ProfileFile,"; operational validity is distinct from historical evidence quality");
   return INIT_SUCCEEDED;
}
bool NowUTC(const long ms,long &out)
{
   datetime utc;
   if(ms<=0 || SnrConvertTime(ea_server,(datetime)(ms/1000),true,utc)!=SNR_TIME_OK) return false;
   out=(long)utc*1000+ms%1000; return true;
}
bool PositionFor(int k,ulong &ticket)
{
   ticket=0;
   for(int i=PositionsTotal()-1;i>=0;i--)
   {
      ulong t=PositionGetTicket(i); if(!t) return false;
      if(PositionGetString(POSITION_SYMBOL)!=feeds[k].mapped) continue;
      if(ticket || PositionGetInteger(POSITION_MAGIC)!=Magic || StringLen(ea_owned[k].id)==0) return false;
      ulong id=(ulong)PositionGetInteger(POSITION_IDENTIFIER);
      if(ea_owned[k].position_id!=0 && ea_owned[k].position_id!=id) return false;
      ea_owned[k].position_id=id; ticket=t;
   }
   return ticket==0 || PositionSelectByTicket(ticket);
}
bool FillMode(string symbol,ENUM_ORDER_TYPE_FILLING &mode)
{
   long flags=SymbolInfoInteger(symbol,SYMBOL_FILLING_MODE);
   if((flags&SYMBOL_FILLING_FOK)!=0) { mode=ORDER_FILLING_FOK; return true; }
   if((flags&SYMBOL_FILLING_IOC)!=0) { mode=ORDER_FILLING_IOC; return true; }
   return false;
}
bool Command(MqlTradeRequest &r,MqlTradeResult &z)
{
   if(!MQLInfoInteger(MQL_TESTER) || MQLInfoInteger(MQL_OPTIMIZATION)) return false;
   r.magic=(ulong)Magic; r.deviation=(ulong)DeviationPoints;
   bool sent=OrderSend(r,z);
   PrintFormat("A0 command %s action=%d position=%I64u order=%I64u ret=%u price=%.10f volume=%.8f",r.symbol,r.action,r.position,z.order,z.retcode,r.price,r.volume);
   return sent && (z.retcode==TRADE_RETCODE_DONE || z.retcode==TRADE_RETCODE_DONE_PARTIAL || z.retcode==TRADE_RETCODE_PLACED);
}
bool TerminalOrder(ulong id)
{
   if(id==0 || !HistoryOrderSelect(id)) return false;
   ENUM_ORDER_STATE s=(ENUM_ORDER_STATE)HistoryOrderGetInteger(id,ORDER_STATE);
   return s==ORDER_STATE_FILLED || s==ORDER_STATE_CANCELED || s==ORDER_STATE_EXPIRED || s==ORDER_STATE_REJECTED;
}
void ExitPosition(int k,ulong ticket,double lots,MqlTick &t,const string reason)
{
   if(ea_owned[k].exit_order!=0 && !TerminalOrder(ea_owned[k].exit_order)) return;
   MqlTradeRequest r={}; MqlTradeResult z={};
   r.action=TRADE_ACTION_DEAL; r.symbol=feeds[k].mapped; r.position=ticket; r.volume=lots;
   r.type=ea_owned[k].buy ? ORDER_TYPE_SELL : ORDER_TYPE_BUY; r.price=ea_owned[k].buy ? t.bid : t.ask;
   if(!FillMode(r.symbol,r.type_filling)) { Invalid("unsupported exit fill mode"); return; }
   ea_owned[k].exit_reason=reason;
   PrintFormat("A0 exit_request %s intent=%s reason=%s lots=%.8f equity=%.2f admission_cap=%.2f open_risk=%.2f reserved=%.2f day_reference=%.2f peak=%.2f",
      ea_pairs[k],ea_owned[k].id,reason,lots,AccountInfoDouble(ACCOUNT_EQUITY),ea_owned[k].admission_cap,ea_risk.OpenRisk(),ea_risk.ReservedRisk(),ea_risk.DayReference(),ea_risk.Peak());
   if(Command(r,z)) ea_owned[k].exit_order=z.order;
   else if(z.retcode==TRADE_RETCODE_TIMEOUT || z.retcode==TRADE_RETCODE_CONNECTION)
   { ea_owned[k].exit_order=z.order ? z.order : ULONG_MAX; Invalid("ambiguous exit"); }
}
void CancelResidual(int k,const string reason)
{
   if(!ea_owned[k].order || !OrderSelect(ea_owned[k].order)) return;
   if(OrderGetInteger(ORDER_MAGIC)!=Magic || OrderGetString(ORDER_SYMBOL)!=feeds[k].mapped)
   { Invalid("residual ownership mismatch"); return; }
   MqlTradeRequest r={}; MqlTradeResult z={}; r.action=TRADE_ACTION_REMOVE;
   r.order=ea_owned[k].order; r.symbol=feeds[k].mapped;
   Print("A0 cancel_residual ",ea_pairs[k]," reason=",reason);
   Command(r,z); // Retain reservation until terminal evidence; service retries.
}
bool CashLoss(int k,double lots,double from,double stop,double &cash)
{
   double pnl;
   if(!OrderCalcProfit(ea_owned[k].buy?ORDER_TYPE_BUY:ORDER_TYPE_SELL,feeds[k].mapped,lots,from,stop,pnl)) return false;
   cash=MathMax(0,-pnl+lots*(feeds[k].fee+feeds[k].slippage)); return MathIsValidNumber(cash);
}
bool ReadLedger(int k,SnrExecutionLedger &ledger,double &fees,datetime &last_exit,string &exit_reason)
{
   fees=0; last_exit=0; exit_reason="";
   bool terminal=TerminalOrder(ea_owned[k].order);
   if(ea_owned[k].position_id==0 && terminal)
      ea_owned[k].position_id=(ulong)HistoryOrderGetInteger(ea_owned[k].order,ORDER_POSITION_ID);
   if(!ea_owned[k].position_id || !HistorySelectByPosition(ea_owned[k].position_id) ||
      !ledger.Reserve(ea_owned[k].terms) || !ledger.MarkSendAttempt()) return false;
   for(int i=0;i<HistoryDealsTotal();i++)
   {
      ulong d=HistoryDealGetTicket(i);
      if(!d || HistoryDealGetInteger(d,DEAL_MAGIC)!=Magic) return false;
      long kind=HistoryDealGetInteger(d,DEAL_ENTRY);
      if(kind!=DEAL_ENTRY_IN && kind!=DEAL_ENTRY_OUT) return false;
      SnrExecDeal deal={}; deal.id=d; deal.entry=kind==DEAL_ENTRY_IN;
      deal.units=(long)MathRound(HistoryDealGetDouble(d,DEAL_VOLUME)/ea_owned[k].terms.volume_unit);
      deal.price_points=HistoryDealGetDouble(d,DEAL_PRICE)/SymbolInfoDouble(feeds[k].mapped,SYMBOL_POINT);
      deal.gross=HistoryDealGetDouble(d,DEAL_PROFIT);
      double cost=HistoryDealGetDouble(d,DEAL_COMMISSION)+HistoryDealGetDouble(d,DEAL_FEE);
      fees+=cost; deal.fees=cost+HistoryDealGetDouble(d,DEAL_SWAP);
      if(!ledger.Deal(deal)) return false;
      if(!deal.entry)
      {
         last_exit=(datetime)HistoryDealGetInteger(d,DEAL_TIME);
         long utc; if(!NowUTC((long)last_exit*1000,utc)) return false;
         last_exit=(datetime)(utc/1000);
         ENUM_DEAL_REASON r=(ENUM_DEAL_REASON)HistoryDealGetInteger(d,DEAL_REASON);
         exit_reason=SnrExitReason(r,(ulong)HistoryDealGetInteger(d,DEAL_ORDER),ea_owned[k].exit_order,ea_owned[k].exit_reason,finalizing);
         if(last_exit>=ea_owned[k].boundary) Invalid("overnight violation "+ea_pairs[k]);
         if(exit_reason=="TEST_END_FORCED") Invalid("tester forced liquidation "+ea_pairs[k]);
      }
   }
   return !ledger.HasConflict() && (!terminal || ledger.TerminalEvidence(ledger.FilledUnits()));
}
void Finish(int k)
{
   if(ea_owned[k].uncertain || !TerminalOrder(ea_owned[k].order)) return;
   if((ulong)HistoryOrderGetInteger(ea_owned[k].order,ORDER_POSITION_ID)==0)
   {
      if(HistoryOrderGetInteger(ea_owned[k].order,ORDER_STATE)==ORDER_STATE_FILLED) { Invalid("filled order missing position identity"); return; }
      if(!ea_risk.Reconcile(ea_pairs[k],ea_owned[k].id,0,0,0,true)) { Invalid("unfilled release failed"); return; }
      ZeroMemory(ea_owned[k]); return;
   }
   SnrExecutionLedger ledger; double fees,net_r; datetime last_exit; string reason;
   if(!ReadLedger(k,ledger,fees,last_exit,reason)) { Invalid("missing or inconsistent deal history"); return; }
   if(ledger.OccupiesSlot() || !ledger.NetR(net_r)) return;
   feeds[k].analytics.ConfirmFilledLineage(ea_owned[k].lineage,ea_owned[k].day);
   double lots=ledger.FilledUnits()*ea_owned[k].terms.volume_unit;
   if(MathAbs(-fees-lots*feeds[k].fee)>0.011*HistoryDealsTotal()) Invalid("tester commission differs from profile");
   closures[k].Observe(last_exit,true,true,false);
   if(closures[k].Overnight()>0) Invalid("overnight incident retained "+ea_pairs[k]);
   completed++; net_cash+=ledger.NetCash();
   PrintFormat("A0 closed %s intent=%s reason=%s planned_risk=%.2f net_ZAR=%.2f net_R=%.6f flatten_utc=%s exit_utc=%s",
      ea_pairs[k],ea_owned[k].id,reason,ledger.ExecutedBasis(),ledger.NetCash(),net_r,TimeToString(ea_owned[k].flatten),TimeToString(last_exit));
   if(!ea_risk.Reconcile(ea_pairs[k],ea_owned[k].id,0,0,0,true)) { Invalid("release failed"); return; }
   ZeroMemory(ea_owned[k]);
}
void Service(int k,long now)
{
   ulong ticket;
   if(!PositionFor(k,ticket)) { Invalid("foreign or mixed position"); return; }
   if(StringLen(ea_owned[k].id)==0) return;
   if(now/1000>=ea_owned[k].flatten || fault || ea_risk.NeedsLiquidation()) CancelResidual(k,"EOD_OR_EMERGENCY");
   if(!ticket) { Finish(k); return; }
   string symbol=feeds[k].mapped;
   MqlTick t;
   if(!SymbolInfoTick(symbol,t)) { Invalid("no liquidation quote"); return; }
   double lots=PositionGetDouble(POSITION_VOLUME),fill=PositionGetDouble(POSITION_PRICE_OPEN);
   double sl=PositionGetDouble(POSITION_SL),tp=PositionGetDouble(POSITION_TP);
   feeds[k].analytics.ConfirmFilledLineage(ea_owned[k].lineage,ea_owned[k].day);
   double down,point=SymbolInfoDouble(symbol,SYMBOL_POINT),tick=SymbolInfoDouble(symbol,SYMBOL_TRADE_TICK_SIZE);
   SnrExecutionLedger ledger; double fees; datetime last_exit; string last_reason;
   bool priced=ReadLedger(k,ledger,fees,last_exit,last_reason) &&
      MathAbs(ledger.OpenUnits()*ea_owned[k].terms.volume_unit-lots)<1e-8 &&
      CashLoss(k,lots,ea_owned[k].buy?t.bid:t.ask,ea_owned[k].stop,down);
   if(!priced || MathAbs(sl-ea_owned[k].stop)>point*.1 || tp<=0) Invalid("position protection or valuation missing");
   if(priced && !ea_risk.Reconcile(ea_pairs[k],ea_owned[k].id,ledger.OpenRisk(),ledger.ReservedRisk(),down,false))
      Invalid("risk reconciliation failed");
   closures[k].Observe((datetime)(now/1000),false,true,
      ea_owned[k].exit_order!=0 && !TerminalOrder(ea_owned[k].exit_order));
   if(closures[k].Overnight()>0) Invalid("overnight violation "+symbol);
   string exit_reason="";
   if(now/1000>=ea_owned[k].flatten) exit_reason="EOD";
   else if(ea_risk.PeakLatched()) exit_reason="PEAK_BREAKER";
   else if(ea_risk.DailyLatched()) exit_reason="DAILY_LOSS";
   else if(ea_risk.NeedsLiquidation()) exit_reason="OVERDUE_PORTFOLIO";
   else if(fault) exit_reason="EXECUTION_FAULT";
   if(exit_reason!="") { ExitPosition(k,ticket,lots,t,exit_reason); return; }
   // The admission cap and conversion are frozen. Only actual fill price/quantity
   // changes can require reduction; later equity/FX drift never creates this exit.
   long cut=ledger.ReductionUnits(ea_owned[k].admission_cap,
      (long)MathRound(SymbolInfoDouble(symbol,SYMBOL_VOLUME_MIN)/ea_owned[k].terms.volume_unit),1);
   if(cut>0)
   { CancelResidual(k,"ADVERSE_FILL_RISK"); ExitPosition(k,ticket,cut*ea_owned[k].terms.volume_unit,t,"ADVERSE_FILL_RISK"); return; }
   double raw=fill+(ea_owned[k].buy?RewardToRisk:-RewardToRisk)*MathAbs(fill-sl);
   double target=(ea_owned[k].buy?MathCeil(raw/tick):MathFloor(raw/tick))*tick;
   if(MathAbs(tp-target)<=point*.1) return;
   if(MathAbs(tp-ea_owned[k].initial_tp)>point*.1) { Invalid("unexpected TP"); ExitPosition(k,ticket,lots,t,"TP_PROTECTION_FAULT"); return; }
   if(!ea_owned[k].mismatch_ms) ea_owned[k].mismatch_ms=now;
   if(now-ea_owned[k].mismatch_ms>=5000 || ea_owned[k].amend_attempts>=2)
   { Invalid("TP amendment expired"); ExitPosition(k,ticket,lots,t,"TP_PROTECTION_FAULT"); return; }
   MqlTradeRequest r={}; MqlTradeResult z={};
   r.action=TRADE_ACTION_SLTP; r.symbol=symbol; r.position=ticket; r.sl=sl; r.tp=target;
   ea_owned[k].amend_attempts++;
   if(!Command(r,z) && z.retcode!=TRADE_RETCODE_REQUOTE && z.retcode!=TRADE_RETCODE_PRICE_CHANGED)
   { Invalid("TP amendment unconfirmed"); ExitPosition(k,ticket,lots,t,"TP_PROTECTION_FAULT"); }
}

bool FlatSymbol(int k)
{
   for(int i=0;i<PositionsTotal();i++)
      if(PositionGetTicket(i) && PositionGetString(POSITION_SYMBOL)==feeds[k].mapped) return false;
   for(int i=0;i<OrdersTotal();i++)
      if(OrderGetTicket(i) && OrderGetString(ORDER_SYMBOL)==feeds[k].mapped) return false;
   return StringLen(ea_owned[k].id)==0;
}
void Submit(int k,MqlTick &quote,SnrSessionResult &session,long day)
{
   SnrSignal signal=feeds[k].signal;
   string symbol=feeds[k].mapped,reason;
   if(!FlatSymbol(k) || fault || !ea_risk.Ready()) { Print("A0 rejected ",symbol," OWNERSHIP_FAULT_OR_CAPITAL_STATE"); return; }
   MqlTick fresh;
   if(!SymbolInfoTick(symbol,fresh) || fresh.bid!=quote.bid || fresh.ask!=quote.ask) { Print("A0 rejected ",symbol," QUOTE_MISSING_OR_CHANGED"); return; }
   SnrSizingInput p={};
   p.buy=signal.zone.support;
   p.point=SymbolInfoDouble(symbol,SYMBOL_POINT);
   double step=SymbolInfoDouble(symbol,SYMBOL_VOLUME_STEP);
   if(p.point<=0 || step<=0) { Print("A0 rejected ",symbol," INVALID_SYMBOL_GRID"); return; }
   p.bid_points=(long)MathRound(fresh.bid/p.point); p.ask_points=(long)MathRound(fresh.ask/p.point);
   p.tick_points=(long)MathRound(SymbolInfoDouble(symbol,SYMBOL_TRADE_TICK_SIZE)/p.point);
   p.stops_level_points=SymbolInfoInteger(symbol,SYMBOL_TRADE_STOPS_LEVEL);
   p.zone_low_points=signal.zone.lower/p.point; p.zone_high_points=signal.zone.upper/p.point;
   p.atr_points=signal.confirmation_atr/p.point; p.equity=AccountInfoDouble(ACCOUNT_EQUITY);
   p.volume_unit=step; p.step_units=1;
   p.min_units=(long)MathCeil(SymbolInfoDouble(symbol,SYMBOL_VOLUME_MIN)/step);
   p.max_units=(long)MathFloor(SymbolInfoDouble(symbol,SYMBOL_VOLUME_MAX)/step);
   p.commission_per_lot=feeds[k].fee; p.adverse_slippage_per_lot=feeds[k].slippage;
   p.free_margin=AccountInfoDouble(ACCOUNT_MARGIN_FREE);
   ENUM_ORDER_TYPE side=p.buy?ORDER_TYPE_BUY:ORDER_TYPE_SELL;
   double entry=p.buy?fresh.ask:fresh.bid,raw=p.buy?signal.zone.lower-.5*signal.confirmation_atr:
         signal.zone.upper+.5*signal.confirmation_atr+fresh.ask-fresh.bid;
   long stop;
   if(!SnrOutwardPoints(raw/p.point,p.tick_points,!p.buy,stop)) { Print("A0 rejected ",symbol," INVALID_STOP_GRID"); return; }
   double pnl;
   if(!OrderCalcProfit(side,symbol,1,entry,stop*p.point,pnl) || pnl>=0 ||
      !OrderCalcMargin(side,symbol,1,entry,p.margin_per_lot)) { Print("A0 rejected ",symbol," VALUATION_OR_MARGIN_UNAVAILABLE"); return; }
   p.cash_per_price_unit_per_lot=-pnl/MathAbs(entry-stop*p.point);
   SnrSizedTrade sized;
   if(!SnrSizePlan(p,sized,RewardToRisk,MaxSpreadToStopRatio,StopLossATRBuffer)) { Print("A0 rejected ",symbol," ",sized.reason); return; }
   MqlTradeRequest request={}; MqlTradeResult result={}; MqlTradeCheckResult check={};
   request.action=TRADE_ACTION_DEAL; request.symbol=symbol; request.magic=(ulong)Magic;
   request.type=side; request.volume=sized.lots; request.price=entry;
   request.sl=sized.stop_points*p.point; request.tp=sized.target_points*p.point;
   request.deviation=(ulong)DeviationPoints;
   if(!FillMode(symbol,request.type_filling)) { Print("A0 rejected ",symbol," UNSUPPORTED_FILL_MODE"); return; }
   if(!OrderCheck(request,check) || (check.retcode!=0 && check.retcode!=TRADE_RETCODE_DONE))
   { PrintFormat("A0 rejected %s PREFLIGHT retcode=%u %s",symbol,check.retcode,check.comment); return; }
   long current;
   if(!NowUTC((long)TimeCurrent()*1000,current) || current-(long)signal.scheduled_close*1000>60000 ||
      current/1000>=session.cutoff_utc) { Print("A0 rejected ",symbol," CLOCK_OR_DEADLINE"); return; }
   string id=ea_pairs[k]+"-"+IntegerToString(signal.scheduled_close);
   closures[k].Reset();
   if(!closures[k].Arm(session)) { Print("A0 rejected ",symbol," INVALID_CLOSURE_SCHEDULE"); return; }
   if(!ea_risk.Reserve(ea_pairs[k],p.buy,id,sized.planned_loss,reason)) { Print("A0 rejected ",symbol," ",reason); return; }
   ea_owned[k].id=id; ea_owned[k].lineage=signal.zone.id; ea_owned[k].buy=p.buy; ea_owned[k].day=day;
   ea_owned[k].stop=request.sl; ea_owned[k].initial_tp=request.tp; ea_owned[k].requested=sized.lots;
   ea_owned[k].risk_per_lot=sized.planned_loss/sized.lots; ea_owned[k].flatten=session.flatten_utc;
   ea_owned[k].boundary=session.boundary_utc;
   ea_owned[k].admission_cap=0.005*p.equity;
   SnrExecTerms terms={}; terms.fingerprint=id; terms.buy=p.buy;
   terms.requested_units=sized.volume_units; terms.volume_unit=step;
   terms.stop_points=sized.stop_points; terms.provisional_tp=sized.target_points; terms.tick_points=p.tick_points;
   terms.planned_loss_per_lot=ea_owned[k].risk_per_lot;
   terms.point_cash_per_lot=p.cash_per_price_unit_per_lot*p.point;
   terms.fill_cost_per_lot=feeds[k].fee+feeds[k].slippage; ea_owned[k].terms=terms;
   PrintFormat("A0 admission %s intent=%s planned_risk=%.2f cap=%.2f equity=%.2f flatten_utc=%s boundary_utc=%s",
      symbol,id,sized.planned_loss,ea_owned[k].admission_cap,p.equity,TimeToString(session.flatten_utc),TimeToString(session.boundary_utc));
   ea_owned[k].uncertain=true;
   bool accepted=Command(request,result);
   ea_owned[k].order=result.order;
   if(accepted && result.order>0) ea_owned[k].uncertain=false;
   else { Invalid("entry outcome requires reconciliation"); }
}
bool pumping=false;
datetime last_service_utc=0;
bool clock_paused=false;
void Pump(bool allow_entries)
{
   if(pumping) return;
   pumping=true;
   long now;
   datetime stamp=TimeTradeServer(),mapped,lower,upper;
   bool uncertain=SnrConvertTime(ea_server,stamp,true,mapped)!=SNR_TIME_OK;
   if(uncertain)
   {
      bool closed=MQLInfoInteger(MQL_TESTER) && SnrTransitionBounds(ea_server,stamp,lower,upper);
      for(int k=0;k<7 && closed;k++) closed=feeds[k].ClosedBetween(lower,upper,ea_ny);
      if(!closed || !SnrSafetyClock(lower,upper,last_service_utc,mapped))
      { Invalid("unmapped tester clock"); pumping=false; return; }
      allow_entries=false;
      if(!clock_paused) Print("A0 clock: closed-calendar DST uncertainty; entries suspended, safety servicing retained");
   }
   else if(mapped<last_service_utc)
   { Invalid("backward tester clock"); pumping=false; return; }
   if(clock_paused && !uncertain) Print("A0 clock: unique UTC restored; entry processing resumed");
   clock_paused=uncertain;
   last_service_utc=mapped;
   now=(long)mapped*1000;
   datetime utc=(datetime)(now/1000),local,boundary;
   if(SnrConvertTime(ea_ny,utc,false,local)!=SNR_TIME_OK) { pumping=false; return; }
   datetime civil=local-local%86400+17*3600;
   if(local<civil) civil-=86400;
   if(SnrConvertTime(ea_ny,civil,true,boundary)!=SNR_TIME_OK) { Invalid("missing day boundary"); pumping=false; return; }
   bool overdue=false;
   for(int k=0;k<7;k++) if(StringLen(ea_owned[k].id)>0 && utc>=ea_owned[k].flatten) overdue=true;
   ea_risk.Observe(now,(long)boundary*1000,AccountInfoDouble(ACCOUNT_EQUITY),true,
                PositionsTotal()==0 && OrdersTotal()==0,overdue,false);
   if(utc>=EndUTC && (PositionsTotal()>0 || OrdersTotal()>0 || ea_risk.Slots()>0)) Invalid("unfinished exposure at configured test boundary");
   for(int k=0;k<7;k++) Service(k,now);
   bool drift=ea_risk.Drifted();
   if(drift!=drift_logged)
   {
      PrintFormat("A0 portfolio_drift active=%s equity=%.2f initial_risk=%.2f reserved=%.2f",drift?"true":"false",
         AccountInfoDouble(ACCOUNT_EQUITY),ea_risk.OpenRisk(),ea_risk.ReservedRisk());
      drift_logged=drift;
   }
   if(!allow_entries || fault) { pumping=false; return; }
   SnrObservation rows[7]; ZeroMemory(rows);
   MqlTick quotes[7]; SnrSessionResult sessions[7];
   for(int k=0;k<7;k++)
   {
      string why;
      if(!feeds[k].Advance(utc,(long)boundary,ea_server,why)) { Invalid("history "+ea_pairs[k]+" "+why); break; }
      if(!SymbolInfoTick(feeds[k].mapped,quotes[k])) continue;
      long tick;
      if(!NowUTC(quotes[k].time_msc,tick)) continue;
      rows[k].candidate=utc>=ScoreFromUTC && feeds[k].signal.reason=="A0_CANDIDATE";
      rows[k].close_ms=(long)feeds[k].signal.scheduled_close*1000;
      rows[k].tick_ms=tick; rows[k].receipt_ms=now; rows[k].now_ms=now;
      rows[k].new_tick=quotes[k].time_msc>prior_tick[k]; rows[k].continuity=true;
      rows[k].exact_close_proven=false;
      SnrSessionResult close_session;
      rows[k].close_session_ok=feeds[k].Session(feeds[k].signal.scheduled_close,ea_london,ea_ny,close_session) && close_session.eligible;
      rows[k].send_session_ok=feeds[k].Session(utc,ea_london,ea_ny,sessions[k]) && sessions[k].eligible;
      rows[k].version_ok=feeds[k].analytics.VersionAtSubmission(feeds[k].signal.zone.id,feeds[k].signal.zone.version)=="ACTIVE";
      rows[k].owned_clear=FlatSymbol(k); rows[k].can_trade=true;
      rows[k].bid=1; rows[k].ask=2; rows[k].preflight_bid=1; rows[k].preflight_ask=2;
      prior_tick[k]=quotes[k].time_msc;
   }
   SnrAdmission decisions[];
   if(!fault && admission.Seal(rows,FreshnessMs,999,decisions))
      for(int i=0;i<ArraySize(decisions);i++)
      {
         int k=decisions[i].rank;
         Print("A0 decision ",ea_pairs[k]," ",decisions[i].reason);
         if(decisions[i].reason=="QUOTE_ORDER_UNKNOWN")
            PrintFormat("A0 quote_order %s close_ms=%I64d tick_ms=%I64d receipt_ms=%I64d exact_close_proven=false",
               ea_pairs[k],rows[k].close_ms,rows[k].tick_ms,rows[k].receipt_ms);
         if(decisions[i].reason=="OBSERVATION_ACCEPTED") Submit(k,quotes[k],sessions[k],(long)boundary);
      }
   pumping=false;
}
void OnTick() { Pump(true); }
void OnTimer() { Pump(true); }
void OnTradeTransaction(const MqlTradeTransaction &transaction,const MqlTradeRequest &request,const MqlTradeResult &result)
{ Pump(false); }
void OnDeinit(const int reason)
{
   EventKillTimer();
   Print("A0 result classification=",ExploratoryMode ? "EXPLORATORY_UNVERIFIED" : "STRICT");
   PrintFormat("A0 stopped reason=%d valid=%s completed=%d net_ZAR=%.2f",reason,valid?"true":"false",completed,net_cash);
}
double OnTester()
{
   Print("A0 tester result classification=",ExploratoryMode ? "EXPLORATORY_UNVERIFIED" : "STRICT");
   finalizing=true;
   for(int k=0;k<7;k++)
   {
      ulong ticket;
      if(!PositionFor(k,ticket)) { Invalid("end ownership unknown"); continue; }
      if(ticket) Invalid("unfinished position at test end");
      else if(StringLen(ea_owned[k].id)>0) Finish(k);
   }
   if(PositionsTotal()>0 || OrdersTotal()>0 || ea_risk.Slots()>0) Invalid("unfinished exposure at test end");
   return valid ? net_cash : -DBL_MAX;
}
