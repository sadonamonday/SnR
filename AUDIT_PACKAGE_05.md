# 05  Numbered source

## MQL5/Experts/SnR/SnR_A1.mq5

~~~~text
   1  #property strict
   2  #include <SnR/A1/Foundation.mqh>
   3  
   4  #include <SnR/A1/Broker.mqh>
   5  
   6  input string ContextProfileFile=""; // Common Files dated calendar/bar profile
   7  input bool ExploratoryContextProfile=false;
   8  input double SwingReversalATR=1.0;
   9  input double CompressionATRRatio=0.80;
  10  input double TrendADX=25;
  11  input double RangeADX=20;
  12  input double EMASlopeThreshold=0.05;
  13  CA1ContextFeed context[7];
  14  SnrOffsetInterval contextOffsets[];
  15  A1Thresholds thresholds;
  16  bool contextActive=false;
  17  
  18  input bool DetectDoubleTurns=true;
  19  input bool DetectTriangles=true;
  20  input bool DetectFlags=true;
  21  input bool DetectWedges=true;
  22  input bool DetectCandles=true;
  23  input bool DetectInsideBars=true;
  24  input double PatternProximityM15ATR=0.50;
  25  
  26  input long FreshnessMs=-1; // Supply verified broker quote age for entry pricing
  27  input bool ReversalSetup=false;
  28  input bool BreakoutRetestSetup=false;
  29  input bool TrendContinuationSetup=false;
  30  input A1LevelSource LevelSource=A1_LEVEL_SWING;
  31  input A1RegimeFilter RegimeFilterMode=A1_REGIME_SETUP_SPECIFIC;
  32  input A1PatternFilter PatternFilterMode=A1_PATTERN_OFF;
  33  input A1EntryMode EntryMode=A1_MARKET_CONFIRMATION;
  34  input double StopLossATRBuffer=0.50;
  35  input double MaxSpreadToStopRatio=0.10;
  36  input A1TargetMode TargetMode=A1_TARGET_FIXED_R;
  37  input A1PositionMode PositionManagementMode=M0_FIXED;
  38  input double FixedTargetR=2.0;
  39  input double StructuralFallbackR=2.0;
  40  input double PartialTriggerR=1.0;
  41  input double PartialFinalR=3.0;
  42  input string TesterRunId=""; // Empty keeps analytical replay
  43  input bool CreateTesterRun=false;
  44  input long A1Magic=511506;
  45  input long DeviationPoints=-1;
  46  CA1Broker broker;
  47  bool testerOrders=false;
  48  input A1JournalLevel ResearchJournalLevel=A1_JOURNAL_RESEARCH;
  49  
  50  double initialBalance;
  51  bool journalOpen=false;
  52  void SnapshotInputs()
  53  {
  54     research.Meta("run",research.run);
  55     research.Meta("ea","SnR_A1-0.9");
  56     research.Meta("spec","A1-Part8");
  57     research.Meta("start_server",JI(TimeCurrent()));
  58     research.Meta("deposit",JN(initialBalance));
  59     research.Meta("currency",AccountInfoString(ACCOUNT_CURRENCY));
  60     research.Meta("server",AccountInfoString(ACCOUNT_SERVER));
  61     research.Meta("leverage",JI(AccountInfoInteger(ACCOUNT_LEVERAGE)));
  62     research.Meta("account_mode",EnumToString((ENUM_ACCOUNT_MARGIN_MODE)AccountInfoInteger(ACCOUNT_MARGIN_MODE)));
  63     research.Meta("terminal_build",JI(TerminalInfoInteger(TERMINAL_BUILD)));
  64     research.Meta("instruments","EURUSD GBPUSD USDJPY USDCHF USDCAD AUDUSD NZDUSD");
  65     research.Meta("classification",ExploratoryContextProfile ? "EXPLORATORY_UNVERIFIED" : "STRICT");
  66     research.Meta("limitations",(ExploratoryContextProfile ? "Provisional calendar and costs. " : "")+
  67        "Tester ticks only. Missing paths are blank. Dates are observed server timestamps.");
  68     research.Meta("input.ContextProfileFile",ContextProfileFile);
  69     research.Meta("input.ExploratoryContextProfile",JI(ExploratoryContextProfile));
  70     research.Meta("input.SwingReversalATR",JN(SwingReversalATR));
  71     research.Meta("input.CompressionATRRatio",JN(CompressionATRRatio));
  72     research.Meta("input.TrendADX",JN(TrendADX));
  73     research.Meta("input.RangeADX",JN(RangeADX));
  74     research.Meta("input.EMASlopeThreshold",JN(EMASlopeThreshold));
  75     research.Meta("input.DetectDoubleTurns",JI(DetectDoubleTurns));
  76     research.Meta("input.DetectTriangles",JI(DetectTriangles));
  77     research.Meta("input.DetectFlags",JI(DetectFlags));
  78     research.Meta("input.DetectWedges",JI(DetectWedges));
  79     research.Meta("input.DetectCandles",JI(DetectCandles));
  80     research.Meta("input.DetectInsideBars",JI(DetectInsideBars));
  81     research.Meta("input.PatternProximityM15ATR",JN(PatternProximityM15ATR));
  82     research.Meta("input.FreshnessMs",JI(FreshnessMs));
  83     research.Meta("input.ReversalSetup",JI(ReversalSetup));
  84     research.Meta("input.BreakoutRetestSetup",JI(BreakoutRetestSetup));
  85     research.Meta("input.TrendContinuationSetup",JI(TrendContinuationSetup));
  86     research.Meta("input.LevelSource",EnumToString(LevelSource));
  87     research.Meta("input.RegimeFilterMode",EnumToString(RegimeFilterMode));
  88     research.Meta("input.PatternFilterMode",EnumToString(PatternFilterMode));
  89     research.Meta("input.EntryMode",EnumToString(EntryMode));
  90     research.Meta("input.StopLossATRBuffer",JN(StopLossATRBuffer));
  91     research.Meta("input.MaxSpreadToStopRatio",JN(MaxSpreadToStopRatio));
  92     research.Meta("input.TargetMode",EnumToString(TargetMode));
  93     research.Meta("input.PositionManagementMode",EnumToString(PositionManagementMode));
  94     research.Meta("input.FixedTargetR",JN(FixedTargetR));
  95     research.Meta("input.StructuralFallbackR",JN(StructuralFallbackR));
  96     research.Meta("input.PartialTriggerR",JN(PartialTriggerR));
  97     research.Meta("input.PartialFinalR",JN(PartialFinalR));
  98     research.Meta("input.TesterRunId",TesterRunId);
  99     research.Meta("input.CreateTesterRun",JI(CreateTesterRun));
 100     research.Meta("input.A1Magic",JI(A1Magic));
 101     research.Meta("input.DeviationPoints",JI(DeviationPoints));
 102     research.Meta("input.ResearchJournalLevel",EnumToString(ResearchJournalLevel));
 103  }
 104  int OnInit()
 105  {
 106     A1Config c={ReversalSetup,BreakoutRetestSetup,TrendContinuationSetup,LevelSource,
 107                 RegimeFilterMode,PatternFilterMode,EntryMode,StopLossATRBuffer,
 108                 MaxSpreadToStopRatio,TargetMode,PositionManagementMode,ResearchJournalLevel};
 109     A1PatternOptions patterns={DetectDoubleTurns,DetectTriangles,DetectFlags,DetectWedges,
 110                                DetectCandles,DetectInsideBars,PatternProximityM15ATR};
 111     A1Policy policy={TargetMode,PositionManagementMode,StopLossATRBuffer,MaxSpreadToStopRatio,
 112                      FixedTargetR,StructuralFallbackR,PartialTriggerR,PartialFinalR};
 113     string reason;
 114     int status=A1InitStatus(c,(bool)MQLInfoInteger(MQL_TESTER),(bool)MQLInfoInteger(MQL_OPTIMIZATION),reason);
 115     A1Thresholds selected={SwingReversalATR,CompressionATRRatio,TrendADX,RangeADX,EMASlopeThreshold};
 116     thresholds=selected;
 117     if(status==INIT_SUCCEEDED && (!A1ThresholdsValid(thresholds) || !A1Measured(patterns.proximity) || patterns.proximity<0 || (ContextProfileFile=="" && ExploratoryContextProfile)))
 118     { reason="INVALID_CONTEXT_INPUTS"; status=INIT_PARAMETERS_INCORRECT; }
 119     if(status==INIT_SUCCEEDED && (!A1ValidPolicy(policy) || (CreateTesterRun && TesterRunId=="") ||
 120        (TesterRunId!="" && (!SnrId(TesterRunId) || A1Magic<=0 || FreshnessMs<=0 || ContextProfileFile=="" || DeviationPoints<0 ||
 121         (!c.reversal && !c.breakout_retest && !c.trend_continuation)))))
 122     { reason="INVALID_EXECUTION_INPUTS"; status=INIT_PARAMETERS_INCORRECT; }
 123     if(status==INIT_SUCCEEDED)
 124     {
 125        initialBalance=AccountInfoDouble(ACCOUNT_BALANCE);
 126        journalOpen=research.Open(TesterRunId,ResearchJournalLevel);
 127        if(!journalOpen) { research.Error("CSV_OPEN"); research.Close(); return INIT_FAILED; }
 128        SnapshotInputs();
 129        research.Checkpoint();
 130     }
 131     if(status==INIT_SUCCEEDED && ContextProfileFile!="")
 132     {
 133        if(!A1LoadContext(ContextProfileFile,ExploratoryContextProfile,context,contextOffsets,LevelSource,reason,CreateTesterRun)) status=INIT_FAILED;
 134        else
 135        {
 136           for(int i=0;i<7;i++)
 137           {
 138              datetime firstUTC;
 139              if(SnrConvertTime(contextOffsets,TimeCurrent(),true,firstUTC)!=SNR_TIME_OK)
 140              { reason="START_CLOCK"; status=INIT_FAILED; break; }
 141              context[i].testStart=firstUTC;
 142              if(CreateTesterRun && !context[i].Preflight(firstUTC,contextOffsets,reason)) status=INIT_FAILED;
 143              string symbol=context[i].mapped;
 144              research.Meta("map."+context[i].pair,symbol);
 145              research.Meta("terms."+context[i].pair,JN(SymbolInfoDouble(symbol,SYMBOL_TRADE_TICK_SIZE))+"|"+
 146                 JN(SymbolInfoDouble(symbol,SYMBOL_VOLUME_MIN))+"|"+JN(SymbolInfoDouble(symbol,SYMBOL_VOLUME_STEP))+"|"+
 147                 JN(context[i].fee)+"|"+JN(context[i].slippage));
 148              context[i].EnablePatterns(patterns);
 149              context[i].EnableSetups(c,FreshnessMs);
 150           }
 151           if(status!=INIT_SUCCEEDED) { research.Error(reason); return status; }
 152           if((c.reversal || c.breakout_retest || c.trend_continuation) && !EventSetTimer(1))
 153           { reason="SETUP_TIMER"; status=INIT_FAILED; }
 154           else if(TesterRunId!="" && !broker.Initialize(TesterRunId,CreateTesterRun,A1Magic,DeviationPoints,policy,ContextProfileFile))
 155           { reason="TESTER_RUN_OR_JOURNAL"; status=INIT_FAILED; }
 156           else { testerOrders=TesterRunId!=""; contextActive=!testerOrders || CreateTesterRun; }
 157        }
 158     }
 159     if(status!=INIT_SUCCEEDED) research.Error("INIT "+reason);
 160     if(journalOpen) research.Meta("execution",testerOrders ? "tester" : "disabled");
 161     return status;
 162  }
 163  
 164  void PumpA1(bool signals)
 165  {
 166     if(!contextActive && !testerOrders) return;
 167     datetime utc;
 168     static datetime lastKnown=0;
 169     static bool missingClock=false;
 170     datetime stamp=TimeTradeServer();
 171     if(SnrConvertTime(contextOffsets,stamp,true,utc)!=SNR_TIME_OK)
 172     {
 173        datetime lo,hi,day;
 174        SnrSessionResult first,last;
 175        bool closed=SnrTransitionBounds(contextOffsets,stamp,lo,hi);
 176        for(int k=0;k<7 && closed;k++)
 177           closed=context[k].Session(lo,first,day) && context[k].Session(hi,last,day) &&
 178                  first.reason=="BROKER_HOLIDAY" && last.reason=="BROKER_HOLIDAY";
 179        if(closed && SnrSafetyClock(lo,hi,lastKnown,utc))
 180        {
 181           lastKnown=utc;
 182           broker.Pump(context,contextOffsets,utc,false);
 183           return;
 184        }
 185        if(!missingClock) research.Error("UNRESOLVED_SERVER_TIME");
 186        missingClock=true;
 187        broker.Halt("CLOCK_UNRESOLVED");
 188        broker.Pump(context,contextOffsets,lastKnown,false);
 189        return;
 190     }
 191     research.now=utc; lastKnown=utc; missingClock=false;
 192     if(signals && contextActive)
 193     {
 194        string why;
 195        for(int k=0;k<7;k++)
 196        {
 197           if(!context[k].Advance(utc,contextOffsets,thresholds,false,why))
 198           {
 199              PrintFormat("strategy=A1 event=context_fault symbol=%s asof_utc=%I64d reason=%s regime=REG_UNKNOWN",
 200                          context[k].pair,(long)utc,why);
 201              research.Error(context[k].pair+" "+why);
 202              contextActive=false; broker.Halt(why);
 203              break;
 204           }
 205           context[k].PollEntry(utc,contextOffsets);
 206           if(!testerOrders && context[k].entry.state==PRICED_INTENT)
 207              context[k].Verdict("PRICED","EXECUTION_DISABLED");
 208        }
 209     }
 210     broker.Pump(context,contextOffsets,utc,signals && contextActive);
 211  }
 212  void OnTick() { PumpA1(true); }
 213  void OnTimer() { PumpA1(true); }
 214  void OnTradeTransaction(const MqlTradeTransaction &transaction,const MqlTradeRequest &request,const MqlTradeResult &result)
 215  {
 216     PumpA1(false);
 217  }
 218  double OnTester()
 219  {
 220     research.completed=true;
 221     research.Meta("equity_dd",JN(TesterStatistics(STAT_EQUITY_DD)));
 222     research.Meta("balance_dd",JN(TesterStatistics(STAT_BALANCE_DD)));
 223     research.Meta("tester_profit",JN(TesterStatistics(STAT_PROFIT)));
 224     return 0;
 225  }
 226  void OnDeinit(const int reason)
 227  {
 228     EventKillTimer();
 229     if(!journalOpen) return;
 230     for(int k=0;k<7;k++) context[k].Verdict("UNRESOLVED","RUN_END");
 231     broker.FinishRun();
 232     research.Meta("end_server",JI(TimeCurrent()));
 233     research.Meta("deinit",JI(reason));
 234     if(testerOrders) research.Account(initialBalance);
 235     else research.Meta("reconciliation","NO_EXECUTION");
 236     research.Close();
 237  }
~~~~

## MQL5/Include/SnR/A1/Broker.mqh

