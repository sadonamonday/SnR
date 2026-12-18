#property strict
#define SNR_A1_PEAK_RESEARCH
#include <SnR/A1/Foundation.mqh>

#include <SnR/A1/Broker.mqh>

input string ContextProfileFile=""; // Common Files dated calendar/bar profile
input bool ExploratoryContextProfile=false;
input double SwingReversalATR=1.0;
input double CompressionATRRatio=0.80;
input double TrendADX=25;
input double RangeADX=20;
input double EMASlopeThreshold=0.05;
CA1ContextFeed context[7];
SnrOffsetInterval contextOffsets[];
A1Thresholds thresholds;
bool contextActive=false;

input bool DetectDoubleTurns=true;
input bool DetectTriangles=true;
input bool DetectFlags=true;
input bool DetectWedges=true;
input bool DetectCandles=true;
input bool DetectInsideBars=true;
input double PatternProximityM15ATR=0.50;

input long FreshnessMs=-1; // Supply verified broker quote age for entry pricing
input bool ReversalSetup=false;
input bool BreakoutRetestSetup=false;
input bool TrendContinuationSetup=false;
input A1LevelSource LevelSource=A1_LEVEL_SWING;
input A1RegimeFilter RegimeFilterMode=A1_REGIME_SETUP_SPECIFIC;
input A1PatternFilter PatternFilterMode=A1_PATTERN_OFF;
input A1EntryMode EntryMode=A1_MARKET_CONFIRMATION;
input double StopLossATRBuffer=0.50;
input double MaxSpreadToStopRatio=0.10;
input A1TargetMode TargetMode=A1_TARGET_FIXED_R;
input A1PositionMode PositionManagementMode=M0_FIXED;
input double FixedTargetR=2.0;
input double StructuralFallbackR=2.0;
input double PartialTriggerR=1.0;
input double PartialFinalR=3.0;
input string TesterRunId=""; // Empty keeps analytical replay
input bool CreateTesterRun=false;
input bool InpA1ResearchPastPeakBreach=false; // Tester only, log 10% breach and continue
input long A1Magic=511506;
input long DeviationPoints=-1;
CA1Broker broker;
bool testerOrders=false;
input A1JournalLevel ResearchJournalLevel=A1_JOURNAL_RESEARCH;

