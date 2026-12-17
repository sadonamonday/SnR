# 06  Numbered source

## MQL5/Experts/SnR/SnR_A0.mq5

~~~~text
   1  #property strict
   2  #include <SnR/TesterFeed.mqh>
   3  #include <SnR/Risk.mqh>
   4  #include <SnR/Execution.mqh>
   5  #include <SnR/Admission.mqh>
   6  #include <SnR/Exploratory.mqh>
   7  input double RewardToRisk=2.0;
   8  input double MaxSpreadToStopRatio=0.10;
   9  input double StopLossATRBuffer=0.50;
  10  input SnrTrendAlignment TrendAlignmentMode=SNR_ALIGN_STRICT;
  11  input int FinalEntryCutoffNYMinutes=960; // minutes after NY midnight; capped by mandatory flatten
  12  input bool ExploratoryMode=false;
  13  input string ProfileFile="SnR_XM_ZAR.tsv";
  14  input long Magic=511502;
  15  input long FreshnessMs=-1;
  16  input int DeviationPoints=-1;
  17  input datetime ScoreFromUTC=0;
  18  input datetime EndUTC=0; // exclusive; schedule includes the final flatten
  19  const string ea_pairs[7]={"EURUSD","GBPUSD","USDJPY","USDCHF","USDCAD","AUDUSD","NZDUSD"};
  20  CSnrTesterFeed feeds[7];
  21  CSnrClosure closures[7];
  22  CSnrPortfolioRisk ea_risk;
  23  CSnrAdmission admission;
  24  SnrOffsetInterval ea_server[],ea_london[],ea_ny[];
  25  struct Tracked
  26  {
  27     string id,lineage,exit_reason;
  28     SnrExecTerms terms;
  29     double admission_cap;
  30     datetime boundary;
  31     bool buy,uncertain;
  32     ulong order,position_id,exit_order;
  33     datetime flatten;
  34     long day;
  35     double stop,initial_tp,requested,risk_per_lot,filled;
  36     int amend_attempts;
  37     long mismatch_ms;
  38  };
  39  Tracked ea_owned[7];
  40  long prior_tick[7];
  41  bool fault=false,valid=true;
  42  bool finalizing=false,drift_logged=false;
  43  int completed=0;
  44  double net_cash=0;
  45  void Invalid(const string reason)
  46  {
  47     if(valid) Print("A0 INVALID: ",reason);
  48     valid=false; fault=true;
  49  }
  50  int Rank(string symbol)
  51  { for(int i=0;i<7;i++) if(symbol==ea_pairs[i]) return i; return -1; }
  52  bool Offset(SnrOffsetInterval &rows[],datetime a,datetime b,int seconds)
  53  {
  54     int n=ArraySize(rows); if(ArrayResize(rows,n+1)!=n+1) return false;
  55     rows[n].from_utc=a; rows[n].until_utc=b; rows[n].offset_seconds=seconds; return true;
  56  }
  57  bool Load()
  58  {
  59     int f=FileOpen(ProfileFile,FILE_COMMON|FILE_READ|FILE_TXT|FILE_ANSI,0,CP_UTF8);
  60     if(f==INVALID_HANDLE) { Print("Missing tester profile: ",ProfileFile); return false; }
  61     bool ok=true,exploratory_profile=false;
  62     while(ok && !FileIsEnding(f))
  63     {
  64        string line=FileReadString(f),x[];
  65        if(StringLen(line)==0 || StringSubstr(line,0,1)=="#") continue;
  66        int n=StringSplit(line,'\t',x);
  67        if(n<2) { ok=false; break; }
  68        int k=Rank(x[1]);
  69        if(x[0]=="X" && n==2 && x[1]=="EXPLORATORY_UNVERIFIED_V1" && !exploratory_profile)
  70        { exploratory_profile=true; ok=ExploratoryMode && MQLInfoInteger(MQL_TESTER); }
  71        else if(x[0]=="O" && n==7 && SnrCalendarReference(x[6],ExploratoryMode,MQLInfoInteger(MQL_TESTER)))
  72        {
  73           datetime a=(datetime)StringToInteger(x[1]),b=(datetime)StringToInteger(x[2]);
  74           ok=Offset(ea_server,a,b,(int)StringToInteger(x[3])) && Offset(ea_london,a,b,(int)StringToInteger(x[4])) &&
  75              Offset(ea_ny,a,b,(int)StringToInteger(x[5]));
  76        }
  77        else if(k>=0 && x[0]=="P" && n==5)
  78        {
  79           feeds[k].pair=ea_pairs[k]; feeds[k].mapped=x[2]; feeds[k].fee=StringToDouble(x[3]);
  80           feeds[k].slippage=StringToDouble(x[4]);
  81           ok=StringLen(x[2])>0 && SnrNonnegative(feeds[k].fee) && SnrNonnegative(feeds[k].slippage);
  82        }
  83        else if(k>=0 && x[0]=="B" && n==5)
  84        {
  85           int frame=(int)StringToInteger(x[2]),index=frame==900 ? 0 : (frame==3600 ? 1 : 2);
  86           ok=(frame==900 || frame==3600 || frame==14400) &&
  87              feeds[k].frames[index].Range((datetime)StringToInteger(x[3]),(int)StringToInteger(x[4]),frame);
  88        }
  89        else if(k>=0 && x[0]=="W" && n==7 && SnrCalendarReference(x[6],ExploratoryMode,MQLInfoInteger(MQL_TESTER)))
  90        {
  91           SnrTesterWindow w; w.date=(datetime)StringToInteger(x[2]); w.open=(datetime)StringToInteger(x[3]);
  92           w.end=(datetime)StringToInteger(x[4]); w.cutoff=(datetime)StringToInteger(x[5]);
  93           int at=ArraySize(feeds[k].windows);
  94           ok=ArrayResize(feeds[k].windows,at+1,128)==at+1;
  95           if(ok) feeds[k].windows[at]=w;
  96        }
  97        else { Print("A0 profile rejected: invalid row or missing dated calendar evidence: ",line); ok=false; }
  98     }
  99     FileClose(f);
 100     if(!SnrProfileMode(ExploratoryMode,exploratory_profile,MQLInfoInteger(MQL_TESTER),MQLInfoInteger(MQL_OPTIMIZATION)))
 101     { Print("A0 profile/mode mismatch: exploratory profile requires explicit tester-only ExploratoryMode"); return false; }
 102     if(!ok || !SnrValidIntervals(ea_server) || !SnrValidIntervals(ea_london) || !SnrValidIntervals(ea_ny)) return false;
 103     for(int i=0;i<7;i++) if(!feeds[i].Init(ea_server)) return false;
 104     return true;
 105  }
 106  int OnInit()
 107  {
 108     if(!MQLInfoInteger(MQL_TESTER) || MQLInfoInteger(MQL_OPTIMIZATION) ||
 109        AccountInfoString(ACCOUNT_CURRENCY)!="ZAR" || AccountInfoString(ACCOUNT_SERVER)!="[REDACTED]" ||
 110        Magic<=0 || FreshnessMs<=0 || DeviationPoints<0 || ScoreFromUTC<=0 || EndUTC<=ScoreFromUTC)
 111        return INIT_PARAMETERS_INCORRECT;
 112     if(!SnrPositive(RewardToRisk) || !SnrNonnegative(MaxSpreadToStopRatio) ||
 113        !SnrNonnegative(StopLossATRBuffer) || TrendAlignmentMode<SNR_ALIGN_STRICT ||
 114        TrendAlignmentMode>SNR_ALIGN_H4_ONLY || FinalEntryCutoffNYMinutes<0 || FinalEntryCutoffNYMinutes>1005)
 115        return INIT_PARAMETERS_INCORRECT;
 116     for(int k=0;k<7;k++)
 117     { feeds[k].analytics.alignment=TrendAlignmentMode; feeds[k].entry_cutoff_minutes=FinalEntryCutoffNYMinutes; }
 118     PrintFormat("A0 research inputs RR=%.8g spread_ratio=%.8g ATR_buffer=%.8g alignment=%d cutoff_NY_minutes=%d",
 119        RewardToRisk,MaxSpreadToStopRatio,StopLossATRBuffer,(int)TrendAlignmentMode,FinalEntryCutoffNYMinutes);
 120     if(!Load() || !ea_risk.StartNew("A0-XM-ZAR",AccountInfoDouble(ACCOUNT_EQUITY)) || !EventSetTimer(1))
 121        return INIT_FAILED;
 122     Print("A0 classification=",ExploratoryMode ? "EXPLORATORY_UNVERIFIED" : "STRICT",
 123        " profile=",ProfileFile,"; operational validity is distinct from historical evidence quality");
 124     return INIT_SUCCEEDED;
 125  }
 126  bool NowUTC(const long ms,long &out)
 127  {
 128     datetime utc;
 129     if(ms<=0 || SnrConvertTime(ea_server,(datetime)(ms/1000),true,utc)!=SNR_TIME_OK) return false;
 130     out=(long)utc*1000+ms%1000; return true;
 131  }
 132  bool PositionFor(int k,ulong &ticket)
 133  {
 134     ticket=0;
 135     for(int i=PositionsTotal()-1;i>=0;i--)
 136     {
 137        ulong t=PositionGetTicket(i); if(!t) return false;
 138        if(PositionGetString(POSITION_SYMBOL)!=feeds[k].mapped) continue;
 139        if(ticket || PositionGetInteger(POSITION_MAGIC)!=Magic || StringLen(ea_owned[k].id)==0) return false;
 140        ulong id=(ulong)PositionGetInteger(POSITION_IDENTIFIER);
 141        if(ea_owned[k].position_id!=0 && ea_owned[k].position_id!=id) return false;
 142        ea_owned[k].position_id=id; ticket=t;
 143     }
 144     return ticket==0 || PositionSelectByTicket(ticket);
 145  }
 146  bool FillMode(string symbol,ENUM_ORDER_TYPE_FILLING &mode)
 147  {
 148     long flags=SymbolInfoInteger(symbol,SYMBOL_FILLING_MODE);
 149     if((flags&SYMBOL_FILLING_FOK)!=0) { mode=ORDER_FILLING_FOK; return true; }
 150     if((flags&SYMBOL_FILLING_IOC)!=0) { mode=ORDER_FILLING_IOC; return true; }
 151     return false;
 152  }
 153  bool Command(MqlTradeRequest &r,MqlTradeResult &z)
 154  {
 155     if(!MQLInfoInteger(MQL_TESTER) || MQLInfoInteger(MQL_OPTIMIZATION)) return false;
 156     r.magic=(ulong)Magic; r.deviation=(ulong)DeviationPoints;
 157     bool sent=OrderSend(r,z);
 158     PrintFormat("A0 command %s action=%d position=%I64u order=%I64u ret=%u price=%.10f volume=%.8f",r.symbol,r.action,r.position,z.order,z.retcode,r.price,r.volume);
 159     return sent && (z.retcode==TRADE_RETCODE_DONE || z.retcode==TRADE_RETCODE_DONE_PARTIAL || z.retcode==TRADE_RETCODE_PLACED);
 160  }
 161  bool TerminalOrder(ulong id)
 162  {
 163     if(id==0 || !HistoryOrderSelect(id)) return false;
 164     ENUM_ORDER_STATE s=(ENUM_ORDER_STATE)HistoryOrderGetInteger(id,ORDER_STATE);
 165     return s==ORDER_STATE_FILLED || s==ORDER_STATE_CANCELED || s==ORDER_STATE_EXPIRED || s==ORDER_STATE_REJECTED;
 166  }
 167  void ExitPosition(int k,ulong ticket,double lots,MqlTick &t,const string reason)
 168  {
 169     if(ea_owned[k].exit_order!=0 && !TerminalOrder(ea_owned[k].exit_order)) return;
 170     MqlTradeRequest r={}; MqlTradeResult z={};
 171     r.action=TRADE_ACTION_DEAL; r.symbol=feeds[k].mapped; r.position=ticket; r.volume=lots;
 172     r.type=ea_owned[k].buy ? ORDER_TYPE_SELL : ORDER_TYPE_BUY; r.price=ea_owned[k].buy ? t.bid : t.ask;
 173     if(!FillMode(r.symbol,r.type_filling)) { Invalid("unsupported exit fill mode"); return; }
 174     ea_owned[k].exit_reason=reason;
 175     PrintFormat("A0 exit_request %s intent=%s reason=%s lots=%.8f equity=%.2f admission_cap=%.2f open_risk=%.2f reserved=%.2f day_reference=%.2f peak=%.2f",
 176        ea_pairs[k],ea_owned[k].id,reason,lots,AccountInfoDouble(ACCOUNT_EQUITY),ea_owned[k].admission_cap,ea_risk.OpenRisk(),ea_risk.ReservedRisk(),ea_risk.DayReference(),ea_risk.Peak());
 177     if(Command(r,z)) ea_owned[k].exit_order=z.order;
 178     else if(z.retcode==TRADE_RETCODE_TIMEOUT || z.retcode==TRADE_RETCODE_CONNECTION)
 179     { ea_owned[k].exit_order=z.order ? z.order : ULONG_MAX; Invalid("ambiguous exit"); }
 180  }
 181  void CancelResidual(int k,const string reason)
 182  {
 183     if(!ea_owned[k].order || !OrderSelect(ea_owned[k].order)) return;
 184     if(OrderGetInteger(ORDER_MAGIC)!=Magic || OrderGetString(ORDER_SYMBOL)!=feeds[k].mapped)
 185     { Invalid("residual ownership mismatch"); return; }
 186     MqlTradeRequest r={}; MqlTradeResult z={}; r.action=TRADE_ACTION_REMOVE;
 187     r.order=ea_owned[k].order; r.symbol=feeds[k].mapped;
 188     Print("A0 cancel_residual ",ea_pairs[k]," reason=",reason);
 189     Command(r,z); // Retain reservation until terminal evidence; service retries.
 190  }
 191  bool CashLoss(int k,double lots,double from,double stop,double &cash)
 192  {
 193     double pnl;
 194     if(!OrderCalcProfit(ea_owned[k].buy?ORDER_TYPE_BUY:ORDER_TYPE_SELL,feeds[k].mapped,lots,from,stop,pnl)) return false;
 195     cash=MathMax(0,-pnl+lots*(feeds[k].fee+feeds[k].slippage)); return MathIsValidNumber(cash);
 196  }
 197  bool ReadLedger(int k,SnrExecutionLedger &ledger,double &fees,datetime &last_exit,string &exit_reason)
 198  {
 199     fees=0; last_exit=0; exit_reason="";
 200     bool terminal=TerminalOrder(ea_owned[k].order);
 201     if(ea_owned[k].position_id==0 && terminal)
 202        ea_owned[k].position_id=(ulong)HistoryOrderGetInteger(ea_owned[k].order,ORDER_POSITION_ID);
 203     if(!ea_owned[k].position_id || !HistorySelectByPosition(ea_owned[k].position_id) ||
 204        !ledger.Reserve(ea_owned[k].terms) || !ledger.MarkSendAttempt()) return false;
 205     for(int i=0;i<HistoryDealsTotal();i++)
 206     {
 207        ulong d=HistoryDealGetTicket(i);
 208        if(!d || HistoryDealGetInteger(d,DEAL_MAGIC)!=Magic) return false;
 209        long kind=HistoryDealGetInteger(d,DEAL_ENTRY);
 210        if(kind!=DEAL_ENTRY_IN && kind!=DEAL_ENTRY_OUT) return false;
 211        SnrExecDeal deal={}; deal.id=d; deal.entry=kind==DEAL_ENTRY_IN;
 212        deal.units=(long)MathRound(HistoryDealGetDouble(d,DEAL_VOLUME)/ea_owned[k].terms.volume_unit);
 213        deal.price_points=HistoryDealGetDouble(d,DEAL_PRICE)/SymbolInfoDouble(feeds[k].mapped,SYMBOL_POINT);
 214        deal.gross=HistoryDealGetDouble(d,DEAL_PROFIT);
 215        double cost=HistoryDealGetDouble(d,DEAL_COMMISSION)+HistoryDealGetDouble(d,DEAL_FEE);
 216        fees+=cost; deal.fees=cost+HistoryDealGetDouble(d,DEAL_SWAP);
 217        if(!ledger.Deal(deal)) return false;
 218        if(!deal.entry)
 219        {
 220           last_exit=(datetime)HistoryDealGetInteger(d,DEAL_TIME);
 221           long utc; if(!NowUTC((long)last_exit*1000,utc)) return false;
 222           last_exit=(datetime)(utc/1000);
 223           ENUM_DEAL_REASON r=(ENUM_DEAL_REASON)HistoryDealGetInteger(d,DEAL_REASON);
 224           exit_reason=SnrExitReason(r,(ulong)HistoryDealGetInteger(d,DEAL_ORDER),ea_owned[k].exit_order,ea_owned[k].exit_reason,finalizing);
 225           if(last_exit>=ea_owned[k].boundary) Invalid("overnight violation "+ea_pairs[k]);
 226           if(exit_reason=="TEST_END_FORCED") Invalid("tester forced liquidation "+ea_pairs[k]);
 227        }
 228     }
 229     return !ledger.HasConflict() && (!terminal || ledger.TerminalEvidence(ledger.FilledUnits()));
 230  }
 231  void Finish(int k)
 232  {
 233     if(ea_owned[k].uncertain || !TerminalOrder(ea_owned[k].order)) return;
 234     if((ulong)HistoryOrderGetInteger(ea_owned[k].order,ORDER_POSITION_ID)==0)
 235     {
 236        if(HistoryOrderGetInteger(ea_owned[k].order,ORDER_STATE)==ORDER_STATE_FILLED) { Invalid("filled order missing position identity"); return; }
 237        if(!ea_risk.Reconcile(ea_pairs[k],ea_owned[k].id,0,0,0,true)) { Invalid("unfilled release failed"); return; }
 238        ZeroMemory(ea_owned[k]); return;
 239     }
 240     SnrExecutionLedger ledger; double fees,net_r; datetime last_exit; string reason;
 241     if(!ReadLedger(k,ledger,fees,last_exit,reason)) { Invalid("missing or inconsistent deal history"); return; }
 242     if(ledger.OccupiesSlot() || !ledger.NetR(net_r)) return;
 243     feeds[k].analytics.ConfirmFilledLineage(ea_owned[k].lineage,ea_owned[k].day);
 244     double lots=ledger.FilledUnits()*ea_owned[k].terms.volume_unit;
 245     if(MathAbs(-fees-lots*feeds[k].fee)>0.011*HistoryDealsTotal()) Invalid("tester commission differs from profile");
 246     closures[k].Observe(last_exit,true,true,false);
 247     if(closures[k].Overnight()>0) Invalid("overnight incident retained "+ea_pairs[k]);
 248     completed++; net_cash+=ledger.NetCash();
 249     PrintFormat("A0 closed %s intent=%s reason=%s planned_risk=%.2f net_ZAR=%.2f net_R=%.6f flatten_utc=%s exit_utc=%s",
 250        ea_pairs[k],ea_owned[k].id,reason,ledger.ExecutedBasis(),ledger.NetCash(),net_r,TimeToString(ea_owned[k].flatten),TimeToString(last_exit));
 251     if(!ea_risk.Reconcile(ea_pairs[k],ea_owned[k].id,0,0,0,true)) { Invalid("release failed"); return; }
 252     ZeroMemory(ea_owned[k]);
 253  }
 254  void Service(int k,long now)
 255  {
 256     ulong ticket;
 257     if(!PositionFor(k,ticket)) { Invalid("foreign or mixed position"); return; }
 258     if(StringLen(ea_owned[k].id)==0) return;
 259     if(now/1000>=ea_owned[k].flatten || fault || ea_risk.NeedsLiquidation()) CancelResidual(k,"EOD_OR_EMERGENCY");
 260     if(!ticket) { Finish(k); return; }
 261     string symbol=feeds[k].mapped;
 262     MqlTick t;
 263     if(!SymbolInfoTick(symbol,t)) { Invalid("no liquidation quote"); return; }
 264     double lots=PositionGetDouble(POSITION_VOLUME),fill=PositionGetDouble(POSITION_PRICE_OPEN);
 265     double sl=PositionGetDouble(POSITION_SL),tp=PositionGetDouble(POSITION_TP);
 266     feeds[k].analytics.ConfirmFilledLineage(ea_owned[k].lineage,ea_owned[k].day);
 267     double down,point=SymbolInfoDouble(symbol,SYMBOL_POINT),tick=SymbolInfoDouble(symbol,SYMBOL_TRADE_TICK_SIZE);
 268     SnrExecutionLedger ledger; double fees; datetime last_exit; string last_reason;
 269     bool priced=ReadLedger(k,ledger,fees,last_exit,last_reason) &&
 270        MathAbs(ledger.OpenUnits()*ea_owned[k].terms.volume_unit-lots)<1e-8 &&
 271        CashLoss(k,lots,ea_owned[k].buy?t.bid:t.ask,ea_owned[k].stop,down);
 272     if(!priced || MathAbs(sl-ea_owned[k].stop)>point*.1 || tp<=0) Invalid("position protection or valuation missing");
 273     if(priced && !ea_risk.Reconcile(ea_pairs[k],ea_owned[k].id,ledger.OpenRisk(),ledger.ReservedRisk(),down,false))
 274        Invalid("risk reconciliation failed");
 275     closures[k].Observe((datetime)(now/1000),false,true,
 276        ea_owned[k].exit_order!=0 && !TerminalOrder(ea_owned[k].exit_order));
 277     if(closures[k].Overnight()>0) Invalid("overnight violation "+symbol);
 278     string exit_reason="";
 279     if(now/1000>=ea_owned[k].flatten) exit_reason="EOD";
 280     else if(ea_risk.PeakLatched()) exit_reason="PEAK_BREAKER";
 281     else if(ea_risk.DailyLatched()) exit_reason="DAILY_LOSS";
 282     else if(ea_risk.NeedsLiquidation()) exit_reason="OVERDUE_PORTFOLIO";
 283     else if(fault) exit_reason="EXECUTION_FAULT";
 284     if(exit_reason!="") { ExitPosition(k,ticket,lots,t,exit_reason); return; }
 285     // The admission cap and conversion are frozen. Only actual fill price/quantity
 286     // changes can require reduction; later equity/FX drift never creates this exit.
 287     long cut=ledger.ReductionUnits(ea_owned[k].admission_cap,
 288        (long)MathRound(SymbolInfoDouble(symbol,SYMBOL_VOLUME_MIN)/ea_owned[k].terms.volume_unit),1);
 289     if(cut>0)
 290     { CancelResidual(k,"ADVERSE_FILL_RISK"); ExitPosition(k,ticket,cut*ea_owned[k].terms.volume_unit,t,"ADVERSE_FILL_RISK"); return; }
 291     double raw=fill+(ea_owned[k].buy?RewardToRisk:-RewardToRisk)*MathAbs(fill-sl);
 292     double target=(ea_owned[k].buy?MathCeil(raw/tick):MathFloor(raw/tick))*tick;
 293     if(MathAbs(tp-target)<=point*.1) return;
 294     if(MathAbs(tp-ea_owned[k].initial_tp)>point*.1) { Invalid("unexpected TP"); ExitPosition(k,ticket,lots,t,"TP_PROTECTION_FAULT"); return; }
 295     if(!ea_owned[k].mismatch_ms) ea_owned[k].mismatch_ms=now;
 296     if(now-ea_owned[k].mismatch_ms>=5000 || ea_owned[k].amend_attempts>=2)
 297     { Invalid("TP amendment expired"); ExitPosition(k,ticket,lots,t,"TP_PROTECTION_FAULT"); return; }
 298     MqlTradeRequest r={}; MqlTradeResult z={};
 299     r.action=TRADE_ACTION_SLTP; r.symbol=symbol; r.position=ticket; r.sl=sl; r.tp=target;
 300     ea_owned[k].amend_attempts++;
 301     if(!Command(r,z) && z.retcode!=TRADE_RETCODE_REQUOTE && z.retcode!=TRADE_RETCODE_PRICE_CHANGED)
 302     { Invalid("TP amendment unconfirmed"); ExitPosition(k,ticket,lots,t,"TP_PROTECTION_FAULT"); }
 303  }
 304  
 305  bool FlatSymbol(int k)
 306  {
 307     for(int i=0;i<PositionsTotal();i++)
 308        if(PositionGetTicket(i) && PositionGetString(POSITION_SYMBOL)==feeds[k].mapped) return false;
 309     for(int i=0;i<OrdersTotal();i++)
 310        if(OrderGetTicket(i) && OrderGetString(ORDER_SYMBOL)==feeds[k].mapped) return false;
 311     return StringLen(ea_owned[k].id)==0;
 312  }
 313  void Submit(int k,MqlTick &quote,SnrSessionResult &session,long day)
 314  {
 315     SnrSignal signal=feeds[k].signal;
 316     string symbol=feeds[k].mapped,reason;
 317     if(!FlatSymbol(k) || fault || !ea_risk.Ready()) { Print("A0 rejected ",symbol," OWNERSHIP_FAULT_OR_CAPITAL_STATE"); return; }
 318     MqlTick fresh;
 319     if(!SymbolInfoTick(symbol,fresh) || fresh.bid!=quote.bid || fresh.ask!=quote.ask) { Print("A0 rejected ",symbol," QUOTE_MISSING_OR_CHANGED"); return; }
 320     SnrSizingInput p={};
 321     p.buy=signal.zone.support;
 322     p.point=SymbolInfoDouble(symbol,SYMBOL_POINT);
 323     double step=SymbolInfoDouble(symbol,SYMBOL_VOLUME_STEP);
 324     if(p.point<=0 || step<=0) { Print("A0 rejected ",symbol," INVALID_SYMBOL_GRID"); return; }
 325     p.bid_points=(long)MathRound(fresh.bid/p.point); p.ask_points=(long)MathRound(fresh.ask/p.point);
 326     p.tick_points=(long)MathRound(SymbolInfoDouble(symbol,SYMBOL_TRADE_TICK_SIZE)/p.point);
 327     p.stops_level_points=SymbolInfoInteger(symbol,SYMBOL_TRADE_STOPS_LEVEL);
 328     p.zone_low_points=signal.zone.lower/p.point; p.zone_high_points=signal.zone.upper/p.point;
 329     p.atr_points=signal.confirmation_atr/p.point; p.equity=AccountInfoDouble(ACCOUNT_EQUITY);
 330     p.volume_unit=step; p.step_units=1;
 331     p.min_units=(long)MathCeil(SymbolInfoDouble(symbol,SYMBOL_VOLUME_MIN)/step);
 332     p.max_units=(long)MathFloor(SymbolInfoDouble(symbol,SYMBOL_VOLUME_MAX)/step);
 333     p.commission_per_lot=feeds[k].fee; p.adverse_slippage_per_lot=feeds[k].slippage;
 334     p.free_margin=AccountInfoDouble(ACCOUNT_MARGIN_FREE);
 335     ENUM_ORDER_TYPE side=p.buy?ORDER_TYPE_BUY:ORDER_TYPE_SELL;
 336     double entry=p.buy?fresh.ask:fresh.bid,raw=p.buy?signal.zone.lower-.5*signal.confirmation_atr:
 337           signal.zone.upper+.5*signal.confirmation_atr+fresh.ask-fresh.bid;
 338     long stop;
 339     if(!SnrOutwardPoints(raw/p.point,p.tick_points,!p.buy,stop)) { Print("A0 rejected ",symbol," INVALID_STOP_GRID"); return; }
 340     double pnl;
 341     if(!OrderCalcProfit(side,symbol,1,entry,stop*p.point,pnl) || pnl>=0 ||
 342        !OrderCalcMargin(side,symbol,1,entry,p.margin_per_lot)) { Print("A0 rejected ",symbol," VALUATION_OR_MARGIN_UNAVAILABLE"); return; }
 343     p.cash_per_price_unit_per_lot=-pnl/MathAbs(entry-stop*p.point);
 344     SnrSizedTrade sized;
 345     if(!SnrSizePlan(p,sized,RewardToRisk,MaxSpreadToStopRatio,StopLossATRBuffer)) { Print("A0 rejected ",symbol," ",sized.reason); return; }
 346     MqlTradeRequest request={}; MqlTradeResult result={}; MqlTradeCheckResult check={};
 347     request.action=TRADE_ACTION_DEAL; request.symbol=symbol; request.magic=(ulong)Magic;
 348     request.type=side; request.volume=sized.lots; request.price=entry;
 349     request.sl=sized.stop_points*p.point; request.tp=sized.target_points*p.point;
 350     request.deviation=(ulong)DeviationPoints;
 351     if(!FillMode(symbol,request.type_filling)) { Print("A0 rejected ",symbol," UNSUPPORTED_FILL_MODE"); return; }
 352     if(!OrderCheck(request,check) || (check.retcode!=0 && check.retcode!=TRADE_RETCODE_DONE))
 353     { PrintFormat("A0 rejected %s PREFLIGHT retcode=%u %s",symbol,check.retcode,check.comment); return; }
 354     long current;
 355     if(!NowUTC((long)TimeCurrent()*1000,current) || current-(long)signal.scheduled_close*1000>60000 ||
 356        current/1000>=session.cutoff_utc) { Print("A0 rejected ",symbol," CLOCK_OR_DEADLINE"); return; }
 357     string id=ea_pairs[k]+"-"+IntegerToString(signal.scheduled_close);
 358     closures[k].Reset();
 359     if(!closures[k].Arm(session)) { Print("A0 rejected ",symbol," INVALID_CLOSURE_SCHEDULE"); return; }
 360     if(!ea_risk.Reserve(ea_pairs[k],p.buy,id,sized.planned_loss,reason)) { Print("A0 rejected ",symbol," ",reason); return; }
 361     ea_owned[k].id=id; ea_owned[k].lineage=signal.zone.id; ea_owned[k].buy=p.buy; ea_owned[k].day=day;
 362     ea_owned[k].stop=request.sl; ea_owned[k].initial_tp=request.tp; ea_owned[k].requested=sized.lots;
 363     ea_owned[k].risk_per_lot=sized.planned_loss/sized.lots; ea_owned[k].flatten=session.flatten_utc;
 364     ea_owned[k].boundary=session.boundary_utc;
 365     ea_owned[k].admission_cap=0.005*p.equity;
 366     SnrExecTerms terms={}; terms.fingerprint=id; terms.buy=p.buy;
 367     terms.requested_units=sized.volume_units; terms.volume_unit=step;
 368     terms.stop_points=sized.stop_points; terms.provisional_tp=sized.target_points; terms.tick_points=p.tick_points;
 369     terms.planned_loss_per_lot=ea_owned[k].risk_per_lot;
 370     terms.point_cash_per_lot=p.cash_per_price_unit_per_lot*p.point;
 371     terms.fill_cost_per_lot=feeds[k].fee+feeds[k].slippage; ea_owned[k].terms=terms;
 372     PrintFormat("A0 admission %s intent=%s planned_risk=%.2f cap=%.2f equity=%.2f flatten_utc=%s boundary_utc=%s",
 373        symbol,id,sized.planned_loss,ea_owned[k].admission_cap,p.equity,TimeToString(session.flatten_utc),TimeToString(session.boundary_utc));
 374     ea_owned[k].uncertain=true;
 375     bool accepted=Command(request,result);
 376     ea_owned[k].order=result.order;
 377     if(accepted && result.order>0) ea_owned[k].uncertain=false;
 378     else { Invalid("entry outcome requires reconciliation"); }
 379  }
 380  bool pumping=false;
 381  datetime last_service_utc=0;
 382  bool clock_paused=false;
 383  void Pump(bool allow_entries)
 384  {
 385     if(pumping) return;
 386     pumping=true;
 387     long now;
 388     datetime stamp=TimeTradeServer(),mapped,lower,upper;
 389     bool uncertain=SnrConvertTime(ea_server,stamp,true,mapped)!=SNR_TIME_OK;
 390     if(uncertain)
 391     {
 392        bool closed=MQLInfoInteger(MQL_TESTER) && SnrTransitionBounds(ea_server,stamp,lower,upper);
 393        for(int k=0;k<7 && closed;k++) closed=feeds[k].ClosedBetween(lower,upper,ea_ny);
 394        if(!closed || !SnrSafetyClock(lower,upper,last_service_utc,mapped))
 395        { Invalid("unmapped tester clock"); pumping=false; return; }
 396        allow_entries=false;
 397        if(!clock_paused) Print("A0 clock: closed-calendar DST uncertainty; entries suspended, safety servicing retained");
 398     }
 399     else if(mapped<last_service_utc)
 400     { Invalid("backward tester clock"); pumping=false; return; }
 401     if(clock_paused && !uncertain) Print("A0 clock: unique UTC restored; entry processing resumed");
 402     clock_paused=uncertain;
 403     last_service_utc=mapped;
 404     now=(long)mapped*1000;
 405     datetime utc=(datetime)(now/1000),local,boundary;
 406     if(SnrConvertTime(ea_ny,utc,false,local)!=SNR_TIME_OK) { pumping=false; return; }
 407     datetime civil=local-local%86400+17*3600;
 408     if(local<civil) civil-=86400;
 409     if(SnrConvertTime(ea_ny,civil,true,boundary)!=SNR_TIME_OK) { Invalid("missing day boundary"); pumping=false; return; }
 410     bool overdue=false;
 411     for(int k=0;k<7;k++) if(StringLen(ea_owned[k].id)>0 && utc>=ea_owned[k].flatten) overdue=true;
 412     ea_risk.Observe(now,(long)boundary*1000,AccountInfoDouble(ACCOUNT_EQUITY),true,
 413                  PositionsTotal()==0 && OrdersTotal()==0,overdue,false);
 414     if(utc>=EndUTC && (PositionsTotal()>0 || OrdersTotal()>0 || ea_risk.Slots()>0)) Invalid("unfinished exposure at configured test boundary");
 415     for(int k=0;k<7;k++) Service(k,now);
 416     bool drift=ea_risk.Drifted();
 417     if(drift!=drift_logged)
 418     {
 419        PrintFormat("A0 portfolio_drift active=%s equity=%.2f initial_risk=%.2f reserved=%.2f",drift?"true":"false",
 420           AccountInfoDouble(ACCOUNT_EQUITY),ea_risk.OpenRisk(),ea_risk.ReservedRisk());
 421        drift_logged=drift;
 422     }
 423     if(!allow_entries || fault) { pumping=false; return; }
 424     SnrObservation rows[7]; ZeroMemory(rows);
 425     MqlTick quotes[7]; SnrSessionResult sessions[7];
 426     for(int k=0;k<7;k++)
 427     {
 428        string why;
 429        if(!feeds[k].Advance(utc,(long)boundary,ea_server,why)) { Invalid("history "+ea_pairs[k]+" "+why); break; }
 430        if(!SymbolInfoTick(feeds[k].mapped,quotes[k])) continue;
 431        long tick;
 432        if(!NowUTC(quotes[k].time_msc,tick)) continue;
 433        rows[k].candidate=utc>=ScoreFromUTC && feeds[k].signal.reason=="A0_CANDIDATE";
 434        rows[k].close_ms=(long)feeds[k].signal.scheduled_close*1000;
 435        rows[k].tick_ms=tick; rows[k].receipt_ms=now; rows[k].now_ms=now;
 436        rows[k].new_tick=quotes[k].time_msc>prior_tick[k]; rows[k].continuity=true;
 437        rows[k].exact_close_proven=false;
 438        SnrSessionResult close_session;
 439        rows[k].close_session_ok=feeds[k].Session(feeds[k].signal.scheduled_close,ea_london,ea_ny,close_session) && close_session.eligible;
 440        rows[k].send_session_ok=feeds[k].Session(utc,ea_london,ea_ny,sessions[k]) && sessions[k].eligible;
 441        rows[k].version_ok=feeds[k].analytics.VersionAtSubmission(feeds[k].signal.zone.id,feeds[k].signal.zone.version)=="ACTIVE";
 442        rows[k].owned_clear=FlatSymbol(k); rows[k].can_trade=true;
 443        rows[k].bid=1; rows[k].ask=2; rows[k].preflight_bid=1; rows[k].preflight_ask=2;
 444        prior_tick[k]=quotes[k].time_msc;
 445     }
 446     SnrAdmission decisions[];
 447     if(!fault && admission.Seal(rows,FreshnessMs,999,decisions))
 448        for(int i=0;i<ArraySize(decisions);i++)
 449        {
 450           int k=decisions[i].rank;
 451           Print("A0 decision ",ea_pairs[k]," ",decisions[i].reason);
 452           if(decisions[i].reason=="QUOTE_ORDER_UNKNOWN")
 453              PrintFormat("A0 quote_order %s close_ms=%I64d tick_ms=%I64d receipt_ms=%I64d exact_close_proven=false",
 454                 ea_pairs[k],rows[k].close_ms,rows[k].tick_ms,rows[k].receipt_ms);
 455           if(decisions[i].reason=="OBSERVATION_ACCEPTED") Submit(k,quotes[k],sessions[k],(long)boundary);
 456        }
 457     pumping=false;
 458  }
 459  void OnTick() { Pump(true); }
 460  void OnTimer() { Pump(true); }
 461  void OnTradeTransaction(const MqlTradeTransaction &transaction,const MqlTradeRequest &request,const MqlTradeResult &result)
 462  { Pump(false); }
 463  void OnDeinit(const int reason)
 464  {
 465     EventKillTimer();
 466     Print("A0 result classification=",ExploratoryMode ? "EXPLORATORY_UNVERIFIED" : "STRICT");
 467     PrintFormat("A0 stopped reason=%d valid=%s completed=%d net_ZAR=%.2f",reason,valid?"true":"false",completed,net_cash);
 468  }
 469  double OnTester()
 470  {
 471     Print("A0 tester result classification=",ExploratoryMode ? "EXPLORATORY_UNVERIFIED" : "STRICT");
 472     finalizing=true;
 473     for(int k=0;k<7;k++)
 474     {
 475        ulong ticket;
 476        if(!PositionFor(k,ticket)) { Invalid("end ownership unknown"); continue; }
 477        if(ticket) Invalid("unfinished position at test end");
 478        else if(StringLen(ea_owned[k].id)>0) Finish(k);
 479     }
 480     if(PositionsTotal()>0 || OrdersTotal()>0 || ea_risk.Slots()>0) Invalid("unfinished exposure at test end");
 481     return valid ? net_cash : -DBL_MAX;
 482  }