~~~~text
   1  #ifndef SNR_A1_BROKER
   2  #define SNR_A1_BROKER
   3  #include "Lifecycle.mqh"
   4  #include <SnR/Journal.mqh>
   5  
   6  struct A1Owned
   7  {
   8     string id;
   9     ulong order,exitOrder,position;
  10     bool uncertain,cancel,liquidate;
  11     datetime flatten,boundary;
  12     long amendmentMs,validatedUnits;
  13     double downside;
  14     A1Plan plan;
  15     A1Management manage;
  16     A1Record record;
  17  };
  18  
  19  string A1Checkpoint(string state,const A1Owned &owned[])
  20  {
  21     for(int i=0;i<7;i++)
  22        state+="\n"+owned[i].id+","+IntegerToString(owned[i].order)+","+IntegerToString(owned[i].position)+
  23            ","+IntegerToString(owned[i].exitOrder);
  24     return state;
  25  }
  26  bool A1Restore(string run,string payload,CSnrPortfolioRisk &risk,A1Owned &owned[])
  27  {
  28     string rows[];
  29     if(ArraySize(owned)!=7 || StringSplit(payload,'\n',rows)!=8) return false;
  30     for(int i=0;i<7;i++)
  31     {
  32        string fields[];
  33        if(StringSplit(rows[i+1],',',fields)!=4 || (StringLen(fields[0]) && !SnrDigest(fields[0]))) return false;
  34        owned[i].id=fields[0];
  35        owned[i].order=(ulong)StringToInteger(fields[1]);
  36        owned[i].position=(ulong)StringToInteger(fields[2]);
  37        owned[i].exitOrder=(ulong)StringToInteger(fields[3]);
  38     }
  39     return A1Checkpoint(rows[0],owned)==payload && risk.Restore(run,rows[0]);
  40  }
  41  
  42  bool A1Terminal(ulong ticket)
  43  {
  44     if(!ticket || !HistoryOrderSelect(ticket)) return false;
  45     ENUM_ORDER_STATE state=(ENUM_ORDER_STATE)HistoryOrderGetInteger(ticket,ORDER_STATE);
  46     return state==ORDER_STATE_FILLED || state==ORDER_STATE_CANCELED ||
  47            state==ORDER_STATE_EXPIRED || state==ORDER_STATE_REJECTED;
  48  }
  49  // Terminal status alone cannot prove that all fills have reached deal history.
  50  bool A1TerminalUnits(ulong order,double step,long &units)
  51  {
  52     double initial,left;
  53     units=0;
  54     if(!A1Terminal(order) || !HistoryOrderGetDouble(order,ORDER_VOLUME_INITIAL,initial) ||
  55        !HistoryOrderGetDouble(order,ORDER_VOLUME_CURRENT,left) || left<0 || initial<=0 || left>initial) return false;
  56     if(HistoryOrderGetInteger(order,ORDER_STATE)==ORDER_STATE_FILLED) return A1Grid(initial,step,units);
  57     return initial==left || A1Grid(initial-left,step,units);
  58  }
  59  bool A1Filling(string symbol,ENUM_ORDER_TYPE_FILLING &mode)
  60  {
  61     long flags;
  62     if(!SymbolInfoInteger(symbol,SYMBOL_FILLING_MODE,flags)) return false;
  63     if((flags&SYMBOL_FILLING_FOK)!=0) { mode=ORDER_FILLING_FOK; return true; }
  64     if((flags&SYMBOL_FILLING_IOC)!=0) { mode=ORDER_FILLING_IOC; return true; }
  65     return false;
  66  }
  67  bool A1BuildPlan(CA1ContextFeed &feed,const A1Policy &policy,datetime now,A1Plan &p)
  68  {
  69     string symbol=feed.mapped;
  70     A1Quote q=feed.entry.quote;
  71     A1Candidate c=feed.entry.selected;
  72     SnrSizingInput g={};
  73     g.point=q.point; g.buy=c.direction>0;
  74     if(!SymbolInfoInteger(symbol,SYMBOL_TRADE_STOPS_LEVEL,g.stops_level_points)) return A1Fail(p,"STOP_RULES");
  75     long entry;
  76     if(!A1Grid(q.bid,g.point,g.bid_points) || !A1Grid(q.ask,g.point,g.ask_points) ||
  77        !A1Grid(q.tick,g.point,g.tick_points) || !A1Grid(feed.entry.price,g.point,entry))
  78        return A1Fail(p,"PRICE_GRID");
  79     g.volume_unit=SymbolInfoDouble(symbol,SYMBOL_VOLUME_STEP);
  80     if(!SnrPositive(g.volume_unit)) return A1Fail(p,"VOLUME_GRID");
  81     g.step_units=1;
  82     g.min_units=(long)MathCeil(SymbolInfoDouble(symbol,SYMBOL_VOLUME_MIN)/g.volume_unit-1e-9);
  83     g.max_units=(long)MathFloor(SymbolInfoDouble(symbol,SYMBOL_VOLUME_MAX)/g.volume_unit+1e-9);
  84     g.commission_per_lot=feed.fee; g.adverse_slippage_per_lot=feed.slippage;
  85     g.equity=AccountInfoDouble(ACCOUNT_EQUITY); g.free_margin=AccountInfoDouble(ACCOUNT_MARGIN_FREE);
  86     long stop;
  87     if(!A1Stop(c,policy,g,entry,stop)) return A1Fail(p,"STOP_DISTANCE");
  88     ENUM_ORDER_TYPE side=g.buy ? ORDER_TYPE_BUY : ORDER_TYPE_SELL;
  89     double pnl;
  90     if(!OrderCalcProfit(side,symbol,1,feed.entry.price,stop*g.point,pnl) || pnl>=0 ||
  91        !OrderCalcMargin(side,symbol,1,feed.entry.price,g.margin_per_lot)) return A1Fail(p,"VALUATION");
  92     A1Level zones[];
  93     if(!feed.levels.Active(zones)) return A1Fail(p,"LEVEL_SNAPSHOT");
  94     if(!A1Size(c,zones,now,policy,g,entry,-pnl,p)) return false;
  95     p.terms.fingerprint=feed.entry.Intent();
  96     double gross;
  97     if(!OrderCalcProfit(side,symbol,1,feed.entry.price,p.reference*g.point,gross) ||
  98        !A1RewardOK(p,gross,-pnl)) return A1Fail(p,"NET_REWARD_BELOW_1_2");
  99     return true;
 100  }
 101  
 102  class CA1Broker
 103  {
 104  private:
 105     CSnrPortfolioRisk risk;
 106     CSnrJournal journal;
 107     CSnrClosure closure[7];
 108     SnrProtection protection[7];
 109     A1Owned owned[7];
 110     A1Policy policy;
 111     long magic,deviation,sequence;
 112     bool fault,ready,recovering;
 113     double savedPeak,savedDay;
 114     bool savedDaily,savedBreaker;
 115     datetime lastUTC;
 116     void Fault(string why)
 117     {
 118        research.Error(why);
 119        fault=true;
 120     }
 121     bool Save()
 122     {
 123        string state=risk.ExportState(),error;
 124        if(state=="") { Fault("EMPTY_RISK_STATE"); return false; }
 125        state=A1Checkpoint(state,owned);
 126        if(!journal.Append(sequence+1,true,state,error))
 127        { Fault("RISK_CHECKPOINT "+error); return false; }
 128        sequence++;
 129        savedPeak=risk.Peak(); savedDay=risk.DayReference();
 130        savedDaily=risk.DailyLatched(); savedBreaker=risk.PeakLatched();
 131        return true;
 132     }
 133     bool Send(MqlTradeRequest &r,MqlTradeResult &z,string why)
 134     {
 135        if(!MQLInfoInteger(MQL_TESTER) || MQLInfoInteger(MQL_OPTIMIZATION)) return false;
 136        r.magic=(ulong)magic; r.deviation=(ulong)deviation;
 137        bool sent=OrderSend(r,z);
 138  
 139        return sent && (z.retcode==TRADE_RETCODE_DONE || z.retcode==TRADE_RETCODE_DONE_PARTIAL || z.retcode==TRADE_RETCODE_PLACED);
 140     }
 141     bool Ambiguous(const MqlTradeResult &z)
 142     { return !z.retcode || z.retcode==TRADE_RETCODE_TIMEOUT || z.retcode==TRADE_RETCODE_CONNECTION; }
 143  
 144     bool FindPosition(string symbol,A1Owned &o,ulong &ticket)
 145     {
 146        ticket=0;
 147        for(int j=PositionsTotal()-1;j>=0;j--)
 148        {
 149           ulong t=PositionGetTicket(j);
 150           if(!t) return false;
 151           if(PositionGetString(POSITION_SYMBOL)!=symbol) continue;
 152           ulong id=(ulong)PositionGetInteger(POSITION_IDENTIFIER);
 153           if(ticket || !id || PositionGetInteger(POSITION_MAGIC)!=magic || !o.order ||
 154              (o.position && o.position!=id)) return false;
 155           if(!o.position)
 156           {
 157              bool linked=OrderSelect(o.order) && OrderGetInteger(ORDER_MAGIC)==magic &&
 158                          (ulong)OrderGetInteger(ORDER_POSITION_ID)==id;
 159              if(!linked && (!HistoryOrderSelect(o.order) || HistoryOrderGetInteger(o.order,ORDER_MAGIC)!=magic ||
 160                 (ulong)HistoryOrderGetInteger(o.order,ORDER_POSITION_ID)!=id)) return false;
 161              o.position=id;
 162           }
 163           ticket=t;
 164        }
 165        return !ticket || PositionSelectByTicket(ticket);
 166     }
 167     void Cancel(string symbol,A1Owned &o)
 168     {
 169        if(!o.order || !OrderSelect(o.order)) return;
 170        if(OrderGetInteger(ORDER_MAGIC)!=magic || OrderGetString(ORDER_SYMBOL)!=symbol)
 171        { Fault("ORDER_OWNERSHIP"); return; }
 172        MqlTradeRequest r={}; MqlTradeResult result={};
 173        r.action=TRADE_ACTION_REMOVE; r.symbol=symbol; r.order=o.order;
 174        bool sent=Send(r,result,"CANCEL_RESIDUAL");
 175        research.Event(o.record.sid,o.position,"CANCEL_REQUEST","","",0,sent ? o.record.cancellation : "FAILED",result.retcode,o.order);
 176     }
 177     bool Close(string symbol,A1Owned &o,ulong ticket,long units,string why)
 178     {
 179        if(o.exitOrder && !A1Terminal(o.exitOrder)) return false;
 180        if(!PositionSelectByTicket(ticket) || PositionGetInteger(POSITION_MAGIC)!=magic ||
 181           (ulong)PositionGetInteger(POSITION_IDENTIFIER)!=o.position || PositionGetString(POSITION_SYMBOL)!=symbol ||
 182           (PositionGetInteger(POSITION_TYPE)==POSITION_TYPE_BUY)!=o.plan.terms.buy)
 183        { Fault("EXIT_OWNERSHIP"); return false; }
 184        if(!HistorySelectByPosition(o.position) || HistoryDealsTotal()==0) { Fault("EXIT_HISTORY"); return false; }
 185        for(int j=0;j<HistoryDealsTotal();j++)
 186        {
 187           ulong deal=HistoryDealGetTicket(j);
 188           if(!deal || HistoryDealGetInteger(deal,DEAL_MAGIC)!=magic ||
 189              (HistoryDealGetInteger(deal,DEAL_ENTRY)==DEAL_ENTRY_IN &&
 190               (ulong)HistoryDealGetInteger(deal,DEAL_ORDER)!=o.order)) { Fault("MIXED_OWNERSHIP"); return false; }
 191        }
 192        if(!PositionSelectByTicket(ticket)) return false;
 193        double lots=units*o.plan.terms.volume_unit;
 194        if(units<=0 || lots>PositionGetDouble(POSITION_VOLUME)+1e-9) return false;
 195        MqlTick tick;
 196        MqlTradeRequest r={}; MqlTradeResult result={};
 197        if(!SymbolInfoTick(symbol,tick) || !A1Filling(symbol,r.type_filling)) { Fault("EXIT_QUOTE"); return false; }
 198        r.action=TRADE_ACTION_DEAL; r.symbol=symbol; r.position=ticket; r.volume=lots;
 199        r.type=o.plan.terms.buy ? ORDER_TYPE_SELL : ORDER_TYPE_BUY;
 200        r.price=o.plan.terms.buy ? tick.bid : tick.ask;
 201        bool partial=why=="PARTIAL";
 202        if(!partial) research.Event(o.record.sid,o.position,"SAFETY","","",lots,why,0,o.order);
 203        if(partial) r.comment="A1partial";
 204        else o.record.request=why;
 205        bool ok=Send(r,result,why);
 206        research.Event(o.record.sid,o.position,partial ? "PARTIAL_REQUEST" : "EXIT_REQUEST","","",lots,why,result.retcode,result.order);
 207        if(!ok) research.Event(o.record.sid,o.position,partial ? "PARTIAL_FAILED" : "EXIT_FAILED","","",lots,why,result.retcode,result.order);
 208        if(partial && ok)
 209        {
 210           o.record.partialOrder=result.order;
 211           int n=ArraySize(o.record.partialTickets);
 212           if(ArrayResize(o.record.partialTickets,n+1)==n+1) o.record.partialTickets[n]=result.order;
 213           else research.Error("PARTIAL_TICKET_MEMORY");
 214        }
 215        if(ok && result.order) { o.exitOrder=result.order; Save(); return true; }
 216        if(ok || Ambiguous(result))
 217        {
 218           o.exitOrder=result.order ? result.order : ULONG_MAX;
 219           Fault("AMBIGUOUS_EXIT"); Save();
 220        }
 221        return false;
 222     }
 223     bool ReadLedger(string symbol,A1Owned &o,SnrExecutionLedger &ledger,long &partial,long &firstMs,
 224                     const SnrOffsetInterval &offset[])
 225     {
 226        partial=0; firstMs=0;
 227        bool terminal=A1Terminal(o.order);
 228        if(!o.position || !HistorySelectByPosition(o.position) ||
 229           !ledger.Reserve(o.plan.terms) || !ledger.MarkSendAttempt()) return false;
 230        for(int j=0;j<HistoryDealsTotal();j++)
 231        {
 232           ulong deal=HistoryDealGetTicket(j);
 233           if(!deal || HistoryDealGetInteger(deal,DEAL_MAGIC)!=magic || HistoryDealGetString(deal,DEAL_SYMBOL)!=symbol)
 234              return false;
 235           long kind=HistoryDealGetInteger(deal,DEAL_ENTRY);
 236           if(kind!=DEAL_ENTRY_IN && kind!=DEAL_ENTRY_OUT) return false;
 237           ulong order=(ulong)HistoryDealGetInteger(deal,DEAL_ORDER);
 238           SnrExecDeal d={}; d.id=deal; d.entry=kind==DEAL_ENTRY_IN;
 239           if(d.entry && order!=o.order) return false;
 240           long ms=HistoryDealGetInteger(deal,DEAL_TIME_MSC);
 241           datetime utc;
 242           if(SnrConvertTime(offset,(datetime)(ms/1000),true,utc)!=SNR_TIME_OK) return false;
 243           if(d.entry && !firstMs) firstMs=(long)utc*1000+ms%1000;
 244           if(utc>=o.boundary) Fault("OVERNIGHT");
 245           if(!A1Grid(HistoryDealGetDouble(deal,DEAL_VOLUME),o.plan.terms.volume_unit,d.units)) return false;
 246           // Convert each executable tick before calculating a potentially fractional VWAP.
 247           long points;
 248           if(!A1Grid(HistoryDealGetDouble(deal,DEAL_PRICE),o.plan.point,points) ||
 249              points%o.plan.terms.tick_points!=0) return false;
 250           d.price_points=(double)points;
 251           d.gross=HistoryDealGetDouble(deal,DEAL_PROFIT);
 252           d.fees=HistoryDealGetDouble(deal,DEAL_FEE)+HistoryDealGetDouble(deal,DEAL_COMMISSION)+HistoryDealGetDouble(deal,DEAL_SWAP);
 253           if(!ledger.Deal(d)) return false;
 254           if(!d.entry && order==o.manage.partialOrder) partial+=d.units;
 255        }
 256        long expected;
 257        return !ledger.HasConflict() && (!terminal || (A1TerminalUnits(o.order,o.plan.terms.volume_unit,expected) &&
 258               ledger.TerminalEvidence(expected) && expected==ledger.FilledUnits()));
 259     }
 260     void Finish(CA1ContextFeed &feed,A1Owned &o,int k,const SnrOffsetInterval &offset[],datetime now)
 261     {
 262        if(!A1Terminal(o.order)) return;
 263        if(HistoryOrderGetInteger(o.order,ORDER_MAGIC)!=magic || HistoryOrderGetString(o.order,ORDER_SYMBOL)!=feed.mapped)
 264        { Fault("HISTORY_OWNERSHIP"); return; }
 265        if(!o.position) o.position=(ulong)HistoryOrderGetInteger(o.order,ORDER_POSITION_ID);
 266        if(o.position)
 267        {
 268           SnrExecutionLedger ledger;
 269           long partial,first;
 270           if(!ReadLedger(feed.mapped,o,ledger,partial,first,offset) || !ledger.Locked() || ledger.OccupiesSlot()) return;
 271           if(!feed.entry.RecordFill(o.id)) { Fault("FILL_LOCK"); return; }
 272           if(!o.validatedUnits && ledger.FilledUnits()>0)
 273           {
 274              double initial=ledger.FilledUnits()*o.plan.terms.volume_unit*
 275                 (MathAbs(ledger.VWAP()-o.plan.terms.stop_points)*o.plan.terms.point_cash_per_lot+o.plan.terms.fill_cost_per_lot);
 276              if(initial>o.plan.cap)
 277                 research.Event(o.record.sid,o.position,"SAFETY",JN(initial),JN(o.plan.cap),0,"ADVERSE_ALREADY_FLAT",0,o.order);
 278           }
 279           o.record.Entry(feed,first,o.flatten,o.position,o.order,ledger,o.plan);
 280           if(!o.record.Complete(feed,offset,o.position,o.order,ledger,o.plan)) Fault("TRADE_HISTORY_MISMATCH");
 281           double charges=0;
 282           for(int j=0;j<HistoryDealsTotal();j++)
 283           {
 284              ulong d=HistoryDealGetTicket(j);
 285              charges-=HistoryDealGetDouble(d,DEAL_FEE)+HistoryDealGetDouble(d,DEAL_COMMISSION);
 286           }
 287           if(MathAbs(charges-ledger.FilledUnits()*o.plan.terms.volume_unit*feed.fee)>.011*HistoryDealsTotal())
 288              Fault("COMMISSION_PROFILE_MISMATCH");
 289           double net;
 290           if(!ledger.NetR(net)) { Fault("NET_R"); return; }
 291        }
 292        else
 293        {
 294           long filled;
 295           if(!A1TerminalUnits(o.order,o.plan.terms.volume_unit,filled) || filled!=0)
 296           { Fault("MISSING_DEALS"); return; }
 297        }
 298        if(!o.position) research.Event(o.record.sid,0,feed.entry.mode==A1_STOP_CONFIRMATION ? "PENDING_CANCEL" : "NO_FILL",
 299           "","",0,o.record.cancellation+" "+EnumToString((ENUM_ORDER_STATE)HistoryOrderGetInteger(o.order,ORDER_STATE)),0,o.order);
 300        if(!feed.entry.Reconcile(risk,0,0,0,true)) { Fault("FLAT_RECONCILIATION"); return; }
 301        closure[k].Observe(now,true,true,false);
 302        ZeroMemory(o); Save();
 303     }
 304     void Amend(string symbol,A1Owned &o,ulong ticket,long stop,long target,datetime now,bool be,int k)
 305     {
 306        if(!PositionSelectByTicket(ticket) || PositionGetInteger(POSITION_MAGIC)!=magic ||
 307           (ulong)PositionGetInteger(POSITION_IDENTIFIER)!=o.position) { Fault("AMEND_OWNERSHIP"); return; }
 308        long current=(long)MathRound(PositionGetDouble(POSITION_SL)/o.plan.point);
 309        if(!current || (o.plan.terms.buy ? stop<current : stop>current)) { Fault("STOP_WIDENING"); return; }
 310        MqlTradeRequest r={}; MqlTradeResult result={};
 311        r.action=TRADE_ACTION_SLTP; r.symbol=symbol; r.position=ticket;
 312        r.sl=stop*o.plan.point; r.tp=target*o.plan.point;
 313        bool trailing=stop!=current;
 314        bool sent=Send(r,result,trailing ? "TIGHTEN" : "FILL_TP");
 315        research.Event(o.record.sid,o.position,trailing ? (sent ? "SL_REQUEST" : "SL_FAILED") : (sent ? "TP_REQUEST" : "TP_FAILED"),
 316           JN(trailing ? current*o.plan.point : PositionGetDouble(POSITION_TP)),JN(trailing ? r.sl : r.tp),
 317           PositionGetDouble(POSITION_VOLUME),be ? "BE" : (trailing ? "TRAIL" : "FILL_TP"),result.retcode,result.order);
 318        if(sent)
 319        {
 320           if(trailing)
 321           {
 322              o.manage.requestedStop=stop; o.manage.beRequested=be;
 323              o.amendmentMs=(long)now*1000;
 324           }
 325           return;
 326        }
 327        if(Ambiguous(result)) { Fault("AMBIGUOUS_MODIFICATION"); return; }
 328        if(trailing) o.manage.Refused();
 329        else protection[k].Refused(protection[k].Attempts(),result.retcode!=TRADE_RETCODE_REQUOTE &&
 330                                  result.retcode!=TRADE_RETCODE_PRICE_CHANGED);
 331     }
 332     void Service(int k,CA1ContextFeed &feed,A1Owned &o,datetime now,const SnrOffsetInterval &offset[])
 333     {
 334        if(StringLen(o.id)==0) return;
 335        string symbol=feed.mapped;
 336        if(o.uncertain && !o.order)
 337        {
 338           // A late accepted entry can be identified by its original intent comment.
 339           for(int j=OrdersTotal()-1;j>=0;j--)
 340           {
 341              ulong ticket=OrderGetTicket(j);
 342              if(ticket && OrderGetInteger(ORDER_MAGIC)==magic && OrderGetString(ORDER_SYMBOL)==symbol &&
 343                 OrderGetString(ORDER_COMMENT)==StringSubstr(o.id,0,24)) o.order=ticket;
 344           }
 345           if(!o.order && PositionSelect(symbol) && PositionGetInteger(POSITION_MAGIC)==magic &&
 346              PositionGetString(POSITION_COMMENT)==StringSubstr(o.id,0,24))
 347              o.order=(ulong)PositionGetInteger(POSITION_IDENTIFIER);
 348        }
 349        if(!o.order) { Fault("UNRESOLVED_INTENT"); return; }
 350        if(OrderSelect(o.order) && (OrderGetInteger(ORDER_MAGIC)!=magic || OrderGetString(ORDER_SYMBOL)!=symbol ||
 351           MathAbs(OrderGetDouble(ORDER_SL)-o.plan.terms.stop_points*o.plan.point)>o.plan.point*.1 ||
 352           MathAbs(OrderGetDouble(ORDER_TP)-o.plan.target*o.plan.point)>o.plan.point*.1))
 353           Fault("PENDING_PROTECTION_OR_OWNERSHIP");
 354        if(now>=feed.entry.selected.signal.cutoff) o.cancel=true;
 355        ulong ticket;
 356        bool emergency=fault || risk.NeedsLiquidation() || now>=o.flatten || o.liquidate;
 357        if(feed.entry.state==CANCEL_REQUIRED || emergency) o.cancel=true;
 358        if(o.cancel && !StringLen(o.record.cancellation))
 359           o.record.cancellation=emergency ? "SAFETY" : feed.entry.reason;
 360        if(o.cancel && feed.entry.state!=OWNED_FILL) Cancel(symbol,o);
 361        if(!FindPosition(symbol,o,ticket)) { Fault("POSITION_OWNERSHIP"); return; }
 362        if(!ticket) { Finish(feed,o,k,offset,now); return; }
 363        if(!feed.entry.RecordFill(o.id)) Fault("FILL_ID");
 364        long units;
 365        if(!A1Grid(PositionGetDouble(POSITION_VOLUME),o.plan.terms.volume_unit,units))
 366        { Fault("POSITION_VOLUME"); return; }
 367        closure[k].Observe(now,false,true,o.exitOrder!=0 && !A1Terminal(o.exitOrder));
 368        if(closure[k].Overnight()) Fault("OVERNIGHT");
 369        if(emergency || fault)
 370        {
 371           Close(symbol,o,ticket,units,now>=o.flatten ? "EOD" : (risk.PeakLatched() ? "PEAK_BREAKER" : (risk.DailyLatched() ? "DAILY_LOSS" : "EMERGENCY")));
 372           return;
 373        }
 374        long partial,first;
 375        SnrExecutionLedger ledger;
 376        MqlTick tick;
 377        if(!ReadLedger(symbol,o,ledger,partial,first,offset) || ledger.OpenUnits()!=units ||
 378           !o.manage.Bind(ticket,o.position,first,ledger,o.plan) || !SymbolInfoTick(symbol,tick))
 379        { Fault("DEAL_RECONCILIATION"); return; }
 380        o.record.Entry(feed,first,o.flatten,o.position,o.order,ledger,o.plan);
 381        if(!o.record.cancelled && ledger.FilledUnits()<o.plan.terms.requested_units && !ledger.ResidualUnits())
 382        {
 383           o.record.cancelled=true;
 384           research.Event(o.record.sid,o.position,"RESIDUAL_CANCEL","","",0,"TERMINAL",0,o.order);
 385        }
 386        if(ledger.ResidualUnits()>0 && !o.cancel) { o.cancel=true; Cancel(symbol,o); }
 387        if(!PositionSelectByTicket(ticket)) return;
 388        if(MathAbs(PositionGetDouble(POSITION_PRICE_OPEN)-ledger.VWAP()*o.plan.point)>o.plan.point*.51)
 389        { Fault("FILL_PRICE_CONFLICT"); return; }
 390        long sl=(long)MathRound(PositionGetDouble(POSITION_SL)/o.plan.point);
 391        long tp=(long)MathRound(PositionGetDouble(POSITION_TP)/o.plan.point);
 392        long requested=o.manage.requestedStop,oldSL=o.manage.stop;
 393        bool wasBE=o.manage.beRequested;
 394        if(!o.manage.ConfirmStop(ticket,sl,now) ||
 395           (o.manage.requestedStop && (long)now*1000-o.amendmentMs>=5000))
 396        {
 397           research.Event(o.record.sid,o.position,"SL_FAILED",JN(oldSL*o.plan.point),JP(requested*o.plan.point),units*o.plan.terms.volume_unit,"UNVERIFIED",0,0);
 398           Fault("STOP_UNVERIFIED"); Close(symbol,o,ticket,units,"PROTECTION"); return; }
 399        if(requested && !o.manage.requestedStop)
 400           research.Event(o.record.sid,o.position,"SL_CONFIRMED",JN(oldSL*o.plan.point),JN(sl*o.plan.point),units*o.plan.terms.volume_unit,wasBE ? "BE" : "TRAIL",0,0);
 401        if(!SnrPositive(tick.bid) || !SnrPositive(tick.ask) || tick.ask<tick.bid)
 402        { Fault("INVALID_MARK"); return; }
 403        double mark=o.plan.terms.buy ? tick.bid : tick.ask,pnl;
 404        ENUM_ORDER_TYPE side=o.plan.terms.buy ? ORDER_TYPE_BUY : ORDER_TYPE_SELL;
 405        double lots=units*o.plan.terms.volume_unit;
 406        if(!OrderCalcProfit(side,symbol,lots,mark,sl*o.plan.point,pnl)) { Fault("MARK_FAILED"); return; }
 407        double downside=MathMax(0,-pnl+lots*(feed.fee+feed.slippage));
 408        o.downside=downside;
 409        if(!feed.entry.Reconcile(risk,ledger.OpenRisk(),ledger.ReservedRisk(),downside,false))
 410        { Fault("RISK_RECONCILIATION"); return; }
 411        if(o.exitOrder && !A1Terminal(o.exitOrder)) return;
 412        if(o.manage.partialOrder)
 413        {
 414           long expectedPartial;
 415           if(!A1TerminalUnits(o.manage.partialOrder,o.plan.terms.volume_unit,expectedPartial) ||
 416              expectedPartial!=partial) return;
 417           long total=o.manage.initialUnits-units;
 418           if(partial!=total-o.manage.partialClosed ||
 419              !o.manage.ConfirmPartial(ticket,o.manage.partialOrder,total,units,true))
 420           { Fault("PARTIAL_EVIDENCE"); return; }
 421           research.Event(o.record.sid,o.position,partial ? "PARTIAL_RESULT" : "PARTIAL_FAILED","","",partial*o.plan.terms.volume_unit,
 422                          o.manage.partialConfirmed ? "CONFIRMED" : "INCOMPLETE",0,o.exitOrder);
 423        }
 424        long reduce=ledger.ReductionUnits(o.plan.cap,o.plan.minimum,o.plan.step);
 425        if(reduce>0)
 426        {
 427           research.Debug(o.record.sid,"risk="+JN(ledger.OpenRisk())+" reserved="+JN(ledger.ReservedRisk())+" cap="+JN(o.plan.cap));
 428           o.cancel=true;
 429           Close(symbol,o,ticket,reduce,"ADVERSE_FILL_RISK"); return;
 430        }
 431        if(ledger.ResidualUnits()>0) return;
 432        if(o.validatedUnits!=ledger.FilledUnits())
 433        {
 434           double fill=ledger.VWAP()*o.plan.point,loss,profit;
 435           long reference=o.plan.reference;
 436           if(o.plan.fallback && !SnrTargetPoints(o.plan.terms.buy,ledger.VWAP(),o.plan.terms.stop_points,
 437              o.plan.terms.tick_points,reference,o.plan.policy.fallback)) { Fault("FALLBACK_PRICE"); return; }
 438           if(!OrderCalcProfit(side,symbol,1,fill,o.plan.terms.stop_points*o.plan.point,loss) ||
 439              !OrderCalcProfit(side,symbol,1,fill,reference*o.plan.point,profit) ||
 440              !A1RewardOK(o.plan,profit,-loss))
 441           { o.liquidate=true; Close(symbol,o,ticket,units,"FILL_REWARD_INVALID"); return; }
 442           o.validatedUnits=ledger.FilledUnits();
 443           Save();
 444        }
 445        if((o.plan.model==M1_PARTIAL_FIXED || o.plan.model==M2_PARTIAL_BE_TRAIL) &&
 446           (!A1Half(ledger.FilledUnits(),o.plan.minimum,o.plan.step) ||
 447            (!o.manage.partialConfirmed && !o.manage.partialClosed && units!=ledger.FilledUnits())))
 448        { o.liquidate=true; Close(symbol,o,ticket,units,"UNSPLITTABLE_FILL"); return; }
 449        long expected;
 450        if(!A1FillTarget(o.plan,ledger.VWAP(),expected))
 451        { o.liquidate=true; Close(symbol,o,ticket,units,"FILL_TARGET_INVALID"); return; }
 452        if(expected)
 453        {
 454           SnrProtectionAction action=protection[k].Observe((long)now*1000,true,true,false,o.plan.terms,ledger.VWAP(),expected,sl,tp);
 455           if(action==SNR_PROTECT_LIQUIDATE || action==SNR_PROTECT_RECONCILE)
 456           { Fault("BRACKET_UNVERIFIED"); Close(symbol,o,ticket,units,"PROTECTION"); return; }
 457           if(action==SNR_PROTECT_AMEND) { Amend(symbol,o,ticket,sl,expected,now,false,k); return; }
 458           if(tp!=expected) return;
 459        }
 460        else if(tp!=0) { Fault("CONFLICTING_TP"); Close(symbol,o,ticket,units,"CONFLICTING_TP"); return; }
 461        long bid,ask,amount,stops,freeze;
 462        if(!A1Grid(tick.bid,o.plan.point,bid) || !A1Grid(tick.ask,o.plan.point,ask) || ask<bid ||
 463           !SymbolInfoInteger(symbol,SYMBOL_TRADE_STOPS_LEVEL,stops) ||
 464           !SymbolInfoInteger(symbol,SYMBOL_TRADE_FREEZE_LEVEL,freeze)) return;
 465        // No separate remaining per-lot charge is evidenced in the round-turn cost profile.
 466        A1ExitAction action=o.manage.Decide(o.plan,feed.trail,bid,ask,stops,freeze,0,false,amount);
 467        if(!o.record.life.trail && ((o.plan.model==M3_STRUCTURE_TRAIL && o.manage.activated) ||
 468           (o.plan.model==M2_PARTIAL_BE_TRAIL && o.manage.beConfirmed)))
 469        {
 470           o.record.life.trail=true;
 471           research.Event(o.record.sid,o.position,"TRAIL_ACTIVE","","",lots,EnumToString(o.plan.model),0,0);
 472        }
 473        if(action==A1_CLOSE_HALF)
 474        {
 475           if(Close(symbol,o,ticket,amount,"PARTIAL")) o.manage.partialOrder=o.exitOrder;
 476        }
 477        else if(action==A1_TIGHTEN)
 478        {
 479           bool be=o.plan.model==M2_PARTIAL_BE_TRAIL && !o.manage.beConfirmed;
 480           if(!be) o.manage.lastTrail=feed.trail.closed;
 481           Amend(symbol,o,ticket,amount,0,now,be,k);
 482        }
 483        else if(action==A1_FLATTEN) { o.liquidate=true; Close(symbol,o,ticket,units,"MANAGEMENT_GRID"); }
 484     }
 485     // Restart is liquidation-only. Match both journal identity and broker evidence.
 486     void Recover(string symbol,A1Owned &o)
 487     {
 488        if(StringLen(o.id)==0) return;
 489        for(int i=OrdersTotal()-1;i>=0;i--)
 490        {
 491           ulong id=OrderGetTicket(i);
 492           if(!id || OrderGetInteger(ORDER_MAGIC)!=magic || OrderGetString(ORDER_SYMBOL)!=symbol) continue;
 493           if(id!=o.order && (o.order || OrderGetString(ORDER_COMMENT)!=StringSubstr(o.id,0,24))) continue;
 494           o.order=id;
 495           Cancel(symbol,o);
 496        }
 497        if(!o.order && PositionSelect(symbol) && PositionGetInteger(POSITION_MAGIC)==magic &&
 498           PositionGetString(POSITION_COMMENT)==StringSubstr(o.id,0,24))
 499           o.order=(ulong)PositionGetInteger(POSITION_IDENTIFIER);
 500        ulong ticket;
 501        if(!FindPosition(symbol,o,ticket) || !ticket || !HistorySelectByPosition(o.position)) return;
 502        bool linked=false;
 503        for(int j=0;j<HistoryDealsTotal();j++)
 504        {
 505           ulong deal=HistoryDealGetTicket(j);
 506           if(!deal || HistoryDealGetInteger(deal,DEAL_MAGIC)!=magic) return;
 507           if(HistoryDealGetInteger(deal,DEAL_ENTRY)==DEAL_ENTRY_IN)
 508           {
 509              if((ulong)HistoryDealGetInteger(deal,DEAL_ORDER)!=o.order) return;
 510              linked=true;
 511           }
 512        }
 513        if(!linked || !PositionSelectByTicket(ticket)) return;
 514        o.plan.terms.buy=PositionGetInteger(POSITION_TYPE)==POSITION_TYPE_BUY;
 515        o.plan.terms.volume_unit=SymbolInfoDouble(symbol,SYMBOL_VOLUME_STEP);
 516        long units;
 517        if(A1Grid(PositionGetDouble(POSITION_VOLUME),o.plan.terms.volume_unit,units))
 518           Close(symbol,o,ticket,units,"RECOVERY_CLOSE");
 519     }
 520     bool Dedicated(CA1ContextFeed &feeds[])
 521     {
 522        for(int j=PositionsTotal()-1;j>=0;j--)
 523        {
 524           if(!PositionGetTicket(j) || PositionGetInteger(POSITION_MAGIC)!=magic) return false;
 525           bool found=false;
 526           for(int k=0;k<7;k++)
 527              if(feeds[k].mapped==PositionGetString(POSITION_SYMBOL) && StringLen(owned[k].id)>0)
 528                 found=true;
 529           if(!found) return false;
 530        }
 531        for(int j=OrdersTotal()-1;j>=0;j--)
 532        {
 533           ulong order=OrderGetTicket(j);
 534           if(!order || OrderGetInteger(ORDER_MAGIC)!=magic) return false;
 535           bool found=false;
 536           for(int k=0;k<7;k++)
 537              if(feeds[k].mapped==OrderGetString(ORDER_SYMBOL) && (order==owned[k].order || order==owned[k].exitOrder))
 538                 found=true;
 539           if(!found) return false;
 540        }
 541        return true;
 542     }
 543     void Reject(CA1ContextFeed &feed,string why)
 544     {
 545        feed.entry.Decline(why);
 546        feed.Verdict("REJECTED",why);
 547     }
 548     void Submit(int k,CA1ContextFeed &feed,datetime now)
 549     {
 550        if(feed.entry.state!=PRICED_INTENT) return;
 551        if(research.failed || fault || !risk.Ready() || StringLen(owned[k].id)>0 || PositionSelect(feed.mapped))
 552        { Reject(feed,research.failed ? "CSV_WRITE" : fault ? "EXECUTION_HALTED" :
 553           !risk.Ready() ? (risk.PeakLatched() ? "PEAK_BREAKER" : risk.DailyLatched() ? "DAILY_LOSS" : "RISK_NOT_READY") :
 554           StringLen(owned[k].id)>0 ? "OWNED_SLOT" : "POSITION_EXISTS"); return; }
 555        SnrSessionResult session;
 556        datetime boundary;
 557        if(!feed.Session(now,session,boundary) || !session.eligible || now>feed.entry.selected.signal.m15.closed+60)
 558        { Reject(feed,"SESSION"); return; }
 559        A1Plan plan={};
 560        bool sized=A1BuildPlan(feed,policy,now,plan);
 561        feed.plannedSL=plan.terms.stop_points*plan.point;
 562        feed.plannedTP=plan.target*plan.point;
 563        if(!sized) { Reject(feed,plan.reason); return; }
 564        MqlTradeRequest r={}; MqlTradeResult result={}; MqlTradeCheckResult check={};
 565        bool pending=feed.entry.mode==A1_STOP_CONFIRMATION;
 566        r.symbol=feed.mapped; r.magic=(ulong)magic; r.deviation=(ulong)deviation;
 567        r.price=feed.entry.price; r.sl=plan.terms.stop_points*plan.point; r.tp=plan.target*plan.point;
 568        r.volume=plan.terms.requested_units*plan.terms.volume_unit;
 569        r.comment=StringSubstr(feed.entry.Intent(),0,24);
 570        if(pending)
 571        {
 572           r.action=TRADE_ACTION_PENDING; r.type=plan.terms.buy ? ORDER_TYPE_BUY_STOP : ORDER_TYPE_SELL_STOP;
 573           r.type_filling=ORDER_FILLING_RETURN;
 574        }
 575        else
 576        {
 577           r.action=TRADE_ACTION_DEAL; r.type=plan.terms.buy ? ORDER_TYPE_BUY : ORDER_TYPE_SELL;
 578           if(!A1Filling(r.symbol,r.type_filling)) { Reject(feed,"FILL_POLICY"); return; }
 579        }
 580        long flags;
 581        if(!SymbolInfoInteger(r.symbol,SYMBOL_ORDER_MODE,flags) || !(flags & SYMBOL_ORDER_SL) ||
 582           (plan.target && !(flags & SYMBOL_ORDER_TP))) { Reject(feed,"PROTECTION_UNAVAILABLE"); return; }
 583        if(!OrderCheck(r,check) || (check.retcode!=0 && check.retcode!=TRADE_RETCODE_DONE))
 584        { Reject(feed,"ORDER_CHECK_"+IntegerToString(check.retcode)); return; }
 585        MqlTick fresh;
 586        if(!SymbolInfoTick(r.symbol,fresh) || fresh.bid!=feed.entry.quote.bid || fresh.ask!=feed.entry.quote.ask)
 587        { Reject(feed,"PREFLIGHT_REPRICED"); return; }
 588        closure[k].Reset();
 589        if(!closure[k].Arm(session)) { Reject(feed,"CLOSURE"); return; }
 590        double equity=AccountInfoDouble(ACCOUNT_EQUITY);
 591        string base=StringSubstr(feed.pair,0,3),quote=StringSubstr(feed.pair,3,3);
 592        plan.cap=MathMin(plan.cap,.015*equity-risk.OpenRisk()-risk.ReservedRisk());
 593        plan.cap=MathMin(plan.cap,.01*equity-risk.BucketRisk(base,plan.terms.buy));
 594        plan.cap=MathMin(plan.cap,.01*equity-risk.BucketRisk(quote,!plan.terms.buy));
 595        double daily=equity-.985*risk.DayReference()-risk.ReservedRisk();
 596        for(int j=0;j<7;j++) daily-=owned[j].downside;
 597        plan.cap=MathMin(plan.cap,daily);
 598        if(plan.loss>plan.cap) { Reject(feed,"ADMISSION_HEADROOM"); return; }
 599        if(!feed.entry.Reserve(risk,plan.loss)) { Reject(feed,feed.entry.reason); return; }
 600        ZeroMemory(owned[k]);
 601        SnrProtection freshProtection;
 602        protection[k]=freshProtection;
 603        owned[k].record.sid=feed.entry.selected.id;
 604        owned[k].id=feed.entry.Intent(); owned[k].plan=plan;
 605        owned[k].flatten=session.flatten_utc; owned[k].boundary=session.boundary_utc;
 606        owned[k].uncertain=true;
 607        if(plan.partialFallback || plan.fallback)
 608           research.Event(owned[k].record.sid,0,"FALLBACK","","",r.volume,
 609              (plan.partialFallback ? "PARTIAL_GRID " : "")+(plan.fallback ? "NO_ZONE" : ""),0,0);
 610        if(!Save())
 611        {
 612           feed.Verdict("REJECTED","CHECKPOINT_FAILED");
 613           if(!feed.entry.Reconcile(risk,0,0,0,true)) Fault("UNSENT_RELEASE");
 614           ZeroMemory(owned[k]); return;
 615        }
 616        bool sent=Send(r,result,"ENTRY");
 617        owned[k].order=result.order;
 618        if(sent && result.order)
 619        {
 620           feed.Verdict("ADMITTED",pending ? "PENDING" : "MARKET",result.order);
 621           research.Event(owned[k].record.sid,0,pending ? "PENDING_PLACE" : "ENTRY_REQUEST","",JN(r.price),r.volume,"ACCEPTED",result.retcode,result.order);
 622        }
 623        else if(!sent && !Ambiguous(result) && !result.order && !result.deal)
 624           feed.Verdict("REJECTED","BROKER_"+JI(result.retcode));
 625        else feed.Verdict("UNRESOLVED","AMBIGUOUS_"+JI(result.retcode),result.order);
 626        if(sent && result.order) { owned[k].uncertain=false; Save(); }
 627        else if(!sent && !Ambiguous(result) && !result.order && !result.deal)
 628        {
 629           if(!feed.entry.Reconcile(risk,0,0,0,true)) Fault("REJECTION_RELEASE");
 630           ZeroMemory(owned[k]); Save();
 631        }
 632        else { Fault("AMBIGUOUS_ENTRY"); Save(); }
 633     }
 634  public:
 635     CA1Broker() { recovering=false; ready=false; fault=false; sequence=0; lastUTC=0; }
 636     bool Initialize(string run,bool create,long owner,long allowed,const A1Policy &settings,string profile)
 637     {
 638        if(!MQLInfoInteger(MQL_TESTER) || MQLInfoInteger(MQL_OPTIMIZATION) ||
 639           !SnrId(run) || !A1ValidPolicy(settings) || owner<=0 || allowed<0 ||
 640           AccountInfoInteger(ACCOUNT_MARGIN_MODE)!=ACCOUNT_MARGIN_MODE_RETAIL_HEDGING ||
 641           AccountInfoString(ACCOUNT_SERVER)!="[REDACTED]" || AccountInfoString(ACCOUNT_CURRENCY)!="ZAR") return false;
 642        magic=owner; deviation=allowed; policy=settings;
 643        string error,manifest=SnrHash("A1/6/"+run+"/"+IntegerToString(owner)+"/"+profile);
 644        string filename="SnR-foundation-"+run+".bin";
 645        bool legacy=FileIsExist(filename);
 646        bool persistent=FileIsExist("SnR_A1\\state\\"+filename,FILE_COMMON);
 647        if(legacy && persistent) { research.Error("AMBIGUOUS_CHECKPOINT "+run); return false; }
 648        if((legacy || persistent)==create)
 649        { research.Error(create ? "TESTER_RUN_ID_COLLISION "+run : "RECOVERY_NOT_FOUND "+run); return false; }
 650        research.Meta("checkpoint",legacy ? "agent/"+filename : "Common/Files/SnR_A1/state/"+filename);
 651        if(!journal.Open(run,manifest,create,error,-1,!legacy)) { research.Error("RISK_JOURNAL "+error); return false; }
 652        if(create)
 653        {
 654           if(OrdersTotal() || PositionsTotal() || !risk.StartNew(run,AccountInfoDouble(ACCOUNT_EQUITY)) || !Save()) return false;
 655        }
 656        else
 657        {
 658           SnrJournalRecord record;
 659           bool available;
 660           if(!journal.Next(record,available,error) || !available || !record.checkpoint ||
 661              !A1Restore(run,record.payload,risk,owned)) return false;
 662           recovering=true;
 663           sequence=record.sequence;
 664           // Recovery cannot confer new trading capacity without replaying the ownership and daily locks.
 665           Fault("RECOVERED_RUN_REQUIRES_RECONCILIATION");
 666        }
 667        research.Meta("initial_peak",JN(risk.Peak()));
 668        research.Meta("initial_peak_latch",JI(risk.PeakLatched()));
 669        research.Meta("initial_daily_latch",JI(risk.DailyLatched()));
 670        research.Meta("initial_slots",JI(risk.Slots()));
 671        research.Meta("initial_reserved",JN(risk.ReservedRisk()));
 672        ready=true;
 673        return true;
 674     }
 675     void Halt(string reason) { if(ready) Fault(reason); }
 676     void Pump(CA1ContextFeed &feeds[],const SnrOffsetInterval &offset[],datetime now,bool allow)
 677     {
 678        if(!ready) return;
 679        if(research.failed) Fault("CSV_WRITE");
 680        datetime boundary;
 681        SnrSessionResult day;
 682        if(!Dedicated(feeds)) Fault("UNRECOGNIZED_INVENTORY");
 683        bool clockOK=now>=lastUTC && feeds[0].Session(now,day,boundary);
 684        if(!clockOK) Fault("CAPITAL_CLOCK");
 685        else
 686        {
 687           lastUTC=now;
 688           bool overdue=false;
 689           for(int k=0;k<7;k++) if(StringLen(owned[k].id)>0 && now>=owned[k].flatten) overdue=true;
 690           bool wasPeak=risk.PeakLatched(),wasDaily=risk.DailyLatched();
 691           double observed=AccountInfoDouble(ACCOUNT_EQUITY);
 692           if(!risk.Observe((long)now*1000,(long)boundary*1000,observed,true,
 693                            !PositionsTotal() && !OrdersTotal(),overdue,false)) Fault("EQUITY_OBSERVATION");
 694           if((!wasPeak && risk.PeakLatched()) || (!wasDaily && risk.DailyLatched()))
 695           {
 696              string affected="";
 697              for(int k=0;k<7;k++) if(StringLen(owned[k].id))
 698                 affected+=feeds[k].mapped+"/position="+JI(owned[k].position)+"/order="+JI(owned[k].order)+"|";
 699              if(!wasPeak && risk.PeakLatched()) research.Capital(now,true,observed,risk.Peak(),.90*risk.Peak(),affected);
 700              if(!wasDaily && risk.DailyLatched()) research.Capital(now,false,observed,risk.Peak(),.985*risk.DayReference(),affected);
 701           }
 702           if(savedPeak!=risk.Peak() || savedDay!=risk.DayReference() ||
 703              savedDaily!=risk.DailyLatched() || savedBreaker!=risk.PeakLatched()) Save();
 704        }
 705        for(int i=0;i<7;i++)
 706        {
 707           if(recovering) Recover(feeds[i].mapped,owned[i]);
 708           else Service(i,feeds[i],owned[i],now,offset);
 709        }
 710        if(allow && !fault)
 711           for(int i=0;i<7;i++) Submit(i,feeds[i],now);
 712        if(fault) for(int i=0;i<7;i++) feeds[i].Verdict("REJECTED","EXECUTION_HALTED");
 713     }
 714     void FinishRun()
 715     {
 716        if(!ready) return;
 717        if(risk.Slots() || OrdersTotal() || PositionsTotal()) Fault("UNFINISHED_EXPOSURE");
 718        Save(); journal.Close(); ready=false;
 719     }
 720  };
 721  #endif
 722  