double initialBalance;
bool journalOpen=false;
void SnapshotInputs()
{
   research.Meta("run",research.run);
   research.Meta("ea","SnR_A1-0.11");
   research.Meta("spec","A1-Part8");
   research.Meta("start_server",JI(TimeCurrent()));
   research.Meta("deposit",JN(initialBalance));
   research.Meta("currency",AccountInfoString(ACCOUNT_CURRENCY));
   research.Meta("server",AccountInfoString(ACCOUNT_SERVER));
   research.Meta("leverage",JI(AccountInfoInteger(ACCOUNT_LEVERAGE)));
   research.Meta("account_mode",EnumToString((ENUM_ACCOUNT_MARGIN_MODE)AccountInfoInteger(ACCOUNT_MARGIN_MODE)));
   research.Meta("terminal_build",JI(TerminalInfoInteger(TERMINAL_BUILD)));
   research.Meta("instruments","EURUSD GBPUSD USDJPY USDCHF USDCAD AUDUSD NZDUSD");
   research.Meta("classification",ExploratoryContextProfile ? "EXPLORATORY_UNVERIFIED" : "STRICT");
   research.Meta("limitations",(ExploratoryContextProfile ? "Provisional calendar and costs. " : "")+
      "Tester ticks only. Missing paths are blank. Dates are observed server timestamps.");
   research.Meta("input.ContextProfileFile",ContextProfileFile);
   research.Meta("input.ExploratoryContextProfile",JI(ExploratoryContextProfile));
   research.Meta("input.SwingReversalATR",JN(SwingReversalATR));
   research.Meta("input.CompressionATRRatio",JN(CompressionATRRatio));
   research.Meta("input.TrendADX",JN(TrendADX));
   research.Meta("input.RangeADX",JN(RangeADX));
   research.Meta("input.EMASlopeThreshold",JN(EMASlopeThreshold));
   research.Meta("input.DetectDoubleTurns",JI(DetectDoubleTurns));
   research.Meta("input.DetectTriangles",JI(DetectTriangles));
   research.Meta("input.DetectFlags",JI(DetectFlags));
   research.Meta("input.DetectWedges",JI(DetectWedges));
   research.Meta("input.DetectCandles",JI(DetectCandles));
   research.Meta("input.DetectInsideBars",JI(DetectInsideBars));
   research.Meta("input.PatternProximityM15ATR",JN(PatternProximityM15ATR));
   research.Meta("input.FreshnessMs",JI(FreshnessMs));
   research.Meta("input.ReversalSetup",JI(ReversalSetup));
   research.Meta("input.BreakoutRetestSetup",JI(BreakoutRetestSetup));
   research.Meta("input.TrendContinuationSetup",JI(TrendContinuationSetup));
   research.Meta("input.LevelSource",EnumToString(LevelSource));
   research.Meta("input.RegimeFilterMode",EnumToString(RegimeFilterMode));
   research.Meta("input.PatternFilterMode",EnumToString(PatternFilterMode));
   research.Meta("input.EntryMode",EnumToString(EntryMode));
   research.Meta("input.StopLossATRBuffer",JN(StopLossATRBuffer));
   research.Meta("input.MaxSpreadToStopRatio",JN(MaxSpreadToStopRatio));
   research.Meta("input.TargetMode",EnumToString(TargetMode));
   research.Meta("input.PositionManagementMode",EnumToString(PositionManagementMode));
   research.Meta("input.FixedTargetR",JN(FixedTargetR));
   research.Meta("input.StructuralFallbackR",JN(StructuralFallbackR));
   research.Meta("input.PartialTriggerR",JN(PartialTriggerR));
   research.Meta("input.PartialFinalR",JN(PartialFinalR));
   research.Meta("input.TesterRunId",TesterRunId);
   research.Meta("input.InpA1SwingSeed",EnumToString(InpA1SwingSeed));
   research.Meta("input.InpA1PatternGateV2",EnumToString(InpA1PatternGateV2));
   research.Meta("input.InpA1LockMode",EnumToString(InpA1LockMode));
   research.Meta("input.InpA1ResearchPastPeakBreach",JI(InpA1ResearchPastPeakBreach));
   research.Meta("capital_mode",InpA1ResearchPastPeakBreach ? "RESEARCH_PAST_BREACH" : "PROTECTED");
   research.Meta("input.CreateTesterRun",JI(CreateTesterRun));
   research.Meta("input.A1Magic",JI(A1Magic));
   research.Meta("input.DeviationPoints",JI(DeviationPoints));
   research.Meta("input.ResearchJournalLevel",EnumToString(ResearchJournalLevel));
}
int OnInit()
{
   A1Config c={ReversalSetup,BreakoutRetestSetup,TrendContinuationSetup,LevelSource,
               RegimeFilterMode,PatternFilterMode,EntryMode,StopLossATRBuffer,
               MaxSpreadToStopRatio,TargetMode,PositionManagementMode,ResearchJournalLevel};
   A1PatternOptions patterns={DetectDoubleTurns,DetectTriangles,DetectFlags,DetectWedges,
                              DetectCandles,DetectInsideBars,PatternProximityM15ATR};
   A1Policy policy={TargetMode,PositionManagementMode,StopLossATRBuffer,MaxSpreadToStopRatio,
                    FixedTargetR,StructuralFallbackR,PartialTriggerR,PartialFinalR};
   string runID=TesterRunId+(InpA1ResearchPastPeakBreach ? "-RESEARCH_PAST_BREACH" : "");
   string reason;
   int status=A1InitStatus(c,(bool)MQLInfoInteger(MQL_TESTER),(bool)MQLInfoInteger(MQL_OPTIMIZATION),reason);
   A1Thresholds selected={SwingReversalATR,CompressionATRRatio,TrendADX,RangeADX,EMASlopeThreshold};
   thresholds=selected;
   if(status==INIT_SUCCEEDED && (!A1ThresholdsValid(thresholds) || !A1Measured(patterns.proximity) || patterns.proximity<0 || (ContextProfileFile=="" && ExploratoryContextProfile)))
   { reason="INVALID_CONTEXT_INPUTS"; status=INIT_PARAMETERS_INCORRECT; }
   if(status==INIT_SUCCEEDED && (!A1ValidPolicy(policy) || (InpA1ResearchPastPeakBreach && !CreateTesterRun) || (CreateTesterRun && TesterRunId=="") ||
      (TesterRunId!="" && (!SnrId(TesterRunId) || A1Magic<=0 || FreshnessMs<=0 || ContextProfileFile=="" || DeviationPoints<0 ||
       (!c.reversal && !c.breakout_retest && !c.trend_continuation)))))
   { reason="INVALID_EXECUTION_INPUTS"; status=INIT_PARAMETERS_INCORRECT; }
   if(status==INIT_SUCCEEDED)
   {
      initialBalance=AccountInfoDouble(ACCOUNT_BALANCE);
      journalOpen=research.Open(runID,ResearchJournalLevel);
      if(!journalOpen) { research.Error("CSV_OPEN"); research.Close(); return INIT_FAILED; }
      SnapshotInputs();
      research.Checkpoint();
   }
   if(status==INIT_SUCCEEDED && ContextProfileFile!="")
   {
      if(!A1LoadContext(ContextProfileFile,ExploratoryContextProfile,context,contextOffsets,LevelSource,reason,CreateTesterRun)) status=INIT_FAILED;
      else
      {
         for(int i=0;i<7;i++)
         {
            datetime firstUTC;
            if(SnrConvertTime(contextOffsets,TimeCurrent(),true,firstUTC)!=SNR_TIME_OK)
            { reason="START_CLOCK"; status=INIT_FAILED; break; }
            context[i].testStart=firstUTC;
            if(CreateTesterRun && !context[i].Preflight(firstUTC,contextOffsets,reason)) status=INIT_FAILED;
            string symbol=context[i].mapped;
            research.Meta("map."+context[i].pair,symbol);
            research.Meta("terms."+context[i].pair,JN(SymbolInfoDouble(symbol,SYMBOL_TRADE_TICK_SIZE))+"|"+
               JN(SymbolInfoDouble(symbol,SYMBOL_VOLUME_MIN))+"|"+JN(SymbolInfoDouble(symbol,SYMBOL_VOLUME_STEP))+"|"+
               JN(context[i].fee)+"|"+JN(context[i].slippage));
            context[i].EnablePatterns(patterns);
            context[i].EnableSetups(c,FreshnessMs);
         }
         if(status!=INIT_SUCCEEDED) { research.Error(reason); return status; }
         if((c.reversal || c.breakout_retest || c.trend_continuation) && !EventSetTimer(1))
         { reason="SETUP_TIMER"; status=INIT_FAILED; }
         else if(TesterRunId!="" && !broker.Initialize(runID,CreateTesterRun,A1Magic,DeviationPoints,policy,ContextProfileFile,InpA1ResearchPastPeakBreach))
         { reason="TESTER_RUN_OR_JOURNAL"; status=INIT_FAILED; }
         else { testerOrders=TesterRunId!=""; contextActive=!testerOrders || CreateTesterRun; }
      }
   }
   if(status!=INIT_SUCCEEDED) research.Error("INIT "+reason);
   if(journalOpen) research.Meta("execution",testerOrders ? "tester" : "disabled");
   return status;
}