~~~~

## MQL5/Include/SnR/Admission.mqh

~~~~text
   1  #ifndef SNR_ADMISSION_MQH
   2  #define SNR_ADMISSION_MQH
   3  // One sealed row per canonical pair per poll. All times are mapped UTC ms.
   4  // Clock precision/freshness are verified run inputs. A silent row is revisited
   5  // only until the absolute deadline. Consuming a row exhausts that signal.
   6  struct SnrObservation
   7  {
   8     long close_ms,tick_ms,receipt_ms,now_ms;
   9     bool candidate,new_tick,missed_tick,replayed,exact_close_proven,continuity;
  10     bool close_session_ok,send_session_ok,version_ok,can_trade,owned_clear;
  11     long bid,ask,preflight_bid,preflight_ask;
  12  };
  13  struct SnrAdmission
  14  {
  15     int rank;
  16     long close_ms;
  17     string reason;
  18  };
  19  class CSnrAdmission
  20  {
  21  private:
  22     long consumed[7];
  23  public:
  24     CSnrAdmission(void) { ArrayInitialize(consumed,0); }
  25     long Watermark(const int rank) const { return rank>=0 && rank<7 ? consumed[rank] : -1; }
  26     bool Restore(const long &marks[])
  27     {
  28        if(ArraySize(marks)!=7) return false;
  29        for(int i=0;i<7;i++) if(marks[i]<consumed[i]) return false;
  30        for(int i=0;i<7;i++) consumed[i]=marks[i];
  31        return true;
  32     }
  33     bool Seal(const SnrObservation &rows[],const long freshness_ms,const long precision_ms,
  34               SnrAdmission &result[])
  35     {
  36        ArrayFree(result);
  37        if(ArraySize(rows)!=7 || freshness_ms<0 || precision_ms<0) return false;
  38        for(int i=0;i<7;i++)
  39           if(rows[i].candidate && (rows[i].close_ms<=0 || rows[i].now_ms<rows[i].close_ms)) return false;
  40        if(ArrayResize(result,7)!=7) return false;
  41        int count=0;
  42        for(int i=0;i<7;i++)
  43        {
  44           SnrObservation r=rows[i];
  45           if(!r.candidate || r.close_ms<=consumed[i]) continue;
  46           string reason="OBSERVATION_ACCEPTED";
  47           if(!r.close_session_ok || !r.send_session_ok) reason="SESSION_CLOSED";
  48           else if(r.now_ms-r.close_ms>60000) reason="DEADLINE";
  49           else if(r.replayed || r.missed_tick || !r.continuity) reason="MISSED_OR_REPLAYED";
  50           else if(!r.new_tick) continue;
  51           else if(r.tick_ms<r.close_ms || (r.tick_ms==r.close_ms && !r.exact_close_proven))
  52              reason="QUOTE_ORDER_UNKNOWN";
  53           else if(r.receipt_ms<r.close_ms || r.receipt_ms>r.now_ms ||
  54                   r.tick_ms-r.receipt_ms>precision_ms || r.now_ms-r.tick_ms>freshness_ms)
  55              reason="STALE_OR_UNVERIFIED_QUOTE";
  56           else if(r.bid<=0 || r.ask<r.bid || r.preflight_bid!=r.bid || r.preflight_ask!=r.ask)
  57              reason="QUOTE_CHANGED_OR_INVALID";
  58           else if(!r.version_ok) reason="VERSION_CHANGED";
  59           else if(!r.owned_clear || !r.can_trade) reason="OWNERSHIP_OR_PERMISSION";
  60           int j=count;
  61           while(j>0 && result[j-1].close_ms>r.close_ms) { result[j]=result[j-1]; j--; }
  62           result[j].rank=i; result[j].close_ms=r.close_ms; result[j].reason=reason; count++;
  63           consumed[i]=r.close_ms;
  64        }
  65        return ArrayResize(result,count)==count;
  66     }
  67  };
  68  #endif
~~~~

## MQL5/Include/SnR/Analytics.mqh