~~~~

## MQL5/Include/SnR/A1/ContextFeed.mqh

~~~~text
   1  #ifndef SNR_A1_CONTEXT_FEED
   2  #define SNR_A1_CONTEXT_FEED
   3  #include "SetupFeed.mqh"
   4  #include "Research.mqh"
   5  #include <SnR/TesterFeed.mqh>
   6  #include <SnR/Exploratory.mqh>
   7  
   8  
   9  class CA1ContextFeed
  10  {
  11  private:
  12     CA1Frame higher[2]; // H1, H4
  13     bool seeded,levelsEnabled,patternsEnabled;
  14     CA1Frame execution;
  15     CA1Patterns detectors[2];
  16     A1PatternOptions settings;
  17     bool setupsEnabled;
  18     MqlRates previousBar;
  19     A1EntryMode style;
  20     long freshness;
  21     bool EvaluateSetups(const MqlRates &bar,const A1FrameView &beforeH1,double priorATR)
  22     {
  23        A1SetupFrame f={};
  24        f.bar=bar; f.previous=previousBar; f.priorATR=priorATR; f.beforeH1=beforeH1;
  25        f.h4=higher[1].view; f.h1=higher[0].view; f.m15=execution.view;
  26        f.warm=f.h4.bars>250 && f.h1.bars>250 && f.m15.bars>250;
  27        SnrSessionResult session;
  28        if(!A1CalendarAt(pair,f.m15.closed,uk,ny,windows,session,f.day)) return false;
  29        f.cutoff=session.cutoff_utc; f.session=session.eligible;
  30        A1Level opening[],active[];
  31        A1Pattern current[];
  32        if(!levels.AtOpen(opening,true) || !levels.Active(active) || !Patterns(current)) return false;
  33        if(entry.state!=ENTRY_IDLE)
  34        {
  35           bool invalid=entry.selected.direction>0 ? bar.low<=entry.selected.invalidation : bar.high>=entry.selected.invalidation;
  36           ServiceEntry(f.m15.closed,invalid || !A1VersionActive(entry.selected,active));
  37        }
  38        if(!setups.Advance(f,opening,current)) return false;
  39        previousBar=bar;
  40        // Replay builds structural state and outstanding watches only before the tester starts.
  41        if(f.m15.closed<testStart || !ArraySize(setups.candidates)) return true;
  42        string tag=SessionTag(f.m15.closed);
  43        string minutes=session.flatten_utc ? JI((session.flatten_utc-f.m15.closed)/60) : "";
  44        for(int i=0;i<ArraySize(setups.candidates);i++)
  45        {
  46           A1Candidate c=setups.candidates[i];
  47           string why=c.reason;
  48           if(i==setups.chosen)
  49           {
  50              if(entry.Offer(c,style))
  51              {
  52                 awaiting=true; signalSession=tag; signalMinutes=minutes; suppressed=setups.suppressed;
  53                 plannedSL=0; plannedTP=0;
  54                 continue;
  55              }
  56              why=entry.reason;
  57           }
  58           research.Signal(c,style,tag,minutes,i==setups.chosen ? setups.suppressed : "","REJECTED",why,0,-1,0,0,0);
  59        }
  60        return true;
  61     }
  62     void ServiceEntry(datetime at,bool invalid)
  63     {
  64        A1EntryState before=entry.state;
  65        entry.Service(at,execution.view.bars,invalid);
  66        if(entry.state!=before && entry.state==ENTRY_IDLE) Verdict("REJECTED",entry.reason);
  67     }
  68     bool Recognize(datetime at,const datetime &due[],const MqlRates &bars[],const A1Thresholds &t,bool detail)
  69     {
  70        if(due[1]==at && !detectors[1].Advance(bars[1],higher[0].view)) return false;
  71        if(due[0]==at && (!execution.Advance(bars[0],900,at,t) ||
  72                           !detectors[0].Advance(bars[0],execution.view))) return false;
  73        if(due[0]==at) trail.Observe(bars[0],execution.view);
  74        return true;
  75     }
  76     A1LevelSource source;
  77     SnrOffsetInterval uk[],ny[];
  78     bool ObserveLevels(const MqlRates &b)
  79     {
  80        datetime london,local;
  81        if(SnrConvertTime(uk,b.time,false,london)!=SNR_TIME_OK ||
  82           SnrConvertTime(ny,b.time,false,local)!=SNR_TIME_OK) return false;
  83        datetime date=local-local%86400,cutoff;
  84        if(SnrConvertTime(ny,date+16*3600,true,cutoff)!=SNR_TIME_OK) return false;
  85        int lo=0,hi=ArraySize(windows);
  86        while(lo<hi)
  87        {
  88           int mid=(lo+hi)/2;
  89           if(windows[mid].date<date) lo=mid+1;
  90           else hi=mid;
  91        }
  92        if(lo>=ArraySize(windows) || windows[lo].date!=date) return false;
  93        SnrTesterWindow w=windows[lo];
  94        if(!w.end) cutoff=0;
  95        else
  96        {
  97           if(w.end-900<cutoff) cutoff=w.end-900;
  98           if(w.cutoff && w.cutoff<cutoff) cutoff=w.cutoff;
  99        }
 100        return levels.Observe(b,london,local,cutoff);
 101     }
 102     bool awaiting;
 103     string signalSession,signalMinutes,suppressed;
 104  public:
 105     datetime testStart;
 106     double plannedSL,plannedTP;
 107     string SessionTag(datetime utc)
 108     {
 109        datetime a,b;
 110        if(SnrConvertTime(uk,utc,false,a)!=SNR_TIME_OK || SnrConvertTime(ny,utc,false,b)!=SNR_TIME_OK) return "UNKNOWN";
 111        bool london=a%86400>=28800 && a%86400<61200,us=b%86400>=28800 && b%86400<57600;
 112        return london ? (us ? "OVERLAP" : "LONDON") : (us ? "NY" : "OUTSIDE");
 113     }
 114     void Verdict(string outcome,string reason,ulong order=0)
 115     {
 116        if(!awaiting) return;
 117        awaiting=false;
 118        double spread=entry.quote.bid>0 ? entry.quote.ask-entry.quote.bid : -1;
 119        research.Signal(entry.selected,style,signalSession,signalMinutes,suppressed,outcome,reason,
 120                        entry.price,spread,plannedSL,plannedTP,order);
 121     }
 122     A1TrailData trail;
 123     double fee,slippage;
 124     bool Session(datetime utc,SnrSessionResult &result,datetime &boundary)
 125     {
 126        datetime civil;
 127        return A1CalendarAt(pair,utc,uk,ny,windows,result,civil) &&
 128               SnrConvertTime(ny,civil,true,boundary)==SNR_TIME_OK;
 129     }
 130     CA1Setups setups;
 131     CA1Entry entry;
 132     void EnableSetups(const A1Config &config,long freshness_ms)
 133     {
 134        setupsEnabled=config.reversal || config.breakout_retest || config.trend_continuation;
 135        setups.Init(config,settings.proximity);
 136        style=config.entry; freshness=freshness_ms; ZeroMemory(previousBar);
 137     }
 138     void PollEntry(datetime now,const SnrOffsetInterval &offset[])
 139     {
 140        if(!setupsEnabled) return;
 141        setups.Expire(now);
 142        if(entry.state==ENTRY_IDLE) return;
 143        ServiceEntry(now,false);
 144        if(entry.state==ENTRY_IDLE) return;
 145        if(entry.state!=WAITING_QUOTE)
 146        {
 147           MqlTick live;
 148           if(SymbolInfoTick(mapped,live) && live.bid>0 && live.ask>=live.bid)
 149              ServiceEntry(now,entry.selected.direction>0 ? live.bid<=entry.selected.invalidation :
 150                                                           live.ask>=entry.selected.invalidation);
 151           return;
 152        }
 153        A1Quote q={};
 154        if(!A1FirstQuote(mapped,now,offset,entry,q)) return;
 155        A1Level active[];
 156        SnrSessionResult session;
 157        datetime day;
 158        bool calendar=A1CalendarAt(pair,now,uk,ny,windows,session,day);
 159        q.eligible=calendar && session.eligible && day==entry.selected.signal.day;
 160        bool listed=levels.Active(active);
 161        q.version_ok=listed && A1VersionActive(entry.selected,active);
 162        if(!q.eligible) q.gate=!calendar ? "CALENDAR_UNAVAILABLE" : !session.eligible ? "SESSION_"+session.reason : "SESSION_DAY_CHANGED";
 163        else if(q.available && !q.version_ok) q.gate=listed ? "VERSION_INACTIVE" : "LEVEL_LOOKUP_FAILED";
 164        if(!entry.Price(q,freshness) && entry.state==ENTRY_IDLE)
 165        {
 166           entry.quote=q;
 167           Verdict("REJECTED",entry.reason);
 168        }
 169     }
 170     void EnablePatterns(const A1PatternOptions &config)
 171     {
 172        patternsEnabled=true;
 173        settings=config;
 174        for(int f=0;f<2;f++) detectors[f].Init(pair,seconds[f],settings);
 175     }
 176     bool Patterns(A1Pattern &out[]) const
 177     {
 178        ArrayResize(out,0);
 179        return detectors[1].Append(out) && detectors[0].Append(out);
 180     }
 181     CA1Levels levels;
 182     SnrTesterWindow windows[];
 183     string pair,mapped;
 184     bool Configure(A1LevelSource mode,const SnrOffsetInterval &london[],const SnrOffsetInterval &newYork[])
 185     {
 186        source=mode; levelsEnabled=mode!=A1_LEVEL_NONE;
 187        if(!levelsEnabled) return true;
 188        return ArraySize(windows)>0 && SnrValidIntervals(london) && SnrValidIntervals(newYork) &&
 189               ArrayCopy(uk,london)==ArraySize(london) && ArrayCopy(ny,newYork)==ArraySize(newYork);
 190     }
 191     CSnrTesterFrame frames[3];
 192     int seconds[3];
 193     CA1ContextFeed() { testStart=0; awaiting=false; ZeroMemory(trail); seconds[0]=900; seconds[1]=3600; seconds[2]=14400; seeded=false; levelsEnabled=false; patternsEnabled=false; setupsEnabled=false; }
 194     // Keep the original profile for its first scoring year. Later years start
 195     // at a common scheduled block, independent of cache availability.
 196     datetime predecessor[3];
 197     bool Prepare(datetime start,const SnrOffsetInterval &offset[],string &why)
 198     {
 199        datetime utc;
 200        MqlDateTime year;
 201        if(!TimeToStruct(start,year) || SnrConvertTime(offset,start,true,utc)!=SNR_TIME_OK)
 202        { why="START_CLOCK"; return false; }
 203        year.mon=1; year.day=1; year.hour=0; year.min=0; year.sec=0;
 204        datetime earliest=StructToTime(year)-77*86400;
 205        datetime origin=0;
 206        for(int i=0;i<ArraySize(frames[2].bars);i++)
 207           if((!i || frames[2].bars[i].verified_gap_before) && frames[2].bars[i].open_utc>=earliest)
 208           { origin=frames[2].bars[i].open_utc; break; }
 209        if(!origin || origin>=utc) { why="NO_SCHEDULED_WARMUP"; return false; }
 210        for(int f=0;f<3;f++)
 211        {
 212           int i=0,n=ArraySize(frames[f].bars);
 213           while(i<n && frames[f].bars[i].open_utc<origin) i++;
 214           predecessor[f]=0;
 215           if(i>0 && SnrConvertTime(offset,frames[f].bars[i-1].open_utc,false,predecessor[f])!=SNR_TIME_OK)
 216           { why="PREDECESSOR_CLOCK"; return false; }
 217           if(i==n || frames[f].bars[i].open_utc!=origin ||
 218              (i>0 && !ArrayRemove(frames[f].bars,0,i))) { why="ORIGIN_MISMATCH"; return false; }
 219           frames[f].bars[0].verified_gap_before=false;
 220        }
 221        return true;
 222     }
 223     bool Preflight(datetime utc,const SnrOffsetInterval &offset[],string &why)
 224     {
 225        ENUM_TIMEFRAMES tf[3]={PERIOD_M15,PERIOD_H1,PERIOD_H4};
 226        datetime origin=frames[0].bars[0].open_utc,server;
 227        if(SnrConvertTime(offset,origin,false,server)!=SNR_TIME_OK) { why="ORIGIN_CLOCK"; return false; }
 228        research.Meta("origin_utc."+pair,JI(origin));
 229        bool ok=true;
 230        for(int f=0;f<3;f++)
 231        {
 232           int count=0,n=ArraySize(frames[f].bars);
 233           while(count<n && frames[f].bars[count].open_utc+seconds[f]<=utc) count++;
 234           string key=pair+"."+EnumToString(tf[f]),issue="";
 235           research.Meta("warmup."+key,JI(count));
 236           int shift=iBarShift(mapped,tf[f],server,true);
 237           MqlRates history[];
 238           if(shift<0 || iTime(mapped,tf[f],shift)!=server) issue="MISSING_ORIGIN";
 239           else if((predecessor[f]>0 && iTime(mapped,tf[f],shift+1)!=predecessor[f]) ||
 240                   iTime(mapped,tf[f],shift+1)<=0 || iTime(mapped,tf[f],shift+1)>=server ||
 241                   !SnrPositive(iClose(mapped,tf[f],shift+1))) issue="MISSING_PREDECESSOR";
 242           else if(count<100 || count==n || n<251) issue="INSUFFICIENT_WARMUP_OR_COVERAGE";
 243           else for(int j=0;j<count;j+=512)
 244              if(!frames[f].data.ReadClosed(j,MathMin(512,count-j),utc,history,issue))
 245              { issue="WARMUP_"+issue+" at="+JI(frames[f].bars[j].open_utc); break; }
 246           if(!StringLen(issue) && count<251)
 247           {
 248              research.Meta("admission_after_utc."+key,JI(frames[f].bars[250].open_utc+seconds[f]));
 249              Print("A1 WARMUP ",key," ",count,"/251 closed bars, entries remain gated");
 250           }
 251           if(StringLen(issue))
 252           {
 253              research.Error(key+" "+issue+" origin_server="+JI(server)+" bars="+JI(count));
 254              why="HISTORY_PREFLIGHT"; ok=false;
 255           }
 256        }
 257        return ok;
 258     }
 259     bool Init(const SnrOffsetInterval &offset[],string &why)
 260     {
 261        ENUM_TIMEFRAMES tf[3]={PERIOD_M15,PERIOD_H1,PERIOD_H4};
 262        if(!StringLen(mapped) || !SymbolSelect(mapped,true)) { why="MISSING_SYMBOL"; return false; }
 263        for(int f=0;f<3;f++)
 264        {
 265           frames[f].cursor=0;
 266           if(!frames[f].data.Init(pair,mapped,tf[f],frames[f].bars,offset,why)) return false;
 267           if(frames[f].bars[0].open_utc!=frames[0].bars[0].open_utc) { why="ORIGIN_MISMATCH"; return false; }
 268        }
 269        return true;
 270     }
 271     bool SeedFrames(double previous,datetime origin=0,bool detail=false)
 272     {
 273        seeded=(!patternsEnabled || execution.Seed(previous)) && higher[0].Seed(previous) && higher[1].Seed(previous) &&
 274               (!levelsEnabled || levels.Init(pair,source,origin,previous,detail));
 275        return seeded;
 276     }
 277     void Snapshot(A1FrameView &h4,A1FrameView &h1) const
 278     {
 279        h4=higher[1].view; h1=higher[0].view;
 280     }
 281     bool ApplyClosed(datetime next,const datetime &due[],const MqlRates &b[],const A1Thresholds &t,bool detail,string &why)
 282     {
 283        A1FrameView beforeH1=higher[0].view;
 284        double priorATR=execution.view.atr;
 285        // The closing M15 candle observes the versions available at its open.
 286        if(levelsEnabled)
 287        {
 288           bool ok=due[0]==next ? ObserveLevels(b[0]) : levels.Through(next-1);
 289           if(!ok) { why="LEVEL_OBSERVATION"; return false; }
 290        }
 291        for(int f=2;f>=0;f--)
 292        {
 293           if(due[f]!=next) continue;
 294           if(f>0)
 295           {
 296              if(!higher[f-1].Advance(b[f],seconds[f],next,t)) { why="FRAME_SEQUENCE"; return false; }
 297              if(levelsEnabled && !levels.Higher(f-1,b[f],higher[f-1].view)) { why="LEVEL_FRAME"; return false; }
 298           }
 299           frames[f].cursor++;
 300        }
 301        if(levelsEnabled && !levels.Through(next)) { why="LEVEL_PERIOD"; return false; }
 302        if(patternsEnabled && !Recognize(next,due,b,t,detail)) { why="PATTERN_FRAME"; return false; }
 303        if(setupsEnabled && due[0]==next && !EvaluateSetups(b[0],beforeH1,priorATR))
 304        { why="SETUP_FRAME"; return false; }
 305        return true;
 306     }
 307     bool Advance(datetime now,const SnrOffsetInterval &offset[],const A1Thresholds &t,bool detail,string &why)
 308     {
 309        datetime origin=frames[0].bars[0].open_utc;
 310        if(now<origin) return true;
 311        if(!seeded)
 312        {
 313           datetime server;
 314           if(SnrConvertTime(offset,origin,false,server)!=SNR_TIME_OK) { why="ORIGIN_CLOCK"; return false; }
 315           int shift=iBarShift(mapped,PERIOD_M15,server,true);
 316           if(shift<0) { why="MISSING_ORIGIN"; return false; }
 317           double previous=iClose(mapped,PERIOD_M15,shift+1);
 318           if(!SeedFrames(previous,origin,detail)) { why="MISSING_PREDECESSOR"; return false; }
 319        }
 320        while(true)
 321        {
 322           datetime next=now+1,due[3]={};
 323           for(int f=0;f<3;f++)
 324           {
 325              int i=frames[f].cursor;
 326              if(i>=ArraySize(frames[f].bars)) continue;
 327              due[f]=frames[f].bars[i].open_utc+seconds[f];
 328              if(due[f]<next) next=due[f];
 329           }
 330           if(next>now)
 331           {
 332              if(levelsEnabled)
 333              {
 334                 // A scheduled gap can span a civil period end or a non-aligned cutoff.
 335                 int cursor=frames[0].cursor;
 336                 if(cursor<ArraySize(frames[0].bars) && frames[0].bars[cursor].open_utc>now &&
 337                    !levels.Through(now)) { why="LEVEL_GAP"; return false; }
 338                 levels.ExpireCutoff(now);
 339              }
 340              return true;
 341           }
 342           // Validate the entire simultaneous batch before publishing a frame.
 343           MqlRates b[3];
 344           for(int f=2;f>=0;f--)
 345              if(due[f]==next && !frames[f].Read(next,b[f],why)) return false;
 346           if(!ApplyClosed(next,due,b,t,detail,why)) return false;
 347        }
 348        return true;
 349     }
 350  };
 351  
 352  bool A1CostField(string value,double &out)
 353  {
 354     bool decimal=false,digit=false;
 355     for(int i=0;i<StringLen(value);i++)
 356     {
 357        ushort ch=StringGetCharacter(value,i);
 358        if(ch=='.' && !decimal) decimal=true;
 359        else if(ch>='0' && ch<='9') digit=true;
 360        else return false;
 361     }
 362     out=StringToDouble(value);
 363     return digit && SnrNonnegative(out);
 364  }
 365  bool A1LoadContext(string file,bool exploratory,CA1ContextFeed &feeds[],SnrOffsetInterval &offset[],A1LevelSource source,string &why,bool prepare=false)
 366  {
 367     SnrOffsetInterval uk[],ny[];
 368     string pairs[7]={"EURUSD","GBPUSD","USDJPY","USDCHF","USDCAD","AUDUSD","NZDUSD"};
 369     for(int i=0;i<7;i++) feeds[i].pair=pairs[i];
 370     int h=FileOpen(file,FILE_COMMON|FILE_READ|FILE_TXT|FILE_ANSI,0,CP_UTF8);
 371     if(h==INVALID_HANDLE) { why="PROFILE_OPEN"; return false; }
 372     bool marked=false,ok=true; int row=0;
 373     while(ok && !FileIsEnding(h))
 374     {
 375        row++;
 376        string line=FileReadString(h),x[];
 377        if(StringLen(line)==0 || StringSubstr(line,0,1)=="#") continue;
 378        int n=StringSplit(line,'\t',x);
 379        if(n<2) { ok=false; break; }
 380        int k=0;
 381        while(k<7 && pairs[k]!=x[1]) k++;
 382        if(x[0]=="X") { ok=n==2 && !marked && x[1]=="EXPLORATORY_UNVERIFIED_V1"; marked=true; }
 383        else if(x[0]=="O" && n==7 && SnrCalendarReference(x[6],exploratory,true))
 384        {
 385           int i=ArraySize(offset);
 386           if(ArrayResize(offset,i+1)!=i+1) { ok=false; break; }
 387           offset[i].from_utc=(datetime)StringToInteger(x[1]); offset[i].until_utc=(datetime)StringToInteger(x[2]);
 388           offset[i].offset_seconds=(int)StringToInteger(x[3]);
 389           if(ArrayResize(uk,i+1)!=i+1 || ArrayResize(ny,i+1)!=i+1) { ok=false; break; }
 390           uk[i]=offset[i]; ny[i]=offset[i];
 391           uk[i].offset_seconds=(int)StringToInteger(x[4]); ny[i].offset_seconds=(int)StringToInteger(x[5]);
 392           ok=IntegerToString(uk[i].offset_seconds)==x[4] && IntegerToString(ny[i].offset_seconds)==x[5] &&
 393              IntegerToString(offset[i].offset_seconds)==x[3] && IntegerToString((long)offset[i].from_utc)==x[1] &&
 394              IntegerToString((long)offset[i].until_utc)==x[2];
 395        }
 396        else if(k<7 && x[0]=="P" && n==5 && StringLen(feeds[k].mapped)==0)
 397        {
 398           feeds[k].mapped=x[2];
 399           ok=A1CostField(x[3],feeds[k].fee) && A1CostField(x[4],feeds[k].slippage);
 400        }
 401        else if(k<7 && x[0]=="B" && n==5)
 402        {
 403           int f=0; while(f<3 && IntegerToString(feeds[k].seconds[f])!=x[2]) f++;
 404           datetime start=(datetime)StringToInteger(x[3]); int count=(int)StringToInteger(x[4]);
 405           ok=f<3 && IntegerToString((long)start)==x[3] && IntegerToString(count)==x[4] &&
 406              feeds[k].frames[f].Range(start,count,feeds[k].seconds[f]);
 407        }
 408        else if(k<7 && x[0]=="W" && n==7 && SnrCalendarReference(x[6],exploratory,true))
 409        {
 410           SnrTesterWindow w;
 411           w.date=(datetime)StringToInteger(x[2]); w.open=(datetime)StringToInteger(x[3]);
 412           w.end=(datetime)StringToInteger(x[4]); w.cutoff=(datetime)StringToInteger(x[5]);
 413           int j=ArraySize(feeds[k].windows);
 414           ok=IntegerToString(w.date)==x[2] && IntegerToString(w.open)==x[3] &&
 415              IntegerToString(w.end)==x[4] && IntegerToString(w.cutoff)==x[5] &&
 416              w.date>0 && w.date%86400==0 && (j==0 || feeds[k].windows[j-1].date<w.date) &&
 417              ((w.open==0 && w.end==0) || (w.open>0 && w.end>w.open)) && w.cutoff>=0 && w.cutoff<=w.end &&
 418              ArrayResize(feeds[k].windows,j+1,128)==j+1;
 419           if(ok) feeds[k].windows[j]=w;
 420        }
 421        else ok=false;
 422     }
 423     FileClose(h);
 424     if(!ok) { why="PROFILE_ROW_"+IntegerToString(row); return false; }
 425     if(!SnrProfileMode(exploratory,marked,true,false) || !SnrValidIntervals(offset))
 426     { why="PROFILE_INVALID"; return false; }
 427     for(int i=0;i<7;i++)
 428     {
 429        for(int j=0;j<i;j++) if(feeds[i].mapped==feeds[j].mapped) { why="DUPLICATE_SYMBOL"; return false; }
 430        if(!feeds[i].Configure(source,uk,ny)) { why="LEVEL_CALENDAR"; return false; }
 431        if(prepare && !feeds[i].Prepare(TimeCurrent(),offset,why)) { why=pairs[i]+" "+why; return false; }
 432        if(!feeds[i].Init(offset,why)) return false;
 433     }
 434     return true;
 435  }
 436  #endif
 437  