void PumpA1(bool signals,string caller)
{
   research.caller=caller;
   if(!contextActive && !testerOrders) return;
   datetime utc;
   static datetime lastKnown=0;
   static bool missingClock=false;
   datetime stamp=TimeTradeServer();
   if(SnrConvertTime(contextOffsets,stamp,true,utc)!=SNR_TIME_OK)
   {
      datetime lo,hi,day;
      SnrSessionResult first,last;
      bool closed=SnrTransitionBounds(contextOffsets,stamp,lo,hi);
      for(int k=0;k<7 && closed;k++)
         closed=context[k].Session(lo,first,day) && context[k].Session(hi,last,day) &&
                first.reason=="BROKER_HOLIDAY" && last.reason=="BROKER_HOLIDAY";
      if(closed && SnrSafetyClock(lo,hi,lastKnown,utc))
      {
         lastKnown=utc;
         broker.Pump(context,contextOffsets,utc,false);
         return;
      }
      if(!missingClock) research.Error("UNRESOLVED_SERVER_TIME");
      missingClock=true;
      broker.Halt("CLOCK_UNRESOLVED");
      broker.Pump(context,contextOffsets,lastKnown,false);
      return;
   }
   research.now=utc; lastKnown=utc; missingClock=false;
   if(signals && contextActive)
   {
      string why;
      for(int k=0;k<7;k++)
      {
         if(!context[k].Advance(utc,contextOffsets,thresholds,false,why))
         {
            PrintFormat("strategy=A1 event=context_fault symbol=%s asof_utc=%I64d reason=%s regime=REG_UNKNOWN",
                        context[k].pair,(long)utc,why);
            research.Error(context[k].pair+" "+why);
            contextActive=false; broker.Halt(why);
            break;
         }
         context[k].PollEntry(utc,contextOffsets);
         if(!testerOrders && context[k].entry.state==PRICED_INTENT)
            context[k].Verdict("PRICED","EXECUTION_DISABLED");
      }
   }
   broker.Pump(context,contextOffsets,utc,signals && contextActive);
}
void OnTick() { PumpA1(true,"OnTick"); }
void OnTimer() { PumpA1(true,"OnTimer"); }
void OnTradeTransaction(const MqlTradeTransaction &transaction,const MqlTradeRequest &request,const MqlTradeResult &result)
{
   PumpA1(false,"OnTradeTransaction");
}
double OnTester()
{
   research.completed=true;
   research.Meta("equity_dd_relative_pct",JN(TesterStatistics(STAT_EQUITY_DDREL_PERCENT)));
   research.Meta("equity_dd",JN(TesterStatistics(STAT_EQUITY_DD)));
   research.Meta("balance_dd",JN(TesterStatistics(STAT_BALANCE_DD)));
   research.Meta("tester_profit",JN(TesterStatistics(STAT_PROFIT)));
   return 0;
}
void OnDeinit(const int reason)
{
   EventKillTimer();
   if(!journalOpen) return;
   for(int k=0;k<7;k++) context[k].Verdict("UNRESOLVED","RUN_END");
   broker.FinishRun();
   if(contextActive)
      for(int frame=0;frame<2;frame++)
         for(int j=0;j<=FLAG_OK;j++)
         {
            long total=0;
            for(int k=0;k<7;k++) total+=context[k].FlagCount(frame,j);
            research.Meta("P3."+string(frame ? "H1." : "M15.")+EnumToString((A1FlagResult)j),JI(total));
         }
   research.Meta("end_server",JI(TimeCurrent()));
   research.Meta("deinit",JI(reason));
   if(testerOrders) research.Account(initialBalance);
   else research.Meta("reconciliation","NO_EXECUTION");
   research.Close();
}