~~~~text
   1  #ifndef SNR_ANALYTICS_MQH
   2  #define SNR_ANALYTICS_MQH
   3  #include "SignalA0.mqh"
   4  #include "MarketData.mqh"
   5  
   6  // Continuous, synchronized synthetic bid series with a common verified origin.
   7  // A broker adapter must establish actual session boundaries before using a bar.
   8  class CSnrAnalytics
   9  {
  10  private:
  11     SnrFrame m15,h1,h4;
  12     CSnrZoneBook hourly,context;
  13     SnrFrameClose h1_close,h4_close;
  14     SnrZoneView opening[],opening_h4[];
  15     datetime origin,next_open;
  16     double previous;
  17     bool ready;
  18     string symbol;
  19  
  20     bool AdvanceBook(SnrFrame &frame,CSnrZoneBook &book,const MqlRates &bar,
  21                      const datetime end,const bool gap,SnrFrameClose &out)
  22     {
  23        if(!frame.Advance(bar,end,gap,out) || !out.advanced) return false;
  24        double lowest=0,highest=0;
  25        if(out.atr_valid && (out.pivot_high || out.pivot_low) &&
  26           !frame.RecentRange(out.pivot_index,out.index,lowest,highest)) return false;
  27        return book.ApplyClose(out,bar.close,lowest,highest);
  28     }
  29  
  30  public:
  31     SnrTrendAlignment alignment;
  32     CSnrAnalytics(void) { ready=false; alignment=SNR_ALIGN_STRICT; }
  33     bool Init(const string pair,const datetime start,const double predecessor)
  34     {
  35        ready=false;
  36        origin=start; next_open=start; previous=predecessor; symbol=pair;
  37        ArrayFree(opening); ArrayFree(opening_h4);
  38        ZeroMemory(h1_close); ZeroMemory(h4_close);
  39        if(!m15.Init(pair,PERIOD_M15,start,predecessor) ||
  40           !h1.Init(pair,PERIOD_H1,start,predecessor) ||
  41           !h4.Init(pair,PERIOD_H4,start,predecessor)) return false;
  42        if(!hourly.Init(pair,PERIOD_H1) || !context.Init(pair,PERIOD_H4)) return false;
  43        ready=true;
  44        return true;
  45     }
  46  
  47     bool ConfirmFilledLineage(const string id,const long day) { return ready && hourly.Lock(id,day); }
  48     string VersionAtSubmission(const string id,const int version) const
  49     { return ready ? hourly.Status(id,version) : "REPLAY_REQUIRED"; }
  50  
  51     bool Advance(const MqlRates &bar,const datetime as_of,const long day,
  52                  const bool has_h1,const MqlRates &hour,const bool has_h4,
  53                  const MqlRates &four,SnrSignal &decision)
  54     {
  55        long elapsed=(long)(bar.time-origin)+900;
  56        return AdvanceBoundary(bar,as_of,day,has_h1,hour,has_h4,four,
  57                               elapsed%3600==0,elapsed%14400==0,false,false,false,decision);
  58     }
  59  
  60     // Delivered UTC bars must have passed the corresponding series' Normalize or ReadClosed.
  61     bool AdvanceScheduled(const CSnrMarketSeries &quarters,const CSnrMarketSeries &hours,
  62                           const CSnrMarketSeries &fours,const MqlRates &bar,const datetime as_of,const long day,
  63                           const bool has_h1,const MqlRates &hour,const bool has_h4,
  64                           const MqlRates &four,SnrSignal &decision)
  65     {
  66        bool due15,due1,due4,gap15,gap1,gap4;
  67        const datetime end=bar.time+900;
  68        if(quarters.Timeframe()!=PERIOD_M15 || hours.Timeframe()!=PERIOD_H1 || fours.Timeframe()!=PERIOD_H4 ||
  69           quarters.SymbolKey()!=symbol || hours.SymbolKey()!=symbol || fours.SymbolKey()!=symbol ||
  70           !quarters.NextDue(m15.Count(),end,due15,gap15) || !due15 ||
  71           !hours.NextDue(h1.Count(),end,due1,gap1) || !fours.NextDue(h4.Count(),end,due4,gap4))
  72        {
  73           ZeroMemory(decision); decision.symbol=symbol; decision.scheduled_close=end;
  74           decision.reason="SCHEDULE_MISMATCH"; return false;
  75        }
  76        return AdvanceBoundary(bar,as_of,day,has_h1,hour,has_h4,four,due1,due4,gap15,gap1,gap4,decision);
  77     }
  78  
  79     // A higher-frame close need not coincide with an observed M15 candle.
  80     // Advance only scheduled, normalized closed bars; generate no entry signal.
  81     bool AdvanceHigherScheduled(const CSnrMarketSeries &hours,const CSnrMarketSeries &fours,
  82                                 const datetime end,const bool has_h1,const MqlRates &hour,
  83                                 const bool has_h4,const MqlRates &four,string &reason)
  84     {
  85        bool due1,due4,gap1,gap4;
  86        if(!ready || end<next_open || hours.SymbolKey()!=symbol || fours.SymbolKey()!=symbol ||
  87           !hours.NextDue(h1.Count(),end,due1,gap1) || !fours.NextDue(h4.Count(),end,due4,gap4) ||
  88           has_h1!=due1 || has_h4!=due4 || (!due1 && !due4) ||
  89           (has_h1 && hour.time+3600!=end) || (has_h4 && four.time+14400!=end))
  90        { reason="HIGHER_SCHEDULE_MISMATCH"; return false; }
  91        ready=false;
  92        if((has_h4 && !AdvanceBook(h4,context,four,end,gap4,h4_close)) ||
  93           (has_h1 && !AdvanceBook(h1,hourly,hour,end,gap1,h1_close)) ||
  94           !hourly.Snapshot(opening) || !context.Snapshot(opening_h4))
  95        { reason="HIGHER_BOUNDARY_REPLAY_REQUIRED"; return false; }
  96        ready=true; return true;
  97     }
  98  
  99  private:
 100     bool AdvanceBoundary(const MqlRates &bar,const datetime as_of,const long day,
 101                  const bool has_h1,const MqlRates &hour,const bool has_h4,const MqlRates &four,
 102                  const bool due1,const bool due4,const bool gap15,const bool gap1,const bool gap4,
 103                  SnrSignal &decision)
 104     {
 105        ZeroMemory(decision);
 106        decision.symbol=symbol;
 107        if(!ready) { decision.reason="REPLAY_REQUIRED"; return false; }
 108        if(bar.time<next_open) { decision.reason="ALREADY_PROCESSED"; return false; }
 109        if((bar.time>next_open)!=gap15 || bar.time>SNR_MAX_DATETIME-900)
 110        { decision.reason="MISSING_OR_INVALID_TIME"; return false; }
 111        datetime end=bar.time+900;
 112        decision.scheduled_close=end;
 113        if(as_of<end) { decision.reason="FORMING_BAR"; return false; }
 114        if(has_h1!=due1 || has_h4!=due4 ||
 115           (has_h1 && hour.time!=end-3600) || (has_h4 && four.time!=end-14400))
 116        { decision.reason="UNVERIFIED_HTF_BOUNDARY"; return false; }
 117        // Partial internal advancement requires a clean replay before another call.
 118        ready=false;
 119        SnrFrameClose current;
 120        if(!m15.Advance(bar,end,gap15,current) || !current.advanced)
 121        { decision.reason=current.reason; return false; }
 122        if(!hourly.Observe(end,previous,bar.high,bar.low,bar.close) ||
 123           !context.Observe(end,previous,bar.high,bar.low,bar.close) ||
 124           (has_h4 && !AdvanceBook(h4,context,four,end,gap4,h4_close)) ||
 125           (has_h1 && !AdvanceBook(h1,hourly,hour,end,gap1,h1_close)))
 126        { decision.reason="BOUNDARY_REPLAY_REQUIRED"; return false; }
 127        decision.confirmation_atr=current.atr;
 128        decision.trend_h4=h4_close.trend; decision.trend_h1=h1_close.trend;
 129        if(!current.warm || !h4_close.warm || !h1_close.warm)
 130           decision.reason="WARMUP";
 131        else
 132           SnrEvaluateSignal(h4_close.trend,h1_close.trend,bar,previous,opening,hourly,day,decision,alignment);
 133        SnrH4Context(opening_h4,bar.close,decision);
 134        if(!hourly.Snapshot(opening) || !context.Snapshot(opening_h4))
 135        { decision.reason="SNAPSHOT_FAILED"; return false; }
 136        previous=bar.close; next_open=end; ready=true;
 137        return true;
 138     }
 139  };
 140  #endif
~~~~

## MQL5/Include/SnR/Clock.mqh

~~~~text
   1  #ifndef SNR_CLOCK_MQH
   2  #define SNR_CLOCK_MQH
   3  #include "Types.mqh"
   4  
   5  enum SnrTimeStatus
   6  {
   7     SNR_TIME_OK, SNR_TIME_NO_COVERAGE, SNR_TIME_AMBIGUOUS, SNR_TIME_INVALID
   8  };
   9  
  10  // Gaps are permitted and produce NO_COVERAGE. UTC overlaps are invalid.
  11  bool SnrValidIntervals(const SnrOffsetInterval &rows[])
  12  {
  13     if(ArraySize(rows)==0) return false;
  14     for(int i=0;i<ArraySize(rows);i++)
  15     {
  16        if(rows[i].from_utc<0 || rows[i].until_utc<=rows[i].from_utc ||
  17           rows[i].until_utc>SNR_MAX_DATETIME ||
  18           rows[i].offset_seconds<=-86400 || rows[i].offset_seconds>=86400) return false;
  19        if(i>0 && rows[i].from_utc<rows[i-1].until_utc) return false;
  20     }
  21     return true;
  22  }
  23  
  24  SnrTimeStatus SnrConvertTime(const SnrOffsetInterval &rows[],const datetime stamp,
  25                               const bool local_to_utc,datetime &converted)
  26  {
  27     converted=0;
  28     if(!SnrValidIntervals(rows) || stamp<0 || stamp>SNR_MAX_DATETIME)
  29        return SNR_TIME_INVALID;
  30     bool found=false;
  31     datetime result=0;
  32     for(int i=0;i<ArraySize(rows);i++)
  33     {
  34        long utc=(long)stamp;
  35        if(local_to_utc) utc-=rows[i].offset_seconds;
  36        if(utc<(long)rows[i].from_utc || utc>=(long)rows[i].until_utc) continue;
  37        if(found) return SNR_TIME_AMBIGUOUS;
  38        long value=local_to_utc ? utc : utc+rows[i].offset_seconds;
  39        if(value<0 || value>(long)SNR_MAX_DATETIME) return SNR_TIME_INVALID;
  40        result=(datetime)value;
  41        found=true;
  42     }
  43     if(!found) return SNR_TIME_NO_COVERAGE;
  44     converted=result;
  45     return SNR_TIME_OK;
  46  }
  47  // Only adjacent, continuous UTC intervals can explain a local DST gap/fold.
  48  // Bounds are for safety servicing, never market-data or entry timestamps.
  49  bool SnrTransitionBounds(const SnrOffsetInterval &rows[],datetime stamp,datetime &lower,datetime &upper)
  50  {
  51     lower=0; upper=0;
  52     datetime ignored;
  53     SnrTimeStatus status=SnrConvertTime(rows,stamp,true,ignored);
  54     if(status!=SNR_TIME_NO_COVERAGE && status!=SNR_TIME_AMBIGUOUS) return false;
  55     for(int i=1;i<ArraySize(rows);i++)
  56     {
  57        if(rows[i-1].until_utc!=rows[i].from_utc) continue;
  58        int a=rows[i-1].offset_seconds,b=rows[i].offset_seconds;
  59        if(MathAbs(a-b)!=3600) continue;
  60        long transition=(long)rows[i].from_utc;
  61        long lo=transition+(long)MathMin(a,b),hi=transition+(long)MathMax(a,b);
  62        if((long)stamp<lo || (long)stamp>=hi) continue;
  63        lower=(datetime)((long)stamp-(long)MathMax(a,b));
  64        upper=(datetime)((long)stamp-(long)MathMin(a,b));
  65        return true;
  66     }
  67     return false;
  68  }
  69  bool SnrSafetyClock(datetime lower,datetime upper,datetime previous,datetime &now)
  70  {
  71     if(lower<=0 || upper<lower || previous>upper) return false;
  72     now=previous>lower ? previous : lower;
  73     return true;
  74  }
  75  #endif
~~~~

## MQL5/Include/SnR/Config.mqh

~~~~text
   1  #ifndef SNR_CONFIG_MQH
   2  #define SNR_CONFIG_MQH
   3  #include "Types.mqh"
   4  
   5  bool SnrId(const string value)
   6  {
   7     int n=StringLen(value);
   8     if(n<1 || n>64) return false;
   9     for(int i=0;i<n;i++)
  10     {
  11        ushort c=StringGetCharacter(value,i);
  12        if(!((c>='A' && c<='Z') || (c>='a' && c<='z') ||
  13             (c>='0' && c<='9') || c=='_' || c=='-')) return false;
  14     }
  15     return true;
  16  }
  17  
  18  bool SnrDigest(const string value)
  19  {
  20     if(StringLen(value)!=64) return false;
  21     for(int i=0;i<64;i++)
  22     {
  23        ushort c=StringGetCharacter(value,i);
  24        if(!((c>='0' && c<='9') || (c>='A' && c<='F'))) return false;
  25     }
  26     return true;
  27  }
  28  
  29  // Canonical digests are uppercase SHA-256 over UTF-8 without a trailing NUL.
  30  bool SnrUtf8(const string value,uchar &bytes[])
  31  {
  32     int n=StringToCharArray(value,bytes,0,WHOLE_ARRAY,CP_UTF8);
  33     if(n<=1 || ArrayResize(bytes,n-1)!=n-1) return false;
  34     return CharArrayToString(bytes,0,n-1,CP_UTF8)==value;
  35  }
  36  
  37  string SnrHash(const string value)
  38  {
  39     uchar bytes[],key[],digest[];
  40     if(!SnrUtf8(value,bytes) || CryptEncode(CRYPT_HASH_SHA256,bytes,key,digest)!=32)
  41        return "";
  42     string hex="";
  43     for(int i=0;i<32;i++) hex+=StringFormat("%02X",digest[i]);
  44     return hex;
  45  }
  46  
  47  bool SnrConfigHash(const SnrConfig &cfg,string &hash,string &error)
  48  {
  49     hash="";
  50     error="";
  51     if(cfg.profile!="synthetic" || !SnrId(cfg.run_id) || ArraySize(cfg.series_ids)==0)
  52     {
  53        error="Invalid synthetic profile, run ID or empty series list";
  54        return false;
  55     }
  56     string canonical="config/1\n"+cfg.profile+"\n"+cfg.run_id;
  57     for(int i=0;i<ArraySize(cfg.series_ids);i++)
  58     {
  59        if(!SnrId(cfg.series_ids[i])) { error="Invalid series ID"; return false; }
  60        for(int j=0;j<i;j++)
  61           if(cfg.series_ids[i]==cfg.series_ids[j]) { error="Duplicate series"; return false; }
  62        canonical+="\n"+cfg.series_ids[i];
  63     }
  64     hash=SnrHash(canonical);
  65     if(hash=="") error="Unable to hash configuration";
  66     return hash!="";
  67  }
  68  
  69  // Inputs are actual content fingerprints supplied by the calling data reader.
  70  bool SnrValidateManifest(const SnrConfig &cfg,const SnrManifest &m,
  71                           const string source,const string input_hash,const string calendar,
  72                           string &identity,string &error)
  73  {
  74     identity="";
  75     string config_hash;
  76     if(!SnrConfigHash(cfg,config_hash,error)) return false;
  77     if(m.schema!=1 || m.revision!="P51-R1" || m.config_sha256!=config_hash ||
  78        !SnrDigest(source) || !SnrDigest(input_hash) || !SnrDigest(calendar) ||
  79        m.source_sha256!=source || m.input_sha256!=input_hash || m.calendar_sha256!=calendar ||
  80        m.coverage_from<0 || m.coverage_until<=m.coverage_from ||
  81        m.coverage_until>SNR_MAX_DATETIME)
  82     {
  83        error="Manifest schema, identity, coverage or evidence mismatch";
  84        return false;
  85     }
  86     identity=SnrHash("manifest/1\n"+m.revision+"\n"+config_hash+"\n"+source+
  87                      "\n"+input_hash+"\n"+calendar+"\n"+IntegerToString((long)m.coverage_from)+
  88                      "\n"+IntegerToString((long)m.coverage_until));
  89     if(identity=="") error="Unable to hash manifest";
  90     return identity!="";
  91  }
  92  #endif
~~~~

## MQL5/Include/SnR/Execution.mqh

~~~~text
   1  #ifndef SNR_EXECUTION_MQH
   2  #define SNR_EXECUTION_MQH
   3  #include "Sizing.mqh"
   4  
   5  string SnrExitReason(const ENUM_DEAL_REASON broker_reason,const ulong deal_order,
   6                       const ulong requested_exit_order,const string requested_reason,const bool at_test_end)
   7  {
   8     if(broker_reason==DEAL_REASON_SL) return "SL";
   9     if(broker_reason==DEAL_REASON_TP) return "TP";
  10     if(deal_order==requested_exit_order && requested_exit_order>0 && requested_reason!="") return requested_reason;
  11     return at_test_end ? "TEST_END_FORCED" : EnumToString(broker_reason);
  12  }
  13  
  14  // One instance belongs to one durable, owned entry intent. Rebuild by
  15  // replaying the bound journal before inspecting any broker observations.
  16  struct SnrExecTerms
  17  {
  18     string fingerprint;
  19     bool buy;
  20     long requested_units,stop_points,tick_points,provisional_tp;
  21     double volume_unit,planned_loss_per_lot,point_cash_per_lot,fill_cost_per_lot;
  22  };
  23  
  24  struct SnrExecDeal
  25  {
  26     ulong id;
  27     bool entry;
  28     long units;
  29     double price_points,gross,fees;  // signed broker cash flows, fees usually negative
  30  };
  31  
  32  class SnrExecutionLedger
  33  {
  34  private:
  35     SnrExecTerms m_terms;
  36     SnrExecDeal m_deals[];
  37     bool m_bound,m_sent,m_conflict,m_terminal;
  38     long m_filled,m_open,m_expected;
  39     double m_average,m_residual_rate,m_cash;
  40  
  41  public:
  42     SnrExecutionLedger()
  43     {
  44        m_bound=false; m_sent=false; m_conflict=false; m_terminal=false;
  45        m_filled=0; m_open=0; m_expected=-1; m_average=0; m_residual_rate=0; m_cash=0;
  46        ZeroMemory(m_terms);
  47     }
  48     bool Reserve(const SnrExecTerms &t)
  49     {
  50        if(m_bound || t.fingerprint=="" || t.requested_units<=0 || t.requested_units>SNR_MAX_POINTS ||
  51           t.stop_points<=0 || t.tick_points<=0 || t.stop_points%t.tick_points!=0 ||
  52           t.provisional_tp<=0 || t.provisional_tp%t.tick_points!=0 ||
  53           (t.buy ? t.provisional_tp<=t.stop_points : t.provisional_tp>=t.stop_points) ||
  54           !SnrPositive(t.volume_unit) || !SnrPositive(t.planned_loss_per_lot) ||
  55           !SnrPositive(t.point_cash_per_lot) || !SnrNonnegative(t.fill_cost_per_lot) ||
  56           !SnrPositive(t.requested_units*t.volume_unit*t.planned_loss_per_lot)) return false;
  57        m_terms=t; m_bound=true; m_sent=false; m_conflict=false; m_terminal=false;
  58        m_open=0; m_filled=0; m_expected=-1; m_average=0; m_cash=0;
  59        m_residual_rate=t.planned_loss_per_lot;
  60        ArrayFree(m_deals);
  61        return true;
  62     }
  63     // A write-ahead send marker consumes the only send permit. Replay the same
  64     // marker after restart even when the broker response was never observed.
  65     bool MarkSendAttempt()
  66     {
  67        if(!m_bound || m_sent || m_conflict || m_terminal) return false;
  68        m_sent=true;
  69        return true;
  70     }
  71     bool UpdateResidualRate(const double downside_per_lot)
  72     {
  73        if(!m_bound || !SnrNonnegative(downside_per_lot)) return false;
  74        m_residual_rate=MathMax(m_terms.planned_loss_per_lot,downside_per_lot);
  75        return true;
  76     }
  77     bool TerminalEvidence(const long cumulative_filled)
  78     {
  79        if(!m_sent || cumulative_filled<0 || cumulative_filled>m_terms.requested_units ||
  80           cumulative_filled<m_filled || (m_expected>=0 && cumulative_filled!=m_expected))
  81        { m_conflict=true; return false; }
  82        m_expected=cumulative_filled;
  83        m_terminal=(m_filled==m_expected);
  84        return true;
  85     }
  86     bool Deal(const SnrExecDeal &d)
  87     {
  88        if(!m_sent || d.id==0 || d.units<1 || d.units>SNR_MAX_POINTS ||
  89           !SnrPositive(d.price_points) || d.price_points>SNR_MAX_POINTS ||
  90           !MathIsValidNumber(d.gross) || !MathIsValidNumber(d.fees))
  91        { m_conflict=true; return false; }
  92        for(int i=0;i<ArraySize(m_deals);i++)
  93        {
  94           if(m_deals[i].id!=d.id) continue;
  95           if(m_deals[i].entry!=d.entry || m_deals[i].units!=d.units ||
  96              m_deals[i].price_points!=d.price_points || m_deals[i].gross!=d.gross ||
  97              m_deals[i].fees!=d.fees) { m_conflict=true; return false; }
  98           return true;
  99        }
 100        if(!d.entry && d.units>m_open)
 101        { m_conflict=true; return false; } // quarantine until a complete ordered history rebuild
 102        const int n=ArraySize(m_deals);
 103        if(ArrayResize(m_deals,n+1)!=n+1) { m_conflict=true; return false; }
 104        m_deals[n]=d;
 105        if(d.entry)
 106        {
 107           m_average+=(d.price_points-m_average)*((double)d.units/(m_open+d.units));
 108           m_open+=d.units; m_filled+=d.units;
 109           if(m_filled>m_terms.requested_units || (m_expected>=0 && m_filled>m_expected))
 110              m_conflict=true; // keep the actual fill and its risk visible
 111        }
 112        else m_open-=d.units;
 113        m_cash+=d.gross+d.fees;
 114        if(m_expected>=0 && m_expected==m_filled) m_terminal=true;
 115        return true;
 116     }
 117     bool HasConflict() const { return m_conflict; }
 118     bool Locked() const { return m_filled>0; }
 119     long FilledUnits() const { return m_filled; }
 120     long OpenUnits() const { return m_open; }
 121     long ResidualUnits() const { return m_terminal ? 0 : (long)MathMax(0,m_terms.requested_units-m_filled); }
 122     bool OccupiesSlot() const { return m_bound && (m_conflict || !m_terminal || m_open>0); }
 123     double VWAP() const { return m_average; }
 124     double ReservedRisk() const { return ResidualUnits()*m_terms.volume_unit*m_residual_rate; }
 125     double OpenRisk() const
 126     {
 127        const double distance=(m_terms.buy ? m_average-m_terms.stop_points : m_terms.stop_points-m_average);
 128        return m_open*m_terms.volume_unit*(MathMax(0,distance)*m_terms.point_cash_per_lot+m_terms.fill_cost_per_lot);
 129     }
 130     double ExecutedBasis() const { return m_filled*m_terms.volume_unit*m_terms.planned_loss_per_lot; }
 131     // Caller first requests cancellation of any residual, which still consumes
 132     // capacity until terminal evidence. Both closed and remaining quantities
 133     // must fit the evidenced broker grid for a partial reduction.
 134     long ReductionUnits(const double available_cap,const long minimum,const long step) const
 135     {
 136        if(m_open<=0) return 0;
 137        if(!SnrNonnegative(available_cap) || minimum<=0 || step<=0) return m_open;
 138        const double allowed=available_cap-ReservedRisk(),risk=OpenRisk();
 139        if(risk<=allowed) return 0;
 140        if(allowed<=0 || !SnrPositive(risk) || m_open<minimum || m_open-minimum<minimum ||
 141           (m_open-2*minimum)%step!=0) return m_open;
 142        long lo=0,hi=(m_open-2*minimum)/step,keep=0;
 143        while(lo<=hi)
 144        {
 145           const long middle=lo+(hi-lo)/2;
 146           const long units=minimum+middle*step;
 147           if(risk*((double)units/m_open)<=allowed) { keep=units; lo=middle+1; }
 148           else hi=middle-1;
 149        }
 150        return m_open-keep;
 151     }
 152     double NetCash() const { return m_cash; }
 153     bool NetR(double &result) const
 154     {
 155        result=0;
 156        if(!m_terminal || OccupiesSlot() || ExecutedBasis()<=0) return false;
 157        result=m_cash/ExecutedBasis();
 158        return MathIsValidNumber(result);
 159     }
 160     long Target() const
 161     {
 162        long value;
 163        if(m_open<=0 || !SnrTargetPoints(m_terms.buy,m_average,m_terms.stop_points,m_terms.tick_points,value)) return 0;
 164        return value;
 165     }
 166  };
 167  
 168  enum SnrProtectionAction { SNR_PROTECT_HOLD, SNR_PROTECT_AMEND, SNR_PROTECT_LIQUIDATE, SNR_PROTECT_RECONCILE };
 169  
 170  // Commands are dispositions for an owned intent. The coordinator persists a
 171  // disposition before dispatch, reconciles unknown acknowledgements and owns
 172  // emergency cancel/close retries. No broker API is called here.
 173  class SnrProtection
 174  {
 175  private:
 176     long m_deadline,m_last_attempt,m_sent_target,m_confirmed_tp,m_last_receipt;
 177     int m_attempts;
 178     bool m_pending,m_fault;
 179  public:
 180     SnrProtection()
 181     {
 182        m_deadline=0; m_last_attempt=-1; m_sent_target=0; m_confirmed_tp=0; m_last_receipt=-1;
 183        m_attempts=0; m_pending=false; m_fault=false;
 184     }
 185     bool Fault() const { return m_fault; }
 186     int Attempts() const { return m_attempts; }
 187     long Deadline() const { return m_deadline; }
 188     // Correlate rejection to the exact attempt. Late/duplicate refusals cannot
 189     // clear a different outstanding request. A timeout is not a refusal.
 190     void Refused(const int attempt,const bool permanent)
 191     {
 192        if(!m_pending || attempt!=m_attempts) return;
 193        m_pending=false;
 194        if(permanent || m_attempts>=2) m_fault=true;
 195     }
 196     SnrProtectionAction Observe(const long receipt_ms,const bool owned,const bool tradable,
 197                                const bool emergency,const SnrExecTerms &t,const double fill_points,const long expected_tp,
 198                                const long verified_stop,const long verified_tp)
 199     {
 200        if(!owned) { m_fault=true; return SNR_PROTECT_RECONCILE; }
 201        if(emergency) return SNR_PROTECT_LIQUIDATE;
 202        if(m_fault || receipt_ms<0 || receipt_ms<m_last_receipt ||
 203           receipt_ms>LONG_MAX-5000 || !SnrPositive(fill_points) || expected_tp<=0 ||
 204           (t.buy ? verified_tp<=fill_points || verified_stop>=fill_points :
 205                    verified_tp>=fill_points || verified_stop<=fill_points) || verified_stop!=t.stop_points ||
 206           verified_tp<=0 || (verified_tp!=expected_tp && verified_tp!=t.provisional_tp &&
 207           verified_tp!=m_confirmed_tp && verified_tp!=m_sent_target))
 208        { m_fault=true; return SNR_PROTECT_LIQUIDATE; }
 209        m_last_receipt=receipt_ms;
 210        if(verified_tp==expected_tp)
 211        {
 212           m_confirmed_tp=verified_tp;
 213           if(m_pending && verified_tp==m_sent_target) m_pending=false;
 214           return SNR_PROTECT_HOLD;
 215        }
 216        if(m_deadline==0) m_deadline=receipt_ms+5000;
 217        if(receipt_ms>=m_deadline) { m_fault=true; return SNR_PROTECT_LIQUIDATE; }
 218        if(m_pending && verified_tp==m_sent_target)
 219        { m_pending=false; m_confirmed_tp=verified_tp; }
 220        if(!tradable || m_pending || m_attempts>=2 || receipt_ms<=m_last_attempt) return SNR_PROTECT_HOLD;
 221        m_attempts++; m_pending=true; m_sent_target=expected_tp; m_last_attempt=receipt_ms;
 222        return SNR_PROTECT_AMEND;
 223     }
 224  };
 225  #endif