~~~~

## MQL5/Include/SnR/A1/Entry.mqh

~~~~text
   1  #ifndef SNR_A1_ENTRY
   2  #define SNR_A1_ENTRY
   3  #include "Setups.mqh"
   4  #include <SnR/Risk.mqh>
   5  
   6  enum A1EntryState { ENTRY_IDLE, WAITING_QUOTE, PRICED_INTENT, RISK_RESERVED, CANCEL_REQUIRED, OWNED_FILL };
   7  struct A1Quote
   8  {
   9     long tick_ms,receipt_ms;
  10     double bid,ask,point,tick;
  11     long stops,freeze;
  12     bool eligible,available,version_ok;
  13     string gate;
  14  };
  15  struct A1DailyFill { string lineage; datetime day; };
  16  
  17  class CA1Entry
  18  {
  19  private:
  20     datetime watermark;
  21     A1DailyFill fills[];
  22     string key;
  23     bool filled;
  24     bool Reject(string code)
  25     {
  26        reason=code; state=ENTRY_IDLE; return false;
  27     }
  28  public:
  29     A1Candidate selected;
  30     A1EntryMode mode;
  31     A1EntryState state;
  32     double price;
  33     string reason;
  34     A1Quote quote;
  35     CA1Entry() { state=ENTRY_IDLE; watermark=0; filled=false; price=0; }
  36     bool Offer(const A1Candidate &c,A1EntryMode style)
  37     {
  38        if(c.signal.m15.closed<=watermark) { reason="CONSUMED"; return false; }
  39        watermark=c.signal.m15.closed;
  40        if(state!=ENTRY_IDLE) { reason="SYMBOL_OCCUPIED"; return false; }
  41        if(c.reason!="SELECTED" || c.signal.day<=0 || !c.signal.session || !c.signal.warm ||
  42           c.signal.m15.closed>=c.signal.cutoff) return Reject("NOT_ELIGIBLE");
  43        for(int i=ArraySize(fills)-1;i>=0;i--)
  44        {
  45           if(fills[i].day<c.signal.day) ArrayRemove(fills,i,1);
  46           else if(fills[i].lineage==c.lineage) return Reject("DAILY_LINEAGE_LOCK");
  47        }
  48        selected=c; mode=style; filled=false; price=0; ZeroMemory(quote);
  49        key=SnrHash(c.id);
  50        if(key=="") return Reject("NO_INTENT_ID");
  51        state=WAITING_QUOTE; reason="WAITING_QUOTE"; return true;
  52     }
  53     bool Price(const A1Quote &q,long freshness)
  54     {
  55        if(state!=WAITING_QUOTE) return false;
  56        long close=(long)selected.signal.m15.closed*1000;
  57        if(q.receipt_ms>close+60000 || q.receipt_ms>=(long)selected.signal.cutoff*1000) return Reject("DEADLINE");
  58        if(q.tick_ms<=close) return false;
  59        if(q.receipt_ms<close) return Reject("QUOTE_ORDER_UNKNOWN");
  60        if(freshness<=0 || q.tick_ms>q.receipt_ms+999 || q.receipt_ms-q.tick_ms>freshness ||
  61           q.tick_ms>close+60000 || q.tick_ms>=(long)selected.signal.cutoff*1000)
  62           return Reject("STALE_OR_UNVERIFIED_QUOTE");
  63        if(!q.eligible || !q.available || !q.version_ok) return Reject(StringLen(q.gate) ? q.gate : !q.eligible ? "SESSION_INELIGIBLE" : !q.available ? "QUOTE_UNAVAILABLE" : "VERSION_INACTIVE");
  64        if(!SnrPositive(q.bid) || !SnrPositive(q.ask) || q.ask<q.bid ||
  65           !SnrPositive(q.tick) || !SnrPositive(q.point) || q.stops<0 || q.freeze<0) return Reject("INVALID_QUOTE");
  66        bool buy=selected.direction>0;
  67        price=buy ? q.ask : q.bid;
  68        if(buy ? q.bid<=selected.invalidation : q.ask>=selected.invalidation) return Reject("INVALIDATED");
  69        if(mode==A1_STOP_CONFIRMATION)
  70        {
  71           double tip=buy ? selected.signal.bar.high : selected.signal.bar.low;
  72           double units=MathRound(tip/q.tick);
  73           if(MathAbs(tip-units*q.tick)>q.point*1e-6) return Reject("OFF_TICK_TRIGGER");
  74           double stop=(units+selected.direction)*q.tick;
  75           double gap=selected.direction*(stop-price);
  76           if(!SnrPositive(stop) || gap<=0 || gap+q.point*1e-6<q.stops*q.point ||
  77              gap<=q.freeze*q.point+q.point*1e-6) return Reject("INVALID_STOP_PRICE");
  78           price=stop;
  79        }
  80        quote=q; state=PRICED_INTENT; reason="AWAITING_RISK";
  81        return true;
  82     }
  83     void Decline(string why)
  84     {
  85        if(state==PRICED_INTENT) Reject(why);
  86     }
  87     // Only the portfolio coordinator supplies costed, volume-rounded planned loss.
  88     bool Reserve(CSnrPortfolioRisk &risk,double planned_loss)
  89     {
  90        if(state!=PRICED_INTENT) return false;
  91        string why;
  92        if(!risk.Reserve(selected.zone.symbol,selected.direction>0,key,planned_loss,why)) return Reject(why);
  93        state=RISK_RESERVED; reason="RESERVED"; return true;
  94     }
  95     void Service(datetime now,int completed,bool invalid)
  96     {
  97        if(state==ENTRY_IDLE || state==CANCEL_REQUIRED || state==OWNED_FILL) return;
  98        string code="";
  99        if(now>=selected.signal.cutoff) code="ENTRY_CUTOFF";
 100        else if(invalid) code="SETUP_INVALIDATED";
 101        else if(mode==A1_STOP_CONFIRMATION && completed>=selected.signal.m15.bars+2) code="STOP_EXPIRED";
 102        else if((state==WAITING_QUOTE || (mode==A1_MARKET_CONFIRMATION && state==PRICED_INTENT)) &&
 103                 now>selected.signal.m15.closed+60) code="DEADLINE";
 104        if(code=="") return;
 105        reason=code;
 106        state=state==RISK_RESERVED ? CANCEL_REQUIRED : ENTRY_IDLE;
 107     }
 108     bool RecordFill(const string intent)
 109     {
 110        if(intent!=key || (state!=RISK_RESERVED && state!=CANCEL_REQUIRED && state!=OWNED_FILL)) return false;
 111        if(!filled)
 112        {
 113           int n=ArraySize(fills);
 114           if(ArrayResize(fills,n+1,16)!=n+1) return false;
 115           fills[n].lineage=selected.lineage; fills[n].day=selected.signal.day;
 116           filled=true;
 117        }
 118        return true;
 119     }
 120     string Intent() const { return key; }
 121     bool Reconcile(CSnrPortfolioRisk &risk,double initial,double residual,double downside,bool terminalFlat)
 122     {
 123        if(state!=RISK_RESERVED && state!=CANCEL_REQUIRED && state!=OWNED_FILL) return false;
 124        if(initial>0 && !RecordFill(key)) return false;
 125        if(!risk.Reconcile(selected.zone.symbol,key,initial,residual,downside,terminalFlat)) return false;
 126        if(terminalFlat) { state=ENTRY_IDLE; reason="RECONCILED_FLAT"; }
 127        else if(filled && residual==0) { state=OWNED_FILL; reason="FILLED"; }
 128        return true;
 129     }
 130  };
 131  #endif
~~~~

## MQL5/Include/SnR/A1/Foundation.mqh

~~~~text
   1  #ifndef SNR_A1_FOUNDATION_MQH
   2  #define SNR_A1_FOUNDATION_MQH
   3  #include <SnR/Sizing.mqh>
   4  
   5  enum A1LevelSource { A1_LEVEL_NONE, A1_LEVEL_PIVOT_ZONE, A1_LEVEL_PREVIOUS_DAY, A1_LEVEL_SWING, A1_LEVEL_ROLLING_24 };
   6  enum A1RegimeFilter { A1_REGIME_OFF, A1_REGIME_SETUP_SPECIFIC };
   7  enum A1PatternFilter { A1_PATTERN_OFF, A1_PATTERN_ALIGNED, A1_PATTERN_GEOMETRIC_ONLY, A1_PATTERN_CANDLE_ONLY };
   8  enum A1EntryMode { A1_MARKET_CONFIRMATION, A1_STOP_CONFIRMATION };
   9  // Preserve the original Part 1 source names and preset ordinals.
  10  #define A1_REGIME_REQUIRED A1_REGIME_SETUP_SPECIFIC
  11  #define A1_PATTERN_REQUIRED A1_PATTERN_ALIGNED
  12  #define A1_ENTRY_MARKET A1_MARKET_CONFIRMATION
  13  #define A1_ENTRY_PENDING_STOP A1_STOP_CONFIRMATION
  14  enum A1TargetMode { A1_TARGET_FIXED_R, A1_TARGET_STRUCTURAL, A1_TARGET_MEASURED_MOVE };
  15  #define A1_TARGET_OPPOSING_LEVEL A1_TARGET_STRUCTURAL
  16  enum A1PositionMode { M0_FIXED, M1_PARTIAL_FIXED, M2_PARTIAL_BE_TRAIL, M3_STRUCTURE_TRAIL };
  17  #define A1_POSITION_FIXED M0_FIXED
  18  #define A1_POSITION_MANAGED M1_PARTIAL_FIXED
  19  enum A1JournalLevel { A1_JOURNAL_SUMMARY, A1_JOURNAL_RESEARCH, A1_JOURNAL_DEBUG };
  20  #define A1_JOURNAL_CONFIG A1_JOURNAL_RESEARCH
  21  
  22  struct A1Config
  23  {
  24     bool reversal,breakout_retest,trend_continuation;
  25     A1LevelSource levels;
  26     A1RegimeFilter regime;
  27     A1PatternFilter pattern;
  28     A1EntryMode entry;
  29     double stop_buffer_atr,spread_to_stop;
  30     A1TargetMode target;
  31     A1PositionMode management;
  32     A1JournalLevel journal;
  33  };
  34  
  35  // Validate the configuration independently of terminal or account state.
  36  string A1ConfigError(const A1Config &c)
  37  {
  38     if(c.levels<A1_LEVEL_NONE || c.levels>A1_LEVEL_ROLLING_24 ||
  39        c.regime<A1_REGIME_OFF || c.regime>A1_REGIME_SETUP_SPECIFIC ||
  40        c.pattern<A1_PATTERN_OFF || c.pattern>A1_PATTERN_CANDLE_ONLY ||
  41        c.entry<A1_MARKET_CONFIRMATION || c.entry>A1_STOP_CONFIRMATION ||
  42        c.target<A1_TARGET_FIXED_R || c.target>A1_TARGET_MEASURED_MOVE ||
  43        c.management<A1_POSITION_FIXED || c.management>M3_STRUCTURE_TRAIL ||
  44        c.journal<A1_JOURNAL_SUMMARY || c.journal>A1_JOURNAL_DEBUG)
  45        return "UNKNOWN_MODE";
  46     if(!SnrNonnegative(c.stop_buffer_atr)) return "INVALID_STOP_BUFFER";
  47     if(!SnrNonnegative(c.spread_to_stop) || c.spread_to_stop>1) return "INVALID_SPREAD_RATIO";
  48     if(c.levels==A1_LEVEL_NONE &&
  49        (c.reversal || c.breakout_retest || c.trend_continuation || c.target!=A1_TARGET_FIXED_R))
  50        return "LEVEL_SOURCE_REQUIRED";
  51     if(c.target==A1_TARGET_MEASURED_MOVE && c.reversal && !c.breakout_retest && !c.trend_continuation)
  52        return "MEASURED_REQUIRES_BREAKOUT_OR_CONTINUATION";
  53     return "";
  54  }
  55  
  56  int A1InitStatus(const A1Config &c,const bool tester,const bool optimizing,string &reason)
  57  {
  58     if(!tester || optimizing) { reason="ISOLATED_TESTER_REQUIRED"; return INIT_FAILED; }
  59     reason=A1ConfigError(c);
  60     return reason=="" ? INIT_SUCCEEDED : INIT_PARAMETERS_INCORRECT;
  61  }
  62  #endif
  63  
  64  
~~~~

## MQL5/Include/SnR/A1/Levels.mqh