~~~~

## MQL5/Include/SnR/Exploratory.mqh

~~~~text
   1  #ifndef SNR_EXPLORATORY_MQH
   2  #define SNR_EXPLORATORY_MQH
   3  bool SnrCalendarReference(const string reference,const bool exploratory,const bool tester)
   4  {
   5     if(reference=="") return false;
   6     if(StringFind(reference,"PROVISIONAL:")==0) return exploratory && tester;
   7     return true;
   8  }
   9  bool SnrProfileMode(const bool exploratory,const bool marked,const bool tester,const bool optimization)
  10  { return tester && !optimization && exploratory==marked; }
  11  #endif
~~~~

## MQL5/Include/SnR/Journal.mqh

~~~~text
   1  #ifndef SNR_JOURNAL_MQH
   2  #define SNR_JOURNAL_MQH
   3  #include "Config.mqh"
   4  
   5  #ifdef SNR_JOURNAL_FIXTURES
   6  enum SnrJournalFault { SNR_NO_FAULT, SNR_SHORT_DIGEST, SNR_LOST_FLUSH_ACK };
   7  #endif
   8  
   9  // Exclusive sandbox-local binary stream. Each frame stores byte count, UTF-8
  10  // body, and SHA-256(body). Identity, sequence and kind are inside the digest.
  11  class CSnrJournal
  12  {
  13  private:
  14     int file;
  15     string identity;
  16     long last;
  17     long cursor;
  18     ulong checkpoint_offset;
  19     long checkpoint_sequence;
  20  #ifdef SNR_JOURNAL_FIXTURES
  21     SnrJournalFault next_fault;
  22  #endif
  23  
  24     bool Stop(const string reason,string &error)
  25     {
  26        error=reason;
  27        Close();
  28        return false;
  29     }
  30  
  31     bool ReadFrame(const long expected,string &kind,string &payload)
  32     {
  33        ulong size=FileSize(file), pos=FileTell(file);
  34        if(size<pos || size-pos<4) return false;
  35        int n=FileReadInteger(file,INT_VALUE);
  36        if(n<1 || n>1048576 || size-pos-4<(ulong)n+32) return false;
  37        uchar data[],stored[],digest[],key[];
  38        if(ArrayResize(data,n)!=n || ArrayResize(stored,32)!=32) return false;
  39        if(FileReadArray(file,data,0,n)!=(uint)n || FileReadArray(file,stored,0,32)!=32)
  40           return false;
  41        if(CryptEncode(CRYPT_HASH_SHA256,data,key,digest)!=32 || ArrayCompare(digest,stored)!=0)
  42           return false;
  43        string body=CharArrayToString(data,0,n,CP_UTF8);
  44        // Reject lossy decoding, including a valid-looking prefix followed by NUL.
  45        uchar canonical[];
  46        if(!SnrUtf8(body,canonical) || ArrayCompare(data,canonical)!=0) return false;
  47        string prefix="SNR1\n"+identity+"\n"+IntegerToString(expected)+"\n";
  48        if(StringFind(body,prefix)!=0) return false;
  49        int p=StringLen(prefix);
  50        kind=StringSubstr(body,p,1);
  51        if(StringSubstr(body,p+1,1)!="\n") return false;
  52        payload=StringSubstr(body,p+2);
  53        if(expected==0) return kind=="H" && payload=="";
  54        return (kind=="E" || kind=="C") && StringLen(payload)>0;
  55     }
  56  
  57     bool WriteFrame(const long seq,const string kind,const string payload,string &error)
  58     {
  59        string body="SNR1\n"+identity+"\n"+IntegerToString(seq)+"\n"+kind+"\n"+payload;
  60        uchar data[],digest[],key[];
  61        if(!SnrUtf8(body,data) || ArraySize(data)>1048576 ||
  62           CryptEncode(CRYPT_HASH_SHA256,data,key,digest)!=32)
  63        {
  64           error="Invalid or oversized journal frame";
  65           return false;
  66        }
  67        int n=ArraySize(data);
  68        if(!FileSeek(file,0,SEEK_END)) return Stop("Journal seek failed",error);
  69        ulong start=FileTell(file);
  70        ResetLastError();
  71        int digest_count=32;
  72  #ifdef SNR_JOURNAL_FIXTURES
  73        SnrJournalFault fault=next_fault;
  74        next_fault=SNR_NO_FAULT;
  75        if(fault==SNR_SHORT_DIGEST) digest_count=31;
  76  #endif
  77        if(FileWriteInteger(file,n,INT_VALUE)!=4 || FileWriteArray(file,data)!=(uint)n ||
  78           FileWriteArray(file,digest,0,digest_count)!=32) return Stop("Incomplete journal write",error);
  79        FileFlush(file);
  80  #ifdef SNR_JOURNAL_FIXTURES
  81        if(fault==SNR_LOST_FLUSH_ACK) return Stop("Unconfirmed journal flush",error);
  82  #endif
  83        if(GetLastError()!=0 || FileTell(file)!=start+4+(ulong)n+32)
  84           return Stop("Unconfirmed journal flush",error);
  85        string actual_kind,actual_payload;
  86        if(!FileSeek(file,(long)start,SEEK_SET) || !ReadFrame(seq,actual_kind,actual_payload) ||
  87           actual_kind!=kind || actual_payload!=payload)
  88           return Stop("Journal readback failed",error);
  89        if(kind=="C") { checkpoint_offset=start; checkpoint_sequence=seq; }
  90        last=seq;
  91        cursor=seq+1;
  92        return true;
  93     }
  94  
  95  public:
  96     CSnrJournal(void)
  97     {
  98        file=INVALID_HANDLE; last=-1; cursor=0; checkpoint_sequence=0; checkpoint_offset=0;
  99  #ifdef SNR_JOURNAL_FIXTURES
 100        next_fault=SNR_NO_FAULT;
 101  #endif
 102     }
 103  #ifdef SNR_JOURNAL_FIXTURES
 104     void FailNextFrame(const SnrJournalFault fault) { next_fault=fault; }
 105  #endif
 106     ~CSnrJournal(void) { Close(); }
 107     void Close(void)
 108     {
 109        if(file!=INVALID_HANDLE) FileClose(file);
 110        file=INVALID_HANDLE;
 111     }
 112  
 113     // create_new must be chosen explicitly. A failed recovery never initializes
 114     // an empty run. Keep the run path stable across manifest changes.
 115     bool Open(const string run_id,const string manifest_hash,const bool create_new,string &error,
 116               const long confirmed_high_water=-1,const bool a1_tester=false)
 117     {
 118        error="";
 119        if(file!=INVALID_HANDLE || !SnrId(run_id) || !SnrDigest(manifest_hash) ||
 120           confirmed_high_water < -1 || (create_new && confirmed_high_water>=0))
 121        { error="Invalid open parameters or journal already open"; return false; }
 122        string path="SnR-foundation-"+run_id+".bin";
 123        // A1 tester agents may discard local files at process shutdown.
 124        // All existing callers retain the original local path and access flags.
 125        int location=0;
 126        if(a1_tester)
 127        {
 128           if(!MQLInfoInteger(MQL_TESTER)) { error="Tester storage only"; return false; }
 129           path="SnR_A1\\state\\"+path;
 130           location=FILE_COMMON;
 131        }
 132        bool exists=FileIsExist(path,location);
 133        if(exists==create_new) { error="Unexpected journal existence"; return false; }
 134        file=FileOpen(path,FILE_BIN|FILE_READ|FILE_WRITE|location);
 135        if(file==INVALID_HANDLE) { error="Exclusive journal open failed"; return false; }
 136        identity=manifest_hash;
 137        last=-1;
 138        cursor=0;
 139        checkpoint_sequence=0;
 140        checkpoint_offset=0;
 141        if(create_new)
 142        {
 143           if(FileSize(file)!=0) return Stop("Existing journal cannot be initialized",error);
 144           if(!WriteFrame(0,"H","",error)) { Close(); return false; }
 145           return true;
 146        }
 147        ulong end=FileSize(file);
 148        while(FileTell(file)<end)
 149        {
 150           ulong pos=FileTell(file);
 151           string kind,payload;
 152           if(!ReadFrame(last+1,kind,payload)) return Stop("Invalid identity, sequence or frame",error);
 153           last++;
 154           if(kind=="C") { checkpoint_offset=pos; checkpoint_sequence=last; }
 155        }
 156        if(last<0) return Stop("Missing journal header",error);
 157        if(last<confirmed_high_water) return Stop("Journal predates confirmed high-water mark",error);
 158        return BeginReplay(error);
 159     }
 160  
 161     // A checkpoint is an append-only full snapshot. Earlier generations remain
 162     // in the stream. A torn or corrupt stream blocks all further writes.
 163     bool BeginReplay(string &error)
 164     {
 165        error="";
 166        if(file==INVALID_HANDLE) { error="Journal closed"; return false; }
 167        if(!FileSeek(file,(long)checkpoint_offset,SEEK_SET)) return Stop("Replay seek failed",error);
 168        cursor=checkpoint_sequence;
 169        if(cursor==0)
 170        {
 171           string kind,payload;
 172           if(!ReadFrame(0,kind,payload)) return Stop("Invalid journal header",error);
 173           cursor=1;
 174        }
 175        return true;
 176     }
 177  
 178     bool Next(SnrJournalRecord &record,bool &available,string &error)
 179     {
 180        available=false;
 181        error="";
 182        if(file==INVALID_HANDLE) { error="Journal closed"; return false; }
 183        if(cursor>last) return true;
 184        string kind,payload;
 185        if(!ReadFrame(cursor,kind,payload)) return Stop("Invalid replay frame",error);
 186        record.sequence=cursor++;
 187        record.checkpoint=(kind=="C");
 188        record.payload=payload;
 189        available=true;
 190        return true;
 191     }
 192  
 193     bool Append(const long expected_sequence,const bool checkpoint,const string payload,string &error)
 194     {
 195        error="";
 196        if(file==INVALID_HANDLE || cursor<=last || expected_sequence!=last+1 || payload=="")
 197        { error="Journal closed, replay pending, sequence mismatch or empty payload"; return false; }
 198        return WriteFrame(expected_sequence,checkpoint ? "C" : "E",payload,error);
 199     }
 200  };
 201  #endif
~~~~

## MQL5/Include/SnR/MarketData.mqh

~~~~text
   1  #ifndef SNR_MARKET_DATA_MQH
   2  #define SNR_MARKET_DATA_MQH
   3  #include "Clock.mqh"
   4  
   5  // Dated schedule of expected UTC bid-bar opens. Rows and gap flags are supplied
   6  // by the verified calendar, independently of the observations being checked.
   7  struct SnrExpectedBar
   8  {
   9     datetime open_utc;
  10     bool verified_gap_before;
  11  };
  12  
  13  class CSnrMarketSeries
  14  {
  15  private:
  16     string canonical,broker;
  17     ENUM_TIMEFRAMES frame;
  18     int period;
  19     SnrExpectedBar plan[];
  20     SnrOffsetInterval offsets[];
  21     bool Fail(string &reason,const string code) const { reason=code; return false; }
  22     bool ServerOpen(const int index,datetime &server) const
  23     {
  24        datetime roundtrip;
  25        return SnrConvertTime(offsets,plan[index].open_utc,false,server)==SNR_TIME_OK &&
  26               SnrConvertTime(offsets,server,true,roundtrip)==SNR_TIME_OK &&
  27               roundtrip==plan[index].open_utc;
  28     }
  29     bool Eligible(const int first,const int count,const datetime as_of,string &reason) const
  30     {
  31        if(period<=0 || count<1 || count>512 || first<0 || count>ArraySize(plan) ||
  32           first>ArraySize(plan)-count || as_of>SNR_MAX_DATETIME)
  33           return Fail(reason,"INVALID_READ_RANGE");
  34        if(plan[first+count-1].open_utc+period>as_of) return Fail(reason,"FORMING_BAR");
  35        return true;
  36     }
  37  public:
  38     CSnrMarketSeries(void) { period=0; }
  39     string SymbolKey(void) const { return canonical; }
  40     ENUM_TIMEFRAMES Timeframe(void) const { return frame; }
  41     // The index is the number of previously consumed bars in this frame.
  42     // A request beyond the next scheduled close would skip a required record.
  43     bool NextDue(const int index,const datetime end,bool &due,bool &gap) const
  44     {
  45        due=false; gap=false;
  46        if(period>0 && index==ArraySize(plan) && index>0)
  47           return end>=plan[index-1].open_utc+period;
  48        if(period<=0 || index<0 || index>=ArraySize(plan) || end<=plan[0].open_utc ||
  49           end>plan[index].open_utc+period) return false;
  50        due=end==plan[index].open_utc+period;
  51        if(due) gap=plan[index].verified_gap_before;
  52        return true;
  53     }
  54     bool Init(const string pair,const string mapped_symbol,const ENUM_TIMEFRAMES tf,
  55               const SnrExpectedBar &rows[],const SnrOffsetInterval &map[],string &reason)
  56     {
  57        period=0; reason="";
  58        const int n=ArraySize(rows);
  59        if(pair=="" || mapped_symbol=="" || n==0 || (tf!=PERIOD_M15 && tf!=PERIOD_H1 && tf!=PERIOD_H4) ||
  60           !SnrValidIntervals(map)) return Fail(reason,"UNVERIFIED_SERIES_PROFILE");
  61        int seconds=PeriodSeconds(tf);
  62        for(int i=0;i<n;i++)
  63        {
  64           if(rows[i].open_utc<0 || rows[i].open_utc>SNR_MAX_DATETIME-seconds)
  65              return Fail(reason,"INVALID_SCHEDULE_TIME");
  66           if(i==0 && rows[i].verified_gap_before) return Fail(reason,"UNKNOWN_ORIGIN");
  67           if(i>0)
  68           {
  69              datetime expected=rows[i-1].open_utc+seconds;
  70              if(rows[i].open_utc<expected || (rows[i].open_utc>expected)!=rows[i].verified_gap_before)
  71                 return Fail(reason,"UNVERIFIED_OR_OVERLAPPING_GAP");
  72           }
  73        }
  74        if(ArrayCopy(plan,rows)!=n || ArrayResize(plan,n)!=n ||
  75           ArrayCopy(offsets,map)!=ArraySize(map) || ArrayResize(offsets,ArraySize(map))!=ArraySize(map))
  76           return Fail(reason,"PROFILE_COPY_FAILED");
  77        frame=tf; period=seconds; canonical=pair; broker=mapped_symbol;
  78        return true;
  79     }
  80     // Allows the coordinator to distinguish an absent higher-timeframe close
  81     // from missing data at a close that the verified calendar required.
  82     bool Due(const datetime end,bool &due,bool &gap) const
  83     {
  84        due=false; gap=false;
  85        int n=ArraySize(plan);
  86        if(period<=0 || end<=plan[0].open_utc || end>plan[n-1].open_utc+period) return false;
  87        int lo=0,hi=n-1;
  88        while(lo<=hi)
  89        {
  90           int mid=lo+(hi-lo)/2;
  91           datetime close=plan[mid].open_utc+period;
  92           if(close<end) lo=mid+1;
  93           else if(close>end) hi=mid-1;
  94           else { due=true; gap=plan[mid].verified_gap_before; return true; }
  95        }
  96        return true;
  97     }
  98  
  99     // Both captured synthetic observations and CopyRates pass through this path.
 100     bool Normalize(const int first,const int count,const datetime as_of,const MqlRates &server_bars[],
 101                    MqlRates &closed_utc[],string &reason) const
 102     {
 103        ArrayFree(closed_utc); reason="";
 104        if(!Eligible(first,count,as_of,reason)) return false;
 105        if(ArraySize(server_bars)!=count || ArrayGetAsSeries(server_bars))
 106           return Fail(reason,"SHORT_OR_REVERSED_HISTORY");
 107        for(int i=0;i<count;i++)
 108        {
 109           MqlRates r=server_bars[i];
 110           datetime server,utc;
 111           if(!ServerOpen(first+i,server) || SnrConvertTime(offsets,r.time,true,utc)!=SNR_TIME_OK)
 112              return Fail(reason,"UNVERIFIED_SERVER_UTC");
 113           if(r.time!=server || utc!=plan[first+i].open_utc)
 114              return Fail(reason,"UNEXPECTED_BAR_TIME");
 115           // The analytical frame requires a complete elapsed-period bid bar.
 116           // Reject an offset transition or uncovered instant inside this bar.
 117           bool covered=false;
 118           for(int j=0;j<ArraySize(offsets);j++)
 119              if(utc>=offsets[j].from_utc && utc+period<=offsets[j].until_utc) { covered=true; break; }
 120           if(!covered) return Fail(reason,"NONUNIFORM_BAR_CLOCK");
 121           if(!MathIsValidNumber(r.open) || !MathIsValidNumber(r.high) || !MathIsValidNumber(r.low) ||
 122              !MathIsValidNumber(r.close) || r.low<=0 || r.low>MathMin(r.open,r.close) ||
 123              r.high<MathMax(r.open,r.close)) return Fail(reason,"INVALID_BID_OHLC");
 124        }
 125        if(ArrayResize(closed_utc,count)!=count || !ArraySetAsSeries(closed_utc,false))
 126           return Fail(reason,"OUTPUT_ALLOCATION_FAILED");
 127        for(int i=0;i<count;i++) { closed_utc[i]=server_bars[i]; closed_utc[i].time=plan[first+i].open_utc; }
 128        return true;
 129     }
 130     bool ReadClosed(const int first,const int count,const datetime as_of,MqlRates &closed_utc[],
 131                     string &reason) const
 132     {
 133        ArrayFree(closed_utc); reason="";
 134        if(!Eligible(first,count,as_of,reason)) return false;
 135        long synchronized=0,chart_mode=-1;
 136        if(!SeriesInfoInteger(broker,frame,SERIES_SYNCHRONIZED,synchronized) || synchronized==0 ||
 137           !SymbolInfoInteger(broker,SYMBOL_CHART_MODE,chart_mode) || chart_mode!=SYMBOL_CHART_MODE_BID)
 138           return Fail(reason,"UNSYNCHRONIZED_OR_NONBID");
 139        MqlRates raw[];
 140        if(ArrayResize(raw,count)!=count) return Fail(reason,"OUTPUT_ALLOCATION_FAILED");
 141        // Bound each query to one contiguous scheduled interval. A long closure
 142        // never turns a bounded read into an unbounded history request.
 143        for(int i=0;i<count;)
 144        {
 145           int last=i;
 146           while(last+1<count && !plan[first+last+1].verified_gap_before) last++;
 147           datetime start,stop;
 148           if(!ServerOpen(first+i,start) || !ServerOpen(first+last,stop) ||
 149              (long)stop-(long)start!=(long)(last-i)*period) return Fail(reason,"UNVERIFIED_SERVER_RANGE");
 150           MqlRates part[];
 151           int needed=last-i+1;
 152           if(CopyRates(broker,frame,start,stop,part)!=needed || ArrayCopy(raw,part,i,0,needed)!=needed)
 153              return Fail(reason,"MISSING_CLOSED_BARS");
 154           i=last+1;
 155        }
 156        return Normalize(first,count,as_of,raw,closed_utc,reason);
 157     }
 158  };
 159  #endif
~~~~

## MQL5/Include/SnR/Portfolio.mqh

~~~~text
   1  #ifndef SNR_PORTFOLIO_MQH
   2  #define SNR_PORTFOLIO_MQH
   3  #include "Risk.mqh"
   4  #include "Execution.mqh"
   5  #include "Journal.mqh"
   6  
   7  // Identity and inventory classified by the synthetic broker adapter. Mixed
   8  // netting ownership or incomplete deal history cannot prove an owned action.
   9  struct SnrOwnerProof
  10  {
  11     string account,symbol,intent;
  12     long magic;
  13     bool dedicated,mixed,complete;
  14  };
  15  
  16  class CSnrSyntheticPortfolio
  17  {
  18  private:
  19     CSnrJournal m_journal;
  20     CSnrPortfolioRisk m_risk;
  21     SnrExecutionLedger *m_books[7];
  22     string m_symbols[7],m_active[7],m_lineage[7],m_seen[],m_locks[],m_deal_ids[],m_deal_records[];
  23     bool m_verified[7],m_healthy,m_observed,m_quarantine;
  24     string m_run,m_account;
  25     long m_magic,m_seq;
  26     int m_commands;
  27     double m_equity;
  28  
  29     string I(const long x) const { return IntegerToString(x); }
  30     string D(const double x) const { return DoubleToString(x,-16); }
  31     string B(const bool x) const { return x ? "1" : "0"; }
  32     int Index(const string symbol) const
  33     {
  34        for(int i=0;i<7;i++) if(m_symbols[i]==symbol) return i;
  35        return -1;
  36     }
  37     bool Owner(const SnrOwnerProof &p) const
  38     {
  39        return p.account==m_account && p.magic==m_magic && p.dedicated && !p.mixed && p.complete &&
  40               Index(p.symbol)>=0 && SnrId(p.intent);
  41     }
  42     bool Lineage(const string symbol,const string key) const
  43     {
  44        // Older synthetic journals used simple IDs; zone books use a structured key.
  45        if(SnrId(key)) return true;
  46        string fields[];
  47        if(StringSplit(key,'/',fields)!=4 || fields[0]!=symbol ||
  48           fields[1]!=IntegerToString((int)PERIOD_H1) || StringLen(fields[2])!=12 ||
  49           (fields[3]!="H" && fields[3]!="L")) return false;
  50        for(int i=0;i<12;i++)
  51        {
  52           ushort c=StringGetCharacter(fields[2],i);
  53           if(c<'0' || c>'9') return false;
  54        }
  55        return true;
  56     }
  57     bool Contains(const string &items[],const string value) const
  58     {
  59        for(int n=0;n<ArraySize(items);n++) if(items[n]==value) return true;
  60        return false;
  61     }
  62     bool Add(string &items[],const string value)
  63     {
  64        if(Contains(items,value)) return true;
  65        int n=ArraySize(items);
  66        if(ArrayResize(items,n+1)!=n+1) return false;
  67        items[n]=value;
  68        return true;
  69     }
  70     bool Write(const string event,string &reason)
  71     {
  72        if(!m_healthy || !m_journal.Append(m_seq+1,false,event,reason))
  73        { m_healthy=false; return false; }
  74        m_seq++;
  75        return true;
  76     }
  77     bool Install(const string &a[],const bool replay)
  78     {
  79        if(ArraySize(a)!=18) return false;
  80        const int k=Index(a[1]);
  81        if(k<0 || !SnrId(a[2]) || !Lineage(a[1],a[3]) || !SnrId(a[4]) || Contains(m_seen,a[2]) ||
  82           StringLen(m_active[k])>0 || Locked(a[1],a[3],a[4])) return false;
  83        SnrExecTerms t;
  84        t.fingerprint=a[2]; t.buy=a[5]=="1"; t.requested_units=StringToInteger(a[6]);
  85        t.stop_points=StringToInteger(a[7]); t.tick_points=StringToInteger(a[8]);
  86        t.provisional_tp=StringToInteger(a[9]); t.volume_unit=StringToDouble(a[10]);
  87        t.planned_loss_per_lot=StringToDouble(a[11]); t.point_cash_per_lot=StringToDouble(a[12]);
  88        t.fill_cost_per_lot=StringToDouble(a[13]);
  89        const double reserved=StringToDouble(a[14]);
  90        if(!SnrPositive(reserved) || StringToInteger(a[15])<=0 ||
  91           StringToInteger(a[16])<StringToInteger(a[15]) || a[17]!="MARK_SEND") return false;
  92        string reason;
  93        if(replay && !m_risk.Reserve(a[1],t.buy,t.fingerprint,reserved,reason)) return false;
  94        m_books[k]=new SnrExecutionLedger;
  95        if(CheckPointer(m_books[k])==POINTER_INVALID || !m_books[k].Reserve(t) ||
  96           !m_books[k].MarkSendAttempt() || !Add(m_seen,a[2])) return false;
  97        m_active[k]=a[2]; m_lineage[k]=a[3]; m_verified[k]=true;
  98        return true;
  99     }
 100     bool Apply(const string event)
 101     {
 102        string a[];
 103        int n=StringSplit(event,'|',a);
 104        if(n<2) return false;
 105        if(a[0]=="Q" && n==2) { m_quarantine=true; return true; }
 106        if(a[0]=="N") return n==2 && m_risk.StartNew(m_run,StringToDouble(a[1]));
 107        if(a[0]=="O" && n==8)
 108        {
 109           m_equity=StringToDouble(a[3]);
 110           bool ok=m_risk.Observe(StringToInteger(a[1]),StringToInteger(a[2]),m_equity,
 111                                 a[4]=="1",a[5]=="1",a[6]=="1",a[7]=="1");
 112           m_observed=ok && a[4]=="1";
 113           return true; // a stale/unreliable observation explicitly disables admission
 114        }
 115        if(a[0]=="I") return Install(a,true);
 116        if(n<4) return false;
 117        const int k=Index(a[1]);
 118        if(k<0 || a[2]!=m_active[k] || m_books[k]==NULL) return false;
 119        double downside=0;
 120        bool flat=false;
 121        if(a[0]=="F" && n==11)
 122        {
 123           SnrExecDeal d;
 124           d.id=(ulong)StringToInteger(a[3]); d.entry=a[4]=="1"; d.units=StringToInteger(a[5]);
 125           d.price_points=StringToDouble(a[6]); d.gross=StringToDouble(a[7]); d.fees=StringToDouble(a[8]);
 126           if(!m_books[k].Deal(d)) return false;
 127           const int next=ArraySize(m_deal_ids);
 128           if(ArrayResize(m_deal_ids,next+1)!=next+1 || ArrayResize(m_deal_records,next+1)!=next+1) return false;
 129           m_deal_ids[next]=a[3];
 130           m_deal_records[next]=StringSubstr(event,0,StringLen(event)-StringLen(a[10])-1);
 131           if(d.entry && !Add(m_locks,a[1]+"|"+m_lineage[k]+"|"+a[9])) return false;
 132           downside=StringToDouble(a[10]);
 133        }
 134        else if(a[0]=="T" && n==6)
 135        {
 136           if(!m_books[k].TerminalEvidence(StringToInteger(a[3]))) return false;
 137           flat=a[4]=="1"; downside=StringToDouble(a[5]);
 138        }
 139        else if(a[0]=="M" && n==5)
 140        {
 141           if(!m_books[k].UpdateResidualRate(StringToDouble(a[3]))) return false;
 142           downside=StringToDouble(a[4]);
 143        }
 144        else return false;
 145        if(m_books[k].HasConflict()) return false;
 146        if(flat && m_books[k].OccupiesSlot()) return false;
 147        const double open=m_books[k].OpenRisk(),reserved=m_books[k].ReservedRisk();
 148        // Zero cash risk before independent terminal-flat proof holds the slot
 149        // and blocks new admissions. A later T event can complete reconciliation.
 150        if(!flat && open==0 && reserved==0) { m_verified[k]=false; return downside==0; }
 151        if(!m_risk.Reconcile(a[1],a[2],open,reserved,downside,flat)) return false;
 152        m_verified[k]=true;
 153        if(flat)
 154        {
 155           delete m_books[k]; m_books[k]=NULL; m_active[k]=""; m_lineage[k]="";
 156        }
 157        return true;
 158     }
 159     bool Commit(const string event,string &reason)
 160     {
 161        if(!Write(event,reason)) return false;
 162        if(Apply(event)) return true;
 163        m_healthy=false; reason="INCONSISTENT_EVIDENCE"; return false;
 164     }
 165     bool ActiveEvidence(const SnrOwnerProof &p) const
 166     {
 167        const int k=Index(p.symbol);
 168        return Owner(p) && k>=0 && m_active[k]==p.intent;
 169     }
 170  
 171  public:
 172     CSnrSyntheticPortfolio()
 173     {
 174        string symbols[7]={"EURUSD","GBPUSD","USDJPY","USDCHF","USDCAD","AUDUSD","NZDUSD"};
 175        for(int i=0;i<7;i++) { m_symbols[i]=symbols[i]; m_books[i]=NULL; m_verified[i]=false; }
 176        m_healthy=false; m_observed=false; m_quarantine=false; m_seq=0; m_commands=0; m_magic=0; m_equity=0;
 177     }
 178     ~CSnrSyntheticPortfolio()
 179     {
 180        for(int i=0;i<7;i++) if(CheckPointer(m_books[i])==POINTER_DYNAMIC) delete m_books[i];
 181     }
 182     bool Open(const string run,const string manifest,const string account,const long magic,
 183               const bool create_new,const double start_equity,string &reason)
 184     {
 185        if(StringLen(m_run)>0 || !SnrId(run) || !SnrId(account) || magic<=0 || !SnrDigest(manifest) ||
 186           (create_new && !SnrPositive(start_equity))) return false;
 187        const string bound=SnrHash("synthetic-portfolio/1\n"+manifest+"\n"+account+"\n"+I(magic));
 188        if(!m_journal.Open(run,bound,create_new,reason)) return false;
 189        m_run=run; m_account=account; m_magic=magic; m_healthy=true;
 190        if(create_new) return Commit("N|"+D(start_equity),reason);
 191        SnrJournalRecord row;
 192        bool available;
 193        while(m_journal.Next(row,available,reason))
 194        {
 195           if(!available)
 196           {
 197              m_observed=false;
 198              for(int k=0;k<7;k++) m_verified[k]=false;
 199              if(m_seq>0) return true;
 200              break;
 201           }
 202           if(row.checkpoint || row.sequence!=m_seq+1 || !Apply(row.payload)) break;
 203           m_seq=row.sequence;
 204        }
 205        m_healthy=false; reason="INVALID_PORTFOLIO_REPLAY"; return false;
 206     }
 207     void Close() { m_journal.Close(); m_healthy=false; }
 208     bool Observe(const long now,const long boundary,const double equity,const bool reliable,const bool flat,
 209                  const bool overdue,const bool external_flow,string &reason)
 210     {
 211        if(!MathIsValidNumber(equity)) return false;
 212        return Commit("O|"+I(now)+"|"+I(boundary)+"|"+D(equity)+"|"+B(reliable)+"|"+B(flat)+"|"+
 213                      B(overdue)+"|"+B(external_flow),reason);
 214     }
 215     bool Locked(const string symbol,const string lineage,const string day) const
 216     { return Contains(m_locks,symbol+"|"+lineage+"|"+day); }
 217     bool Ready() const
 218     {
 219        if(!m_healthy || !m_observed || m_quarantine || !m_risk.Ready()) return false;
 220        for(int k=0;k<7;k++) if(StringLen(m_active[k])>0 && !m_verified[k]) return false;
 221        return true;
 222     }
 223     int Commands() const { return m_commands; } // count of synthetic entry invocations in this process
 224  #ifdef SNR_JOURNAL_FIXTURES
 225     void LoseNextFlushAck() { m_journal.FailNextFrame(SNR_LOST_FLUSH_ACK); }
 226  #endif
 227     int Slots() const { return m_risk.Slots(); }
 228     double OpenRisk() const { return m_risk.OpenRisk(); }
 229     double ReservedRisk() const { return m_risk.ReservedRisk(); }
 230     bool NeedsLiquidation() const { return m_risk.NeedsLiquidation(); }
 231     bool Submit(const SnrOwnerProof &p,const string lineage,const string day,const long accepted_bid,
 232                 const long accepted_ask,const SnrSizingInput &current,string &reason)
 233     {
 234        reason="";
 235        if(!Owner(p)) { reason="OWNERSHIP"; return false; }
 236        if(!Ready()) { reason="PORTFOLIO_BLOCKED"; return false; }
 237        if(!Lineage(p.symbol,lineage) || !SnrId(day) || current.equity!=m_equity || current.minimum_commission!=0)
 238        { reason="UNSUPPORTED_OR_STALE_TERMS"; return false; }
 239        if(Contains(m_seen,p.intent)) { reason="DUPLICATE_INTENT"; return false; }
 240        if(Locked(p.symbol,lineage,day)) { reason="LINEAGE_LOCKED"; return false; }
 241        SnrSizedTrade plan;
 242        if(!SnrPreflightSize(accepted_bid,accepted_ask,current,plan)) { reason=plan.reason; return false; }
 243        if(!m_risk.Reserve(p.symbol,current.buy,p.intent,plan.planned_loss,reason)) return false;
 244        const string event="I|"+p.symbol+"|"+p.intent+"|"+lineage+"|"+day+"|"+B(current.buy)+"|"+
 245           I(plan.volume_units)+"|"+I(plan.stop_points)+"|"+I(current.tick_points)+"|"+I(plan.target_points)+"|"+
 246           D(current.volume_unit)+"|"+D(plan.planned_loss/plan.lots)+"|"+D(current.point*current.cash_per_price_unit_per_lot)+"|"+
 247           D(current.adverse_slippage_per_lot+current.commission_per_lot)+"|"+D(plan.planned_loss)+"|"+
 248           I(accepted_bid)+"|"+I(accepted_ask)+"|MARK_SEND";
 249        if(!Write(event,reason)) return false;
 250        string fields[];
 251        if(StringSplit(event,'|',fields)!=18 || !Install(fields,false))
 252        { m_healthy=false; reason="INTENT_RECONCILIATION_REQUIRED"; return false; }
 253        m_commands++; // synthetic broker port; recovery never dispatches a command
 254        reason="SYNTHETIC_SEND_ATTEMPTED";
 255        return true;
 256     }
 257     bool OnDeal(const SnrOwnerProof &p,const SnrExecDeal &d,const string fill_day,const double downside,string &reason)
 258     {
 259        if(!Owner(p) || !SnrId(fill_day) || d.id==0 || d.units<1 || !SnrNonnegative(downside) ||
 260           !SnrPositive(d.price_points) || !MathIsValidNumber(d.gross) || !MathIsValidNumber(d.fees))
 261        { reason="INVALID_DEAL_EVIDENCE"; return false; }
 262        const string id=I((long)d.id);
 263        const string record="F|"+p.symbol+"|"+p.intent+"|"+id+"|"+B(d.entry)+"|"+I(d.units)+"|"+
 264                      D(d.price_points)+"|"+D(d.gross)+"|"+D(d.fees)+"|"+fill_day;
 265        for(int i=0;i<ArraySize(m_deal_ids);i++)
 266        {
 267           if(m_deal_ids[i]!=id) continue;
 268           if(m_deal_records[i]==record) { reason="ALREADY_RECONCILED"; return true; }
 269           Commit("Q|CONFLICTING_DEAL",reason);
 270           reason="CONFLICTING_DEAL"; return false;
 271        }
 272        if(!ActiveEvidence(p)) { Commit("Q|UNMATCHED_OWNED_FILL",reason); reason="UNMATCHED_INTENT"; return false; }
 273        return Commit(record+"|"+D(downside),reason);
 274     }
 275     bool OnTerminal(const SnrOwnerProof &p,const long filled,const bool verified_flat,
 276                     const double downside,string &reason)
 277     {
 278        if(!ActiveEvidence(p) || !SnrNonnegative(downside)) { reason="INVALID_TERMINAL_EVIDENCE"; return false; }
 279        return Commit("T|"+p.symbol+"|"+p.intent+"|"+I(filled)+"|"+B(verified_flat)+"|"+D(downside),reason);
 280     }
 281     bool Mark(const SnrOwnerProof &p,const double residual_per_lot,const double downside,string &reason)
 282     {
 283        if(!ActiveEvidence(p) || !SnrNonnegative(residual_per_lot) || !SnrNonnegative(downside)) return false;
 284        return Commit("M|"+p.symbol+"|"+p.intent+"|"+D(residual_per_lot)+"|"+D(downside),reason);
 285     }
 286  };
 287  #endif
~~~~

## MQL5/Include/SnR/ReplayPortfolio.mqh

~~~~text
   1  #ifndef SNR_REPLAY_PORTFOLIO_MQH
   2  #define SNR_REPLAY_PORTFOLIO_MQH
   3  #include "Analytics.mqh"
   4  #include "Admission.mqh"
   5  #include "Portfolio.mqh"
   6  #include "Sessions.mqh"
   7  
   8  struct SnrPollCalendar
   9  {
  10     SnrSessionDay day;
  11     SnrBrokerWindow windows[];
  12  };
  13  
  14  // Synthetic integration point. Each price/fee profile is supplied by the
  15  // fixture adapter. Only the central portfolio can invoke its mock command port.
  16  class CSnrReplayPortfolio
  17  {
  18  private:
  19     CSnrAnalytics series[7];
  20     SnrSignal signals[7];
  21     CSnrAdmission admission;
  22     CSnrSyntheticPortfolio capital;
  23     CSnrJournal batches;
  24     long sequence,magic;
  25     string account;
  26     bool healthy;
  27  
  28  public:
  29     CSnrReplayPortfolio(void) { healthy=false; sequence=0; magic=0; }
  30     string Pair(const int rank) const
  31     {
  32        const string names[7]={"EURUSD","GBPUSD","USDJPY","USDCHF","USDCAD","AUDUSD","NZDUSD"};
  33        return rank>=0 && rank<7 ? names[rank] : "";
  34     }
  35     bool Init(const string run,const string manifest,const string account_id,const long owner_magic,
  36               const bool create,const double equity,const datetime origin,const double &predecessors[],string &reason)
  37     {
  38        if(ArraySize(predecessors)!=7 || StringLen(run)>56) return false;
  39        account=account_id; magic=owner_magic;
  40        for(int i=0;i<7;i++)
  41           if(!series[i].Init(Pair(i),origin,predecessors[i])) return false;
  42        const string bound=SnrHash(manifest+"\n"+account+"\n"+IntegerToString(magic)+"\nbatches/1");
  43        if(!batches.Open(run+"-polls",bound,create,reason) ||
  44           !capital.Open(run,manifest,account,magic,create,equity,reason)) return false;
  45        sequence=0;
  46        if(!create)
  47        {
  48           SnrJournalRecord rec; bool available;
  49           for(;;)
  50           {
  51              if(!batches.Next(rec,available,reason)) return false;
  52              if(!available) break;
  53              string fields[];
  54              if(rec.checkpoint || rec.sequence!=sequence+1 || StringSplit(rec.payload,'\n',fields)!=8 ||
  55                 fields[0]!="B1") return false;
  56              long marks[7];
  57              for(int i=0;i<7;i++)
  58              {
  59                 string row[];
  60                 if(StringSplit(fields[1+i],'|',row)!=13 || row[0]!=Pair(i)) return false;
  61                 marks[i]=StringToInteger(row[1]);
  62              }
  63              if(!admission.Restore(marks)) return false;
  64              sequence=rec.sequence;
  65           }
  66        }
  67        healthy=true; return true;
  68     }
  69     bool CloseBar(const int rank,const MqlRates &bar,const datetime as_of,const long day,
  70                   const bool has_h1,const MqlRates &hour,const bool has_h4,const MqlRates &four,SnrSignal &signal)
  71     {
  72        if(!healthy || rank<0 || rank>=7) return false;
  73        if(!series[rank].Advance(bar,as_of,day,has_h1,hour,has_h4,four,signal)) return false;
  74        signals[rank]=signal;
  75        return true;
  76     }
  77     bool Observe(const long now,const long boundary,const double equity,const bool reliable,
  78                  const bool flat,const bool overdue,const bool flow,string &reason)
  79     { return capital.Observe(now,boundary,equity,reliable,flat,overdue,flow,reason); }
  80     int Commands() const { return capital.Commands(); }
  81     int Slots() const { return capital.Slots(); }
  82     bool Poll(const SnrObservation &inputs[],const SnrSizingInput &terms[],const SnrOwnerProof &proof[],
  83               const SnrPollCalendar &calendar[],const SnrOffsetInterval &london[],const SnrOffsetInterval &ny[],
  84               const long freshness,const long precision,SnrAdmission &out[],string &reason)
  85     {
  86        if(!healthy || ArraySize(calendar)!=7 || ArraySize(inputs)!=7 || ArraySize(terms)!=7 || ArraySize(proof)!=7)
  87           return false;
  88        SnrObservation rows[7];
  89        SnrSessionResult sessions[7];
  90        for(int i=0;i<7;i++)
  91        {
  92           rows[i]=inputs[i];
  93           rows[i].candidate=(signals[i].reason=="A0_CANDIDATE" &&
  94                             rows[i].close_ms==(long)signals[i].scheduled_close*1000);
  95           rows[i].version_ok=rows[i].candidate &&
  96               series[i].VersionAtSubmission(signals[i].zone.id,signals[i].zone.version)=="ACTIVE";
  97           if(!rows[i].candidate) continue;
  98           SnrSessionResult at_close;
  99           rows[i].close_session_ok=SnrSessionAt(Pair(i),signals[i].scheduled_close,calendar[i].day,
 100              london,ny,calendar[i].windows,at_close) && at_close.eligible;
 101           rows[i].send_session_ok=SnrSessionAt(Pair(i),(datetime)(rows[i].now_ms/1000),calendar[i].day,
 102              london,ny,calendar[i].windows,sessions[i]) && sessions[i].eligible;
 103        }
 104        if(!admission.Seal(rows,freshness,precision,out)) return false;
 105        if(ArraySize(out)==0) return true;
 106        string event="B1";
 107        for(int i=0;i<7;i++)
 108        {
 109           string result="SILENT_OR_CONSUMED";
 110           for(int j=0;j<ArraySize(out);j++) if(out[j].rank==i) result=out[j].reason;
 111           event+="\n"+Pair(i)+"|"+IntegerToString(admission.Watermark(i))+"|"+
 112                  IntegerToString(rows[i].close_ms)+"|"+IntegerToString(rows[i].tick_ms)+"|"+
 113                  IntegerToString(rows[i].receipt_ms)+"|"+IntegerToString(rows[i].now_ms)+"|"+
 114                  IntegerToString(rows[i].bid)+"|"+IntegerToString(rows[i].ask)+"|"+
 115                  IntegerToString(rows[i].preflight_bid)+"|"+IntegerToString(rows[i].preflight_ask)+"|"+
 116                  IntegerToString(rows[i].new_tick)+"|"+IntegerToString(rows[i].candidate)+"|"+result;
 117        }
 118        if(!batches.Append(sequence+1,false,event,reason)) { healthy=false; return false; }
 119        sequence++;
 120        for(int j=0;j<ArraySize(out);j++)
 121        {
 122           int k=out[j].rank;
 123           if(out[j].reason!="OBSERVATION_ACCEPTED") continue;
 124           SnrSizingInput p=terms[k]; SnrOwnerProof owner=proof[k];
 125           if(owner.symbol!=Pair(k) || p.bid_points!=rows[k].preflight_bid || p.ask_points!=rows[k].preflight_ask ||
 126              !SnrPositive(p.point)) { out[j].reason="PROFILE_OR_QUOTE_MISMATCH"; continue; }
 127           owner.intent=Pair(k)+"-"+IntegerToString(out[j].close_ms);
 128           p.buy=signals[k].zone.support;
 129           p.zone_low_points=signals[k].zone.lower/p.point;
 130           p.zone_high_points=signals[k].zone.upper/p.point;
 131           p.atr_points=signals[k].confirmation_atr/p.point;
 132           capital.Submit(owner,signals[k].zone.id,IntegerToString(calendar[k].day.ny_date),
 133                          rows[k].bid,rows[k].ask,p,out[j].reason);
 134        }
 135        return true;
 136     }
 137     void Close(void) { healthy=false; batches.Close(); capital.Close(); }
 138  };
 139  #endif