~~~~text
   1  #ifndef SNR_A1_LEVELS
   2  #define SNR_A1_LEVELS
   3  #include "Foundation.mqh"
   4  #include "StructureRegime.mqh"
   5  #include <SnR/Zones.mqh>
   6  #include <SnR/Clock.mqh>
   7  
   8  string A1Number(double x) { return A1Measured(x) ? StringFormat("%.17g",x) : "NA"; }
   9  
  10  enum A1LevelKind { L0_PIVOT, L1_SWING, L2_ROLLING, L3_FX_DAY, L3_LONDON, L3_NEW_YORK };
  11  enum A1BreakState { BROKEN_AWAITING_RETEST };
  12  struct A1Level
  13  {
  14     string symbol,id,lineage;
  15     A1LevelKind kind;
  16     ENUM_TIMEFRAMES frame;
  17     bool support;
  18     int version,age,visits,bounces,penetrations,reclaims;
  19     datetime origin,created,confirmed,last_bounce;
  20     long since_bounce,age_seconds;
  21     double centre,lower,upper,atr,round_distance,opposing_distance,rejection_atr,compression;
  22  };
  23  struct A1Break
  24  {
  25     A1Level original;
  26     A1BreakState state;
  27     datetime broken,cutoff;
  28     int elapsed;
  29     bool bullish;
  30  };
  31  struct A1Slot
  32  {
  33     A1Level level;
  34     bool visiting,pierced,tracked;
  35  };
  36  struct A1Extremes
  37  {
  38     double high,low;
  39     datetime high_at,low_at,start,finish,last;
  40     int bars;
  41     void Add(const MqlRates &b)
  42     {
  43        if(!bars || b.high>high) { high=b.high; high_at=b.time; }
  44        if(!bars || b.low<low) { low=b.low; low_at=b.time; }
  45        bars++; last=b.time+900;
  46     }
  47  };
  48  
  49  class CA1Levels
  50  {
  51  private:
  52     string symbol;
  53     A1LevelKind selected;
  54     A1Slot slots[];
  55     A1Level opening[];
  56     A1Break pending[];
  57     SnrFrame pivots[2];
  58     CSnrZoneBook books[2];
  59     MqlRates hours[24];
  60     int hourCount,observations,versions[8];
  61     double rolling[2],previous,m15atr,tr[12],hourATR;
  62     datetime origin,lastM15,lastHTF[2],asof;
  63     A1Extremes periods[3];
  64     bool detail;
  65  
  66     bool Selected(A1LevelKind kind) const
  67     { return kind==selected || (selected==L3_FX_DAY && kind>=L3_FX_DAY); }
  68     void Record(const A1Level &z,string action,datetime at) const
  69     {
  70        if(!detail) return;
  71        PrintFormat("strategy=A1 event=level action=%s at=%I64d id=%s kind=%s support=%d tf=%d origin=%I64d created=%I64d confirmed=%I64d lower=%.17g upper=%.17g atr=%.17g age=%d visits=%d bounces=%d penetrations=%d last_bounce=%I64d",
  72           action,(long)at,z.id,EnumToString(z.kind),z.support,(int)z.frame,(long)z.origin,
  73           (long)z.created,(long)z.confirmed,z.lower,z.upper,z.atr,z.age,z.visits,z.bounces,z.penetrations,(long)z.last_bounce);
  74     }
  75     void Remove(int i,datetime at,string reason)
  76     {
  77        if(slots[i].visiting) Record(slots[i].level,"CENSORED",at);
  78        Record(slots[i].level,reason,at);
  79        ArrayRemove(slots,i,1);
  80     }
  81     bool Publish(A1Level &z)
  82     {
  83        int n=ArraySize(slots);
  84        if(ArrayResize(slots,n+1,32)!=n+1) return false;
  85        ZeroMemory(slots[n]);
  86        z.symbol=symbol;
  87        z.id=z.lineage+"/v"+IntegerToString(z.version);
  88        z.centre=z.lower+(z.upper-z.lower)/2;
  89        double step=StringSubstr(symbol,3,3)=="JPY" ? 1.0 : .01;
  90        z.round_distance=MathAbs(z.centre-MathRound(z.centre/step)*step);
  91        z.opposing_distance=EMPTY_VALUE; z.rejection_atr=EMPTY_VALUE;
  92        z.since_bounce=-1; z.compression=EMPTY_VALUE;
  93        slots[n].level=z;
  94        Record(z,"PUBLISHED",z.confirmed);
  95        return true;
  96     }
  97     double Compression() const
  98     {
  99        if(observations<12) return EMPTY_VALUE;
 100        double recent=0,prior=0;
 101        for(int k=0;k<12;k++)
 102        {
 103           double value=tr[(observations-1-k)%12];
 104           if(k<4) recent+=value;
 105           else prior+=value;
 106        }
 107        return prior>0 ? 2*recent/prior : EMPTY_VALUE;
 108     }
 109     void Features(int i,datetime at,A1Level &z) const
 110     {
 111        z=slots[i].level;
 112        z.age_seconds=at-z.confirmed;
 113        if(z.last_bounce) z.since_bounce=at-z.last_bounce;
 114        z.compression=Compression();
 115        for(int j=0;j<ArraySize(slots);j++)
 116        {
 117           A1Level other=slots[j].level;
 118           if(other.support==z.support || (other.kind!=z.kind && (z.kind<L3_FX_DAY || other.kind<L3_FX_DAY))) continue;
 119           z.opposing_distance=MathMin(z.opposing_distance,MathAbs(other.centre-z.centre));
 120        }
 121     }
 122     void Visit(A1Slot &s,const MqlRates &b,double atr)
 123     {
 124        A1Level z=s.level;
 125        if(!s.visiting)
 126        {
 127           if(b.low>z.upper || b.high<z.lower || (z.support ? previous<=z.upper : previous>=z.lower)) return;
 128           s.visiting=true; s.pierced=false;
 129           s.level.visits++;
 130           Record(s.level,"VISIT",b.time+900);
 131        }
 132        if(z.support ? b.low<z.lower : b.high>z.upper) s.pierced=true;
 133        double clearance=z.support ? b.close-z.upper : z.lower-b.close;
 134        if(z.support ? b.close<z.lower : b.close>z.upper)
 135        {
 136           s.level.penetrations++;
 137           Record(s.level,"PENETRATION",b.time+900);
 138        }
 139        else if(clearance<=0) return;
 140        else if(s.pierced)
 141        {
 142           s.level.reclaims++;
 143           Record(s.level,"RECLAIM",b.time+900);
 144        }
 145        else
 146        {
 147           s.level.bounces++;
 148           s.level.last_bounce=b.time+900;
 149           s.level.rejection_atr=atr>0 ? clearance/atr : EMPTY_VALUE;
 150           Record(s.level,"BOUNCE",b.time+900);
 151        }
 152        s.visiting=false;
 153     }
 154     bool Replace(A1LevelKind kind,bool support,double price,datetime stamp,datetime end)
 155     {
 156        int key=2*((int)kind-(int)L2_ROLLING)+(support ? 1 : 0);
 157        for(int i=ArraySize(slots)-1;i>=0;i--)
 158           if(slots[i].level.kind==kind && slots[i].level.support==support) Remove(i,end,"REPLACED");
 159        if(!A1Measured(hourATR) || hourATR<=0) return true;
 160        A1Level z={};
 161        z.kind=kind; z.support=support; z.frame=kind==L2_ROLLING ? PERIOD_H1 : PERIOD_M15;
 162        z.origin=stamp; z.created=end; z.confirmed=end; z.atr=hourATR;
 163        z.lower=price-.30*hourATR; z.upper=price+.30*hourATR;
 164        z.lineage=symbol+"/"+EnumToString(kind)+(support ? "/L/" : "/H/")+IntegerToString(end);
 165        z.version=++versions[key];
 166        return Publish(z);
 167     }
 168     bool Rolling(const MqlRates &b,datetime end)
 169     {
 170        hours[hourCount%24]=b; hourCount++;
 171        if(hourCount<24) return true;
 172        A1Extremes range={};
 173        for(int j=0;j<24;j++) range.Add(hours[(hourCount+j)%24]);
 174        for(int side=0;side<2;side++)
 175        {
 176           double price=side==0 ? range.high : range.low;
 177           if(price==rolling[side]) continue;
 178           if(!Replace(L2_ROLLING,side==1,price,side==0 ? range.high_at : range.low_at,end)) return false;
 179           if(hourATR>0 && A1Measured(hourATR)) rolling[side]=price;
 180        }
 181        return true;
 182     }
 183     bool SyncPivots(int f,const MqlRates &b,datetime end,ENUM_TIMEFRAMES tf)
 184     {
 185        SnrFrameClose bar;
 186        if(!pivots[f].Advance(b,end,b.time>lastHTF[f],bar) || !bar.advanced) return false;
 187        double lo=b.close,hi=b.close;
 188        if((bar.pivot_low || bar.pivot_high) && !pivots[f].RecentRange(bar.pivot_index,bar.index,lo,hi)) return false;
 189        if(!books[f].ApplyClose(bar,b.close,lo,hi)) return false;
 190        SnrZoneView views[];
 191        if(!books[f].Snapshot(views)) return false;
 192        for(int i=ArraySize(slots)-1;i>=0;i--)
 193        {
 194           A1Level z=slots[i].level;
 195           if(z.kind!=L0_PIVOT || z.frame!=tf) continue;
 196           if(books[f].Status(z.lineage,z.version)!="ACTIVE")
 197           {
 198              SnrEndedZone old;
 199              if(!books[f].Archived(z.lineage,z.version,old)) return false;
 200              Remove(i,end,old.reason);
 201           }
 202           else slots[i].level.age++;
 203        }
 204        for(int i=0;i<ArraySize(views);i++)
 205        {
 206           SnrZoneView v=views[i];
 207           if(v.last_index!=bar.index) continue;
 208           A1Level z={};
 209           z.kind=L0_PIVOT; z.frame=tf; z.support=v.support; z.lineage=v.id; z.version=v.version;
 210           z.created=v.created; z.confirmed=end; z.origin=bar.pivot_time;
 211           z.atr=bar.atr; z.lower=v.lower; z.upper=v.upper;
 212           if(!Publish(z)) return false;
 213        }
 214        return true;
 215     }
 216     bool Swing(const A1FrameView &v,ENUM_TIMEFRAMES tf)
 217     {
 218        if(!v.confirmed || !A1Measured(v.atr) || v.atr<=0) return true;
 219        A1Level z={};
 220        z.kind=L1_SWING; z.frame=tf; z.support=!v.event.high; z.origin=v.event.extreme_open;
 221        z.created=v.closed; z.confirmed=v.closed; z.version=1; z.atr=v.atr;
 222        z.lineage=symbol+"/L1/"+EnumToString(tf)+"/"+IntegerToString(z.origin)+(z.support ? "/L" : "/H");
 223        double half=(tf==PERIOD_H4 ? .35 : .30)*v.atr;
 224        z.lower=v.event.price-half; z.upper=v.event.price+half;
 225        // A confirmed directional extreme bounds every intervening close, including a close seed.
 226        int winner=-1;
 227        double best=EMPTY_VALUE;
 228        for(int i=0;i<ArraySize(slots);i++)
 229        {
 230           A1Level a=slots[i].level;
 231           if(a.kind!=L1_SWING || a.frame!=tf || a.support!=z.support ||
 232              a.upper<z.lower || a.lower>z.upper ||
 233              MathMax(a.upper,z.upper)-MathMin(a.lower,z.lower)>1.5*v.atr) continue;
 234           double distance=MathAbs(a.centre-v.event.price);
 235           if(distance>best) continue;
 236           if(distance==best && winner>=0)
 237           {
 238              A1Level earlier=slots[winner].level;
 239              if(a.created>earlier.created || (a.created==earlier.created && StringCompare(a.lineage,earlier.lineage)>=0)) continue;
 240           }
 241           best=distance; winner=i;
 242        }
 243        if(winner>=0)
 244        {
 245           A1Level a=slots[winner].level;
 246           z.lower=MathMin(a.lower,z.lower); z.upper=MathMax(a.upper,z.upper);
 247           z.created=a.created; z.lineage=a.lineage; z.version=a.version+1;
 248           Remove(winner,v.closed,"MERGED");
 249        }
 250        return Publish(z);
 251     }
 252     void Collect(int k,const MqlRates &b,datetime local)
 253     {
 254        datetime date=local-local%86400;
 255        if(k==0 && local>=date+17*3600) date+=86400;
 256        MqlDateTime d;
 257        if(!TimeToStruct(date,d) || d.day_of_week==0 || d.day_of_week==6) return;
 258        datetime start=date+(k==0 ? -7 : 8)*3600,finish=date+(k==2 ? 16 : 17)*3600;
 259        if(local<start || local>=finish) return;
 260        datetime utcStart=b.time-(local-start),utcEnd=b.time+(finish-local);
 261        if(utcStart<origin) return;
 262        if(!periods[k].bars) { periods[k].start=utcStart; periods[k].finish=utcEnd; }
 263        periods[k].Add(b);
 264     }
 265  public:
 266     bool Init(string pair,A1LevelSource source,datetime start,double predecessor,bool verbose)
 267     {
 268        if(pair=="" || start<=0 || !SnrPositive(predecessor)) return false;
 269        symbol=pair; origin=start; detail=verbose; previous=predecessor;
 270        observations=0; hourCount=0; m15atr=0; hourATR=EMPTY_VALUE; asof=start; lastM15=start;
 271        ArrayFree(opening); ArrayFree(slots); ArrayFree(pending); ArrayInitialize(versions,0); ArrayInitialize(rolling,0);
 272        for(int k=0;k<3;k++) ZeroMemory(periods[k]);
 273        switch(source)
 274        {
 275           case A1_LEVEL_PIVOT_ZONE: selected=L0_PIVOT; break;
 276           case A1_LEVEL_SWING: selected=L1_SWING; break;
 277           case A1_LEVEL_ROLLING_24: selected=L2_ROLLING; break;
 278           case A1_LEVEL_PREVIOUS_DAY: selected=L3_FX_DAY; break;
 279           default: return false;
 280        }
 281        for(int f=0;f<2;f++)
 282        {
 283           lastHTF[f]=start;
 284           ENUM_TIMEFRAMES tf=f==0 ? PERIOD_H1 : PERIOD_H4;
 285           if(selected==L0_PIVOT && (!pivots[f].Init(pair,tf,start,predecessor) || !books[f].Init(pair,tf))) return false;
 286        }
 287        return true;
 288     }
 289     bool Active(A1Level &out[],bool include_context=false) const
 290     {
 291        int n=0;
 292        if(ArrayResize(out,ArraySize(slots))!=ArraySize(slots)) return false;
 293        for(int i=0;i<ArraySize(slots);i++)
 294           if(include_context || Selected(slots[i].level.kind)) Features(i,asof,out[n++]);
 295        return ArrayResize(out,n)==n;
 296     }
 297     // The snapshot predates the most recent M15 candle and its visit outcomes.
 298     bool AtOpen(A1Level &out[],bool selected_only=false) const
 299     {
 300        int n=ArraySize(opening);
 301        if(ArrayResize(out,n)!=n) return false;
 302        int count=0;
 303        for(int i=0;i<n;i++)
 304           if(!selected_only || Selected(opening[i].kind)) out[count++]=opening[i];
 305        return ArrayResize(out,count)==count;
 306     }
 307     bool Broken(A1Break &out[]) const
 308     {
 309        int n=ArraySize(pending);
 310        if(ArrayResize(out,n)!=n) return false;
 311        for(int i=0;i<n;i++) out[i]=pending[i];
 312        return true;
 313     }
 314     void ExpireCutoff(datetime at)
 315     {
 316        for(int i=ArraySize(pending)-1;i>=0;i--)
 317           if(at>=pending[i].cutoff)
 318           {
 319              Record(pending[i].original,"CUTOFF",pending[i].cutoff);
 320              ArrayRemove(pending,i,1);
 321           }
 322     }
 323     bool Through(datetime at)
 324     {
 325        if(at<asof) return false;
 326        asof=at;
 327        ExpireCutoff(at);
 328        for(int k=0;k<3;k++)
 329        {
 330           A1Extremes p=periods[k];
 331           if(!p.bars || p.finish>at) continue;
 332           if(k==0 || (p.bars==(k==1 ? 36 : 32) && p.last==p.finish))
 333           {
 334              A1LevelKind kind=(A1LevelKind)((int)L3_FX_DAY+k);
 335              if(!Replace(kind,false,p.high,p.high_at,p.finish) || !Replace(kind,true,p.low,p.low_at,p.finish)) return false;
 336           }
 337           ZeroMemory(periods[k]);
 338        }
 339        return true;
 340     }
 341     bool Higher(int f,const MqlRates &b,const A1FrameView &v)
 342     {
 343        ENUM_TIMEFRAMES tf=f==0 ? PERIOD_H1 : PERIOD_H4;
 344        if(v.closed!=b.time+PeriodSeconds(tf) || b.time<lastHTF[f] || v.closed<asof) return false;
 345        if(f==0) hourATR=v.atr;
 346        if(selected==L0_PIVOT && !SyncPivots(f,b,v.closed,tf)) return false;
 347        lastHTF[f]=v.closed; asof=v.closed;
 348        for(int i=ArraySize(slots)-1;i>=0;i--)
 349        {
 350           A1Level z=slots[i].level;
 351           if(z.frame!=tf || z.kind==L0_PIVOT) continue;
 352           slots[i].level.age++;
 353           if(z.support ? b.close<z.lower : b.close>z.upper) Remove(i,v.closed,"INVALIDATED");
 354           else if(z.kind==L1_SWING && slots[i].level.age>=100) Remove(i,v.closed,"EXPIRED");
 355        }
 356        if(selected==L1_SWING) return Swing(v,tf);
 357        if(selected==L2_ROLLING && f==0) return Rolling(b,v.closed);
 358        return true;
 359     }
 360     bool Observe(const MqlRates &b,datetime london,datetime ny,datetime cutoff)
 361     {
 362        datetime end=b.time+900;
 363        if(b.time<lastM15 || end<asof || !Through(b.time)) return false;
 364        if(!Active(opening,true)) return false;
 365        double range=MathMax(previous,b.high)-MathMin(previous,b.low);
 366        m15atr+=(range-m15atr)/MathMin(14,observations+1);
 367        double atr=observations>=13 ? m15atr : 0;
 368        for(int i=ArraySize(pending)-1;i>=0;i--)
 369        {
 370           A1Break a=pending[i];
 371           bool wrong=a.bullish ? b.close<a.original.lower : b.close>a.original.upper;
 372           pending[i].elapsed++;
 373           if(wrong || end>=a.cutoff || pending[i].elapsed>=16)
 374           {
 375              Record(a.original,wrong ? "WRONG_EDGE" : (end>=a.cutoff ? "CUTOFF" : "TIMEOUT"),end);
 376              ArrayRemove(pending,i,1);
 377           }
 378        }
 379        for(int i=ArraySize(slots)-1;i>=0;i--)
 380        {
 381           A1Level z=slots[i].level;
 382           if(z.confirmed>b.time) continue;
 383           double beyond=z.support ? z.lower-b.close : b.close-z.upper;
 384           if(detail && !slots[i].visiting && b.low<=z.upper && b.high>=z.lower &&
 385              (z.support ? previous>z.upper : previous<z.lower))
 386           {
 387              A1Level prior=opening[i];
 388              PrintFormat("strategy=A1 event=approach id=%s open=%I64d age_seconds=%I64d prior_bounces=%d since_bounce=%I64d rejection_atr=%s round=%s opposing=%s compression=%s",
 389                 prior.id,(long)b.time,prior.age_seconds,prior.bounces,prior.since_bounce,
 390                 A1Number(prior.rejection_atr),A1Number(prior.round_distance),
 391                 A1Number(prior.opposing_distance),A1Number(prior.compression));
 392           }
 393           bool crossed=z.support ? b.close<=z.lower-.25*atr : b.close>=z.upper+.25*atr;
 394           if(Selected(z.kind) && !slots[i].tracked && atr>0 && crossed && end<cutoff)
 395           {
 396              int n=ArraySize(pending);
 397              if(ArrayResize(pending,n+1,16)!=n+1) return false;
 398              pending[n].original=opening[i];
 399              pending[n].state=BROKEN_AWAITING_RETEST; pending[n].bullish=!z.support;
 400              pending[n].broken=end; pending[n].cutoff=cutoff; pending[n].elapsed=0;
 401              slots[i].tracked=true;
 402              Record(z,"BROKEN_AWAITING_RETEST",end);
 403           }
 404           Visit(slots[i],b,atr);
 405           if(z.frame==PERIOD_M15) slots[i].level.age++;
 406           if(z.kind!=L0_PIVOT && (slots[i].tracked || (z.kind>=L3_FX_DAY && beyond>0)))
 407              Remove(i,end,"INVALIDATED");
 408        }
 409        Collect(0,b,ny); Collect(1,b,london); Collect(2,b,ny);
 410        tr[observations%12]=range; observations++; previous=b.close; lastM15=end; asof=end;
 411        return true;
 412     }
 413  };
 414  #endif
~~~~

## MQL5/Include/SnR/A1/Lifecycle.mqh

~~~~text
   1  #ifndef SNR_A1_LIFECYCLE
   2  #define SNR_A1_LIFECYCLE
   3  #include "ContextFeed.mqh"
   4  
   5  // Replay bounded, disjoint slices only after terminal flat evidence. No post-exit path.
   6  bool A1Path(string symbol,long first,long end,int side,double fill,double risk,A1Excursion &path)
   7  {
   8     MqlTick ticks[];
   9     for(long start=first;start<end;start+=900000)
  10     {
  11        long until=(long)MathMin(end-1,start+899999);
  12        ResetLastError();
  13        int n=CopyTicksRange(symbol,ticks,COPY_TICKS_ALL,(ulong)start,(ulong)until);
  14        if(n<0 || GetLastError()!=0) { ZeroMemory(path); return false; }
  15        for(int i=0;i<n;i++) path.Observe(first,end,ticks[i],side,fill,risk);
  16     }
  17     return true;
  18  }
  19  struct A1Record
  20  {
  21     string sid,request,confirmedAligned;
  22     A1Life life;
  23     int mask,aligned,dev,conf;
  24     long announced;
  25     ulong partialOrder;
  26     ulong partialTickets[];
  27     bool cancelled,written;
  28     string cancellation;
  29     void Entry(CA1ContextFeed &feed,long first,datetime flatten,ulong position,ulong order,
  30                const SnrExecutionLedger &ledger,const A1Plan &p)
  31     {
  32        if(!life.first)
  33        {
  34           life.first=first;
  35           datetime utc=(datetime)(first/1000);
  36           life.session=feed.SessionTag(utc);
  37           life.remaining=(int)((flatten-utc)/60);
  38           A1FrameView h4,h1;
  39           feed.Snapshot(h4,h1);
  40           A1Candidate c=feed.entry.selected;
  41           life.regime=EnumToString(h1.closed<=utc ? h1.regime : c.signal.h1.regime);
  42           A1Pattern patterns[];
  43           if(feed.trail.closed<=utc && feed.Patterns(patterns))
  44           {
  45              c.signal.m15.closed=utc;
  46              A1PatternGate(c,patterns,feed.setups.Filter(),feed.setups.Tolerance());
  47           }
  48           confirmedAligned=c.confirmedAligned; mask=c.mask; aligned=c.alignedMask; dev=c.developing; conf=c.confirmedMask;
  49        }
  50        if(ledger.FilledUnits()>announced)
  51        {
  52           research.Event(sid,position,feed.entry.mode==A1_STOP_CONFIRMATION ? "PENDING_FILL" : "FILL","",
  53              JN(ledger.VWAP()*p.point),(ledger.FilledUnits()-announced)*p.terms.volume_unit,"DEAL",0,order,
  54              announced ? research.now : first/1000);
  55           announced=ledger.FilledUnits();
  56        }
  57     }
  58     bool Complete(CA1ContextFeed &feed,const SnrOffsetInterval &offset[],ulong position,ulong order,
  59                   const SnrExecutionLedger &ledger,const A1Plan &p)
  60     {
  61        if(written) return true;
  62        if(!HistorySelectByPosition(position)) return false;
  63        life.gross=0; life.commission=0; life.swap=0; life.partLots=0; life.part=0;
  64        long begin=0,end=0;
  65        ulong lastOrder=0;
  66        double closedLots=0,exitPrice=0;
  67        for(int i=0;i<HistoryDealsTotal();i++)
  68        {
  69           ulong d=HistoryDealGetTicket(i);
  70           if(!d) return false;
  71           long ms=HistoryDealGetInteger(d,DEAL_TIME_MSC);
  72           double gross=HistoryDealGetDouble(d,DEAL_PROFIT);
  73           double fees=HistoryDealGetDouble(d,DEAL_COMMISSION)+HistoryDealGetDouble(d,DEAL_FEE);
  74           double swap=HistoryDealGetDouble(d,DEAL_SWAP);
  75           life.gross+=gross; life.commission+=fees; life.swap+=swap;
  76           if(HistoryDealGetInteger(d,DEAL_ENTRY)==DEAL_ENTRY_IN)
  77           {
  78              if(!begin) begin=ms;
  79              continue;
  80           }
  81           end=ms; exitPrice=HistoryDealGetDouble(d,DEAL_PRICE);
  82           lastOrder=(ulong)HistoryDealGetInteger(d,DEAL_ORDER);
  83           double lots=HistoryDealGetDouble(d,DEAL_VOLUME);
  84           bool partial=lastOrder==partialOrder || HistoryDealGetString(d,DEAL_COMMENT)=="A1partial";
  85           for(int k=0;k<ArraySize(partialTickets);k++) if(partialTickets[k]==lastOrder) partial=true;
  86           if(partial)
  87           { life.partLots+=lots; life.part+=gross+fees+swap; }
  88           ENUM_DEAL_REASON why=(ENUM_DEAL_REASON)HistoryDealGetInteger(d,DEAL_REASON);
  89           life.exitWhy=why==DEAL_REASON_EXPERT && StringLen(request) ? request : EnumToString(why);
  90           closedLots=lots;
  91        }
  92        datetime utc;
  93        if(!begin || end<begin || SnrConvertTime(offset,(datetime)(end/1000),true,utc)!=SNR_TIME_OK) return false;
  94        life.last=(long)utc*1000+end%1000;
  95        A1Candidate c=feed.entry.selected;
  96        c.confirmedAligned=confirmedAligned; c.mask=mask; c.alignedMask=aligned; c.developing=dev; c.confirmedMask=conf;
  97        double fill=ledger.VWAP()*p.point,pr=MathAbs(fill-p.terms.stop_points*p.point);
  98        if(A1Path(feed.mapped,begin,end,c.direction,fill,pr,life.path) && SnrPositive(exitPrice))
  99           life.path.Exit(begin,end,exitPrice,c.direction,fill,pr);
 100        else { ZeroMemory(life.path); research.Count("path.unavailable"); }
 101        life.fillSpread=life.path.samples ? life.path.firstSpread : -1;
 102        long tp=0;
 103        if(!A1FillTarget(p,ledger.VWAP(),tp)) research.Error("FINAL_TARGET "+sid);
 104        research.Event(sid,position,"FINAL_EXIT","","",closedLots,life.exitWhy,0,lastOrder,utc);
 105        research.Trade(c,p,life,position,order,fill,ledger.FilledUnits()*p.terms.volume_unit,ledger.ExecutedBasis(),
 106                       feed.entry.quote.ask-feed.entry.quote.bid,tp);
 107        written=true;
 108        return MathAbs(life.gross+life.commission+life.swap-ledger.NetCash())<.005;
 109     }
 110  };
 111  #endif
~~~~

## MQL5/Include/SnR/A1/Management.mqh

~~~~text
   1  #ifndef SNR_A1_MANAGEMENT
   2  #define SNR_A1_MANAGEMENT
   3  #include "TradePlan.mqh"
   4  
   5  struct A1TrailData
   6  {
   7     datetime closed;
   8     double atr,lowest,highest;
   9     A1Swing low,high;
  10     MqlRates bars[3];
  11     int count;
  12     void Observe(const MqlRates &bar,const A1FrameView &v)
  13     {
  14        if(v.closed<=closed) return;
  15        closed=v.closed; atr=v.atr;
  16        bars[count%3]=bar; count++;
  17        lowest=bar.low; highest=bar.high;
  18        if(count>=3)
  19           for(int i=0;i<3;i++)
  20           {
  21              lowest=MathMin(lowest,bars[i].low);
  22              highest=MathMax(highest,bars[i].high);
  23           }
  24        if(v.confirmed)
  25        {
  26           if(v.event.high) high=v.event;
  27           else low=v.event;
  28        }
  29     }
  30  };
  31  enum A1ExitAction { A1_HOLD, A1_CLOSE_HALF, A1_TIGHTEN, A1_FLATTEN };
  32  struct A1Management
  33  {
  34     ulong ticket,position,partialOrder;
  35     long entryMs,initialUnits,stop,requestedStop,partialClosed;
  36     double fill,priceR,moneyR;
  37     bool activated,partialConfirmed,beConfirmed,beRequested;
  38     datetime beTime,lastTrail;
  39     bool Bind(ulong ownedTicket,ulong identifier,long timeMs,const SnrExecutionLedger &ledger,const A1Plan &p)
  40     {
  41        if(!ownedTicket || !identifier || timeMs<=0 || !ledger.Locked() || ledger.HasConflict() ||
  42           (position && position!=identifier)) return false;
  43        if(!position)
  44        {
  45           position=identifier; ticket=ownedTicket; entryMs=timeMs; stop=p.terms.stop_points;
  46        }
  47        if(ticket!=ownedTicket) return false;
  48        fill=ledger.VWAP(); initialUnits=ledger.FilledUnits();
  49        priceR=(p.terms.buy ? fill-p.terms.stop_points : p.terms.stop_points-fill);
  50        moneyR=ledger.ExecutedBasis();
  51        return SnrPositive(priceR) && SnrPositive(moneyR);
  52     }
  53     bool ConfirmStop(ulong ownedTicket,long verified,datetime now)
  54     {
  55        if(ownedTicket!=ticket || !verified) return false;
  56        if(requestedStop && verified==requestedStop)
  57        {
  58           stop=verified; requestedStop=0;
  59           if(beRequested) { beConfirmed=true; beRequested=false; beTime=now; }
  60        }
  61        return verified==stop;
  62     }
  63     void Refused()
  64     {
  65        requestedStop=0; beRequested=false;
  66     }
  67     bool ConfirmPartial(ulong ownedTicket,ulong order,long cumulative,long openUnits,bool terminal)
  68     {
  69        if(ticket!=ownedTicket || !partialOrder || partialOrder!=order || cumulative<partialClosed ||
  70           cumulative>initialUnits/2 || openUnits!=initialUnits-cumulative) return false;
  71        partialClosed=cumulative;
  72        if(terminal)
  73        {
  74           partialOrder=0;
  75           partialConfirmed=partialClosed==initialUnits/2;
  76        }
  77        return true;
  78     }
  79     A1ExitAction Decide(const A1Plan &p,const A1TrailData &data,long bid,long ask,long stops,long freeze,
  80                         double remainingPoints,bool emergency,long &amount)
  81     {
  82        amount=0;
  83        if(emergency) return A1_FLATTEN;
  84        if(!position || requestedStop || partialOrder || p.model==M0_FIXED) return A1_HOLD;
  85        int d=p.terms.buy ? 1 : -1;
  86        long exitPrice=p.terms.buy ? bid : ask;
  87        double trigger=p.model==M3_STRUCTURE_TRAIL ? 1.0 : p.policy.partialTrigger;
  88        if(d*(exitPrice-fill)>=trigger*priceR) activated=true;
  89        if(!activated) return A1_HOLD;
  90        if(p.model!=M3_STRUCTURE_TRAIL && !partialConfirmed)
  91        {
  92           // A rejected close does not authorize a later exit below the trigger.
  93           if(d*(exitPrice-fill)<trigger*priceR) return A1_HOLD;
  94           amount=initialUnits/2-partialClosed;
  95           if(amount<p.minimum || (amount-p.minimum)%p.step!=0) return A1_FLATTEN;
  96           return A1_CLOSE_HALF;
  97        }
  98        if(p.model==M1_PARTIAL_FIXED) return A1_HOLD;
  99        long tick=p.terms.tick_points;
 100        bool be=p.model==M2_PARTIAL_BE_TRAIL && !beConfirmed;
 101        double raw;
 102        if(be)
 103        {
 104           if(!SnrNonnegative(remainingPoints)) return A1_HOLD;
 105           raw=fill+d*remainingPoints;
 106        }
 107        else
 108        {
 109           if(data.closed<=lastTrail || data.closed<=beTime || !A1Measured(data.atr) || data.atr<=0) return A1_HOLD;
 110           if(p.model==M2_PARTIAL_BE_TRAIL)
 111           {
 112              if(data.count<3) return A1_HOLD;
 113              raw=((d>0 ? data.lowest : data.highest)-d*.20*data.atr)/p.point;
 114           }
 115           else
 116           {
 117              A1Swing pivot;
 118              if(d>0) pivot=data.low;
 119              else pivot=data.high;
 120              if((long)pivot.confirmed*1000<=entryMs || pivot.confirmed>data.closed) return A1_HOLD;
 121              raw=(pivot.price-d*.50*data.atr)/p.point;
 122           }
 123        }
 124        long proposed;
 125        if(!SnrOutwardPoints(raw,tick,be ? d>0 : d<0,proposed) || d*(proposed-stop)<=0) return A1_HOLD;
 126        long clearance=d*(exitPrice-proposed);
 127        if(clearance<stops || clearance<=freeze) return A1_HOLD;
 128        amount=proposed;
 129        return A1_TIGHTEN;
 130     }
 131  };
 132  #endif
~~~~

## MQL5/Include/SnR/A1/PatternGeometry.mqh