~~~~

## MQL5/Include/SnR/Risk.mqh

~~~~text
   1  #ifndef SNR_PORTFOLIO_RISK_MQH
   2  #define SNR_PORTFOLIO_RISK_MQH
   3  #include "Config.mqh"
   4  #include "Sizing.mqh"
   5  
   6  // Remaining downside starts at the current liquidation quote. Supply only
   7  // costs still outstanding for the held volume and conversion at this mark.
   8  bool SnrRemainingDownside(const bool buy,const long bid,const long ask,const long stop,
   9                            const double cash_per_point_per_lot,const double lots,
  10                            const double remaining_fees,const double adverse_slippage,double &out)
  11  {
  12     out=0;
  13     if(bid<=0 || ask<bid || ask>SNR_MAX_POINTS || stop<=0 || stop>SNR_MAX_POINTS ||
  14        !SnrPositive(cash_per_point_per_lot) || !SnrPositive(lots) ||
  15        !SnrNonnegative(remaining_fees) || !SnrNonnegative(adverse_slippage)) return false;
  16     double loss=(double)(buy ? bid-stop : stop-ask)*cash_per_point_per_lot*lots+
  17                 remaining_fees+adverse_slippage;
  18     if(!MathIsValidNumber(loss)) return false;
  19     out=MathMax(0,loss);
  20     return true;
  21  }
  22  
  23  struct SnrRiskSlot
  24  {
  25     string intent;
  26     bool buy;
  27     double open_initial,residual,downside;
  28     long marked;
  29  };
  30  
  31  class CSnrPortfolioRisk
  32  {
  33  private:
  34     string run_id;
  35     double peak,day_reference,equity;
  36     long observed,boundary,observation_sequence;
  37     bool peak_latch,day_latch,day_missed,cash_quarantine,reliable_now,overdue_now;
  38     SnrRiskSlot book[7];
  39  
  40     bool Money(const double x) const { return MathIsValidNumber(x) && x>=0; }
  41     string Pair(const int i) const
  42     {
  43        string pairs[7]={"EURUSD","GBPUSD","USDJPY","USDCHF","USDCAD","AUDUSD","NZDUSD"};
  44        return pairs[i];
  45     }
  46     int Index(const string symbol) const
  47     {
  48        for(int i=0;i<7;i++) if(Pair(i)==symbol) return i;
  49        return -1;
  50     }
  51     string Currency(const int i,const bool buy,const bool long_side) const
  52     { return StringSubstr(Pair(i),buy==long_side ? 0 : 3,3); }
  53     string Decimal(const double x) const { return DoubleToString(x,-16); }
  54     string Bit(const bool value) const { return value ? "1" : "0"; }
  55     bool Block(string &reason,const string value) const { reason=value; return false; }
  56     bool CapitalReady(void) const
  57     {
  58        return run_id!="" && reliable_now && !overdue_now && day_reference>0 &&
  59               !day_missed && !peak_latch && !day_latch && !cash_quarantine;
  60     }
  61  public:
  62     CSnrPortfolioRisk(void)
  63     {
  64        run_id=""; peak=0; day_reference=0; equity=0;
  65        observed=0; boundary=0; observation_sequence=0;
  66        peak_latch=false; day_latch=false; day_missed=false; cash_quarantine=false;
  67        reliable_now=false; overdue_now=false;
  68        for(int i=0;i<7;i++) ZeroMemory(book[i]);
  69     }
  70     // Only a freshly authorized run may use StartNew. Restart uses Restore.
  71     bool StartNew(const string run,const double starting_equity)
  72     {
  73        if(run_id!="" || !SnrId(run) || !Money(starting_equity) || starting_equity<=0) return false;
  74        run_id=run; peak=starting_equity; equity=starting_equity; return true;
  75     }
  76     int Slots(void) const
  77     {
  78        int n=0;
  79        for(int i=0;i<7;i++) if(StringLen(book[i].intent)>0) n++;
  80        return n;
  81     }
  82     double OpenRisk(void) const
  83     {
  84        double total=0;
  85        for(int i=0;i<7;i++) total+=book[i].open_initial;
  86        return total;
  87     }
  88     double ReservedRisk(void) const
  89     {
  90        double total=0;
  91        for(int i=0;i<7;i++) total+=book[i].residual;
  92        return total;
  93     }
  94     double BucketRisk(const string currency,const bool long_side) const
  95     {
  96        double total=0;
  97        for(int i=0;i<7;i++)
  98           if(StringLen(book[i].intent)>0 && currency==Currency(i,book[i].buy,long_side))
  99              total+=book[i].open_initial+book[i].residual;
 100        return total;
 101     }
 102     bool PeakLatched(void) const { return peak_latch; }
 103     bool DailyLatched(void) const { return day_latch; }
 104     bool NeedsLiquidation(void) const { return peak_latch || day_latch || overdue_now; }
 105     double Peak(void) const { return peak; }
 106     double DayReference(void) const { return day_reference; }
 107     bool Ready(void) const
 108     {
 109        if(!CapitalReady()) return false;
 110        for(int i=0;i<7;i++) if(StringLen(book[i].intent)>0 &&
 111           (book[i].marked<0 || (book[i].open_initial>0 && book[i].marked!=observation_sequence))) return false;
 112        return true;
 113     }
 114     bool Drifted(void) const
 115     {
 116        if(!reliable_now || equity<=0) return false;
 117        if(OpenRisk()+ReservedRisk()>0.015*equity) return true;
 118        for(int i=0;i<7;i++)
 119           if(StringLen(book[i].intent)>0 && (BucketRisk(Currency(i,book[i].buy,true),true)>0.01*equity ||
 120                                    BucketRisk(Currency(i,book[i].buy,false),false)>0.01*equity)) return true;
 121        return false;
 122     }
 123     // 'reliable' includes identity, inventory, cash reconciliation and fresh
 124     // liquidation marks. Nonpositive verified equity still triggers emergency.
 125     bool Observe(const long tick_ms,const long latest_boundary_ms,const double current_equity,
 126                  const bool reliable,const bool verified_flat,const bool overdue,const bool external_flow)
 127     {
 128        reliable_now=false;
 129        if(run_id=="" || tick_ms<observed || latest_boundary_ms<=0 ||
 130           latest_boundary_ms>tick_ms || latest_boundary_ms<boundary) return false;
 131        if(external_flow) cash_quarantine=true;
 132        observed=tick_ms;
 133        if(overdue) overdue_now=true;
 134        else if(reliable && verified_flat && Slots()==0) overdue_now=false;
 135        if(latest_boundary_ms>boundary)
 136        {
 137           boundary=latest_boundary_ms; day_reference=0; day_missed=false;
 138        }
 139        if(day_reference==0 && (overdue_now || (reliable && !verified_flat && Slots()>0) ||
 140                                tick_ms-boundary>60000)) day_missed=true;
 141        if(!reliable || !MathIsValidNumber(current_equity)) return false;
 142        equity=current_equity;
 143        peak=MathMax(peak,equity);
 144        if(equity<=0.90*peak) peak_latch=true;
 145        if(day_reference>0 && equity<=0.985*day_reference) day_latch=true;
 146        if(equity<=0) { day_latch=true; return true; }
 147        if(day_reference==0 && !day_missed && verified_flat && Slots()==0 && !cash_quarantine)
 148        { day_reference=equity; day_latch=false; }
 149        observation_sequence++;
 150        reliable_now=true;
 151        return true;
 152     }
 153     bool Reserve(const string symbol,const bool buy,const string intent,const double planned_loss,
 154                  string &reason)
 155     {
 156        reason="";
 157        if(!CapitalReady()) return Block(reason,"CAPITAL_STATE_BLOCKED");
 158        int i=Index(symbol);
 159        if(i<0 || !SnrId(intent) || !Money(planned_loss) || planned_loss<=0)
 160           return Block(reason,"INVALID_RESERVATION");
 161        if(planned_loss>0.005*equity) return Block(reason,"TRADE_RISK");
 162        if(StringLen(book[i].intent)>0) return Block(reason,"SYMBOL_OCCUPIED");
 163        for(int j=0;j<7;j++)
 164           if(book[j].intent==intent) return Block(reason,"DUPLICATE_INTENT");
 165        if(Slots()>=3) return Block(reason,"SLOT_LIMIT");
 166        if(OpenRisk()+ReservedRisk()+planned_loss>0.015*equity) return Block(reason,"PORTFOLIO_RISK");
 167        if(BucketRisk(Currency(i,buy,true),true)+planned_loss>0.01*equity ||
 168           BucketRisk(Currency(i,buy,false),false)+planned_loss>0.01*equity)
 169           return Block(reason,"CURRENCY_RISK");
 170        double remaining=planned_loss;
 171        for(int j=0;j<7;j++)
 172        {
 173           if(StringLen(book[j].intent)>0 && book[j].marked<0) return Block(reason,"RECONCILIATION_REQUIRED");
 174           if(book[j].open_initial>0 && book[j].marked!=observation_sequence)
 175              return Block(reason,"MISSING_DOWNSIDE_MARK");
 176           remaining+=book[j].residual+book[j].downside;
 177        }
 178        if(equity-remaining<0.985*day_reference) return Block(reason,"DAILY_HEADROOM");
 179        book[i].intent=intent; book[i].buy=buy; book[i].residual=planned_loss;
 180        return true;
 181     }
 182     // Reconciled owned broker evidence must include the unfilled residual.
 183     // Zero balances do not by themselves prove that an ambiguous intent ended.
 184     bool Reconcile(const string symbol,const string intent,const double open_initial,
 185                    const double residual_reserved,const double remaining_downside,const bool terminal_flat)
 186     {
 187        int i=Index(symbol);
 188        if(i<0 || intent=="" || book[i].intent!=intent) return false;
 189        // A failed valuation invalidates this previous mark immediately.
 190        book[i].marked=-1;
 191        if(!Money(open_initial) || !Money(residual_reserved) || !Money(remaining_downside) ||
 192           (open_initial==0 && remaining_downside!=0)) return false;
 193        if(terminal_flat)
 194        {
 195           if(open_initial!=0 || residual_reserved!=0 || remaining_downside!=0) return false;
 196           ZeroMemory(book[i]);
 197           return true;
 198        }
 199        if(open_initial+residual_reserved<=0) return false;
 200        book[i].open_initial=open_initial; book[i].residual=residual_reserved;
 201        book[i].downside=remaining_downside; book[i].marked=observation_sequence;
 202        return true;
 203     }
 204  
 205     // Store this complete record as a manifest-bound journal checkpoint. A
 206     // decoded restart always requires fresh reconciliation and account equity.
 207     string ExportState(void) const
 208     {
 209        if(run_id=="") return "";
 210        string s="RISK1|"+run_id+"|"+Decimal(peak)+"|"+Decimal(day_reference)+"|"+
 211                 Decimal(equity)+"|"+IntegerToString(observed)+"|"+IntegerToString(boundary)+
 212                 "|"+Bit(peak_latch)+"|"+Bit(day_latch)+"|"+Bit(day_missed)+"|"+Bit(cash_quarantine)+
 213                 "|"+Bit(overdue_now);
 214        for(int i=0;i<7;i++)
 215           s+="|"+(StringLen(book[i].intent)==0 ? "." : book[i].intent)+"|"+Bit(book[i].buy)+"|"+
 216              Decimal(book[i].open_initial)+"|"+Decimal(book[i].residual)+"|"+Decimal(book[i].downside);
 217        string digest=SnrHash(s);
 218        return digest=="" ? "" : s+"|"+digest;
 219     }
 220     bool Restore(const string expected_run,const string state)
 221     {
 222        if(run_id!="" || !SnrId(expected_run)) return false;
 223        string a[];
 224        if(StringSplit(state,'|',a)!=48 || a[0]!="RISK1" || a[1]!=expected_run ||
 225           !SnrDigest(a[47]) || SnrHash(StringSubstr(state,0,StringLen(state)-65))!=a[47]) return false;
 226        double p=StringToDouble(a[2]),d=StringToDouble(a[3]),e=StringToDouble(a[4]);
 227        long t=StringToInteger(a[5]),b=StringToInteger(a[6]);
 228        if(!Money(p) || p<=0 || !Money(d) || !MathIsValidNumber(e) || p<e || d>p ||
 229           b<0 || t<b || (b==0 && d!=0)) return false;
 230        if(Decimal(p)!=a[2] || Decimal(d)!=a[3] || Decimal(e)!=a[4] ||
 231           IntegerToString(t)!=a[5] || IntegerToString(b)!=a[6]) return false;
 232        for(int k=7;k<12;k++) if(a[k]!="0" && a[k]!="1") return false;
 233        if((e<=0.9*p && a[7]!="1") || (d>0 && e<=0.985*d && a[8]!="1") ||
 234           (d>0 && a[9]=="1")) return false;
 235        SnrRiskSlot restored[7];
 236        int slots=0;
 237        for(int i=0;i<7;i++)
 238        {
 239           int k=12+5*i;
 240           ZeroMemory(restored[i]);
 241           string id=a[k];
 242           if((id!="." && !SnrId(id)) || (a[k+1]!="0" && a[k+1]!="1")) return false;
 243           double open=StringToDouble(a[k+2]),res=StringToDouble(a[k+3]),down=StringToDouble(a[k+4]);
 244           if(!Money(open) || !Money(res) || !Money(down) || (open==0 && down!=0)) return false;
 245           if(Decimal(open)!=a[k+2] || Decimal(res)!=a[k+3] || Decimal(down)!=a[k+4]) return false;
 246           if(id==".") { if(open!=0 || res!=0 || a[k+1]!="0") return false; continue; }
 247           if(open+res<=0 || ++slots>3) return false;
 248           for(int j=0;j<i;j++) if(restored[j].intent==id) return false;
 249           restored[i].intent=id; restored[i].buy=a[k+1]=="1"; restored[i].open_initial=open;
 250           restored[i].residual=res; restored[i].downside=down; restored[i].marked=-1;
 251        }
 252        run_id=expected_run; peak=p; day_reference=d; equity=e; observed=t; boundary=b;
 253        peak_latch=a[7]=="1"; day_latch=a[8]=="1"; day_missed=a[9]=="1";
 254        cash_quarantine=a[10]=="1"; overdue_now=a[11]=="1"; reliable_now=false;
 255        for(int i=0;i<7;i++) book[i]=restored[i];
 256        return true;
 257     }
 258  };
 259  #endif
 260  
~~~~

## MQL5/Include/SnR/Sessions.mqh

~~~~text
   1  #ifndef SNR_SESSIONS_MQH
   2  #define SNR_SESSIONS_MQH
   3  #include "Clock.mqh"
   4  #include "Config.mqh"
   5  
   6  struct SnrBrokerWindow
   7  {
   8     datetime open_utc,close_utc;
   9  };
  10  struct SnrSessionDay
  11  {
  12     string symbol;
  13     datetime ny_date;  // Civil midnight of the NY calendar date.
  14     bool holiday;
  15     datetime broker_close_utc;
  16     datetime entry_cutoff_utc; // Zero only when the dated schedule has no separate cutoff.
  17  };
  18  struct SnrSessionResult
  19  {
  20     bool eligible;
  21     datetime cutoff_utc,flatten_utc,boundary_utc;
  22     string reason;
  23  };
  24  
  25  bool SnrSessionAt(const string symbol,const datetime utc,const SnrSessionDay &day,
  26                    const SnrOffsetInterval &london[],const SnrOffsetInterval &ny[],
  27                    const SnrBrokerWindow &windows[],SnrSessionResult &out,const int cutoff_minutes=960)
  28  {
  29     ZeroMemory(out);
  30     out.reason="UNVERIFIED_CALENDAR";
  31     datetime uk_local,ny_local;
  32     if(cutoff_minutes<0 || cutoff_minutes>1005 || StringLen(symbol)==0 || day.symbol!=symbol || day.ny_date<=0 || (long)day.ny_date%86400!=0 ||
  33        day.ny_date>SNR_MAX_DATETIME-86400 ||
  34        SnrConvertTime(ny,utc,false,ny_local)!=SNR_TIME_OK ||
  35        SnrConvertTime(london,utc,false,uk_local)!=SNR_TIME_OK ||
  36        ny_local<day.ny_date || ny_local>=day.ny_date+86400) return false;
  37     datetime regular_cut,regular_flat;
  38     if(SnrConvertTime(ny,day.ny_date+cutoff_minutes*60,true,regular_cut)!=SNR_TIME_OK ||
  39        SnrConvertTime(ny,day.ny_date+16*3600+45*60,true,regular_flat)!=SNR_TIME_OK ||
  40        SnrConvertTime(ny,day.ny_date+17*3600,true,out.boundary_utc)!=SNR_TIME_OK) return false;
  41     int n=ArraySize(windows);
  42     if(day.holiday)
  43     {
  44        if(n!=0 || day.broker_close_utc!=0 || day.entry_cutoff_utc!=0) return false;
  45        out.reason="BROKER_HOLIDAY"; return true;
  46     }
  47     if(n==0 || day.broker_close_utc<=900 || day.entry_cutoff_utc<0 ||
  48        day.entry_cutoff_utc>day.broker_close_utc ||
  49        windows[n-1].close_utc!=day.broker_close_utc) return false;
  50     bool broker_open=false;
  51     for(int i=0;i<n;i++)
  52     {
  53        if(windows[i].open_utc<0 || windows[i].close_utc<=windows[i].open_utc ||
  54           (i>0 && windows[i].open_utc<windows[i-1].close_utc)) return false;
  55        if(utc>=windows[i].open_utc && utc<windows[i].close_utc) broker_open=true;
  56     }
  57     out.flatten_utc=(datetime)MathMin(regular_flat,day.broker_close_utc-900);
  58     out.cutoff_utc=(datetime)MathMin(regular_cut,out.flatten_utc);
  59     if(day.entry_cutoff_utc>0 && day.entry_cutoff_utc<out.cutoff_utc) out.cutoff_utc=day.entry_cutoff_utc;
  60     MqlDateTime uk,us;
  61     if(!TimeToStruct(uk_local,uk) || !TimeToStruct(ny_local,us)) return false;
  62     if(us.day_of_week==0 || us.day_of_week==6) out.reason="NY_WEEKEND";
  63     else if(utc>=out.cutoff_utc) out.reason="ENTRY_CUTOFF";
  64     else if(!broker_open) out.reason="BROKER_CLOSED";
  65     else if(!(uk.day_of_week>=1 && uk.day_of_week<=5 && uk.hour>=8 && uk.hour<17) &&
  66             !(us.hour>=8 && us.hour*60+us.min<cutoff_minutes)) out.reason="OUTSIDE_SESSION";
  67     else { out.eligible=true; out.reason="SESSION_OPEN"; }
  68     return true;
  69  }
  70  
  71  // One record per owned exposure/working intent. The coordinator persists this
  72  // with its identity before sending and restores it before admissions resume.
  73  class CSnrClosure
  74  {
  75  private:
  76     datetime deadline,boundary,first_due,overnight,flat_at;
  77  public:
  78     CSnrClosure(void) { Reset(); }
  79     void Reset(void) { deadline=0; boundary=0; first_due=0; overnight=0; flat_at=0; }
  80     bool Arm(const SnrSessionResult &day)
  81     {
  82        if(deadline!=0 || !day.eligible || day.flatten_utc<=0 || day.flatten_utc>=day.boundary_utc) return false;
  83        deadline=day.flatten_utc; boundary=day.boundary_utc; return true;
  84     }
  85     // Caller supplies reconciled, ticket-specific evidence. While ownership is
  86     // uncertain the deadline survives; no ticket-level command is authorized.
  87     bool Observe(const datetime utc,const bool verified_flat,const bool ownership_proven,
  88                  const bool command_outstanding)
  89     {
  90        if(deadline==0 || flat_at>0 || utc<=0) return false;
  91        if(verified_flat) { if(ownership_proven) flat_at=utc; return false; }
  92        if(utc>=deadline && first_due==0) first_due=utc;
  93        if(utc>=boundary && ownership_proven && overnight==0) overnight=utc;
  94        return utc>=deadline && ownership_proven && !command_outstanding;
  95     }
  96     bool Overdue(const datetime utc) const { return deadline>0 && utc>=deadline && flat_at==0; }
  97     datetime FirstDue(void) const { return first_due; }
  98     datetime Overnight(void) const { return overnight; }
  99     datetime FlatAt(void) const { return flat_at; }
 100     string Save(void) const
 101     {
 102        return "closure1|"+IntegerToString(deadline)+"|"+IntegerToString(boundary)+"|"+
 103               IntegerToString(first_due)+"|"+IntegerToString(overnight)+"|"+IntegerToString(flat_at);
 104     }
 105     bool Restore(const string record)
 106     {
 107        if(deadline!=0) return false;
 108        string f[];
 109        if(StringSplit(record,'|',f)!=6 || f[0]!="closure1") return false;
 110        long v[5];
 111        for(int i=0;i<5;i++)
 112        {
 113           v[i]=StringToInteger(f[i+1]);
 114           if(IntegerToString(v[i])!=f[i+1] || v[i]<0 || v[i]>SNR_MAX_DATETIME) return false;
 115        }
 116        if(v[0]<=0 || v[1]<=v[0] || (v[2]>0 && v[2]<v[0]) ||
 117           (v[3]>0 && (v[3]<v[1] || v[2]==0 || v[3]<v[2])) ||
 118           (v[4]>0 && (v[4]<v[2] || v[4]<v[3]))) return false;
 119        deadline=(datetime)v[0]; boundary=(datetime)v[1]; first_due=(datetime)v[2];
 120        overnight=(datetime)v[3]; flat_at=(datetime)v[4]; return true;
 121     }
 122  };
 123  #endif