~~~~text
   1  #ifndef SNR_A1_PATTERN_GEOMETRY
   2  #define SNR_A1_PATTERN_GEOMETRY
   3  #include "Levels.mqh"
   4  
   5  enum A1Family { P1_DOUBLE, P2_TRIANGLE, P3_FLAG, P4_WEDGE, P5_CANDLE, P6_INSIDE };
   6  enum A1PatternState { DEVELOPING, CONFIRMED, BROKEN_OUT, INVALIDATED, EXPIRED };
   7  struct A1PatternOptions
   8  {
   9     bool doubles,triangles,flags,wedges,candles,inside;
  10     double proximity;
  11  };
  12  struct A1Line
  13  {
  14     double price,slope;
  15     int anchor;
  16     double At(int i) const { return price+slope*(i-anchor); }
  17  };
  18  struct A1Pattern
  19  {
  20     string id,refs,parent;
  21     A1Family family;
  22     A1PatternState state;
  23     int direction,first,last,detected,age;
  24     datetime known,confirmed,breakout,retest,changed;
  25     double atr,extreme,limit;
  26     A1Line upper,lower;
  27     bool pin,engulf,big_shadow;
  28  };
  29  string A1SwingKey(const A1Swing &s)
  30  {
  31     return (s.high ? "H" : "L")+IntegerToString(s.extreme_open)+"@"+IntegerToString(s.confirmed);
  32  }
  33  bool A1Double(const A1Swing &a,const A1Swing &b,const A1Swing &c,double atr,A1Pattern &p)
  34  {
  35     if(a.high==b.high || a.high!=c.high || c.index-a.index<4 || c.index-a.index>40 ||
  36        MathAbs(a.price-c.price)>.5*atr) return false;
  37     int d=a.high ? -1 : 1;
  38     if(d*(b.price-a.price)<atr || d*(b.price-c.price)<atr) return false;
  39     ZeroMemory(p);
  40     p.family=P1_DOUBLE; p.direction=d; p.atr=atr; p.first=a.index; p.last=c.index;
  41     p.extreme=d>0 ? MathMin(a.price,c.price) : MathMax(a.price,c.price);
  42     p.upper.price=d>0 ? b.price : p.extreme;
  43     p.lower.price=d>0 ? p.extreme : b.price;
  44     p.refs=A1SwingKey(a)+"/"+A1SwingKey(b)+"/"+A1SwingKey(c);
  45     return true;
  46  }
  47  
  48  // Fit in originating bar indices. Two observations give the exact connecting line.
  49  bool A1Fit(const A1Swing &s[],int start,int n,bool high,A1Line &line)
  50  {
  51     double x=0,y=0,xy=0,xx=0;
  52     int count=0;
  53     for(int j=start;j<n;j++)
  54     {
  55        if(s[j].high!=high) continue;
  56        if(count==0) { line.anchor=s[j].index; line.price=s[j].price; }
  57        double dx=s[j].index-line.anchor,dy=s[j].price-line.price;
  58        x+=dx; y+=dy; xx+=dx*dx; xy+=dx*dy; count++;
  59     }
  60     double denom=count*xx-x*x;
  61     if(count<2 || denom<=0) return false;
  62     line.slope=(count*xy-x*y)/denom;
  63     line.price+=(y-line.slope*x)/count;
  64     return true;
  65  }
  66  bool A1Channel(const A1Swing &s[],int n,double atr,A1Family family,A1Pattern &p)
  67  {
  68     int start=n-4;
  69     if(start<0) return false;
  70     int span=s[n-1].index-s[start].index;
  71     if(span<6 || span>40) return false;
  72     ZeroMemory(p);
  73     p.family=family; p.first=s[start].index; p.last=s[n-1].index; p.atr=atr;
  74     if(!A1Fit(s,start,n,true,p.upper) || !A1Fit(s,start,n,false,p.lower)) return false;
  75     int h=s[start].high ? start : start+1,l=s[start].high ? start+1 : start;
  76     double dh=s[h+2].price-s[h].price,dl=s[l+2].price-s[l].price;
  77     if(family==P2_TRIANGLE)
  78     {
  79        if(MathAbs(dh)<=.30*atr && dl>=.25*atr)
  80        {
  81           p.direction=1; p.upper.slope=0; p.upper.price=(s[h].price+s[h+2].price)/2;
  82        }
  83        else if(MathAbs(dl)<=.30*atr && dh<=-.25*atr)
  84        {
  85           p.direction=-1; p.lower.slope=0; p.lower.price=(s[l].price+s[l+2].price)/2;
  86        }
  87        else return false;
  88     }
  89     else
  90     {
  91        if(p.lower.slope<=p.upper.slope) return false;
  92        if(p.upper.slope>0) p.direction=-1;
  93        else if(p.lower.slope<0) p.direction=1;
  94        else return false;
  95     }
  96     int left=s[start+1].index,right=s[n-2].index;
  97     double initial=p.upper.At(left)-p.lower.At(left),finalWidth=p.upper.At(right)-p.lower.At(right);
  98     if(right<=left || initial<=0 || finalWidth<=0 || finalWidth>.75*initial) return false;
  99     p.extreme=p.direction>0 ? s[l+2].price : s[h+2].price;
 100     for(int j=start;j<n;j++) p.refs+="/"+A1SwingKey(s[j]);
 101     return true;
 102  }
 103  bool A1Flag(const A1Swing &s[],int start,int n,int now,double atr,double pullback,A1Pattern &p)
 104  {
 105     if(n-start<5) return false;
 106     A1Swing a=s[start],b=s[start+1];
 107     int d=a.high ? -1 : 1;
 108     double impulse=d*(b.price-a.price);
 109     int duration=b.index-a.index,consolidation=now-b.index;
 110     if(duration<1 || duration>10 || impulse<2*atr || consolidation<3 || consolidation>15 ||
 111        d*(b.price-pullback)<.2*impulse || d*(b.price-pullback)>.5*impulse) return false;
 112     ZeroMemory(p);
 113     p.family=P3_FLAG; p.direction=d; p.first=a.index; p.last=s[n-1].index; p.atr=atr;
 114     if(!A1Fit(s,start+1,n,true,p.upper) || !A1Fit(s,start+1,n,false,p.lower) ||
 115        d*p.upper.slope>=0 || d*p.lower.slope>=0 || MathAbs(p.upper.slope-p.lower.slope)>.10*atr ||
 116        p.upper.At(b.index)<=p.lower.At(b.index) || p.upper.At(now)<=p.lower.At(now)) return false;
 117     p.limit=(a.price+b.price)/2; p.extreme=pullback;
 118     for(int j=start;j<n;j++) p.refs+="/"+A1SwingKey(s[j]);
 119     return true;
 120  }
 121  
 122  bool A1Candle(const MqlRates &b,const MqlRates &prior,double atr,int direction,A1Pattern &p)
 123  {
 124     double range=b.high-b.low;
 125     if(range<=0) return false;
 126     bool up=direction>0;
 127     double wick=up ? MathMin(b.open,b.close)-b.low : b.high-MathMax(b.open,b.close);
 128     ZeroMemory(p);
 129     p.family=P5_CANDLE; p.direction=direction; p.atr=atr;
 130     p.pin=A1Measured(atr) && atr>0 && 3*wick>=2*range && range>=.5*atr;
 131     bool directional=direction*(b.close-b.open)>0;
 132     if(prior.time>0 && directional)
 133     {
 134        p.engulf=direction*(prior.close-prior.open)<0 && direction*(b.open-prior.close)<=0 &&
 135                 direction*(b.close-prior.open)>=0;
 136        p.big_shadow=b.high>prior.high && b.low<prior.low &&
 137                     3*(up ? b.high-b.close : b.close-b.low)<=range;
 138     }
 139     p.upper.price=b.high; p.lower.price=b.low; p.extreme=up ? b.low : b.high;
 140     p.refs=IntegerToString(b.time);
 141     return p.pin || p.engulf || p.big_shadow;
 142  }
 143  #endif
~~~~

## MQL5/Include/SnR/A1/Patterns.mqh

~~~~text
   1  #ifndef SNR_A1_PATTERNS
   2  #define SNR_A1_PATTERNS
   3  #include "PatternGeometry.mqh"
   4  
   5  struct A1Confluence
   6  {
   7     A1Pattern pattern;
   8     string zone,opposing;
   9     double distance,boundary;
  10     bool near_zone,extreme_hit,boundary_hit;
  11     A1FrameView h4,h1;
  12  };
  13  
  14  class CA1Patterns
  15  {
  16  private:
  17     string prefix;
  18     int period,index,count;
  19     datetime end;
  20     A1PatternOptions options;
  21     A1Swing swings[18];
  22     A1Pattern live[],events[];
  23     MqlRates previous,history[16];
  24     bool tested,abandoned;
  25     double testATR;
  26     string testID;
  27  
  28     bool Emit(const A1Pattern &p)
  29     {
  30        int n=ArraySize(events);
  31        if(ArrayResize(events,n+1,16)!=n+1) return false;
  32        events[n]=p;
  33        return true;
  34     }
  35     bool Publish(A1Pattern &p,bool developing=false)
  36     {
  37        p.id=prefix+EnumToString(p.family)+"/"+IntegerToString(p.direction)+"/"+p.refs;
  38        p.known=end; p.changed=end; p.detected=index;
  39        p.state=developing ? DEVELOPING : CONFIRMED;
  40        if(!developing) p.confirmed=end;
  41        int n=ArraySize(live);
  42        if(ArrayResize(live,n+1,32)!=n+1) return false;
  43        live[n]=p;
  44        return Emit(p);
  45     }
  46     bool PublishChannel(A1Pattern &p,const MqlRates &b)
  47     {
  48        double top=p.upper.At(index),bottom=p.lower.At(index);
  49        if(top<=bottom) return true;
  50        double buffer=p.family==P3_FLAG ? 0 : .25*p.atr;
  51        if(p.direction>0 ? b.close<bottom-buffer : b.close>top+buffer) return true;
  52        return Publish(p);
  53     }
  54     bool Update(A1Pattern &p,const MqlRates &b,bool swing)
  55     {
  56        p.age=index-p.detected;
  57        if(p.state==DEVELOPING)
  58        {
  59           if(swing) return true; // Resolve A/B against the newly available C below.
  60           if(p.direction*(b.close-p.extreme)<-.25*p.atr) { p.state=INVALIDATED; abandoned=true; }
  61           else if(index-p.first>40) { p.state=EXPIRED; abandoned=true; }
  62           else return true;
  63        }
  64        else if(p.family==P5_CANDLE) p.state=EXPIRED;
  65        else
  66        {
  67           double top=p.upper.At(index),bottom=p.lower.At(index);
  68           double boundary=p.direction>0 ? top : bottom;
  69           int ttl=p.family==P6_INSIDE ? 3600/period : 12;
  70           bool wrong=p.direction>0 ? b.close<bottom-.25*p.atr : b.close>top+.25*p.atr;
  71           if(p.family==P3_FLAG)
  72              wrong=p.direction>0 ? b.low<p.limit || b.close<bottom : b.high>p.limit || b.close>top;
  73           if(p.family==P6_INSIDE) wrong=false;
  74           if(top<=bottom || wrong) p.state=INVALIDATED;
  75           else if(p.state==BROKEN_OUT)
  76           {
  77              if(p.age<=ttl && !p.retest && b.low<=boundary && b.high>=boundary)
  78              {
  79                 p.retest=end; p.changed=end;
  80                 if(!Emit(p)) return false;
  81              }
  82              if(p.age<ttl) return true;
  83              p.state=EXPIRED;
  84           }
  85           else
  86           {
  87              bool broke=p.direction>0 ? b.close>top+.10*p.atr : b.close<bottom-.10*p.atr;
  88              if(p.family==P6_INSIDE)
  89              {
  90                 broke=b.close>top || b.close<bottom;
  91                 if(broke) p.direction=b.close>top ? 1 : -1;
  92              }
  93              if(broke) { p.state=BROKEN_OUT; p.breakout=end; }
  94              else if(p.age>=ttl) p.state=EXPIRED;
  95              else return true;
  96           }
  97        }
  98        p.changed=end;
  99        return Emit(p);
 100     }
 101     bool Develop(const MqlRates &b,double atr)
 102     {
 103        if(!options.doubles || tested || count<2) return true;
 104        A1Swing a=swings[count-2],middle=swings[count-1];
 105        int d=a.high ? -1 : 1;
 106        if(index-a.index<4 || index-a.index>40 || d*(middle.price-a.price)<atr ||
 107           b.low>a.price+.5*atr || b.high<a.price-.5*atr || d*(b.close-a.price)<-.25*atr) return true;
 108        A1Pattern p={};
 109        p.family=P1_DOUBLE; p.direction=d; p.first=a.index; p.last=index;
 110        p.atr=atr; p.extreme=a.price; p.refs=A1SwingKey(a)+"/"+A1SwingKey(middle);
 111        p.upper.price=d>0 ? middle.price : a.price;
 112        p.lower.price=d>0 ? a.price : middle.price;
 113        if(!Publish(p,true)) return false;
 114        tested=true; testATR=atr; testID=p.id;
 115        return true;
 116     }
 117     bool Detect(const A1Swing &s,double atr,const MqlRates &b)
 118     {
 119        // Each append introduces a unique final confirmed swing. Old sequences are never rescanned.
 120        if(count==18)
 121        {
 122           for(int j=1;j<count;j++) swings[j-1]=swings[j];
 123           count--;
 124        }
 125        swings[count++]=s;
 126        A1Pattern p;
 127        bool qualifies=options.doubles && !abandoned && count>=3 &&
 128                       A1Double(swings[count-3],swings[count-2],s,tested ? testATR : atr,p);
 129        if(tested && !abandoned)
 130        {
 131           for(int j=ArraySize(live)-1;j>=0;j--)
 132           {
 133              if(live[j].id!=testID) continue;
 134              if(!qualifies)
 135              {
 136                 live[j].state=INVALIDATED; live[j].changed=end;
 137                 if(!Emit(live[j])) return false;
 138              }
 139              ArrayRemove(live,j,1);
 140              break;
 141           }
 142        }
 143        if(qualifies)
 144        {
 145           p.parent=testID;
 146           if(!Publish(p)) return false;
 147        }
 148        tested=false; abandoned=false; testID="";
 149        if(options.triangles && A1Channel(swings,count,atr,P2_TRIANGLE,p) &&
 150           !PublishChannel(p,b)) return false;
 151        if(options.wedges && A1Channel(swings,count,atr,P4_WEDGE,p) &&
 152           !PublishChannel(p,b)) return false;
 153        if(options.flags)
 154        {
 155           for(int j=count-5;j>=0;j--)
 156           {
 157              A1Swing pole=swings[j+1];
 158              if(index-pole.index>15) break;
 159              double pullback=pole.price;
 160              for(int k=pole.index+1;k<=index;k++)
 161                 pullback=pole.high ? MathMin(pullback,history[k%16].low) : MathMax(pullback,history[k%16].high);
 162              if(A1Flag(swings,j,count,index,atr,pullback,p) && !PublishChannel(p,b)) return false;
 163           }
 164        }
 165        return true;
 166     }
 167  public:
 168     void Init(string symbol,int seconds,const A1PatternOptions &settings)
 169     {
 170        prefix=symbol+"/"+IntegerToString(seconds)+"/";
 171        period=seconds; options=settings; count=0; index=-1; end=0;
 172        tested=false; abandoned=false; testID=""; ZeroMemory(previous); ArrayFree(live); ArrayFree(events);
 173     }
 174     bool Advance(const MqlRates &b,const A1FrameView &v)
 175     {
 176        if(v.closed!=b.time+period || b.time<end || v.bars!=index+2) return false;
 177        if(v.confirmed && (v.event.confirmed!=v.closed || v.event.extreme_open>=v.closed ||
 178           v.event.index<0 || v.event.index>=v.bars || (count>0 &&
 179           (swings[count-1].high==v.event.high || swings[count-1].index>v.event.index ||
 180            swings[count-1].confirmed>=v.event.confirmed)))) return false;
 181        ArrayResize(events,0);
 182        end=v.closed; index++; history[index%16]=b;
 183        for(int i=ArraySize(live)-1;i>=0;i--)
 184        {
 185           if(!Update(live[i],b,v.confirmed)) return false;
 186           if(live[i].state==EXPIRED || live[i].state==INVALIDATED) ArrayRemove(live,i,1);
 187        }
 188        if(A1Measured(v.atr) && v.atr>0)
 189        {
 190           if(v.confirmed)
 191           {
 192              if(!Detect(v.event,v.atr,b)) return false;
 193           }
 194           else if(!Develop(b,v.atr)) return false;
 195        }
 196        A1Pattern p;
 197        if(options.candles)
 198           for(int d=-1;d<=1;d+=2)
 199              if(A1Candle(b,previous,v.atr,d,p))
 200              {
 201                 p.first=index; p.last=index;
 202                 if(!Publish(p)) return false;
 203              }
 204        if(options.inside && previous.time>0 && b.high<previous.high && b.low>previous.low)
 205        {
 206           ZeroMemory(p);
 207           p.family=P6_INSIDE; p.atr=v.atr; p.first=index-1; p.last=index;
 208           p.upper.price=previous.high; p.lower.price=previous.low;
 209           p.refs=IntegerToString(previous.time)+"/"+IntegerToString(b.time);
 210           if(!Publish(p)) return false;
 211        }
 212        previous=b;
 213        return true;
 214     }
 215     int Count() const { return ArraySize(live); }
 216     int EventCount() const { return ArraySize(events); }
 217     A1Pattern Event(int i) const { return events[i]; }
 218     A1Pattern Current(int i) const { return live[i]; }
 219     bool Append(A1Pattern &out[]) const
 220     {
 221        int n=ArraySize(out);
 222        if(ArrayResize(out,n+Count())!=n+Count()) return false;
 223        for(int i=0;i<Count();i++) out[n+i]=live[i];
 224        return true;
 225     }
 226  };
 227  
 228  void A1Describe(const A1Pattern &p,const A1Pattern &all[],const A1Level &levels[],
 229                  const A1FrameView &h4,const A1FrameView &h1,double m15atr,double tolerance,A1Confluence &out)
 230  {
 231     ZeroMemory(out);
 232     out.pattern=p; out.h4=h4; out.h1=h1; out.distance=EMPTY_VALUE;
 233     int i=p.detected+p.age;
 234     out.boundary=p.direction>0 ? p.upper.At(i) : p.lower.At(i);
 235     for(int j=0;j<ArraySize(all);j++)
 236        if(p.direction*all[j].direction<0) out.opposing+=all[j].id+"|";
 237     for(int j=0;j<ArraySize(levels);j++)
 238     {
 239        A1Level z=levels[j];
 240        double extreme=p.family==P6_INSIDE ? (p.direction>0 ? p.lower.price : p.upper.price) : p.extreme;
 241        double a=MathMax(0,MathMax(z.lower-extreme,extreme-z.upper));
 242        double b=MathMax(0,MathMax(z.lower-out.boundary,out.boundary-z.upper));
 243        double distance=MathMin(a,b);
 244        if(distance>out.distance || (distance==out.distance && StringCompare(z.id,out.zone)>=0)) continue;
 245        out.zone=z.id; out.distance=distance; out.extreme_hit=a==0; out.boundary_hit=b==0;
 246     }
 247     out.near_zone=out.zone!="" && A1Measured(m15atr) && m15atr>0 && out.distance<=tolerance*m15atr;
 248  }
 249  #endif
~~~~

## MQL5/Include/SnR/A1/Research.mqh

~~~~text
   1  #ifndef SNR_A1_RESEARCH
   2  #define SNR_A1_RESEARCH
   3  #include "Management.mqh"
   4  
   5  string JN(double n) { return A1Measured(n) ? StringFormat("%.15g",n) : ""; }
   6  string JI(long n) { return IntegerToString(n); }
   7  string JQ(string s)
   8  {
   9     if(StringFind(s,",")<0 && StringFind(s,"\"")<0 && StringFind(s,"\n")<0 && StringFind(s,"\r")<0) return s;
  10     StringReplace(s,"\"","\"\"");
  11     return "\""+s+"\"";
  12  }
  13  string JP(double price) { return price>0 ? JN(price) : ""; }
  14  string JMasks(const A1Candidate &c)
  15  {
  16     return JI(c.mask)+","+JI(c.alignedMask)+","+JI(c.developing)+","+JI(c.confirmedMask);
  17  }
  18  string JContext(const A1Candidate &c)
  19  {
  20     A1Direction d=c.signal.h4.swing;
  21     string tag=d==A1_UNKNOWN ? "UNKNOWN" : d==A1_NEUTRAL ? "NEUTRAL" :
  22        ((d==A1_BULLISH)==(c.direction>0) ? "ALIGNED" : "OPPOSED");
  23     return tag+","+JQ(c.confirmedAligned)+","+(c.family==BREAKOUT_RETEST ? EnumToString(c.breakoutContext.regime) : "");
  24  }
  25  struct A1Excursion
  26  {
  27     double mfe,mae;
  28     long hits[5],startMs;
  29     double firstSpread;
  30     int samples;
  31     void Observe(long first,long last,const MqlTick &q,int side,double fill,double risk)
  32     {
  33        if(q.time_msc<first || q.time_msc>=last || risk<=0 || q.bid<=0 || q.ask<q.bid) return;
  34        double r=side*((side>0 ? q.bid : q.ask)-fill)/risk;
  35        if(!samples) startMs=first;
  36        if(!samples) firstSpread=q.time_msc==first ? q.ask-q.bid : -1;
  37        samples++;
  38        if(r>mfe) mfe=r;
  39        if(-r>mae) mae=-r;
  40        double levels[5]={.5,1,1.5,2,3};
  41        for(int i=0;i<5;i++) if(!hits[i] && r+1e-10>=levels[i]) hits[i]=q.time_msc;
  42     }
  43     // Use the actual exit deal as the sole executable observation at the
  44     // terminal millisecond. A tick range at that time can include later quotes.
  45     void Exit(long first,long last,double price,int side,double fill,double risk)
  46     {
  47        if(last<first || !SnrPositive(price)) return;
  48        MqlTick q={}; q.bid=price; q.ask=price; q.time_msc=last;
  49        bool empty=samples==0;
  50        Observe(first,last+1,q,side,fill,risk);
  51        if(empty) firstSpread=-1;
  52     }
  53     string Fields()
  54     {
  55        string s=samples ? JN(mfe)+","+JN(mae) : ",";
  56        for(int i=0;i<5;i++) s+=","+(hits[i] ? JN((hits[i]-startMs)/1000.0) : "");
  57        return s;
  58     }
  59  };
  60  struct A1Life
  61  {
  62     string session,regime,exitWhy;
  63     int remaining;
  64     long first,last;
  65     double gross,commission,swap,part,partLots,fillSpread;
  66     bool trail;
  67     A1Excursion path;
  68  };
  69  enum A1File { J_META,J_TRADES,J_COUNTS,J_ERRORS,J_DEALS,J_SIGNALS,J_EVENTS,J_DEBUG,J_CAPITAL };
  70  class CA1Research
  71  {
  72  private:
  73     int h[9],location;
  74     string buf[9],keys[];
  75     long counts[];
  76     A1JournalLevel mode;
  77     bool active,invalid;
  78     int candidates,trades,admitted;
  79     double net;
  80     bool StartFile(int i,string name,string header)
  81     {
  82        string path=dir+name+".csv";
  83        if(FileIsExist(path,location)) return false;
  84        h[i]=FileOpen(path,FILE_WRITE|FILE_BIN|location);
  85        if(h[i]==INVALID_HANDLE) return false;
  86        buf[i]=header+"\r\n";
  87        return Flush(i);
  88     }
  89     bool Flush(int i)
  90     {
  91        if(!StringLen(buf[i])) return true;
  92        uchar bytes[];
  93        ResetLastError();
  94        bool ok=SnrUtf8(buf[i],bytes) && FileWriteArray(h[i],bytes)==(uint)ArraySize(bytes);
  95        FileFlush(h[i]);
  96        if(!ok || GetLastError())
  97        {
  98           if(!failed) Print("A1 critical journal I/O failure file=",i," path=",dir," error=",GetLastError());
  99           // A short write is ambiguous. Never append a duplicate prefix.
 100           if(i==J_TRADES || i==J_ERRORS)
 101              for(int j=0;j<StringLen(buf[i]);j+=800) Print("A1 unsaved ",StringSubstr(buf[i],j,800));
 102           FileClose(h[i]); h[i]=INVALID_HANDLE; buf[i]="";
 103           failed=true; invalid=true;
 104           return false;
 105        }
 106        buf[i]=""; return true;
 107     }
 108     void Row(int i,string line,bool force=false)
 109     {
 110        if(!active || h[i]==INVALID_HANDLE) return;
 111        buf[i]+=line+"\r\n";
 112        if(force || StringLen(buf[i])>=32768) Flush(i);
 113     }
 114  public:
 115     string run,dir;
 116     bool failed,completed;
 117     datetime peakStop;
 118     int dailyStops;
 119     long now;
 120     CA1Research() { completed=false; peakStop=0; dailyStops=0; active=false; failed=false; invalid=false; candidates=0; trades=0; admitted=0; net=0; now=0; ArrayInitialize(h,INVALID_HANDLE); }
 121     bool Open(string id,A1JournalLevel level)
 122     {
 123        mode=level; location=MQLInfoInteger(MQL_TESTER) ? FILE_COMMON : 0;
 124        run=(StringLen(id) ? id : "analysis")+"-"+JI(TimeLocal())+"-"+JI((long)GetMicrosecondCount());
 125        dir="SnR_A1\\"+run+"\\";
 126        if(StringLen(id) && !SnrId(id)) return false;
 127        if(!FolderCreate("SnR_A1\\"+run,location)) return false;
 128        active=true;
 129        Print("A1 CSV ",dir);
 130        return StartFile(J_META,"run","key,value") &&
 131           StartFile(J_TRADES,"trades","run,sid,tid,order,pair,dir,setup,sub,in_ms,out_ms,session,reg,mask,aligned,dev,conf,src,lineage,age,bounces,fill,sl,tp,lots,risk,pr,spread,rr,gross,commission,swap,net,r,mfe,mae,t05,t1,t15,t2,t3,part_net,part_lots,exit,hold_s,left_min,model,target,trail,cut_min,fill_spread,h4_alignment,confirmed_aligned,pre_break_regime") &&
 132           StartFile(J_CAPITAL,"capital","utc,reason,equity,peak,threshold,affected") &&
 133           StartFile(J_COUNTS,"counts","reason,n") && StartFile(J_ERRORS,"errors","utc,reason") &&
 134           StartFile(J_DEALS,"deals","run,deal,tid,order,symbol,side,leg,lots,price,gross,commission,swap,server_ms") &&
 135           (mode==A1_JOURNAL_SUMMARY ||
 136           (StartFile(J_SIGNALS,"signals","run,sid,utc,pair,dir,setup,sub,session,left_min,h4_s,h4_ema,h4_regdir,h1_s,h1_ema,h1_regdir,reg,adx,atr_ratio,atr15,src,tf,lineage,ver,lo,hi,age,bounces,visits,compression,opp,o,h,l,c,mask,aligned,dev,conf,mode,entry,inv,sl,tp,spread,ratio,outcome,reason,suppressed,order,h4_alignment,confirmed_aligned,pre_break_regime,phase") &&
 137            StartFile(J_EVENTS,"management","run,sid,tid,utc,event,old,new,lots,reason,code,order"))) &&
 138           (mode!=A1_JOURNAL_DEBUG || StartFile(J_DEBUG,"debug","utc,sid,detail"));
 139     }
 140     void Checkpoint()
 141     {
 142        for(int i=0;i<9;i++) if(h[i]!=INVALID_HANDLE) Flush(i);
 143     }
 144     void Meta(string key,string value) { Row(J_META,key+","+JQ(value)); }
 145     void Count(string key)
 146     {
 147        if(!active) return;
 148        int n=ArraySize(keys);
 149        for(int i=0;i<n;i++) if(keys[i]==key) { counts[i]++; return; }
 150        if(ArrayResize(counts,n+1)!=n+1 || ArrayResize(keys,n+1)!=n+1) { Error("COUNTER_MEMORY"); return; }
 151        keys[n]=key; counts[n]=1;
 152     }
 153     void Error(string why)
 154     {
 155        string key="error."+why;
 156        for(int i=0;i<ArraySize(keys);i++) if(keys[i]==key) { counts[i]++; return; }
 157        if(why!="COUNTER_MEMORY") Count(key);
 158        invalid=true;
 159        Row(J_ERRORS,JI(now)+","+JQ(why),true);
 160        for(int i=0;i<StringLen(why);i+=800) Print("A1 critical ",StringSubstr(why,i,800));
 161     }
 162     void Debug(string sid,string detail) { if(mode==A1_JOURNAL_DEBUG) Row(J_DEBUG,JI(now)+","+sid+","+JQ(detail)); }
 163     void Event(string sid,ulong tid,string action,string oldValue,string newValue,double lots,string reason,long code,ulong order,long stamp=0)
 164     {
 165        if(!active) return;
 166        Count("event."+action);
 167        if(mode!=A1_JOURNAL_SUMMARY) Row(J_EVENTS,run+","+sid+","+(tid ? JI(tid) : "")+","+JI(stamp ? stamp : now)+","+action+","+oldValue+","+newValue+","+JP(lots)+","+JQ(reason)+","+JI(code)+","+(order ? JI(order) : ""));
 168     }
 169     void Capital(datetime stamp,bool peak,double equity,double high,double limit,string affected)
 170     {
 171        if(peak) peakStop=stamp; else dailyStops++;
 172        Row(J_CAPITAL,JI(stamp)+","+(peak ? "PEAK_BREAKER" : "DAILY_LOSS")+","+JN(equity)+","+
 173            JN(high)+","+JN(limit)+","+JQ(affected),true);
 174     }
 175     void Signal(const A1Candidate &c,A1EntryMode style,string session,string left,string suppressed,
 176                 string outcome,string reason,double price,double spread,double stop,double target,ulong order)
 177     {
 178        if(!active) return;
 179        candidates++;
 180        string phase=peakStop && c.signal.m15.closed>=peakStop ? "POST_PEAK" : "PRE_PEAK";
 181        Count("candidates."+phase+"."+EnumToString(c.family));
 182        if(outcome=="ADMITTED") admitted++;
 183        Count(outcome+"."+reason);
 184        if(mode==A1_JOURNAL_SUMMARY) return;
 185        A1SetupFrame f=c.signal;
 186        A1Level z=c.zone;
 187        double gap=MathAbs(price-stop);
 188        string ratio=price>0 && stop>0 && gap>0 && spread>=0 ? JN(spread/gap) : "";
 189        Row(J_SIGNALS,run+","+c.id+","+JI(f.m15.closed)+","+z.symbol+","+JI(c.direction)+","+EnumToString(c.family)+","+c.classification+","+
 190           session+","+left+","+EnumToString(f.h4.swing)+","+JN(f.h4.ema_slope)+","+EnumToString(f.h4.regression)+","+
 191           EnumToString(f.h1.swing)+","+JN(f.h1.ema_slope)+","+EnumToString(f.h1.regression)+","+EnumToString(f.h1.regime)+","+
 192           JN(f.h1.adx)+","+JN(f.h1.ratio)+","+JN(f.m15.atr)+","+EnumToString(z.kind)+","+EnumToString(z.frame)+","+z.lineage+","+
 193           JI(z.version)+","+JN(z.lower)+","+JN(z.upper)+","+JI(z.age)+","+JI(z.bounces)+","+JI(z.visits)+","+JN(z.compression)+","+JN(z.opposing_distance)+","+
 194           JN(f.bar.open)+","+JN(f.bar.high)+","+JN(f.bar.low)+","+JN(f.bar.close)+","+JMasks(c)+","+EnumToString(style)+","+
 195           JP(price)+","+JN(c.invalidation)+","+JP(stop)+","+JP(target)+","+(spread>=0 ? JN(spread) : "")+","+ratio+","+
 196           outcome+","+JQ(reason)+","+suppressed+","+(order ? JI(order) : "")+","+JContext(c)+","+phase);
 197        Debug(c.id,c.patterns+" break="+c.breakPatterns+" prior_regime="+EnumToString(c.breakoutContext.regime));
 198     }
 199     void Trade(const A1Candidate &c,const A1Plan &p,const A1Life &life,ulong tid,ulong order,
 200                double fill,double lots,double basis,double spread,long tp)
 201     {
 202        if(!active) return;
 203        double sl=p.terms.stop_points*p.point,pr=MathAbs(fill-sl),cash=life.gross+life.commission+life.swap;
 204        if(!tid || !SnrPositive(pr) || !SnrPositive(basis) || life.last<life.first) Error("INVALID_TRADE "+c.id);
 205        A1Excursion path=life.path;
 206        string row=run+","+c.id+","+JI(tid)+","+JI(order)+","+c.zone.symbol+","+JI(c.direction)+","+EnumToString(c.family)+","+c.classification+","+
 207           JI(life.first)+","+JI(life.last)+","+life.session+","+life.regime+","+JMasks(c)+","+EnumToString(c.zone.kind)+","+c.zone.lineage+","+
 208           JI(c.zone.age)+","+JI(c.zone.bounces)+","+JN(fill)+","+JN(sl)+","+JP(tp*p.point)+","+JN(lots)+","+JN(basis)+","+JN(pr)+","+JN(spread)+","+
 209           JN(MathAbs((double)((p.target ? p.target : p.reference)-p.entry))/MathMax(1,MathAbs(p.entry-p.terms.stop_points)))+","+
 210           JN(life.gross)+","+JN(life.commission)+","+JN(life.swap)+","+JN(cash)+","+(basis>0 ? JN(cash/basis) : "")+","+path.Fields()+","+
 211           JN(life.part)+","+JN(life.partLots)+","+life.exitWhy+","+JN((life.last-life.first)/1000.0)+","+JI(life.remaining)+","+
 212           EnumToString(p.model)+","+EnumToString(p.policy.target)+","+JI(life.trail)+","+
 213           (c.signal.cutoff ? JI(((long)c.signal.cutoff*1000-life.first)/60000) : "")+","+(life.fillSpread>=0 ? JN(life.fillSpread) : "");
 214        Row(J_TRADES,row+","+JContext(c),true);
 215        Checkpoint();
 216        if(failed) Error("TRADE_WRITE_FAILED "+row);
 217        trades++; net+=cash;
 218     }
 219     void Deal(ulong ticket,ulong tid,ulong order,string symbol,int side,string leg,double volume,double price,double gross,double fee,double swap,long ms)
 220     {
 221        Row(J_DEALS,run+","+JI(ticket)+","+JI(tid)+","+JI(order)+","+JQ(symbol)+","+JI(side)+","+leg+","+
 222           JN(volume)+","+JN(price)+","+JN(gross)+","+JN(fee)+","+JN(swap)+","+JI(ms));
 223     }
 224     void Account(double deposit)
 225     {
 226        if(!HistorySelect(0,TimeCurrent())) { Error("ACCOUNT_HISTORY"); return; }
 227        double balance=0;
 228        for(int i=0;i<HistoryDealsTotal();i++)
 229        {
 230           ulong d=HistoryDealGetTicket(i);
 231           if(!d) { Error("ACCOUNT_DEAL"); continue; }
 232           long side=HistoryDealGetInteger(d,DEAL_TYPE);
 233           if(side!=DEAL_TYPE_BUY && side!=DEAL_TYPE_SELL) continue;
 234           double gross=HistoryDealGetDouble(d,DEAL_PROFIT),fee=HistoryDealGetDouble(d,DEAL_COMMISSION)+HistoryDealGetDouble(d,DEAL_FEE);
 235           double swap=HistoryDealGetDouble(d,DEAL_SWAP);
 236           balance+=gross+fee+swap;
 237           Deal(d,HistoryDealGetInteger(d,DEAL_POSITION_ID),HistoryDealGetInteger(d,DEAL_ORDER),
 238              HistoryDealGetString(d,DEAL_SYMBOL),side==DEAL_TYPE_BUY ? 1 : -1,
 239              EnumToString((ENUM_DEAL_ENTRY)HistoryDealGetInteger(d,DEAL_ENTRY)),HistoryDealGetDouble(d,DEAL_VOLUME),
 240              HistoryDealGetDouble(d,DEAL_PRICE),gross,fee,swap,HistoryDealGetInteger(d,DEAL_TIME_MSC));
 241        }
 242        double change=AccountInfoDouble(ACCOUNT_BALANCE)-deposit;
 243        Meta("balance_change",JN(change));
 244        bool ok=MathAbs(net-balance)<.005 && MathAbs(change-net)<.005 && !PositionsTotal() && !OrdersTotal();
 245        Meta("reconciliation",ok ? "TOTAL_MATCH" : "MISMATCH");
 246        if(!ok) Error("ACCOUNT_RECONCILIATION");
 247     }
 248     void Close()
 249     {
 250        if(!active) return;
 251        for(int i=0;i<ArraySize(keys);i++) Row(J_COUNTS,JQ(keys[i])+","+JI(counts[i]));
 252        for(int i=1;i<9;i++) if(h[i]!=INVALID_HANDLE) Flush(i);
 253        Meta("candidates",JI(candidates)); Meta("admitted",JI(admitted)); Meta("trades",JI(trades));
 254        if(!completed) invalid=true;
 255        Meta("peak_shutdown_utc",peakStop ? JI(peakStop) : "");
 256        Meta("daily_shutdowns",JI(dailyStops));
 257        Meta("status",invalid || failed ? "INVALID" : peakStop ? "COMPLETED_PEAK_BREAKER" :
 258             dailyStops ? "COMPLETED_DAILY_PROTECTION" : "COMPLETED");
 259        Meta("valid",invalid || failed ? "false" : "true");
 260        Flush(J_META);
 261        for(int i=0;i<9;i++) if(h[i]!=INVALID_HANDLE) FileClose(h[i]);
 262        active=false;
 263     }
 264  };
 265  CA1Research research;
 266  #endif
~~~~

## MQL5/Include/SnR/A1/SetupFeed.mqh

~~~~text
   1  #ifndef SNR_A1_SETUP_FEED
   2  #define SNR_A1_SETUP_FEED
   3  #include "Entry.mqh"
   4  #include <SnR/TesterFeed.mqh>
   5  
   6  bool A1CalendarAt(string symbol,datetime at,const SnrOffsetInterval &uk[],const SnrOffsetInterval &ny[],
   7                    const SnrTesterWindow &schedule[],SnrSessionResult &result,datetime &day)
   8  {
   9     datetime local;
  10     if(SnrConvertTime(ny,at,false,local)!=SNR_TIME_OK) return false;
  11     datetime date=local-local%86400;
  12     day=date+17*3600;
  13     if(local<day) day-=86400;
  14     int lo=0,hi=ArraySize(schedule);
  15     while(lo<hi)
  16     {
  17        int mid=(lo+hi)/2;
  18        if(schedule[mid].date<date) lo=mid+1;
  19        else hi=mid;
  20     }
  21     if(lo>=ArraySize(schedule) || schedule[lo].date!=date) return false;
  22     SnrTesterWindow w=schedule[lo];
  23     SnrSessionDay session={};
  24     session.symbol=symbol; session.ny_date=date; session.holiday=w.end==0;
  25     session.broker_close_utc=w.end; session.entry_cutoff_utc=w.cutoff;
  26     SnrBrokerWindow windows[];
  27     if(!session.holiday)
  28     {
  29        if(ArrayResize(windows,1)!=1) return false;
  30        windows[0].open_utc=w.open; windows[0].close_utc=w.end;
  31     }
  32     return SnrSessionAt(symbol,at,session,uk,ny,windows,result);
  33  }
  34  bool A1VersionActive(const A1Candidate &c,const A1Level &active[])
  35  {
  36     if(c.family==BREAKOUT_RETEST) return true;
  37     for(int i=0;i<ArraySize(active);i++) if(active[i].id==c.zone.id) return true;
  38     return false;
  39  }
  40  void A1JournalCandidate(const A1Candidate &c)
  41  {
  42     PrintFormat("strategy=A1 event=setup id=%s family=%s class=%s direction=%d decision=%I64d reason=%s zone=%s lower=%.17g upper=%.17g invalidation=%.17g atr=%.17g contact=%I64d break_open=%I64d pre_break_regime=%s h4=%s h1=%s patterns=%s break_patterns=%s",
  43        c.id,EnumToString(c.family),c.classification,c.direction,(long)c.signal.m15.closed,c.reason,c.zone.id,
  44        c.zone.lower,c.zone.upper,c.invalidation,c.frozenATR,(long)c.contact,(long)c.breakout.time,
  45        EnumToString(c.breakoutContext.regime),EnumToString(c.signal.h4.regime),EnumToString(c.signal.h1.regime),c.patterns,c.breakPatterns);
  46  }
  47  
  48  // Fetch the first recorded post-close tick. A missed executable price cannot be chased.
  49  bool A1FirstQuote(string mapped,datetime now,const SnrOffsetInterval &offset[],CA1Entry &entry,A1Quote &q)
  50  {
  51     datetime serverClose,utcTick;
  52     MqlTick latest;
  53     if(!SymbolInfoTick(mapped,latest) || SnrConvertTime(offset,entry.selected.signal.m15.closed,false,serverClose)!=SNR_TIME_OK)
  54        return false;
  55     long start=(long)serverClose*1000+1;
  56     if(latest.time_msc<start) return false;
  57     MqlTick ticks[];
  58     int n=CopyTicksRange(mapped,ticks,COPY_TICKS_ALL,(ulong)start,(ulong)latest.time_msc);
  59     if(n<1) return false;
  60     int first=0;
  61     while(first<n && (!SnrPositive(ticks[first].bid) || ticks[first].ask<ticks[first].bid)) first++;
  62     if(first==n || SnrConvertTime(offset,ticks[first].time,true,utcTick)!=SNR_TIME_OK) return false;
  63     MqlTick tick=ticks[first];
  64     q.tick_ms=(long)utcTick*1000+tick.time_msc%1000;
  65     q.receipt_ms=(long)now*1000;
  66     q.bid=tick.bid; q.ask=tick.ask;
  67     long trade,orders;
  68     q.gate="";
  69     if(tick.time_msc!=latest.time_msc || tick.bid!=latest.bid || tick.ask!=latest.ask) q.gate="FIRST_QUOTE_SUPERSEDED";
  70     else if(PositionSelect(mapped)) q.gate="POSITION_EXISTS";
  71     else if(!SymbolInfoDouble(mapped,SYMBOL_POINT,q.point)) q.gate="POINT_UNAVAILABLE";
  72     else if(!SymbolInfoDouble(mapped,SYMBOL_TRADE_TICK_SIZE,q.tick)) q.gate="TICK_SIZE_UNAVAILABLE";
  73     else if(!SymbolInfoInteger(mapped,SYMBOL_TRADE_STOPS_LEVEL,q.stops)) q.gate="STOPS_UNAVAILABLE";
  74     else if(!SymbolInfoInteger(mapped,SYMBOL_TRADE_FREEZE_LEVEL,q.freeze)) q.gate="FREEZE_UNAVAILABLE";
  75     else if(!SymbolInfoInteger(mapped,SYMBOL_TRADE_MODE,trade)) q.gate="TRADE_MODE_UNAVAILABLE";
  76     else if(!SymbolInfoInteger(mapped,SYMBOL_ORDER_MODE,orders)) q.gate="ORDER_MODE_UNAVAILABLE";
  77     else if(trade!=SYMBOL_TRADE_MODE_FULL && trade!=(entry.selected.direction>0 ? SYMBOL_TRADE_MODE_LONGONLY : SYMBOL_TRADE_MODE_SHORTONLY)) q.gate="SIDE_DISABLED";
  78     else if((orders & (entry.mode==A1_STOP_CONFIRMATION ? SYMBOL_ORDER_STOP : SYMBOL_ORDER_MARKET))==0) q.gate="ORDER_TYPE_DISABLED";
  79     for(int i=OrdersTotal()-1;i>=0 && !StringLen(q.gate);i--)
  80        if(!OrderGetTicket(i)) q.gate="ORDER_LOOKUP_FAILED";
  81        else if(OrderGetString(ORDER_SYMBOL)==mapped) q.gate="ORDER_EXISTS";
  82     q.available=!StringLen(q.gate);
  83     return true;
  84  }
  85  #endif
~~~~

## MQL5/Include/SnR/A1/Setups.mqh

~~~~text
   1  #ifndef SNR_A1_SETUPS
   2  #define SNR_A1_SETUPS
   3  #include "Patterns.mqh"
   4  
   5  // Enum order is the owner's arbitration order.
   6  enum A1SetupFamily { BREAKOUT_RETEST, REVERSAL, TREND_CONTINUATION };
   7  struct A1SetupFrame
   8  {
   9     MqlRates bar,previous;
  10     A1FrameView h4,h1,beforeH1,m15;
  11     double priorATR;
  12     datetime cutoff,day;
  13     bool session,warm;
  14  };
  15  struct A1Candidate
  16  {
  17     string id,lineage,classification,patterns,breakPatterns,reason,confirmedAligned;
  18     A1SetupFamily family;
  19     int direction;
  20     A1Level zone,originOpposite;
  21     A1SetupFrame signal;
  22     A1Swing a,b;
  23     MqlRates breakout;
  24     A1FrameView breakoutContext,breakoutH4;
  25     datetime contact;
  26     double invalidation,frozenATR;
  27     int mask,alignedMask,developing,confirmedMask;
  28     bool geometric,candle;
  29  };
  30  struct A1RetestWatch
  31  {
  32     A1Level zone,originOpposite;
  33     MqlRates bar;
  34     A1FrameView context,h4;
  35     string patterns;
  36     double atr;
  37     int direction,expires;
  38     datetime cutoff;
  39  };
  40  struct A1Pullback
  41  {
  42     A1Swing a,b;
  43     int direction,start;
  44     double atr,extreme;
  45     A1Level zone;
  46     datetime contact;
  47  };
  48  
  49  bool A1SetupRegime(A1SetupFamily family,int d,A1Regime label,A1RegimeFilter mode)
  50  {
  51     if(label==REG_UNKNOWN) return false;
  52     if(mode==A1_REGIME_OFF) return true;
  53     if(family==REVERSAL) return label==REG_RANGE;
  54     if(family==BREAKOUT_RETEST) return label==REG_COMPRESSION || label==REG_TRANSITIONAL;
  55     return label==(d>0 ? REG_BULLISH_TREND : REG_BEARISH_TREND);
  56  }
  57  bool A1Nearer(const A1Level &a,const A1Level &b,double close)
  58  {
  59     double da=MathAbs(close-a.centre),db=MathAbs(close-b.centre);
  60     if(da!=db) return da<db;
  61     if(a.created!=b.created) return a.created<b.created;
  62     return StringCompare(a.id,b.id)<0;
  63  }
  64  bool A1PatternGate(A1Candidate &c,const A1Pattern &patterns[],A1PatternFilter mode,double tolerance)
  65  {
  66     c.mask=0; c.alignedMask=0; c.developing=0; c.confirmedMask=0;
  67     c.confirmedAligned=""; c.patterns=""; c.geometric=false; c.candle=false;
  68     for(int i=0;i<ArraySize(patterns);i++)
  69     {
  70        A1Pattern p=patterns[i];
  71        if(p.known>c.signal.m15.closed || p.confirmed>c.signal.m15.closed ||
  72           p.breakout>c.signal.m15.closed || p.changed>c.signal.m15.closed ||
  73           p.state==EXPIRED || p.state==INVALIDATED) continue;
  74        int bit=1<<(int)p.family;
  75        c.mask|=bit;
  76        if(p.state==DEVELOPING) c.developing|=bit;
  77        else c.confirmedMask|=bit;
  78        if(p.direction!=c.direction) continue;
  79        bool geometric=p.family<=P4_WEDGE;
  80        if(geometric)
  81        {
  82           if(c.family==REVERSAL && p.family!=P1_DOUBLE && p.family!=P4_WEDGE) continue;
  83           if(c.family==BREAKOUT_RETEST && p.family==P1_DOUBLE) continue;
  84           if(c.family==TREND_CONTINUATION && p.family!=P3_FLAG) continue;
  85           int index=p.detected+p.age;
  86           double line=p.direction>0 ? p.upper.At(index) : p.lower.At(index);
  87           double lo=c.zone.lower-tolerance*c.signal.m15.atr,hi=c.zone.upper+tolerance*c.signal.m15.atr;
  88           if((p.extreme<lo || p.extreme>hi) && (line<lo || line>hi)) continue;
  89           c.geometric=true;
  90        }
  91        else
  92        {
  93           if(p.family==P6_INSIDE && (p.state!=BROKEN_OUT || !p.breakout)) continue;
  94           if(p.family==P5_CANDLE && !(p.pin || p.engulf || p.big_shadow)) continue;
  95           if(mode!=A1_PATTERN_CANDLE_ONLY && ((c.family==REVERSAL && p.family==P6_INSIDE) ||
  96              (c.family==BREAKOUT_RETEST && p.family==P5_CANDLE))) continue;
  97           c.candle=true;
  98        }
  99        if(p.state==CONFIRMED || p.state==BROKEN_OUT)
 100        {
 101           string subtype=EnumToString(p.family);
 102           if(p.family==P1_DOUBLE) subtype=p.direction>0 ? "BOTTOM" : "TOP";
 103           if(p.pin) subtype+="/PIN";
 104           if(p.engulf) subtype+="/ENGULF";
 105           if(p.big_shadow) subtype+="/BIG_SHADOW";
 106           c.confirmedAligned+=p.id+"="+subtype+"|";
 107        }
 108        c.alignedMask|=bit;
 109        c.patterns+=p.id;
 110        if(p.pin) c.patterns+="/PIN";
 111        if(p.engulf) c.patterns+="/ENGULF";
 112        if(p.big_shadow) c.patterns+="/BIG_SHADOW";
 113        c.patterns+="|";
 114     }
 115     if(mode==A1_PATTERN_OFF) return true;
 116     if(mode==A1_PATTERN_GEOMETRIC_ONLY) return c.geometric;
 117     if(mode==A1_PATTERN_CANDLE_ONLY) return c.candle;
 118     return c.geometric || c.candle;
 119  }
 120  
 121  int A1Arbitrate(A1Candidate &list[],string &suppressed)
 122  {
 123     suppressed="";
 124     int winner=-1;
 125     bool conflict=false;
 126     for(int i=0;i<ArraySize(list);i++)
 127     {
 128        if(StringLen(list[i].reason)>0) continue;
 129        if(winner<0) { winner=i; continue; }
 130        if(list[i].direction!=list[winner].direction) conflict=true;
 131        if(list[i].family<list[winner].family ||
 132           (list[i].family==list[winner].family && A1Nearer(list[i].zone,list[winner].zone,list[i].signal.bar.close)))
 133           winner=i;
 134     }
 135     if(conflict) winner=-1;
 136     for(int i=0;i<ArraySize(list);i++)
 137     {
 138        if(StringLen(list[i].reason)>0) continue;
 139        if(i==winner) list[i].reason="SELECTED";
 140        else
 141        {
 142           list[i].reason=conflict ? "OPPOSING_SETUPS" : "SUPPRESSED";
 143           suppressed+=list[i].id+"|";
 144        }
 145     }
 146     return winner;
 147  }
 148  
 149  class CA1Setups
 150  {
 151  private:
 152     A1Config config;
 153     double proximity;
 154     A1Swing last;
 155     A1RetestWatch watches[];
 156     A1Pullback pulls[];
 157     datetime watermark;
 158  
 159     bool Add(A1Candidate &c,const A1SetupFrame &f,const A1Pattern &patterns[])
 160     {
 161        c.signal=f; c.reason="";
 162        c.id=c.zone.symbol+"/"+EnumToString(c.family)+"/"+c.lineage+"/"+IntegerToString(f.m15.closed);
 163        for(int j=0;j<ArraySize(candidates);j++)
 164           if(candidates[j].id==c.id) { c.id+="/"+IntegerToString(ArraySize(candidates)); break; }
 165        A1Regime label=c.family==BREAKOUT_RETEST ? c.breakoutContext.regime : f.h1.regime;
 166        bool aligned=A1PatternGate(c,patterns,config.pattern,proximity);
 167        if(!A1SetupRegime(c.family,c.direction,label,config.regime)) c.reason="REGIME";
 168        else if(!aligned) c.reason="PATTERN";
 169        else if(!f.warm) c.reason="WARMUP";
 170        else if(!f.session || f.m15.closed>=f.cutoff) c.reason="SESSION";
 171        int n=ArraySize(candidates);
 172        if(ArrayResize(candidates,n+1,8)!=n+1) return false;
 173        candidates[n]=c;
 174        return true;
 175     }
 176     bool Reversal(const A1Level &z,const A1SetupFrame &f,const A1Pattern &patterns[])
 177     {
 178        MqlRates bar=f.bar;
 179        int d=z.support ? 1 : -1;
 180        double edge=z.support ? z.upper : z.lower,far=z.support ? z.lower : z.upper;
 181        double tip=z.support ? bar.low : bar.high;
 182        double range=bar.high-bar.low,tail=z.support ? bar.high-bar.close : bar.close-bar.low;
 183        if(range<=0 || d*(f.previous.close-edge)<=0 || d*(tip-edge)>0 ||
 184           d*(tip-(far-d*.50*f.priorATR))<0 || d*(bar.close-edge)<=0 || tail>.35*range) return true;
 185        A1Candidate c={};
 186        c.family=REVERSAL; c.direction=d; c.zone=z; c.lineage=z.lineage;
 187        c.classification=d*(tip-far)<0 ? "SPRING" : "BOUNCE";
 188        c.invalidation=z.support ? MathMin(tip,far) : MathMax(tip,far);
 189        c.frozenATR=f.priorATR; c.contact=bar.time;
 190        return Add(c,f,patterns);
 191     }
 192     bool Register(const A1Level &z,const A1SetupFrame &f,const A1Pattern &patterns[],const A1Level &zones[])
 193     {
 194        int d=z.support ? -1 : 1;
 195        double edge=z.support ? z.lower : z.upper,range=f.bar.high-f.bar.low;
 196        if(f.m15.closed>=f.cutoff || range<=0 || d*(f.previous.close-edge)>0 ||
 197           d*(f.bar.close-(edge+d*.25*f.priorATR))<=0 || d*(f.bar.close-f.bar.open)<.5*range ||
 198           !A1SetupRegime(BREAKOUT_RETEST,d,f.beforeH1.regime,config.regime)) return true;
 199        int n=ArraySize(watches);
 200        for(int i=0;i<n;i++) if(watches[i].zone.lineage==z.lineage) return true;
 201        if(ArrayResize(watches,n+1,8)!=n+1) return false;
 202        A1Candidate atBreak={};
 203        atBreak.family=BREAKOUT_RETEST; atBreak.direction=d; atBreak.zone=z; atBreak.signal=f;
 204        A1PatternGate(atBreak,patterns,A1_PATTERN_OFF,proximity);
 205        watches[n].patterns=atBreak.patterns; watches[n].h4=f.h4;
 206        ZeroMemory(watches[n].originOpposite);
 207        for(int j=0;j<ArraySize(zones);j++)
 208        {
 209           A1Level other=zones[j];
 210           if(other.support==z.support || other.confirmed>f.bar.time || d*(z.centre-other.centre)<=0) continue;
 211           if(!watches[n].originOpposite.confirmed || A1Nearer(other,watches[n].originOpposite,z.centre))
 212              watches[n].originOpposite=other;
 213        }
 214        watches[n].zone=z; watches[n].context=f.beforeH1; watches[n].atr=f.priorATR;
 215        watches[n].direction=d; watches[n].bar=f.bar; watches[n].cutoff=f.cutoff;
 216        watches[n].expires=f.m15.bars+16;
 217        return true;
 218     }
 219     bool Retests(const A1SetupFrame &f,const A1Pattern &patterns[])
 220     {
 221        for(int i=ArraySize(watches)-1;i>=0;i--)
 222        {
 223           A1RetestWatch w=watches[i];
 224           int d=w.direction;
 225           double edge=d>0 ? w.zone.upper : w.zone.lower,far=d>0 ? w.zone.lower : w.zone.upper;
 226           double tip=d>0 ? f.bar.low : f.bar.high,range=f.bar.high-f.bar.low;
 227           double tail=d>0 ? f.bar.high-f.bar.close : f.bar.close-f.bar.low;
 228           if(f.m15.closed>=w.cutoff || f.m15.bars>w.expires || d*(f.bar.close-far)<0)
 229           { ArrayRemove(watches,i,1); continue; }
 230           if(f.bar.time>w.bar.time && range>0 && d*(tip-(edge+d*.10*w.atr))<=0 &&
 231              d*(f.bar.close-edge)>0 && tail<=.40*range)
 232           {
 233              A1Candidate c={};
 234              c.family=BREAKOUT_RETEST; c.zone=w.zone; c.lineage=w.zone.lineage; c.direction=d;
 235              c.originOpposite=w.originOpposite;
 236              c.breakPatterns=w.patterns; c.breakoutH4=w.h4;
 237              c.breakout=w.bar; c.breakoutContext=w.context; c.frozenATR=w.atr;
 238              c.contact=f.bar.time; c.classification="RETEST";
 239              c.invalidation=d>0 ? MathMin(tip,far) : MathMax(tip,far);
 240              if(!Add(c,f,patterns)) return false;
 241              ArrayRemove(watches,i,1);
 242           }
 243           else if(f.m15.bars==w.expires) ArrayRemove(watches,i,1);
 244        }
 245        return true;
 246     }
 247     bool Continuations(const A1SetupFrame &f,const A1Level &zones[],const A1Pattern &patterns[])
 248     {
 249        for(int i=ArraySize(pulls)-1;i>=0;i--)
 250        {
 251           A1Pullback p=pulls[i];
 252           int age=f.m15.bars-p.start,d=p.direction;
 253           p.extreme=d>0 ? MathMin(p.extreme,f.bar.low) : MathMax(p.extreme,f.bar.high);
 254           double retrace=(p.b.price-p.extreme)/(p.b.price-p.a.price);
 255           if(age>12 || retrace>.60 || d*(p.extreme-p.a.price)<0) { ArrayRemove(pulls,i,1); continue; }
 256           double margin=proximity*f.m15.atr;
 257           for(int j=0;j<ArraySize(zones);j++)
 258           {
 259              A1Level z=zones[j];
 260              if(z.support!=(d>0) || z.confirmed>f.bar.time ||
 261                 f.bar.low>z.upper+margin || f.bar.high<z.lower-margin) continue;
 262              if(!p.contact || A1Nearer(z,p.zone,f.bar.close)) { p.zone=z; p.contact=f.bar.time; }
 263           }
 264           pulls[i]=p;
 265           double range=f.bar.high-f.bar.low;
 266           bool trigger=d>0 ? f.bar.close>f.previous.high : f.bar.close<f.previous.low;
 267           if(age>=2 && retrace>=.20 && p.contact && trigger && range>0 && d*(f.bar.close-f.bar.open)>=.5*range)
 268           {
 269              A1Candidate c={};
 270              c.family=TREND_CONTINUATION; c.direction=d; c.zone=p.zone; c.contact=p.contact;
 271              c.a=p.a; c.b=p.b; c.frozenATR=p.atr; c.invalidation=p.extreme;
 272              c.lineage=A1SwingKey(p.a)+"/"+A1SwingKey(p.b); c.classification="PULLBACK";
 273              if(!Add(c,f,patterns)) return false;
 274              ArrayRemove(pulls,i,1);
 275           }
 276           else if(age==12) ArrayRemove(pulls,i,1);
 277        }
 278        if(!f.m15.confirmed) return true;
 279        A1Swing b=f.m15.event;
 280        int d=b.high ? 1 : -1;
 281        if(last.confirmed && last.high!=b.high && b.index>last.index && b.index-last.index<=12 &&
 282           d*(b.price-last.price)>=2*f.m15.atr)
 283        {
 284           int n=ArraySize(pulls);
 285           if(ArrayResize(pulls,n+1,8)!=n+1) return false;
 286           ZeroMemory(pulls[n]);
 287           pulls[n].a=last; pulls[n].b=b; pulls[n].direction=d; pulls[n].start=f.m15.bars;
 288           pulls[n].atr=f.m15.atr; pulls[n].extreme=b.price;
 289        }
 290        last=b;
 291        return true;
 292     }
 293  public:
 294     A1Candidate candidates[];
 295     int chosen;
 296     void Expire(datetime at)
 297     {
 298        for(int i=ArraySize(watches)-1;i>=0;i--)
 299           if(at>=watches[i].cutoff) ArrayRemove(watches,i,1);
 300     }
 301     string suppressed;
 302     A1PatternFilter Filter() const { return config.pattern; }
 303     double Tolerance() const { return proximity; }
 304     void Init(const A1Config &cfg,double tolerance)
 305     {
 306        config=cfg; proximity=tolerance; watermark=0; chosen=-1; ZeroMemory(last);
 307        ArrayFree(candidates); ArrayFree(pulls); ArrayFree(watches);
 308     }
 309     bool Advance(const A1SetupFrame &f,const A1Level &zones[],const A1Pattern &patterns[])
 310     {
 311        if(f.m15.closed<=watermark || f.m15.closed!=f.bar.time+900 || f.h1.closed>f.m15.closed ||
 312           f.h4.closed>f.m15.closed || f.beforeH1.closed>f.bar.time ||
 313           (f.m15.confirmed && (f.m15.event.confirmed!=f.m15.closed ||
 314              f.m15.event.index>=f.m15.bars || f.m15.event.extreme_open>f.bar.time))) return false;
 315        watermark=f.m15.closed; chosen=-1; suppressed=""; ArrayResize(candidates,0);
 316        if(!A1Measured(f.m15.atr) || f.m15.atr<=0 || !f.previous.time)
 317        { ArrayFree(watches); ArrayFree(pulls); ZeroMemory(last); return true; }
 318        if(config.breakout_retest && !Retests(f,patterns)) return false;
 319        if(config.trend_continuation && !Continuations(f,zones,patterns)) return false;
 320        if(A1Measured(f.priorATR) && f.priorATR>0)
 321           for(int i=0;i<ArraySize(zones);i++)
 322           {
 323              if(zones[i].confirmed>f.bar.time) continue;
 324              if(config.reversal && !Reversal(zones[i],f,patterns)) return false;
 325              if(config.breakout_retest && !Register(zones[i],f,patterns,zones)) return false;
 326           }
 327        chosen=A1Arbitrate(candidates,suppressed);
 328        return true;
 329     }
 330  };
 331  #endif
 332  