~~~~

## MQL5/Include/SnR/SignalA0.mqh

~~~~text
   1  #ifndef SNR_SIGNAL_A0_MQH
   2  #define SNR_SIGNAL_A0_MQH
   3  #include "Zones.mqh"
   4  
   5  enum SnrTrendAlignment { SNR_ALIGN_STRICT=0, SNR_ALIGN_H1_ONLY=1, SNR_ALIGN_H4_ONLY=2 };
   6  
   7  bool SnrAlignedDirection(SnrTrend h4,SnrTrend h1,SnrTrendAlignment mode,SnrTrend &direction)
   8  {
   9     direction=mode==SNR_ALIGN_H4_ONLY ? h4 : h1;
  10     return (mode==SNR_ALIGN_STRICT || mode==SNR_ALIGN_H1_ONLY || mode==SNR_ALIGN_H4_ONLY) &&
  11        (mode!=SNR_ALIGN_STRICT || h4==h1) &&
  12        (direction==SNR_TREND_BULL || direction==SNR_TREND_BEAR);
  13  }
  14  
  15  struct SnrSignal
  16  {
  17     string symbol;
  18     datetime scheduled_close;
  19     string reason;
  20     bool selected;
  21     SnrZoneView zone;
  22     double confirmation_atr;
  23     SnrTrend trend_h1,trend_h4;
  24     int opening_h4_count;
  25     bool overlaps_h4,has_opposing_h4;
  26     SnrZoneView nearest_opposing_h4;
  27  };
  28  
  29  void SnrH4Context(const SnrZoneView &zones[],const double close,SnrSignal &decision)
  30  {
  31     decision.opening_h4_count=ArraySize(zones);
  32     if(!decision.selected) return;
  33     double best=0;
  34     for(int i=0;i<ArraySize(zones);i++)
  35     {
  36        if(zones[i].lower<=decision.zone.upper && zones[i].upper>=decision.zone.lower)
  37           decision.overlaps_h4=true;
  38        if(zones[i].support==decision.zone.support) continue;
  39        double distance=MathMax(0,MathMax(zones[i].lower-close,close-zones[i].upper));
  40        if(decision.has_opposing_h4 && (distance>best || (distance==best &&
  41           StringCompare(zones[i].id,decision.nearest_opposing_h4.id)>=0))) continue;
  42        decision.nearest_opposing_h4=zones[i];
  43        decision.has_opposing_h4=true;
  44        best=distance;
  45     }
  46  }
  47  
  48  // The caller supplies the book as it stood at the signal candle's open.
  49  // Rank using the frozen geometry before checking the winning version or lock.
  50  void SnrEvaluateSignal(const SnrTrend h4,const SnrTrend h1,const MqlRates &bar,
  51                         const double previous,const SnrZoneView &opening[],
  52                         CSnrZoneBook &current,const long day,SnrSignal &decision,
  53                         const SnrTrendAlignment mode=SNR_ALIGN_STRICT)
  54  {
  55     decision.selected=false;
  56     SnrTrend direction;
  57     if(!SnrAlignedDirection(h4,h1,mode,direction))
  58     { decision.reason="TREND_UNALIGNED"; return; }
  59     bool support=direction==SNR_TREND_BULL;
  60     int best=-1;
  61     double best_distance=0;
  62     for(int i=0;i<ArraySize(opening);i++)
  63     {
  64        if(opening[i].support!=support) continue;
  65        double a=opening[i].lower,b=opening[i].upper;
  66        bool qualifies=support ? previous>b && a<=bar.low && bar.low<=b && bar.close>b :
  67                                 previous<a && a<=bar.high && bar.high<=b && bar.close<a;
  68        if(!qualifies) continue;
  69        double distance=MathAbs(bar.close-(a+(b-a)/2));
  70        if(best>=0 && distance>best_distance) continue;
  71        if(best>=0 && distance==best_distance &&
  72           (opening[i].created>opening[best].created ||
  73            (opening[i].created==opening[best].created &&
  74             StringCompare(opening[i].id,opening[best].id)>=0))) continue;
  75        best=i;
  76        best_distance=distance;
  77     }
  78     if(best<0) { decision.reason="NO_REJECTION"; return; }
  79     decision.zone=opening[best];
  80     decision.selected=true;
  81     decision.reason=current.Status(decision.zone.id,decision.zone.version);
  82     if(decision.reason!="ACTIVE") return;
  83     if(current.Locked(decision.zone.id,day)) { decision.reason="LINEAGE_LOCKED"; return; }
  84     decision.reason="A0_CANDIDATE";
  85  }
  86  #endif
~~~~

## MQL5/Include/SnR/Sizing.mqh

~~~~text
   1  #ifndef SNR_SIZING_MQH
   2  #define SNR_SIZING_MQH
   3  
   4  // All currency amounts are account-currency amounts. Valuation and fee terms
   5  // must be supplied from the same snapshot as the quote; these profiles model
   6  // linear stop valuation and an optional minimum round-turn charge.
   7  struct SnrSizingInput
   8  {
   9     bool buy;
  10     long bid_points,ask_points,tick_points,stops_level_points;
  11     double zone_low_points,zone_high_points,atr_points,point;
  12     double equity,cash_per_price_unit_per_lot,adverse_slippage_per_lot;
  13     double commission_per_lot,minimum_commission;
  14     double volume_unit;                     // e.g. 0.01 lots per integer unit
  15     long min_units,max_units,step_units;   // legal volumes = min + k * step
  16     double free_margin,margin_per_lot;
  17  };
  18  
  19  struct SnrSizedTrade
  20  {
  21     string reason;
  22     long entry_points,stop_points,target_points,volume_units;
  23     double lots,planned_loss,margin;
  24  };
  25  
  26  bool SnrPositive(const double n) { return MathIsValidNumber(n) && n>0; }
  27  bool SnrNonnegative(const double n) { return MathIsValidNumber(n) && n>=0; }
  28  
  29  // Keep arithmetic on price points exact for integer feed values; intermediates
  30  // for stop and target may include a fractional ATR or a volume-weighted fill.
  31  const long SNR_MAX_POINTS=1000000000000;
  32  
  33  bool SnrOutwardPoints(const double raw,const long tick,const bool up,long &points)
  34  {
  35     points=0;
  36     if(tick<1 || tick>SNR_MAX_POINTS || !SnrPositive(raw) || raw>SNR_MAX_POINTS) return false;
  37     const double ticks=raw/(double)tick;
  38     points=(long)(up ? MathCeil(ticks) : MathFloor(ticks))*tick;
  39     return points>0 && points<=SNR_MAX_POINTS;
  40  }
  41  
  42  bool SnrTargetPoints(const bool buy,const double fill_points,const long stop_points,
  43                       const long tick_points,long &target,const double reward=2.0)
  44  {
  45     target=0;
  46     if(!SnrPositive(reward) || !SnrPositive(fill_points) || fill_points>SNR_MAX_POINTS || tick_points<1 ||
  47        stop_points<1 || stop_points>SNR_MAX_POINTS || stop_points%tick_points!=0) return false;
  48     const double distance=buy ? fill_points-stop_points : stop_points-fill_points;
  49     if(distance<=0) return false;
  50     return SnrOutwardPoints(fill_points+(buy ? reward : -reward)*distance,tick_points,buy,target);
  51  }
  52  
  53  double SnrLossAtVolume(const double loss_per_lot,const double lots,const SnrSizingInput &p)
  54  {
  55     return loss_per_lot*lots+MathMax(p.minimum_commission,p.commission_per_lot*lots);
  56  }
  57  
  58  bool SnrSizePlan(const SnrSizingInput &p,SnrSizedTrade &out,
  59                   const double reward=2.0,const double spread_ratio=0.10,const double atr_buffer=0.50)
  60  {
  61     ZeroMemory(out);
  62     out.reason="INVALID_TERMS";
  63     if(!SnrPositive(reward) || !SnrNonnegative(spread_ratio) || !SnrNonnegative(atr_buffer) || p.bid_points<1 || p.ask_points<p.bid_points || p.ask_points>SNR_MAX_POINTS ||
  64        p.tick_points<1 || p.tick_points>SNR_MAX_POINTS || p.bid_points%p.tick_points!=0 ||
  65        p.ask_points%p.tick_points!=0 || p.stops_level_points<0 ||
  66        !SnrPositive(p.zone_low_points) || !SnrPositive(p.zone_high_points) ||
  67        p.zone_low_points>p.zone_high_points || p.zone_high_points>SNR_MAX_POINTS ||
  68        !SnrNonnegative(p.atr_points) || !SnrPositive(p.point) || !SnrPositive(p.equity) ||
  69        !SnrPositive(p.cash_per_price_unit_per_lot) || !SnrNonnegative(p.adverse_slippage_per_lot) ||
  70        !SnrNonnegative(p.commission_per_lot) || !SnrNonnegative(p.minimum_commission) ||
  71        !SnrPositive(p.volume_unit) || p.min_units<1 || p.step_units<1 ||
  72        p.max_units<p.min_units || p.max_units>SNR_MAX_POINTS || !SnrNonnegative(p.free_margin) ||
  73        !SnrNonnegative(p.margin_per_lot)) return false;
  74     const long entry=p.buy ? p.ask_points : p.bid_points;
  75     if((p.buy && entry<=p.zone_high_points) || (!p.buy && entry>=p.zone_low_points))
  76     { out.reason="ZONE_SIDE"; return false; }
  77     const long spread=p.ask_points-p.bid_points;
  78     const double buffer=atr_buffer*p.atr_points;
  79     const double raw=p.buy ? p.zone_low_points-buffer : p.zone_high_points+buffer+spread;
  80     long stop,target;
  81     if(!SnrOutwardPoints(raw,p.tick_points,!p.buy,stop) ||
  82        !SnrTargetPoints(p.buy,entry,stop,p.tick_points,target,reward))
  83     { out.reason="INVALID_BRACKET"; return false; }
  84     const long distance=p.buy ? entry-stop : stop-entry;
  85     if(spread_ratio==0.10 ? 10*spread>distance : spread>spread_ratio*distance) { out.reason="SPREAD_LIMIT"; return false; }
  86     const long stop_clearance=p.buy ? p.bid_points-stop : stop-p.ask_points;
  87     const long tp_clearance=p.buy ? target-p.bid_points : p.ask_points-target;
  88     if(stop_clearance<=0 || tp_clearance<=0 || stop_clearance<p.stops_level_points ||
  89        tp_clearance<p.stops_level_points) { out.reason="BROKER_STOPS"; return false; }
  90  
  91     const double per_lot=(double)distance*p.point*p.cash_per_price_unit_per_lot+p.adverse_slippage_per_lot;
  92     const double budget=0.005*p.equity;
  93     if(!SnrPositive(per_lot) || !SnrPositive(budget)) return false;
  94     // The quote already contains spread. Find the greatest legal grid volume
  95     // whose full monetary loss, including a volume-dependent fee, fits the cap.
  96     long lo=0,hi=(p.max_units-p.min_units)/p.step_units,best=-1;
  97     while(lo<=hi)
  98     {
  99        const long middle=lo+(hi-lo)/2;
 100        const long units=p.min_units+middle*p.step_units;
 101        const double lots=units*p.volume_unit;
 102        const double loss=SnrLossAtVolume(per_lot,lots,p);
 103        if(SnrPositive(lots) && SnrPositive(loss) && loss<=budget)
 104        { best=units; lo=middle+1; }
 105        else hi=middle-1;
 106     }
 107     if(best<0) { out.reason="BELOW_MIN_VOLUME"; return false; }
 108     const double lots=best*p.volume_unit;
 109     const double margin=lots*p.margin_per_lot;
 110     if(!SnrNonnegative(margin) || margin>p.free_margin) { out.reason="MARGIN"; return false; }
 111     out.entry_points=entry;
 112     out.stop_points=stop;
 113     out.target_points=target;
 114     out.volume_units=best;
 115     out.lots=lots;
 116     out.planned_loss=SnrLossAtVolume(per_lot,lots,p);
 117     out.margin=margin;
 118     out.reason="SIZED";
 119     return true;
 120  }
 121  
 122  // Upstream admission owns time, zone version and quote freshness. This is
 123  // the final price/risk recomputation on the refreshed broker snapshot.
 124  bool SnrPreflightSize(const long accepted_bid,const long accepted_ask,const SnrSizingInput &current,
 125                        SnrSizedTrade &out)
 126  {
 127     if(current.bid_points!=accepted_bid || current.ask_points!=accepted_ask)
 128     {
 129        ZeroMemory(out);
 130        out.reason="PREFLIGHT_REPRICED";
 131        return false;
 132     }
 133     return SnrSizePlan(current,out);
 134  }
 135  #endif
~~~~

## MQL5/Include/SnR/Structure.mqh

~~~~text
   1  #ifndef SNR_STRUCTURE_MQH
   2  #define SNR_STRUCTURE_MQH
   3  #include "Types.mqh"
   4  
   5  enum SnrTrend { SNR_TREND_UNKNOWN, SNR_TREND_NEUTRAL, SNR_TREND_BULL, SNR_TREND_BEAR };
   6  
   7  struct SnrFrameClose
   8  {
   9     bool advanced;
  10     string reason;
  11     int index;
  12     datetime close_time;
  13     double atr;
  14     bool atr_valid;
  15     bool warm;               // This bar had at least 250 predecessors at the origin.
  16     SnrTrend trend;
  17     bool pivot_high,pivot_low;
  18     datetime pivot_time;     // Bid bar open, independent of its later availability.
  19     int pivot_index;
  20     double pivot_high_price,pivot_low_price;
  21  };
  22  
  23  // All timestamps are verified UTC, open inclusive and close exclusive.
  24  // The caller supplies closed bid OHLC and explicit evidence for a session gap.
  25  class SnrFrame
  26  {
  27  private:
  28     MqlRates m_bars[100];
  29     bool m_highs[100],m_lows[100];
  30     int m_count,m_period,m_left,m_right;
  31     datetime m_next_open;
  32     double m_previous_close,m_atr;
  33     string m_symbol;
  34     ENUM_TIMEFRAMES m_frame;
  35  
  36     int Slot(const int index) const { return (index-1)%100; }
  37  
  38     void ConfirmPivot(SnrFrameClose &out)
  39     {
  40        const int pivot=m_count-m_right;
  41        if(m_left==0 || pivot<=m_left) return;
  42        const int slot=Slot(pivot);
  43        const double high=m_bars[slot].high,low=m_bars[slot].low;
  44        bool is_high=true,is_low=true;
  45        for(int i=pivot-m_left;i<=m_count;i++)
  46        {
  47           if(i==pivot) continue;
  48           const int other=Slot(i);
  49           if(high<=m_bars[other].high) is_high=false;
  50           if(low>=m_bars[other].low) is_low=false;
  51        }
  52        if(!is_high && !is_low) return;
  53        m_highs[slot]=is_high;
  54        m_lows[slot]=is_low;
  55        out.pivot_time=m_bars[slot].time;
  56        out.pivot_index=pivot;
  57        out.pivot_high=is_high;
  58        out.pivot_low=is_low;
  59        if(is_high) out.pivot_high_price=high;
  60        if(is_low) out.pivot_low_price=low;
  61     }
  62  
  63     SnrTrend Trend() const
  64     {
  65        if(m_left==0) return SNR_TREND_UNKNOWN;
  66        double highs[2],lows[2];
  67        int nh=0,nl=0;
  68        for(int i=m_count;i>0 && i>m_count-100;i--)
  69        {
  70           const int slot=Slot(i);
  71           if(nh<2 && m_highs[slot]) highs[nh++]=m_bars[slot].high;
  72           if(nl<2 && m_lows[slot]) lows[nl++]=m_bars[slot].low;
  73           if(nh==2 && nl==2) break;
  74        }
  75        if(nh<2 || nl<2) return SNR_TREND_UNKNOWN;
  76        if(highs[0]>highs[1] && lows[0]>lows[1]) return SNR_TREND_BULL;
  77        if(highs[0]<highs[1] && lows[0]<lows[1]) return SNR_TREND_BEAR;
  78        return SNR_TREND_NEUTRAL;
  79     }
  80  
  81  public:
  82     SnrFrame(void) { m_period=0; }
  83     string SymbolKey() const { return m_symbol; }
  84     ENUM_TIMEFRAMES Timeframe() const { return m_frame; }
  85     int Count() const { return m_count; }
  86  
  87     bool Init(const string symbol,const ENUM_TIMEFRAMES frame,const datetime origin,
  88               const double predecessor_close)
  89     {
  90        m_period=0;
  91        m_count=0;
  92        if(symbol=="" || origin<0 || origin>SNR_MAX_DATETIME ||
  93           !MathIsValidNumber(predecessor_close) || predecessor_close<=0 ||
  94           (frame!=PERIOD_M15 && frame!=PERIOD_H1 && frame!=PERIOD_H4)) return false;
  95        m_symbol=symbol;
  96        m_frame=frame;
  97        m_period=PeriodSeconds(frame);
  98        m_left=(frame==PERIOD_H4 ? 5 : (frame==PERIOD_H1 ? 3 : 0));
  99        m_right=(frame==PERIOD_H4 ? 3 : (frame==PERIOD_H1 ? 2 : 0));
 100        m_next_open=origin;
 101        m_previous_close=predecessor_close;
 102        m_atr=0;
 103        return true;
 104     }
 105  
 106     bool RecentRange(const int first_index,const int last_index,
 107                      double &min_close,double &max_close) const
 108     {
 109        min_close=0;
 110        max_close=0;
 111        if(m_period<=0 || first_index<1 || last_index<first_index || last_index>m_count ||
 112           first_index<=m_count-100) return false;
 113        min_close=m_bars[Slot(first_index)].close;
 114        max_close=min_close;
 115        for(int i=first_index+1;i<=last_index;i++)
 116        {
 117           const double value=m_bars[Slot(i)].close;
 118           min_close=MathMin(min_close,value);
 119           max_close=MathMax(max_close,value);
 120        }
 121        return true;
 122     }
 123  
 124     bool Advance(const MqlRates &bar,const datetime as_of,const bool verified_gap,SnrFrameClose &out)
 125     {
 126        ZeroMemory(out);
 127        if(m_period<=0) { out.reason="UNINITIALIZED"; return false; }
 128        if(as_of<0 || as_of>SNR_MAX_DATETIME || bar.time<0 ||
 129           bar.time>(datetime)((long)SNR_MAX_DATETIME-m_period))
 130        { out.reason="INVALID_TIME"; return false; }
 131        const datetime end=bar.time+m_period;
 132        if(as_of<end) { out.reason="FORMING_BAR"; return false; }
 133        if(!MathIsValidNumber(bar.open) || !MathIsValidNumber(bar.high) ||
 134           !MathIsValidNumber(bar.low) || !MathIsValidNumber(bar.close) ||
 135           bar.low<=0 || bar.high<MathMax(bar.open,bar.close) ||
 136           bar.low>MathMin(bar.open,bar.close))
 137        { out.reason="INVALID_BID_BAR"; return false; }
 138        if(m_count>0 && bar.time==m_bars[Slot(m_count)].time)
 139        {
 140           const int last=Slot(m_count);
 141           if(m_bars[last].high!=bar.high || m_bars[last].low!=bar.low ||
 142              m_bars[last].open!=bar.open || m_bars[last].close!=bar.close)
 143           { out.reason="REVISED_BAR"; return false; }
 144           out.reason="ALREADY_CLOSED";
 145           return true;
 146        }
 147        if(bar.time<m_next_open) { out.reason="OUT_OF_ORDER"; return false; }
 148        if(bar.time>m_next_open && (m_count==0 || !verified_gap))
 149        { out.reason="MISSING_BARS"; return false; }
 150        if(m_count==2147483647) { out.reason="SEQUENCE_EXHAUSTED"; return false; }
 151  
 152        const double tr=MathMax(bar.high-bar.low,
 153                                MathMax(MathAbs(bar.high-m_previous_close),MathAbs(bar.low-m_previous_close)));
 154        const int index=m_count+1;
 155        // Incremental mean for the first 14 valid TRs; then Wilder's 1/14 update.
 156        m_atr+=(tr-m_atr)/(index<14 ? index : 14);
 157        m_count=index;
 158        const int slot=Slot(index);
 159        m_bars[slot]=bar;
 160        m_highs[slot]=false;
 161        m_lows[slot]=false;
 162        m_previous_close=bar.close;
 163        m_next_open=end;
 164        out.advanced=true;
 165        out.reason="CLOSED";
 166        out.index=index;
 167        out.close_time=end;
 168        out.atr_valid=index>=14;
 169        if(out.atr_valid) out.atr=m_atr;
 170        out.warm=index>250;
 171        ConfirmPivot(out);
 172        out.trend=Trend();
 173        return true;
 174     }
 175  };
 176  #endif