~~~~

## MQL5/Include/SnR/A1/StructureRegime.mqh

~~~~text
   1  #ifndef SNR_A1_STRUCTURE_REGIME
   2  #define SNR_A1_STRUCTURE_REGIME
   3  #include <SnR/Sizing.mqh>
   4  
   5  enum A1Direction { A1_UNKNOWN, A1_NEUTRAL, A1_BULLISH, A1_BEARISH };
   6  enum A1Regime { REG_UNKNOWN, REG_COMPRESSION, REG_BULLISH_TREND, REG_BEARISH_TREND, REG_RANGE, REG_TRANSITIONAL };
   7  struct A1Thresholds { double reversal,compression,trend_adx,range_adx,slope; };
   8  bool A1ThresholdsValid(const A1Thresholds &t)
   9  {
  10     return t.reversal!=EMPTY_VALUE && t.compression!=EMPTY_VALUE && t.slope!=EMPTY_VALUE &&
  11            SnrPositive(t.reversal) && SnrPositive(t.compression) &&
  12            SnrPositive(t.slope) && SnrNonnegative(t.range_adx) &&
  13            SnrPositive(t.trend_adx) && t.range_adx<t.trend_adx && t.trend_adx<=100;
  14  }
  15  
  16  bool A1Measured(double x) { return x!=EMPTY_VALUE && MathIsValidNumber(x); }
  17  A1Direction A1Sign(double x)
  18  {
  19     if(!A1Measured(x)) return A1_UNKNOWN;
  20     if(x>0) return A1_BULLISH;
  21     return x<0 ? A1_BEARISH : A1_NEUTRAL;
  22  }
  23  A1Regime A1Classify(double ratio,double adx,double slope,const A1Thresholds &t)
  24  {
  25     if(!A1Measured(ratio) || ratio<=0 || !A1Measured(adx) || adx<0 || adx>100 ||
  26        !A1Measured(slope)) return REG_UNKNOWN;
  27     if(ratio<=t.compression) return REG_COMPRESSION;
  28     if(adx>=t.trend_adx && slope>=t.slope) return REG_BULLISH_TREND;
  29     if(adx>=t.trend_adx && slope<=-t.slope) return REG_BEARISH_TREND;
  30     if(adx<t.range_adx && MathAbs(slope)<t.slope) return REG_RANGE;
  31     return REG_TRANSITIONAL;
  32  }
  33  struct A1Swing
  34  {
  35     bool high;
  36     int index;
  37     datetime extreme_open,confirmed;
  38     double price,threshold;
  39  };
  40  class CA1Swings
  41  {
  42  private:
  43     bool started;
  44     A1Swing candidate,oldHigh,newHigh,oldLow,newLow;
  45     void Seed(bool high,int i,datetime stamp,double price,double threshold)
  46     {
  47        candidate.high=high; candidate.index=i; candidate.extreme_open=stamp;
  48        candidate.price=price; candidate.threshold=threshold; candidate.confirmed=0;
  49     }
  50  public:
  51     CA1Swings()
  52     {
  53        started=false;
  54        ZeroMemory(oldHigh); ZeroMemory(newHigh); ZeroMemory(oldLow); ZeroMemory(newLow);
  55     }
  56     bool Advance(int i,const MqlRates &b,datetime end,double threshold,A1Swing &event)
  57     {
  58        if(!SnrPositive(threshold)) return false;
  59        if(!started)
  60        {
  61           bool high=b.close>=b.open;
  62           Seed(high,i,b.time,high ? b.high : b.low,threshold);
  63           started=true;
  64        }
  65        if(candidate.high && b.high>candidate.price) Seed(true,i,b.time,b.high,threshold);
  66        else if(!candidate.high && b.low<candidate.price) Seed(false,i,b.time,b.low,threshold);
  67        if(candidate.high ? b.close>candidate.price-candidate.threshold :
  68                            b.close<candidate.price+candidate.threshold) return false;
  69        event=candidate; event.confirmed=end;
  70        if(event.high) { oldHigh=newHigh; newHigh=event; }
  71        else { oldLow=newLow; newLow=event; }
  72        Seed(!event.high,i,b.time,b.close,threshold);
  73        return true;
  74     }
  75     A1Direction Direction(int i) const
  76     {
  77        if(!oldHigh.confirmed || !oldLow.confirmed || oldHigh.index<=i-100 || oldLow.index<=i-100)
  78           return A1_UNKNOWN;
  79        if(newHigh.price>oldHigh.price && newLow.price>oldLow.price) return A1_BULLISH;
  80        if(newHigh.price<oldHigh.price && newLow.price<oldLow.price) return A1_BEARISH;
  81        return A1_NEUTRAL;
  82     }
  83  };
  84  
  85  struct A1FrameView
  86  {
  87     datetime closed;
  88     int bars;
  89     double atr,ema,ema_slope,ols,ols_atr,adx,ratio;
  90     A1Direction swing,ema_dir,regression;
  91     A1Regime regime;
  92     bool confirmed;
  93     A1Swing event;
  94  };
  95  
  96  class CA1Frame
  97  {
  98  private:
  99     CA1Swings swings;
 100     double previous,high,low,atr,plus,minus,adx,ema;
 101     double recentATR[20],closes[20],emaLag[4];
 102     int count;
 103     // Arithmetic seed followed by Wilder smoothing, as in Phase 1.
 104     double Wilder(double prior,double value,int sample)
 105     { return prior+(value-prior)/MathMin(sample,14); }
 106  public:
 107     A1FrameView view;
 108     CA1Frame()
 109     {
 110        count=0; previous=0; high=0; low=0; atr=0; plus=0; minus=0; adx=0; ema=0;
 111        ZeroMemory(view);
 112     }
 113     bool Seed(double predecessor)
 114     {
 115        if(count!=0 || !SnrPositive(predecessor)) return false;
 116        previous=predecessor; return true;
 117     }
 118     bool Advance(const MqlRates &b,int seconds,datetime asof,const A1Thresholds &t)
 119     {
 120        datetime end=b.time+seconds;
 121        if(previous<=0 || (seconds!=900 && seconds!=3600 && seconds!=14400) || end>asof ||
 122           b.time<view.closed || b.time<=0 || !SnrPositive(b.low) ||
 123           !SnrPositive(b.high) || !SnrPositive(b.open) || !SnrPositive(b.close) ||
 124           b.low>MathMin(b.open,b.close) || b.high<MathMax(b.open,b.close)) return false;
 125        int i=count++;
 126        double up=i==0 ? 0 : b.high-high, down=i==0 ? 0 : low-b.low;
 127        plus=Wilder(plus,up>down && up>0 ? up : 0,count);
 128        minus=Wilder(minus,down>up && down>0 ? down : 0,count);
 129        atr=Wilder(atr,MathMax(b.high,previous)-MathMin(b.low,previous),count);
 130        ema=i==0 ? b.close : ema+(2.0/21)*(b.close-ema);
 131        high=b.high; low=b.low; previous=b.close;
 132        view.closed=end; view.bars=count; view.ema=ema;
 133        view.atr=count>=14 ? atr : EMPTY_VALUE;
 134        view.ema_slope=count>=14 && atr>0 ? (ema-emaLag[i%4])/(4*atr) : EMPTY_VALUE;
 135        emaLag[i%4]=ema;
 136        view.ema_dir=A1Sign(view.ema_slope);
 137        if(count>=14)
 138        {
 139           double dx=plus+minus>0 ? 100*(MathAbs(plus-minus)/(plus+minus)) : 0;
 140           adx=Wilder(adx,dx,count-13);
 141        }
 142        view.adx=count>=27 ? adx : EMPTY_VALUE;
 143        view.ratio=EMPTY_VALUE;
 144        if(count>=34 && atr>0)
 145        {
 146           double total=0;
 147           for(int k=0;k<20;k++) total+=recentATR[k];
 148           if(total>0) view.ratio=atr/(total/20);
 149        }
 150        recentATR[i%20]=atr;
 151        closes[i%20]=b.close;
 152        view.ols=EMPTY_VALUE; view.ols_atr=EMPTY_VALUE;
 153        if(count>=20)
 154        {
 155           double sum=0,first=closes[count%20];
 156           for(int k=0;k<20;k++) sum+=(k-9.5)*(closes[(count+k)%20]-first);
 157           view.ols=sum/665;
 158           if(atr>0) view.ols_atr=view.ols/atr;
 159        }
 160        view.regression=A1Sign(view.ols_atr);
 161        view.confirmed=count>=14 && swings.Advance(i,b,end,t.reversal*atr,view.event);
 162        view.swing=swings.Direction(i);
 163        view.regime=A1Classify(view.ratio,view.adx,view.ema_slope,t);
 164        return true;
 165     }
 166  };
 167  #endif
 168  
~~~~

## MQL5/Include/SnR/A1/TradePlan.mqh

~~~~text
   1  #ifndef SNR_A1_TRADE_PLAN
   2  #define SNR_A1_TRADE_PLAN
   3  #include "Entry.mqh"
   4  #include <SnR/Execution.mqh>
   5  
   6  struct A1Policy
   7  {
   8     A1TargetMode target;
   9     A1PositionMode management;
  10     double buffer,spreadLimit,reward,fallback,partialTrigger,partialFinal;
  11  };
  12  bool A1ValidPolicy(const A1Policy &p)
  13  {
  14     return SnrNonnegative(p.buffer) && p.buffer!=EMPTY_VALUE && SnrNonnegative(p.spreadLimit) &&
  15        p.spreadLimit<=1 && SnrPositive(p.reward) && p.reward!=EMPTY_VALUE &&
  16        SnrPositive(p.fallback) && p.fallback!=EMPTY_VALUE && SnrPositive(p.partialTrigger) &&
  17        p.partialFinal>p.partialTrigger && A1Measured(p.partialFinal) &&
  18        p.target>=A1_TARGET_FIXED_R && p.target<=A1_TARGET_MEASURED_MOVE &&
  19        p.management>=M0_FIXED && p.management<=M3_STRUCTURE_TRAIL;
  20  }
  21  struct A1Plan
  22  {
  23     SnrExecTerms terms;
  24     A1Policy policy;
  25     A1PositionMode model;
  26     long entry,target,reference,minimum,step,half;
  27     double point,loss,cap;
  28     string zone,reason;
  29     bool fallback,partialFallback;
  30  };
  31  bool A1Fail(A1Plan &p,string why) { p.reason=why; return false; }
  32  bool A1Grid(double price,double point,long &units)
  33  {
  34     if(!SnrPositive(point) || !SnrPositive(price) || price/point>SNR_MAX_POINTS) return false;
  35     units=(long)MathRound(price/point);
  36     return units>0 && MathAbs(price-units*point)<=point*1e-6;
  37  }
  38  bool A1Stop(const A1Candidate &c,const A1Policy &policy,const SnrSizingInput &grid,long entry,long &stop)
  39  {
  40     double atr=c.signal.m15.atr;
  41     if(!A1Measured(atr) || !SnrPositive(atr) || !SnrPositive(c.invalidation) ||
  42        !SnrPositive(grid.point) || !A1ValidPolicy(policy) || c.direction!=(grid.buy ? 1 : -1) ||
  43        grid.tick_points<=0 || grid.stops_level_points<0 || entry<=0 || entry%grid.tick_points!=0 ||
  44        grid.bid_points<=0 || grid.ask_points<grid.bid_points || grid.ask_points>SNR_MAX_POINTS ||
  45        grid.bid_points%grid.tick_points!=0 || grid.ask_points%grid.tick_points!=0) return false;
  46     double raw=(c.invalidation-c.direction*policy.buffer*atr)/grid.point;
  47     if(!SnrOutwardPoints(raw,grid.tick_points,!grid.buy,stop)) return false;
  48     long gap=c.direction*(entry-stop);
  49     long clearance=grid.buy ? grid.bid_points-stop : stop-grid.ask_points;
  50     return gap>0 && clearance>0 && clearance>=grid.stops_level_points;
  51  }
  52  bool A1Half(long units,long minimum,long step)
  53  {
  54     return minimum>0 && step>0 && units%2==0 && units/2>=minimum && (units/2-minimum)%step==0;
  55  }
  56  // Targets are in native points. The trade retains the selected geometry even after the zone retires.
  57  bool A1Target(const A1Candidate &c,const A1Level &zones[],datetime at,A1Plan &p)
  58  {
  59     int d=c.direction;
  60     bool buy=p.terms.buy;
  61     long tick=p.terms.tick_points;
  62     double entry=p.entry*p.point;
  63     A1Level nearest={};
  64     if(p.policy.target!=A1_TARGET_FIXED_R)
  65     {
  66        for(int i=0;i<ArraySize(zones);i++)
  67        {
  68           A1Level z=zones[i];
  69           if(z.symbol!=c.zone.symbol || z.confirmed<=0 || z.confirmed>at || z.support==buy ||
  70              (z.frame!=PERIOD_H1 && z.frame!=PERIOD_H4) || d*(z.centre-entry)<=0) continue;
  71           double edge=buy ? z.lower : z.upper;
  72           double best=buy ? nearest.lower : nearest.upper;
  73           if(!nearest.confirmed || d*(edge-best)<0 ||
  74              (edge==best && A1Nearer(z,nearest,entry))) nearest=z;
  75        }
  76     }
  77     double structural=0;
  78     if(nearest.confirmed)
  79     {
  80        if(!A1Measured(c.signal.h1.atr) || !SnrPositive(c.signal.h1.atr)) return A1Fail(p,"H1_ATR_MISSING");
  81        structural=(buy ? nearest.lower : nearest.upper)-d*.20*c.signal.h1.atr;
  82        p.zone=nearest.id;
  83     }
  84     p.fallback=p.policy.target==A1_TARGET_STRUCTURAL && !nearest.confirmed;
  85     if(p.policy.target==A1_TARGET_FIXED_R || p.fallback)
  86     {
  87        double multiple=p.fallback ? p.policy.fallback : p.policy.reward;
  88        if(!SnrTargetPoints(buy,p.entry,p.terms.stop_points,tick,p.reference,multiple)) return A1Fail(p,"FIXED_TARGET");
  89     }
  90     else
  91     {
  92        double target=structural;
  93        if(p.policy.target==A1_TARGET_MEASURED_MOVE)
  94        {
  95           if(c.family==BREAKOUT_RETEST && c.originOpposite.confirmed>0 &&
  96              c.originOpposite.confirmed<=c.breakout.time && c.originOpposite.support!=c.zone.support &&
  97              d*(c.zone.centre-c.originOpposite.centre)>0)
  98              target=2*c.zone.centre-c.originOpposite.centre;
  99           else if(c.family==TREND_CONTINUATION && c.a.confirmed>0 && c.b.confirmed>c.a.confirmed &&
 100                   c.b.confirmed<=c.signal.m15.closed && d*(c.b.price-c.a.price)>0)
 101              target=c.invalidation+c.b.price-c.a.price;
 102           else return A1Fail(p,"MEASURED_GEOMETRY");
 103           if(nearest.confirmed && d*(structural-entry)>0 && d*(target-structural)>0) target=structural;
 104        }
 105        // Round toward the entry so a protective offset or structural cap is never exceeded.
 106        if(!SnrOutwardPoints(target/p.point,tick,!buy,p.reference)) return A1Fail(p,"TARGET_GRID");
 107     }
 108     if(d*(p.reference-p.entry)<=0) return A1Fail(p,"TARGET_SIDE");
 109     p.target=p.reference;
 110     if(p.model==M1_PARTIAL_FIXED &&
 111        !SnrTargetPoints(buy,p.entry,p.terms.stop_points,tick,p.target,p.policy.partialFinal))
 112        return A1Fail(p,"PARTIAL_TARGET");
 113     if(p.model==M2_PARTIAL_BE_TRAIL || p.model==M3_STRUCTURE_TRAIL) p.target=0;
 114     // The shared cash ledger validates a positive reference even for a stop-only bracket.
 115     p.terms.provisional_tp=p.target>0 ? p.target : p.reference;
 116     return true;
 117  }
 118  bool A1RewardOK(const A1Plan &p,double grossProfit,double grossLoss)
 119  {
 120     if(p.policy.target==A1_TARGET_FIXED_R) return true;
 121     double costs=p.terms.fill_cost_per_lot;
 122     return SnrPositive(grossProfit) && SnrPositive(grossLoss) &&
 123            grossProfit-costs>=1.2*(grossLoss+costs);
 124  }
 125  bool A1Size(const A1Candidate &c,const A1Level &zones[],datetime at,const A1Policy &policy,
 126              const SnrSizingInput &g,long entry,double lossPerLot,A1Plan &p)
 127  {
 128     ZeroMemory(p);
 129     p.policy=policy; p.model=policy.management; p.entry=entry; p.point=g.point;
 130     p.terms.buy=g.buy; p.terms.tick_points=g.tick_points;
 131     if(!A1Stop(c,policy,g,entry,p.terms.stop_points)) return A1Fail(p,"INVALID_STOP");
 132     long distance=c.direction*(entry-p.terms.stop_points);
 133     if(g.ask_points-g.bid_points>policy.spreadLimit*distance) return A1Fail(p,"SPREAD_LIMIT");
 134     if(!SnrPositive(lossPerLot) || !SnrPositive(g.equity) || !SnrPositive(g.volume_unit) ||
 135        g.min_units<=0 || g.max_units<g.min_units || g.max_units>SNR_MAX_POINTS || g.step_units<=0 ||
 136        !SnrNonnegative(g.commission_per_lot) || !SnrNonnegative(g.adverse_slippage_per_lot) ||
 137        !SnrNonnegative(g.minimum_commission) || !SnrNonnegative(g.margin_per_lot) ||
 138        !SnrNonnegative(g.free_margin)) return A1Fail(p,"INVALID_TERMS");
 139     p.cap=.005*g.equity; p.minimum=g.min_units; p.step=g.step_units;
 140     double adverse=lossPerLot+g.adverse_slippage_per_lot;
 141     long lo=0,hi=(g.max_units-g.min_units)/g.step_units,best=0;
 142     while(lo<=hi)
 143     {
 144        long mid=lo+(hi-lo)/2,units=g.min_units+mid*g.step_units;
 145        double loss=SnrLossAtVolume(adverse,units*g.volume_unit,g);
 146        if(SnrPositive(loss) && loss<=p.cap) { best=units; lo=mid+1; }
 147        else hi=mid-1;
 148     }
 149     if(!best) return A1Fail(p,"BELOW_MIN_VOLUME");
 150     double lots=best*g.volume_unit;
 151     if(lots*g.margin_per_lot>g.free_margin) return A1Fail(p,"MARGIN");
 152     p.loss=SnrLossAtVolume(adverse,lots,g);
 153     p.terms.requested_units=best; p.terms.volume_unit=g.volume_unit;
 154     p.terms.planned_loss_per_lot=p.loss/lots;
 155     p.terms.point_cash_per_lot=lossPerLot/distance;
 156     p.terms.fill_cost_per_lot=g.adverse_slippage_per_lot+MathMax(g.commission_per_lot,g.minimum_commission/lots);
 157     if(p.model==M1_PARTIAL_FIXED || p.model==M2_PARTIAL_BE_TRAIL)
 158     {
 159        if(A1Half(best,p.minimum,p.step)) p.half=best/2;
 160        else { p.model=M0_FIXED; p.partialFallback=true; }
 161     }
 162     if(!A1Target(c,zones,at,p)) return false;
 163     if(p.target>0 && c.direction*(p.target-(g.buy ? g.bid_points : g.ask_points))<g.stops_level_points)
 164        return A1Fail(p,"BROKER_TARGET_DISTANCE");
 165     p.reason="SIZED";
 166     return true;
 167  }
 168  bool A1FillTarget(const A1Plan &p,double fill,long &target)
 169  {
 170     target=p.target;
 171     if(p.model==M2_PARTIAL_BE_TRAIL || p.model==M3_STRUCTURE_TRAIL) return target==0;
 172     if(p.model==M0_FIXED && p.policy.target!=A1_TARGET_FIXED_R && !p.fallback)
 173        return p.terms.buy ? fill<target : fill>target;
 174     double multiple=p.model==M1_PARTIAL_FIXED ? p.policy.partialFinal : (p.fallback ? p.policy.fallback : p.policy.reward);
 175     return SnrTargetPoints(p.terms.buy,fill,p.terms.stop_points,p.terms.tick_points,target,multiple);
 176  }
 177  #endif
~~~~