~~~~

## MQL5/Include/SnR/TesterFeed.mqh

~~~~text
   1  #ifndef SNR_TESTER_FEED
   2  #define SNR_TESTER_FEED
   3  #include "Analytics.mqh"
   4  #include "Sessions.mqh"
   5  struct SnrTesterWindow
   6  {
   7     datetime date,open,end,cutoff;
   8  };
   9  class CSnrTesterFrame
  10  {
  11  public:
  12     CSnrMarketSeries data;
  13     SnrExpectedBar bars[];
  14     int cursor;
  15     bool Range(datetime first,int count,int seconds)
  16     {
  17        int n=ArraySize(bars);
  18        if(count<=0 || count>10000000 || first<=0 || (n>0 && first<bars[n-1].open_utc+seconds) ||
  19           ArrayResize(bars,n+count,4096)!=n+count) return false;
  20        for(int i=0;i<count;i++)
  21        {
  22           bars[n+i].open_utc=(datetime)((long)first+i*(long)seconds);
  23           bars[n+i].verified_gap_before=i==0 && n>0 && first!=bars[n-1].open_utc+seconds;
  24        }
  25        return true;
  26     }
  27     bool Read(datetime utc,MqlRates &bar,string &why)
  28     {
  29        MqlRates one[];
  30        if(!data.ReadClosed(cursor,1,utc,one,why)) return false;
  31        bar=one[0]; return true;
  32     }
  33  };
  34  class CSnrTesterFeed
  35  {
  36  public:
  37     CSnrAnalytics analytics;
  38     CSnrTesterFrame frames[3];
  39     string pair,mapped;
  40     double fee,slippage;
  41     SnrTesterWindow windows[];
  42     SnrSignal signal;
  43     bool initialized;
  44     int entry_cutoff_minutes;
  45     CSnrTesterFeed(void) { initialized=false; entry_cutoff_minutes=960; }
  46     bool Init(const SnrOffsetInterval &offset[])
  47     {
  48        if(StringLen(mapped)==0 || !SymbolSelect(mapped,true)) return false;
  49        ENUM_TIMEFRAMES periods[3]={PERIOD_M15,PERIOD_H1,PERIOD_H4};
  50        string why;
  51        for(int i=0;i<3;i++)
  52        {
  53           frames[i].cursor=0;
  54           if(!frames[i].data.Init(pair,mapped,periods[i],frames[i].bars,offset,why) ||
  55              frames[0].bars[0].open_utc!=frames[i].bars[0].open_utc) return false;
  56        }
  57        initialized=false; return ArraySize(windows)>0;
  58     }
  59     // Require an explicit full-day closure, not merely an ineligible entry hour.
  60     bool ClosedBetween(datetime lower,datetime upper,const SnrOffsetInterval &ny[])
  61     {
  62        datetime a,b;
  63        if(upper<lower || SnrConvertTime(ny,lower,false,a)!=SNR_TIME_OK ||
  64           SnrConvertTime(ny,upper,false,b)!=SNR_TIME_OK) return false;
  65        datetime date=a-a%86400;
  66        if(date!=b-b%86400) return false;
  67        bool closed=false;
  68        for(int i=0;i<ArraySize(windows);i++) if(windows[i].date==date)
  69        {
  70           if(windows[i].end!=0) return false;
  71           closed=true;
  72        }
  73        return closed;
  74     }
  75     bool Session(datetime utc,const SnrOffsetInterval &uk[],const SnrOffsetInterval &ny[],SnrSessionResult &out)
  76     {
  77        datetime local;
  78        if(SnrConvertTime(ny,utc,false,local)!=SNR_TIME_OK) return false;
  79        datetime date=local-local%86400;
  80        SnrBrokerWindow w[];
  81        SnrSessionDay day={}; day.symbol=pair; day.ny_date=date;
  82        for(int i=0;i<ArraySize(windows);i++)
  83        {
  84           if(windows[i].date!=date) continue;
  85           if(windows[i].end==0) { day.holiday=true; break; }
  86           int n=ArraySize(w); if(ArrayResize(w,n+1)!=n+1) return false;
  87           w[n].open_utc=windows[i].open; w[n].close_utc=windows[i].end;
  88           day.broker_close_utc=windows[i].end; day.entry_cutoff_utc=windows[i].cutoff;
  89        }
  90        return SnrSessionAt(pair,utc,day,uk,ny,w,out,entry_cutoff_minutes);
  91     }
  92     bool Advance(datetime utc,long day,const SnrOffsetInterval &offset[],string &why)
  93     {
  94        if(!initialized)
  95        {
  96           datetime origin=frames[0].bars[0].open_utc,server;
  97           if(utc<origin) return true;
  98           if(SnrConvertTime(offset,origin,false,server)!=SNR_TIME_OK) return false;
  99           int shift=iBarShift(mapped,PERIOD_M15,server,true);
 100           if(shift<0) return false;
 101           double predecessor=iClose(mapped,PERIOD_M15,shift+1);
 102           if(!analytics.Init(pair,origin,predecessor)) return false;
 103           initialized=true;
 104        }
 105        while(true)
 106        {
 107           datetime closes[3];
 108           int seconds[3]={900,3600,14400};
 109           datetime end=utc+1;
 110           for(int i=0;i<3;i++)
 111           {
 112              int cursor=frames[i].cursor;
 113              closes[i]=cursor<ArraySize(frames[i].bars) ? frames[i].bars[cursor].open_utc+seconds[i] : utc+1;
 114              if(closes[i]<end) end=closes[i];
 115           }
 116           if(end>utc) break;
 117           bool m15=closes[0]==end,h1=closes[1]==end,h4=closes[2]==end;
 118           MqlRates bar={},hour={},four={};
 119           if((m15 && !frames[0].Read(end,bar,why)) || (h1 && !frames[1].Read(end,hour,why)) ||
 120              (h4 && !frames[2].Read(end,four,why)))
 121           { why=TimeToString(end)+" "+why; return false; }
 122           if(m15)
 123           {
 124              if(!analytics.AdvanceScheduled(frames[0].data,frames[1].data,frames[2].data,bar,end,day,h1,hour,h4,four,signal))
 125              { why=TimeToString(end)+" "+signal.reason; return false; }
 126              frames[0].cursor++;
 127           }
 128           else
 129           {
 130              if(!analytics.AdvanceHigherScheduled(frames[1].data,frames[2].data,end,h1,hour,h4,four,why))
 131              { why=TimeToString(end)+" "+why; return false; }
 132              ZeroMemory(signal); // no fabricated M15 confirmation
 133           }
 134           if(h1) frames[1].cursor++;
 135           if(h4) frames[2].cursor++;
 136        }
 137        return true;
 138     }
 139  };
 140  #endif
~~~~

## MQL5/Include/SnR/Types.mqh

~~~~text
   1  #ifndef SNR_TYPES_MQH
   2  #define SNR_TYPES_MQH
   3  
   4  // Upper bound shared by manifest coverage and the offset table reader.
   5  const datetime SNR_MAX_DATETIME=D'3000.12.31 23:59:59';
   6  
   7  struct SnrConfig
   8  {
   9     string profile;          // Synthetic foundation profiles only.
  10     string run_id;
  11     string series_ids[];     // Ordered, case-sensitive, unique synthetic IDs.
  12  };
  13  
  14  struct SnrManifest
  15  {
  16     int schema;
  17     string revision;
  18     string config_sha256;
  19     string source_sha256;
  20     string input_sha256;
  21     string calendar_sha256;
  22     datetime coverage_from;
  23     datetime coverage_until; // Exclusive UTC bound.
  24  };
  25  
  26  struct SnrOffsetInterval
  27  {
  28     datetime from_utc;
  29     datetime until_utc;
  30     int offset_seconds;
  31  };
  32  
  33  struct SnrJournalRecord
  34  {
  35     long sequence;
  36     bool checkpoint;         // Complete caller-owned state if true.
  37     string payload;
  38  };
  39  
  40  #endif
~~~~

## MQL5/Include/SnR/Zones.mqh

~~~~text
   1  #ifndef SNR_ZONES_MQH
   2  #define SNR_ZONES_MQH
   3  #include "Structure.mqh"
   4  
   5  struct SnrZoneView
   6  {
   7     string id;
   8     bool support;
   9     double lower,upper;
  10     datetime created;
  11     int version,visits,bounces,constituents,first_index,last_index,age,lineage_age;
  12     long lock_day;
  13  };
  14  
  15  struct SnrZoneVisit
  16  {
  17     string id,outcome;
  18     int version,age,dwell;
  19     datetime start,end;
  20     double prior_close,favorable_excursion,adverse_excursion;
  21     bool pierced;
  22  };
  23  
  24  struct SnrZoneSlot
  25  {
  26     SnrZoneView view;
  27     SnrZoneVisit visit;
  28  };
  29  
  30  struct SnrEndedZone
  31  {
  32     SnrZoneView view;
  33     datetime end;
  34     string reason;
  35  };
  36  
  37  struct SnrPivotDisposition
  38  {
  39     string key,lineage,reason;
  40     datetime confirmed;
  41     int version;
  42  };
  43  
  44  class CSnrZoneBook
  45  {
  46  private:
  47     string symbol;
  48     ENUM_TIMEFRAMES frame;
  49     int last_index;
  50     datetime last_close,last_visit;
  51     bool healthy;
  52     SnrZoneSlot active[];
  53     SnrEndedZone archive[];
  54     SnrZoneVisit events[];
  55     SnrPivotDisposition pivots[];
  56  
  57     bool Fault(void) { healthy=false; return false; }
  58     bool Price(const double value) const { return MathIsValidNumber(value) && value>0; }
  59     int Find(const string id) const
  60     {
  61        for(int i=0;i<ArraySize(active);i++) if(active[i].view.id==id) return i;
  62        return -1;
  63     }
  64     bool EndVisit(const int i,const datetime end,const string outcome)
  65     {
  66        if(active[i].visit.dwell==0) return true;
  67        int n=ArraySize(events);
  68        if(ArrayResize(events,n+1,256)!=n+1) return Fault();
  69        active[i].visit.end=end;
  70        active[i].visit.outcome=outcome;
  71        events[n]=active[i].visit;
  72        if(outcome=="BOUNCE" || outcome=="RECLAIM" || outcome=="PENETRATION")
  73           active[i].view.visits++;
  74        if(outcome=="BOUNCE") active[i].view.bounces++;
  75        ZeroMemory(active[i].visit);
  76        return true;
  77     }
  78     bool Archive(const int i,const datetime at,const string reason)
  79     {
  80        if(!EndVisit(i,at,"CENSORED_"+reason)) return false;
  81        int n=ArraySize(archive);
  82        if(ArrayResize(archive,n+1,128)!=n+1) return Fault();
  83        archive[n].view=active[i].view;
  84        archive[n].view.age=last_index-archive[n].view.last_index;
  85        archive[n].view.lineage_age=last_index-archive[n].view.first_index;
  86        archive[n].end=at;
  87        archive[n].reason=reason;
  88        return true;
  89     }
  90     bool Retire(const int i,const datetime at,const string reason)
  91     {
  92        if(!Archive(i,at,reason)) return false;
  93        // Preserve active order so deterministic evidence ordering survives removals.
  94        int n=ArraySize(active);
  95        for(int j=i+1;j<n;j++) active[j-1]=active[j];
  96        return ArrayResize(active,n-1)==n-1 || Fault();
  97     }
  98     bool AddPivot(const SnrFrameClose &bar,const bool support,const double price,
  99                   const double min_close,const double max_close)
 100     {
 101        string key=symbol+"/"+IntegerToString((int)frame)+"/"+
 102                   StringFormat("%012I64d",(long)bar.pivot_time)+(support ? "/L" : "/H");
 103        int n=ArraySize(pivots);
 104        if(ArrayResize(pivots,n+1,256)!=n+1) return Fault();
 105        pivots[n].key=key;
 106        pivots[n].confirmed=bar.close_time;
 107        if(!bar.atr_valid) { pivots[n].reason="ATR_UNAVAILABLE"; return true; }
 108        double half=(frame==PERIOD_H4 ? 0.35 : 0.30)*bar.atr;
 109        double lower=price-half,upper=price+half;
 110        if(!MathIsValidNumber(lower) || !MathIsValidNumber(upper) || upper<=lower) return Fault();
 111        if(support ? min_close<lower : max_close>upper)
 112        { pivots[n].reason="PRECONFIRMATION_BREACH"; return true; }
 113  
 114        int winner=-1;
 115        double best=0;
 116        for(int i=0;i<ArraySize(active);i++)
 117        {
 118           SnrZoneView v=active[i].view;
 119           if(v.support!=support || v.lower>upper || v.upper<lower) continue;
 120           double width=MathMax(v.upper,upper)-MathMin(v.lower,lower);
 121           if(width>1.5*bar.atr) continue;
 122           double distance=MathAbs(price-(v.lower+(v.upper-v.lower)/2.0));
 123           if(winner>=0 && (distance>best || (distance==best &&
 124              (v.created>active[winner].view.created ||
 125               (v.created==active[winner].view.created &&
 126                StringCompare(v.id,active[winner].view.id)>=0))))) continue;
 127           winner=i;
 128           best=distance;
 129        }
 130        if(winner>=0)
 131        {
 132           if(!Archive(winner,bar.close_time,"MERGED")) return false;
 133           active[winner].view.lower=MathMin(active[winner].view.lower,lower);
 134           active[winner].view.upper=MathMax(active[winner].view.upper,upper);
 135           active[winner].view.version++;
 136           active[winner].view.constituents++;
 137           active[winner].view.visits=0;
 138           active[winner].view.bounces=0;
 139           pivots[n].reason="MERGED";
 140        }
 141        else
 142        {
 143           winner=ArraySize(active);
 144           if(ArrayResize(active,winner+1,64)!=winner+1) return Fault();
 145           ZeroMemory(active[winner]);
 146           active[winner].view.id=key;
 147           active[winner].view.support=support;
 148           active[winner].view.created=bar.close_time;
 149           active[winner].view.lower=lower;
 150           active[winner].view.upper=upper;
 151           active[winner].view.version=1;
 152           active[winner].view.constituents=1;
 153           active[winner].view.first_index=bar.index;
 154           pivots[n].reason="CREATED";
 155        }
 156        active[winner].view.last_index=bar.index;
 157        pivots[n].lineage=active[winner].view.id;
 158        pivots[n].version=active[winner].view.version;
 159        return true; // Both constituent intervals have passed the current close test.
 160     }
 161  public:
 162     CSnrZoneBook(void) { healthy=false; }
 163     bool Init(const string symbol_id,const ENUM_TIMEFRAMES tf)
 164     {
 165        if(symbol_id=="" || (tf!=PERIOD_H1 && tf!=PERIOD_H4)) return Fault();
 166        symbol=symbol_id; frame=tf; last_index=0; last_close=0; last_visit=0;
 167        ArrayFree(active); ArrayFree(archive); ArrayFree(events); ArrayFree(pivots);
 168        healthy=true; return true;
 169     }
 170     bool ApplyClose(const SnrFrameClose &bar,const double close,
 171                     const double min_close,const double max_close)
 172     {
 173        if(!healthy || !bar.advanced || bar.index!=last_index+1 || bar.close_time<=last_close ||
 174           bar.close_time<last_visit || !Price(close) ||
 175           (bar.atr_valid && (!MathIsValidNumber(bar.atr) || bar.atr<0))) return Fault();
 176        if(bar.pivot_high || bar.pivot_low)
 177        {
 178           if(bar.pivot_index<1 || bar.pivot_index>=bar.index || bar.pivot_time>=bar.close_time ||
 179              (bar.pivot_high && !Price(bar.pivot_high_price)) ||
 180              (bar.pivot_low && !Price(bar.pivot_low_price))) return Fault();
 181           if(bar.atr_valid && (!Price(min_close) || !Price(max_close) ||
 182                                min_close>close || max_close<close)) return Fault();
 183        }
 184        last_index=bar.index;
 185        for(int i=ArraySize(active)-1;i>=0;i--)
 186        {
 187           SnrZoneView v=active[i].view;
 188           if(v.support ? close<v.lower : close>v.upper)
 189           { if(!Retire(i,bar.close_time,"BROKEN")) return false; }
 190           else if(bar.index-v.last_index>=100 && !Retire(i,bar.close_time,"EXPIRED")) return false;
 191        }
 192        if(bar.pivot_high && !AddPivot(bar,false,bar.pivot_high_price,min_close,max_close)) return false;
 193        if(bar.pivot_low && !AddPivot(bar,true,bar.pivot_low_price,min_close,max_close)) return false;
 194        last_close=bar.close_time;
 195        return true;
 196     }
 197     bool Observe(const datetime end,const double previous_close,const double high,
 198                  const double low,const double close)
 199     {
 200        if(!healthy || end<=last_visit || end<=last_close || !Price(previous_close) ||
 201           !Price(low) || !Price(high) || !Price(close) || close<low || close>high) return Fault();
 202        for(int i=0;i<ArraySize(active);i++)
 203        {
 204           SnrZoneView v=active[i].view;
 205           if(active[i].visit.dwell==0)
 206           {
 207              if(low>v.upper || high<v.lower ||
 208                 (v.support ? previous_close<=v.upper : previous_close>=v.lower)) continue;
 209              active[i].visit.id=v.id;
 210              active[i].visit.version=v.version;
 211              active[i].visit.start=end-PeriodSeconds(PERIOD_M15);
 212              active[i].visit.age=last_index-v.last_index;
 213              active[i].visit.prior_close=previous_close;
 214           }
 215           active[i].visit.dwell++;
 216           double adverse=v.support ? v.lower-low : high-v.upper;
 217           double favorable=v.support ? high-v.upper : v.lower-low;
 218           active[i].visit.adverse_excursion=MathMax(active[i].visit.adverse_excursion,adverse);
 219           active[i].visit.favorable_excursion=MathMax(active[i].visit.favorable_excursion,favorable);
 220           if(adverse>0) active[i].visit.pierced=true;
 221           bool won=v.support ? close>v.upper : close<v.lower;
 222           bool lost=v.support ? close<v.lower : close>v.upper;
 223           if(won && !EndVisit(i,end,active[i].visit.pierced ? "RECLAIM" : "BOUNCE")) return false;
 224           if(lost && !EndVisit(i,end,"PENETRATION")) return false;
 225        }
 226        last_visit=end;
 227        return true;
 228     }
 229     bool FinishObservation(const datetime at)
 230     {
 231        if(!healthy || at<last_visit || at<last_close) return Fault();
 232        for(int i=0;i<ArraySize(active);i++) if(!EndVisit(i,at,"CENSORED_END")) return false;
 233        return true;
 234     }
 235     bool Snapshot(SnrZoneView &out[]) const
 236     {
 237        int n=ArraySize(active);
 238        if(!healthy || ArrayResize(out,n)!=n) return false;
 239        for(int i=0;i<n;i++)
 240        {
 241           out[i]=active[i].view;
 242           out[i].age=last_index-out[i].last_index;
 243           out[i].lineage_age=last_index-out[i].first_index;
 244        }
 245        return true;
 246     }
 247     string Status(const string id,const int version) const
 248     {
 249        if(!healthy) return "BOOK_INVALID";
 250        int i=Find(id);
 251        if(i<0) return "ZONE_RETIRED";
 252        return active[i].view.version==version ? "ACTIVE" : "VERSION_CHANGED";
 253     }
 254     bool Lock(const string id,const long day)
 255     {
 256        int i=Find(id);
 257        if(!healthy || i<0 || day<=0 || day<active[i].view.lock_day) return false;
 258        active[i].view.lock_day=day;
 259        return true;
 260     }
 261     bool Locked(const string id,const long day) const
 262     {
 263        int i=Find(id);
 264        return healthy && i>=0 && day>0 && active[i].view.lock_day==day;
 265     }
 266     bool Archived(const string id,const int version,SnrEndedZone &out) const
 267     {
 268        for(int i=ArraySize(archive)-1;i>=0;i--)
 269           if(archive[i].view.id==id && archive[i].view.version==version)
 270           { out=archive[i]; return true; }
 271        return false;
 272     }
 273     int EventCount(void) const { return ArraySize(events); }
 274     bool Event(const int index,SnrZoneVisit &out) const
 275     {
 276        if(index<0 || index>=ArraySize(events)) return false;
 277        out=events[index]; return true;
 278     }
 279     int PivotCount(void) const { return ArraySize(pivots); }
 280     bool Pivot(const int index,SnrPivotDisposition &out) const
 281     {
 282        if(index<0 || index>=ArraySize(pivots)) return false;
 283        out=pivots[index]; return true;
 284     }
 285     // Clone a verified in-process replay boundary, including incomplete visits
 286     // and retired evidence. Disk persistence is handled by the coordinator.
 287     bool CopyFrom(const CSnrZoneBook &source)
 288     {
 289        if(GetPointer(this)==GetPointer(source)) return healthy;
 290        if(!source.healthy || !Init(source.symbol,source.frame)) return Fault();
 291        if(ArrayResize(active,ArraySize(source.active))!=ArraySize(source.active) ||
 292           ArrayResize(archive,ArraySize(source.archive))!=ArraySize(source.archive) ||
 293           ArrayResize(events,ArraySize(source.events))!=ArraySize(source.events) ||
 294           ArrayResize(pivots,ArraySize(source.pivots))!=ArraySize(source.pivots)) return Fault();
 295        for(int i=0;i<ArraySize(active);i++) active[i]=source.active[i];
 296        for(int i=0;i<ArraySize(archive);i++) archive[i]=source.archive[i];
 297        for(int i=0;i<ArraySize(events);i++) events[i]=source.events[i];
 298        for(int i=0;i<ArraySize(pivots);i++) pivots[i]=source.pivots[i];
 299        last_index=source.last_index; last_close=source.last_close; last_visit=source.last_visit;
 300        return true;
 301     }
 302  };
 303  #endif
~~~~

