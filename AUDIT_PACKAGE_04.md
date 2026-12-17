# 04  Source inventory and version deltas

Reach means transitive include, not a runtime call. A dash marks an adjacent module. Hashes cover original bytes before masking. Numbered listings retain line positions. Server identity literals are masked. Shared files have one listing.

|File|Reach|Responsibility|SHA-256|
|---|---|---|---|
|MQL5/Experts/SnR/SnR_A0.mq5|A0|A0 event loop and broker|2a3bbaf9e35a8548aa2ae02560ee75a720478edda26b73302aaaca877660b558|
|MQL5/Experts/SnR/SnR_A1.mq5|A1|A1 callbacks and dispatch|3fc51df3bb4c4f6cc3589c5c605be260248710e7e5157cd0bbce5042787b32ff|
|MQL5/Include/SnR/Admission.mqh|A0|Admission checks|5feb54e054dc0fc381ebd2e5a0e70a362726cea6cfeebd421da23eda07b81ad3|
|MQL5/Include/SnR/Analytics.mqh|A0, A1|A0 frame orchestration|16ff8caee23ca9a0b1c0e21ce01e92807d5e4aaf57d73e64d9146ba0387fadc8|
|MQL5/Include/SnR/Clock.mqh|A0, A1|Time conversion|b4693a336ab0c17acc8862a3694214ba6804592de76bd5d1d0bab7d10295267a|
|MQL5/Include/SnR/Config.mqh|A0, A1|Configuration|4407d1569aad14e1b067ff45cd483d737a7f22de857b02007ca7b63800a5c277|
|MQL5/Include/SnR/Execution.mqh|A0, A1|Fill ledger and protection|e8a461b871e216318a3e3d9f1784e21d48e3ee3262195d354a828064d17af23e|
|MQL5/Include/SnR/Exploratory.mqh|A0, A1|Provisional profiles|a51ce0a4404080e1bc7fe78e6b53bd4fd9e28af19daeb6fff8b8a8cbd1ff7721|
|MQL5/Include/SnR/Journal.mqh|A1|Safety checkpoint|b1a5680c6e92dd5ae57900ca16e7e8b1c0cb8e448b53e7ff1acd167816ba6073|
|MQL5/Include/SnR/MarketData.mqh|A0, A1|Bid bar reader|e52884f5ec692ed64c701a31775d92ae7db0118300c6b980d97443af6ced6076|
|MQL5/Include/SnR/Portfolio.mqh|-|Portfolio coordination|9272cd5abbc64b9170fd7052fa7ad87d601a38160eef35c1905265cf3666f11d|
|MQL5/Include/SnR/ReplayPortfolio.mqh|-|Replay coordination|5af2278adbe4ce5de3cae9b4f8884509894d14f720bc1130e18061b72861c6ae|
|MQL5/Include/SnR/Risk.mqh|A0, A1|Slots, currency and capital|f9b01742e1c0598f89d9d262391d212fe482295251486ca17a37ccc79bb70a8e|
|MQL5/Include/SnR/Sessions.mqh|A0, A1|Civil windows and closure|46e82bef6fb195a4f4e039cb45b783fa44f1c10bfa2fbd78a511d9b387e609b6|
|MQL5/Include/SnR/SignalA0.mqh|A0, A1|Ordinary rejection|d2a49dc5d0753932106e2bc52eb0970f8dd34b9cfb64b3bed0eeaeccf5173ddd|
|MQL5/Include/SnR/Sizing.mqh|A0, A1|Grid and cash loss|b5279830ae8a7df7af0987f9c03207e6a75b12cd25e95c3533e6c97e3c278014|
|MQL5/Include/SnR/Structure.mqh|A0, A1|Pivots and state|cf5fd8513969af2ab637fc6e00b6142f598b9cfb3b8c40b9e0bf5e4e7db21fc6|
|MQL5/Include/SnR/TesterFeed.mqh|A0, A1|A0 schedule|389fcdc83b65d572cb268e6aad051b36c20d38439a95a20efbe7d8132c84da46|
|MQL5/Include/SnR/Types.mqh|A0, A1|Shared declarations|b6000c908335924e56af67e28a6dcd842c005a49c91974db644980139ce655e4|
|MQL5/Include/SnR/Zones.mqh|A0, A1|Native zone book|f0191a35299a668d0e10e252590a29eb5ca2e807daa04f641edfc20934abbcae|
|MQL5/Include/SnR/A1/Broker.mqh|A1|Tester inventory and commands|e0cd0fb962817a126f26e233ea169e1795da380b5f03a9b1acd070c2d0414e32|
|MQL5/Include/SnR/A1/ContextFeed.mqh|A1|Scheduled frame orchestration|5aedba8689105c04596b6f09ac77a1d6986377ef1dc4462528a3634ccdd27773|
|MQL5/Include/SnR/A1/Entry.mqh|A1|Intent and locks|40cf38e9c31f26e29001abd397f668aafe8ca7bac5c17565ef97642b620a774f|
|MQL5/Include/SnR/A1/Foundation.mqh|A1|Enums and validation|d1901af6fdf4a411616b4b472297197bd3690b3b856f3176310d532060c9951a|
|MQL5/Include/SnR/A1/Levels.mqh|A1|Level lifecycle|1ea15daa779da0245f75e99dcc1fe6137d7f3c0ae20618861a66512d48b5b2c5|
|MQL5/Include/SnR/A1/Lifecycle.mqh|A1|Deals and excursions|1716717a64660e4355c0b680388e213fbdf713fe510d5dc81bf71ee5614fa027|
|MQL5/Include/SnR/A1/Management.mqh|A1|Partial and trail|1077c77235253b93e28c51c2d535af9bae9d9c6cffe74840a00a0d38301ca042|
|MQL5/Include/SnR/A1/PatternGeometry.mqh|A1|Pattern conditions|0f671ae3626cf22ce27f7af10647e8019b5c77b1367d4714f0ec2acad12c231d|
|MQL5/Include/SnR/A1/Patterns.mqh|A1|Pattern lifecycle|70eac3413b084e838972e27b15dfaaa10c09069b70715ff3528c7c57e7130c3e|
|MQL5/Include/SnR/A1/Research.mqh|A1|CSV evidence|365a3df2c8661aae76b3e0564b17588a3b433401c997f4fb8ba37cb6fed64edb|
|MQL5/Include/SnR/A1/SetupFeed.mqh|A1|Calendar and first quote|f071cddb3fff05df4c783736f4aa3a72375c55dcdb3368078d7ff0c3bf5d06c2|
|MQL5/Include/SnR/A1/Setups.mqh|A1|Families and arbitration|37afc4e382207edad7d6ddced64f2cf6c649d696f9264875a57c49f7260674ef|
|MQL5/Include/SnR/A1/StructureRegime.mqh|A1|S1 and indicators|16ee97188ae94d362f96a8af8289f7b20b18dec49bce1c26a9680483d9c5ee1f|
|MQL5/Include/SnR/A1/TradePlan.mqh|A1|Stop target sizing|43f382c3cedc699662cbe0b92e74c6e7399f3791f7616779ad8fb7fb4cfa43b9|


## A0-20261206-pre-research to working copy

Unified hunks use original line numbers. Unlisted files in this EA include tree have identical text after newline normalization.

### MQL5/Experts/SnR/SnR_A0.mq5 original 1d7240ae92efc6f72d9923c92c8d9a1a0157268152ddfa065a002bdd891b146b

~~~~text
--- results/snapshots/A0-20261206-pre-research/MQL5/Experts/SnR/SnR_A0.mq5
+++ MQL5/Experts/SnR/SnR_A0.mq5
@@ -4,6 +4,11 @@
 #include <SnR/Execution.mqh>
 #include <SnR/Admission.mqh>
 #include <SnR/Exploratory.mqh>
+input double RewardToRisk=2.0;
+input double MaxSpreadToStopRatio=0.10;
+input double StopLossATRBuffer=0.50;
+input SnrTrendAlignment TrendAlignmentMode=SNR_ALIGN_STRICT;
+input int FinalEntryCutoffNYMinutes=960; // minutes after NY midnight; capped by mandatory flatten
 input bool ExploratoryMode=false;
 input string ProfileFile="SnR_XM_ZAR.tsv";
 input long Magic=511502;
@@ -104,6 +109,14 @@
       AccountInfoString(ACCOUNT_CURRENCY)!="ZAR" || AccountInfoString(ACCOUNT_SERVER)!="[REDACTED]" ||
       Magic<=0 || FreshnessMs<=0 || DeviationPoints<0 || ScoreFromUTC<=0 || EndUTC<=ScoreFromUTC)
       return INIT_PARAMETERS_INCORRECT;
+   if(!SnrPositive(RewardToRisk) || !SnrNonnegative(MaxSpreadToStopRatio) ||
+      !SnrNonnegative(StopLossATRBuffer) || TrendAlignmentMode<SNR_ALIGN_STRICT ||
+      TrendAlignmentMode>SNR_ALIGN_H4_ONLY || FinalEntryCutoffNYMinutes<0 || FinalEntryCutoffNYMinutes>1005)
+      return INIT_PARAMETERS_INCORRECT;
+   for(int k=0;k<7;k++)
+   { feeds[k].analytics.alignment=TrendAlignmentMode; feeds[k].entry_cutoff_minutes=FinalEntryCutoffNYMinutes; }
+   PrintFormat("A0 research inputs RR=%.8g spread_ratio=%.8g ATR_buffer=%.8g alignment=%d cutoff_NY_minutes=%d",
+      RewardToRisk,MaxSpreadToStopRatio,StopLossATRBuffer,(int)TrendAlignmentMode,FinalEntryCutoffNYMinutes);
    if(!Load() || !ea_risk.StartNew("A0-XM-ZAR",AccountInfoDouble(ACCOUNT_EQUITY)) || !EventSetTimer(1))
       return INIT_FAILED;
    Print("A0 classification=",ExploratoryMode ? "EXPLORATORY_UNVERIFIED" : "STRICT",
@@ -275,7 +288,7 @@
       (long)MathRound(SymbolInfoDouble(symbol,SYMBOL_VOLUME_MIN)/ea_owned[k].terms.volume_unit),1);
    if(cut>0)
    { CancelResidual(k,"ADVERSE_FILL_RISK"); ExitPosition(k,ticket,cut*ea_owned[k].terms.volume_unit,t,"ADVERSE_FILL_RISK"); return; }
-   double raw=fill+(ea_owned[k].buy?2:-2)*MathAbs(fill-sl);
+   double raw=fill+(ea_owned[k].buy?RewardToRisk:-RewardToRisk)*MathAbs(fill-sl);
    double target=(ea_owned[k].buy?MathCeil(raw/tick):MathFloor(raw/tick))*tick;
    if(MathAbs(tp-target)<=point*.1) return;
    if(MathAbs(tp-ea_owned[k].initial_tp)>point*.1) { Invalid("unexpected TP"); ExitPosition(k,ticket,lots,t,"TP_PROTECTION_FAULT"); return; }
@@ -329,7 +342,7 @@
       !OrderCalcMargin(side,symbol,1,entry,p.margin_per_lot)) { Print("A0 rejected ",symbol," VALUATION_OR_MARGIN_UNAVAILABLE"); return; }
    p.cash_per_price_unit_per_lot=-pnl/MathAbs(entry-stop*p.point);
    SnrSizedTrade sized;
-   if(!SnrSizePlan(p,sized)) { Print("A0 rejected ",symbol," ",sized.reason); return; }
+   if(!SnrSizePlan(p,sized,RewardToRisk,MaxSpreadToStopRatio,StopLossATRBuffer)) { Print("A0 rejected ",symbol," ",sized.reason); return; }
    MqlTradeRequest request={}; MqlTradeResult result={}; MqlTradeCheckResult check={};
    request.action=TRADE_ACTION_DEAL; request.symbol=symbol; request.magic=(ulong)Magic;
    request.type=side; request.volume=sized.lots; request.price=entry;
@@ -436,6 +449,9 @@
       {
          int k=decisions[i].rank;
          Print("A0 decision ",ea_pairs[k]," ",decisions[i].reason);
+         if(decisions[i].reason=="QUOTE_ORDER_UNKNOWN")
+            PrintFormat("A0 quote_order %s close_ms=%I64d tick_ms=%I64d receipt_ms=%I64d exact_close_proven=false",
+               ea_pairs[k],rows[k].close_ms,rows[k].tick_ms,rows[k].receipt_ms);
          if(decisions[i].reason=="OBSERVATION_ACCEPTED") Submit(k,quotes[k],sessions[k],(long)boundary);
       }
    pumping=false;
~~~~


### MQL5/Include/SnR/Analytics.mqh original f0fe11d0a1ee350bfafc031ac0722195b2d343887043e9d8b3526f17e1ee8acd

~~~~text
--- results/snapshots/A0-20261206-pre-research/MQL5/Include/SnR/Analytics.mqh
+++ MQL5/Include/SnR/Analytics.mqh
@@ -28,7 +28,8 @@
    }
 
 public:
-   CSnrAnalytics(void) { ready=false; }
+   SnrTrendAlignment alignment;
+   CSnrAnalytics(void) { ready=false; alignment=SNR_ALIGN_STRICT; }
    bool Init(const string pair,const datetime start,const double predecessor)
    {
       ready=false;
@@ -128,7 +129,7 @@
       if(!current.warm || !h4_close.warm || !h1_close.warm)
          decision.reason="WARMUP";
       else
-         SnrEvaluateSignal(h4_close.trend,h1_close.trend,bar,previous,opening,hourly,day,decision);
+         SnrEvaluateSignal(h4_close.trend,h1_close.trend,bar,previous,opening,hourly,day,decision,alignment);
       SnrH4Context(opening_h4,bar.close,decision);
       if(!hourly.Snapshot(opening) || !context.Snapshot(opening_h4))
       { decision.reason="SNAPSHOT_FAILED"; return false; }
~~~~


### MQL5/Include/SnR/Sessions.mqh original 48f625c84daf5e5258b6066bbc0009bed6de88d900a65d8bfc075874217991f5

~~~~text
--- results/snapshots/A0-20261206-pre-research/MQL5/Include/SnR/Sessions.mqh
+++ MQL5/Include/SnR/Sessions.mqh
@@ -24,18 +24,18 @@
 
 bool SnrSessionAt(const string symbol,const datetime utc,const SnrSessionDay &day,
                   const SnrOffsetInterval &london[],const SnrOffsetInterval &ny[],
-                  const SnrBrokerWindow &windows[],SnrSessionResult &out)
+                  const SnrBrokerWindow &windows[],SnrSessionResult &out,const int cutoff_minutes=960)
 {
    ZeroMemory(out);
    out.reason="UNVERIFIED_CALENDAR";
    datetime uk_local,ny_local;
-   if(StringLen(symbol)==0 || day.symbol!=symbol || day.ny_date<=0 || (long)day.ny_date%86400!=0 ||
+   if(cutoff_minutes<0 || cutoff_minutes>1005 || StringLen(symbol)==0 || day.symbol!=symbol || day.ny_date<=0 || (long)day.ny_date%86400!=0 ||
       day.ny_date>SNR_MAX_DATETIME-86400 ||
       SnrConvertTime(ny,utc,false,ny_local)!=SNR_TIME_OK ||
       SnrConvertTime(london,utc,false,uk_local)!=SNR_TIME_OK ||
       ny_local<day.ny_date || ny_local>=day.ny_date+86400) return false;
    datetime regular_cut,regular_flat;
-   if(SnrConvertTime(ny,day.ny_date+16*3600,true,regular_cut)!=SNR_TIME_OK ||
+   if(SnrConvertTime(ny,day.ny_date+cutoff_minutes*60,true,regular_cut)!=SNR_TIME_OK ||
       SnrConvertTime(ny,day.ny_date+16*3600+45*60,true,regular_flat)!=SNR_TIME_OK ||
       SnrConvertTime(ny,day.ny_date+17*3600,true,out.boundary_utc)!=SNR_TIME_OK) return false;
    int n=ArraySize(windows);
@@ -63,7 +63,7 @@
    else if(utc>=out.cutoff_utc) out.reason="ENTRY_CUTOFF";
    else if(!broker_open) out.reason="BROKER_CLOSED";
    else if(!(uk.day_of_week>=1 && uk.day_of_week<=5 && uk.hour>=8 && uk.hour<17) &&
-           !(us.hour>=8 && us.hour<16)) out.reason="OUTSIDE_SESSION";
+           !(us.hour>=8 && us.hour*60+us.min<cutoff_minutes)) out.reason="OUTSIDE_SESSION";
    else { out.eligible=true; out.reason="SESSION_OPEN"; }
    return true;
 }
~~~~


### MQL5/Include/SnR/SignalA0.mqh original c8dcc68f298f0ad0b15798c5d942d651ffb1995080a2354e600bf9b517ca7ddd

~~~~text
--- results/snapshots/A0-20261206-pre-research/MQL5/Include/SnR/SignalA0.mqh
+++ MQL5/Include/SnR/SignalA0.mqh
@@ -1,6 +1,16 @@
 #ifndef SNR_SIGNAL_A0_MQH
 #define SNR_SIGNAL_A0_MQH
 #include "Zones.mqh"
+
+enum SnrTrendAlignment { SNR_ALIGN_STRICT=0, SNR_ALIGN_H1_ONLY=1, SNR_ALIGN_H4_ONLY=2 };
+
+bool SnrAlignedDirection(SnrTrend h4,SnrTrend h1,SnrTrendAlignment mode,SnrTrend &direction)
+{
+   direction=mode==SNR_ALIGN_H4_ONLY ? h4 : h1;
+   return (mode==SNR_ALIGN_STRICT || mode==SNR_ALIGN_H1_ONLY || mode==SNR_ALIGN_H4_ONLY) &&
+      (mode!=SNR_ALIGN_STRICT || h4==h1) &&
+      (direction==SNR_TREND_BULL || direction==SNR_TREND_BEAR);
+}
 
 struct SnrSignal
 {
@@ -39,12 +49,14 @@
 // Rank using the frozen geometry before checking the winning version or lock.
 void SnrEvaluateSignal(const SnrTrend h4,const SnrTrend h1,const MqlRates &bar,
                        const double previous,const SnrZoneView &opening[],
-                       CSnrZoneBook &current,const long day,SnrSignal &decision)
+                       CSnrZoneBook &current,const long day,SnrSignal &decision,
+                       const SnrTrendAlignment mode=SNR_ALIGN_STRICT)
 {
    decision.selected=false;
-   if(h4!=h1 || (h1!=SNR_TREND_BULL && h1!=SNR_TREND_BEAR))
+   SnrTrend direction;
+   if(!SnrAlignedDirection(h4,h1,mode,direction))
    { decision.reason="TREND_UNALIGNED"; return; }
-   bool support=h1==SNR_TREND_BULL;
+   bool support=direction==SNR_TREND_BULL;
    int best=-1;
    double best_distance=0;
    for(int i=0;i<ArraySize(opening);i++)
~~~~


### MQL5/Include/SnR/Sizing.mqh original 49b95fabf6e67caaf98cab0354e30564539fdacd496d0bc411b96fb7f581529b

~~~~text
--- results/snapshots/A0-20261206-pre-research/MQL5/Include/SnR/Sizing.mqh
+++ MQL5/Include/SnR/Sizing.mqh
@@ -40,14 +40,14 @@
 }
 
 bool SnrTargetPoints(const bool buy,const double fill_points,const long stop_points,
-                     const long tick_points,long &target)
+                     const long tick_points,long &target,const double reward=2.0)
 {
    target=0;
-   if(!SnrPositive(fill_points) || fill_points>SNR_MAX_POINTS || tick_points<1 ||
+   if(!SnrPositive(reward) || !SnrPositive(fill_points) || fill_points>SNR_MAX_POINTS || tick_points<1 ||
       stop_points<1 || stop_points>SNR_MAX_POINTS || stop_points%tick_points!=0) return false;
    const double distance=buy ? fill_points-stop_points : stop_points-fill_points;
    if(distance<=0) return false;
-   return SnrOutwardPoints(fill_points+(buy ? 2.0 : -2.0)*distance,tick_points,buy,target);
+   return SnrOutwardPoints(fill_points+(buy ? reward : -reward)*distance,tick_points,buy,target);
 }
 
 double SnrLossAtVolume(const double loss_per_lot,const double lots,const SnrSizingInput &p)
@@ -55,11 +55,12 @@
    return loss_per_lot*lots+MathMax(p.minimum_commission,p.commission_per_lot*lots);
 }
 
-bool SnrSizePlan(const SnrSizingInput &p,SnrSizedTrade &out)
+bool SnrSizePlan(const SnrSizingInput &p,SnrSizedTrade &out,
+                 const double reward=2.0,const double spread_ratio=0.10,const double atr_buffer=0.50)
 {
    ZeroMemory(out);
    out.reason="INVALID_TERMS";
-   if(p.bid_points<1 || p.ask_points<p.bid_points || p.ask_points>SNR_MAX_POINTS ||
+   if(!SnrPositive(reward) || !SnrNonnegative(spread_ratio) || !SnrNonnegative(atr_buffer) || p.bid_points<1 || p.ask_points<p.bid_points || p.ask_points>SNR_MAX_POINTS ||
       p.tick_points<1 || p.tick_points>SNR_MAX_POINTS || p.bid_points%p.tick_points!=0 ||
       p.ask_points%p.tick_points!=0 || p.stops_level_points<0 ||
       !SnrPositive(p.zone_low_points) || !SnrPositive(p.zone_high_points) ||
@@ -74,14 +75,14 @@
    if((p.buy && entry<=p.zone_high_points) || (!p.buy && entry>=p.zone_low_points))
    { out.reason="ZONE_SIDE"; return false; }
    const long spread=p.ask_points-p.bid_points;
-   const double buffer=0.5*p.atr_points;
+   const double buffer=atr_buffer*p.atr_points;
    const double raw=p.buy ? p.zone_low_points-buffer : p.zone_high_points+buffer+spread;
    long stop,target;
    if(!SnrOutwardPoints(raw,p.tick_points,!p.buy,stop) ||
-      !SnrTargetPoints(p.buy,entry,stop,p.tick_points,target))
+      !SnrTargetPoints(p.buy,entry,stop,p.tick_points,target,reward))
    { out.reason="INVALID_BRACKET"; return false; }
    const long distance=p.buy ? entry-stop : stop-entry;
-   if(10*spread>distance) { out.reason="SPREAD_LIMIT"; return false; }
+   if(spread_ratio==0.10 ? 10*spread>distance : spread>spread_ratio*distance) { out.reason="SPREAD_LIMIT"; return false; }
    const long stop_clearance=p.buy ? p.bid_points-stop : stop-p.ask_points;
    const long tp_clearance=p.buy ? target-p.bid_points : p.ask_points-target;
    if(stop_clearance<=0 || tp_clearance<=0 || stop_clearance<p.stops_level_points ||
~~~~


### MQL5/Include/SnR/TesterFeed.mqh original 7c28efe405a751a48e14a46d80720cd0fc8a19fad3034e77a2a6cb72a4138377

~~~~text
--- results/snapshots/A0-20261206-pre-research/MQL5/Include/SnR/TesterFeed.mqh
+++ MQL5/Include/SnR/TesterFeed.mqh
@@ -41,6 +41,8 @@
    SnrTesterWindow windows[];
    SnrSignal signal;
    bool initialized;
+   int entry_cutoff_minutes;
+   CSnrTesterFeed(void) { initialized=false; entry_cutoff_minutes=960; }
    bool Init(const SnrOffsetInterval &offset[])
    {
       if(StringLen(mapped)==0 || !SymbolSelect(mapped,true)) return false;
@@ -85,7 +87,7 @@
          w[n].open_utc=windows[i].open; w[n].close_utc=windows[i].end;
          day.broker_close_utc=windows[i].end; day.entry_cutoff_utc=windows[i].cutoff;
       }
-      return SnrSessionAt(pair,utc,day,uk,ny,w,out);
+      return SnrSessionAt(pair,utc,day,uk,ny,w,out,entry_cutoff_minutes);
    }
    bool Advance(datetime utc,long day,const SnrOffsetInterval &offset[],string &why)
    {
~~~~


## A1-20261217-pre-isolation to working copy

Unified hunks use original line numbers. Unlisted files in this EA include tree have identical text after newline normalization.

### MQL5/Experts/SnR/SnR_A1.mq5 original 38ca340cccc82833023fbf5a6563886ee79299926cc65d7baec0a37a4f29d896

~~~~text
--- results/snapshots/A1-20261217-pre-isolation/MQL5/Experts/SnR/SnR_A1.mq5
+++ MQL5/Experts/SnR/SnR_A1.mq5
@@ -52,7 +52,7 @@
 void SnapshotInputs()
 {
    research.Meta("run",research.run);
-   research.Meta("ea","SnR_A1-0.8");
+   research.Meta("ea","SnR_A1-0.9");
    research.Meta("spec","A1-Part8");
    research.Meta("start_server",JI(TimeCurrent()));
    research.Meta("deposit",JN(initialBalance));
@@ -130,7 +130,7 @@
    }
    if(status==INIT_SUCCEEDED && ContextProfileFile!="")
    {
-      if(!A1LoadContext(ContextProfileFile,ExploratoryContextProfile,context,contextOffsets,LevelSource,reason)) status=INIT_FAILED;
+      if(!A1LoadContext(ContextProfileFile,ExploratoryContextProfile,context,contextOffsets,LevelSource,reason,CreateTesterRun)) status=INIT_FAILED;
       else
       {
          for(int i=0;i<7;i++)
@@ -139,6 +139,7 @@
             if(SnrConvertTime(contextOffsets,TimeCurrent(),true,firstUTC)!=SNR_TIME_OK)
             { reason="START_CLOCK"; status=INIT_FAILED; break; }
             context[i].testStart=firstUTC;
+            if(CreateTesterRun && !context[i].Preflight(firstUTC,contextOffsets,reason)) status=INIT_FAILED;
             string symbol=context[i].mapped;
             research.Meta("map."+context[i].pair,symbol);
             research.Meta("terms."+context[i].pair,JN(SymbolInfoDouble(symbol,SYMBOL_TRADE_TICK_SIZE))+"|"+
@@ -152,7 +153,7 @@
          { reason="SETUP_TIMER"; status=INIT_FAILED; }
          else if(TesterRunId!="" && !broker.Initialize(TesterRunId,CreateTesterRun,A1Magic,DeviationPoints,policy,ContextProfileFile))
          { reason="TESTER_RUN_OR_JOURNAL"; status=INIT_FAILED; }
-         else { contextActive=true; testerOrders=TesterRunId!=""; }
+         else { testerOrders=TesterRunId!=""; contextActive=!testerOrders || CreateTesterRun; }
       }
    }
    if(status!=INIT_SUCCEEDED) research.Error("INIT "+reason);
@@ -216,6 +217,7 @@
 }
 double OnTester()
 {
+   research.completed=true;
    research.Meta("equity_dd",JN(TesterStatistics(STAT_EQUITY_DD)));
    research.Meta("balance_dd",JN(TesterStatistics(STAT_BALANCE_DD)));
    research.Meta("tester_profit",JN(TesterStatistics(STAT_PROFIT)));
~~~~


### MQL5/Include/SnR/A1/Broker.mqh original f37dc33033e44751e5b7d60dc6c268b6b3e050a7f91d485158be9aef659d3794

~~~~text
--- results/snapshots/A1-20261217-pre-isolation/MQL5/Include/SnR/A1/Broker.mqh
+++ MQL5/Include/SnR/A1/Broker.mqh
@@ -549,7 +549,9 @@
    {
       if(feed.entry.state!=PRICED_INTENT) return;
       if(research.failed || fault || !risk.Ready() || StringLen(owned[k].id)>0 || PositionSelect(feed.mapped))
-      { Reject(feed,"RISK_OR_OWNERSHIP"); return; }
+      { Reject(feed,research.failed ? "CSV_WRITE" : fault ? "EXECUTION_HALTED" :
+         !risk.Ready() ? (risk.PeakLatched() ? "PEAK_BREAKER" : risk.DailyLatched() ? "DAILY_LOSS" : "RISK_NOT_READY") :
+         StringLen(owned[k].id)>0 ? "OWNED_SLOT" : "POSITION_EXISTS"); return; }
       SnrSessionResult session;
       datetime boundary;
       if(!feed.Session(now,session,boundary) || !session.eligible || now>feed.entry.selected.signal.m15.closed+60)
@@ -639,8 +641,14 @@
          AccountInfoString(ACCOUNT_SERVER)!="[REDACTED]" || AccountInfoString(ACCOUNT_CURRENCY)!="ZAR") return false;
       magic=owner; deviation=allowed; policy=settings;
       string error,manifest=SnrHash("A1/6/"+run+"/"+IntegerToString(owner)+"/"+profile);
-      if(FileIsExist("SnR-foundation-"+run+".bin")) create=false;
-      if(!journal.Open(run,manifest,create,error)) { research.Error("RISK_JOURNAL "+error); return false; }
+      string filename="SnR-foundation-"+run+".bin";
+      bool legacy=FileIsExist(filename);
+      bool persistent=FileIsExist("SnR_A1\\state\\"+filename,FILE_COMMON);
+      if(legacy && persistent) { research.Error("AMBIGUOUS_CHECKPOINT "+run); return false; }
+      if((legacy || persistent)==create)
+      { research.Error(create ? "TESTER_RUN_ID_COLLISION "+run : "RECOVERY_NOT_FOUND "+run); return false; }
+      research.Meta("checkpoint",legacy ? "agent/"+filename : "Common/Files/SnR_A1/state/"+filename);
+      if(!journal.Open(run,manifest,create,error,-1,!legacy)) { research.Error("RISK_JOURNAL "+error); return false; }
       if(create)
       {
          if(OrdersTotal() || PositionsTotal() || !risk.StartNew(run,AccountInfoDouble(ACCOUNT_EQUITY)) || !Save()) return false;
@@ -656,6 +664,11 @@
          // Recovery cannot confer new trading capacity without replaying the ownership and daily locks.
          Fault("RECOVERED_RUN_REQUIRES_RECONCILIATION");
       }
+      research.Meta("initial_peak",JN(risk.Peak()));
+      research.Meta("initial_peak_latch",JI(risk.PeakLatched()));
+      research.Meta("initial_daily_latch",JI(risk.DailyLatched()));
+      research.Meta("initial_slots",JI(risk.Slots()));
+      research.Meta("initial_reserved",JN(risk.ReservedRisk()));
       ready=true;
       return true;
    }
@@ -674,8 +687,18 @@
          lastUTC=now;
          bool overdue=false;
          for(int k=0;k<7;k++) if(StringLen(owned[k].id)>0 && now>=owned[k].flatten) overdue=true;
-         if(!risk.Observe((long)now*1000,(long)boundary*1000,AccountInfoDouble(ACCOUNT_EQUITY),true,
+         bool wasPeak=risk.PeakLatched(),wasDaily=risk.DailyLatched();
+         double observed=AccountInfoDouble(ACCOUNT_EQUITY);
+         if(!risk.Observe((long)now*1000,(long)boundary*1000,observed,true,
                           !PositionsTotal() && !OrdersTotal(),overdue,false)) Fault("EQUITY_OBSERVATION");
+         if((!wasPeak && risk.PeakLatched()) || (!wasDaily && risk.DailyLatched()))
+         {
+            string affected="";
+            for(int k=0;k<7;k++) if(StringLen(owned[k].id))
+               affected+=feeds[k].mapped+"/position="+JI(owned[k].position)+"/order="+JI(owned[k].order)+"|";
+            if(!wasPeak && risk.PeakLatched()) research.Capital(now,true,observed,risk.Peak(),.90*risk.Peak(),affected);
+            if(!wasDaily && risk.DailyLatched()) research.Capital(now,false,observed,risk.Peak(),.985*risk.DayReference(),affected);
+         }
          if(savedPeak!=risk.Peak() || savedDay!=risk.DayReference() ||
             savedDaily!=risk.DailyLatched() || savedBreaker!=risk.PeakLatched()) Save();
       }
~~~~


### MQL5/Include/SnR/A1/ContextFeed.mqh original f97b5c7707652d10f2b6f825d0e450d227462cdd9ad13d63e1926828206839c6

~~~~text
--- results/snapshots/A1-20261217-pre-isolation/MQL5/Include/SnR/A1/ContextFeed.mqh
+++ MQL5/Include/SnR/A1/ContextFeed.mqh
@@ -155,8 +155,12 @@
       A1Level active[];
       SnrSessionResult session;
       datetime day;
-      q.eligible=A1CalendarAt(pair,now,uk,ny,windows,session,day) && session.eligible && day==entry.selected.signal.day;
-      q.version_ok=levels.Active(active) && A1VersionActive(entry.selected,active);
+      bool calendar=A1CalendarAt(pair,now,uk,ny,windows,session,day);
+      q.eligible=calendar && session.eligible && day==entry.selected.signal.day;
+      bool listed=levels.Active(active);
+      q.version_ok=listed && A1VersionActive(entry.selected,active);
+      if(!q.eligible) q.gate=!calendar ? "CALENDAR_UNAVAILABLE" : !session.eligible ? "SESSION_"+session.reason : "SESSION_DAY_CHANGED";
+      else if(q.available && !q.version_ok) q.gate=listed ? "VERSION_INACTIVE" : "LEVEL_LOOKUP_FAILED";
       if(!entry.Price(q,freshness) && entry.state==ENTRY_IDLE)
       {
          entry.quote=q;
@@ -187,6 +191,71 @@
    CSnrTesterFrame frames[3];
    int seconds[3];
    CA1ContextFeed() { testStart=0; awaiting=false; ZeroMemory(trail); seconds[0]=900; seconds[1]=3600; seconds[2]=14400; seeded=false; levelsEnabled=false; patternsEnabled=false; setupsEnabled=false; }
+   // Keep the original profile for its first scoring year. Later years start
+   // at a common scheduled block, independent of cache availability.
+   datetime predecessor[3];
+   bool Prepare(datetime start,const SnrOffsetInterval &offset[],string &why)
+   {
+      datetime utc;
+      MqlDateTime year;
+      if(!TimeToStruct(start,year) || SnrConvertTime(offset,start,true,utc)!=SNR_TIME_OK)
+      { why="START_CLOCK"; return false; }
+      year.mon=1; year.day=1; year.hour=0; year.min=0; year.sec=0;
+      datetime earliest=StructToTime(year)-77*86400;
+      datetime origin=0;
+      for(int i=0;i<ArraySize(frames[2].bars);i++)
+         if((!i || frames[2].bars[i].verified_gap_before) && frames[2].bars[i].open_utc>=earliest)
+         { origin=frames[2].bars[i].open_utc; break; }
+      if(!origin || origin>=utc) { why="NO_SCHEDULED_WARMUP"; return false; }
+      for(int f=0;f<3;f++)
+      {
+         int i=0,n=ArraySize(frames[f].bars);
+         while(i<n && frames[f].bars[i].open_utc<origin) i++;
+         predecessor[f]=0;
+         if(i>0 && SnrConvertTime(offset,frames[f].bars[i-1].open_utc,false,predecessor[f])!=SNR_TIME_OK)
+         { why="PREDECESSOR_CLOCK"; return false; }
+         if(i==n || frames[f].bars[i].open_utc!=origin ||
+            (i>0 && !ArrayRemove(frames[f].bars,0,i))) { why="ORIGIN_MISMATCH"; return false; }
+         frames[f].bars[0].verified_gap_before=false;
+      }
+      return true;
+   }
+   bool Preflight(datetime utc,const SnrOffsetInterval &offset[],string &why)
+   {
+      ENUM_TIMEFRAMES tf[3]={PERIOD_M15,PERIOD_H1,PERIOD_H4};
+      datetime origin=frames[0].bars[0].open_utc,server;
+      if(SnrConvertTime(offset,origin,false,server)!=SNR_TIME_OK) { why="ORIGIN_CLOCK"; return false; }
+      research.Meta("origin_utc."+pair,JI(origin));
+      bool ok=true;
+      for(int f=0;f<3;f++)
+      {
+         int count=0,n=ArraySize(frames[f].bars);
+         while(count<n && frames[f].bars[count].open_utc+seconds[f]<=utc) count++;
+         string key=pair+"."+EnumToString(tf[f]),issue="";
+         research.Meta("warmup."+key,JI(count));
+         int shift=iBarShift(mapped,tf[f],server,true);
+         MqlRates history[];
+         if(shift<0 || iTime(mapped,tf[f],shift)!=server) issue="MISSING_ORIGIN";
+         else if((predecessor[f]>0 && iTime(mapped,tf[f],shift+1)!=predecessor[f]) ||
+                 iTime(mapped,tf[f],shift+1)<=0 || iTime(mapped,tf[f],shift+1)>=server ||
+                 !SnrPositive(iClose(mapped,tf[f],shift+1))) issue="MISSING_PREDECESSOR";
+         else if(count<100 || count==n || n<251) issue="INSUFFICIENT_WARMUP_OR_COVERAGE";
+         else for(int j=0;j<count;j+=512)
+            if(!frames[f].data.ReadClosed(j,MathMin(512,count-j),utc,history,issue))
+            { issue="WARMUP_"+issue+" at="+JI(frames[f].bars[j].open_utc); break; }
+         if(!StringLen(issue) && count<251)
+         {
+            research.Meta("admission_after_utc."+key,JI(frames[f].bars[250].open_utc+seconds[f]));
+            Print("A1 WARMUP ",key," ",count,"/251 closed bars, entries remain gated");
+         }
+         if(StringLen(issue))
+         {
+            research.Error(key+" "+issue+" origin_server="+JI(server)+" bars="+JI(count));
+            why="HISTORY_PREFLIGHT"; ok=false;
+         }
+      }
+      return ok;
+   }
    bool Init(const SnrOffsetInterval &offset[],string &why)
    {
       ENUM_TIMEFRAMES tf[3]={PERIOD_M15,PERIOD_H1,PERIOD_H4};
@@ -293,7 +362,7 @@
    out=StringToDouble(value);
    return digit && SnrNonnegative(out);
 }
-bool A1LoadContext(string file,bool exploratory,CA1ContextFeed &feeds[],SnrOffsetInterval &offset[],A1LevelSource source,string &why)
+bool A1LoadContext(string file,bool exploratory,CA1ContextFeed &feeds[],SnrOffsetInterval &offset[],A1LevelSource source,string &why,bool prepare=false)
 {
    SnrOffsetInterval uk[],ny[];
    string pairs[7]={"EURUSD","GBPUSD","USDJPY","USDCHF","USDCAD","AUDUSD","NZDUSD"};
@@ -359,6 +428,7 @@
    {
       for(int j=0;j<i;j++) if(feeds[i].mapped==feeds[j].mapped) { why="DUPLICATE_SYMBOL"; return false; }
       if(!feeds[i].Configure(source,uk,ny)) { why="LEVEL_CALENDAR"; return false; }
+      if(prepare && !feeds[i].Prepare(TimeCurrent(),offset,why)) { why=pairs[i]+" "+why; return false; }
       if(!feeds[i].Init(offset,why)) return false;
    }
    return true;
~~~~


### MQL5/Include/SnR/A1/Entry.mqh original f9c70804cec6cb6559e363c102aa229f677652b052a7f771686e2ccc782c94a5

~~~~text
--- results/snapshots/A1-20261217-pre-isolation/MQL5/Include/SnR/A1/Entry.mqh
+++ MQL5/Include/SnR/A1/Entry.mqh
@@ -10,6 +10,7 @@
    double bid,ask,point,tick;
    long stops,freeze;
    bool eligible,available,version_ok;
+   string gate;
 };
 struct A1DailyFill { string lineage; datetime day; };
 
@@ -59,7 +60,7 @@
       if(freshness<=0 || q.tick_ms>q.receipt_ms+999 || q.receipt_ms-q.tick_ms>freshness ||
          q.tick_ms>close+60000 || q.tick_ms>=(long)selected.signal.cutoff*1000)
          return Reject("STALE_OR_UNVERIFIED_QUOTE");
-      if(!q.eligible || !q.available || !q.version_ok) return Reject("EXECUTION_GATE");
+      if(!q.eligible || !q.available || !q.version_ok) return Reject(StringLen(q.gate) ? q.gate : !q.eligible ? "SESSION_INELIGIBLE" : !q.available ? "QUOTE_UNAVAILABLE" : "VERSION_INACTIVE");
       if(!SnrPositive(q.bid) || !SnrPositive(q.ask) || q.ask<q.bid ||
          !SnrPositive(q.tick) || !SnrPositive(q.point) || q.stops<0 || q.freeze<0) return Reject("INVALID_QUOTE");
       bool buy=selected.direction>0;
~~~~


### MQL5/Include/SnR/A1/Lifecycle.mqh original a0559ae25d1f49aa576de66af9f61f98f8b0a526184e9826e5755dd0eb32a977

~~~~text
--- results/snapshots/A1-20261217-pre-isolation/MQL5/Include/SnR/A1/Lifecycle.mqh
+++ MQL5/Include/SnR/A1/Lifecycle.mqh
@@ -14,11 +14,11 @@
       if(n<0 || GetLastError()!=0) { ZeroMemory(path); return false; }
       for(int i=0;i<n;i++) path.Observe(first,end,ticks[i],side,fill,risk);
    }
-   return path.samples>0;
+   return true;
 }
 struct A1Record
 {
-   string sid,request;
+   string sid,request,confirmedAligned;
    A1Life life;
    int mask,aligned,dev,conf;
    long announced;
@@ -45,7 +45,7 @@
             c.signal.m15.closed=utc;
             A1PatternGate(c,patterns,feed.setups.Filter(),feed.setups.Tolerance());
          }
-         mask=c.mask; aligned=c.alignedMask; dev=c.developing; conf=c.confirmedMask;
+         confirmedAligned=c.confirmedAligned; mask=c.mask; aligned=c.alignedMask; dev=c.developing; conf=c.confirmedMask;
       }
       if(ledger.FilledUnits()>announced)
       {
@@ -63,7 +63,7 @@
       life.gross=0; life.commission=0; life.swap=0; life.partLots=0; life.part=0;
       long begin=0,end=0;
       ulong lastOrder=0;
-      double closedLots=0;
+      double closedLots=0,exitPrice=0;
       for(int i=0;i<HistoryDealsTotal();i++)
       {
          ulong d=HistoryDealGetTicket(i);
@@ -78,7 +78,7 @@
             if(!begin) begin=ms;
             continue;
          }
-         end=ms;
+         end=ms; exitPrice=HistoryDealGetDouble(d,DEAL_PRICE);
          lastOrder=(ulong)HistoryDealGetInteger(d,DEAL_ORDER);
          double lots=HistoryDealGetDouble(d,DEAL_VOLUME);
          bool partial=lastOrder==partialOrder || HistoryDealGetString(d,DEAL_COMMENT)=="A1partial";
@@ -93,9 +93,11 @@
       if(!begin || end<begin || SnrConvertTime(offset,(datetime)(end/1000),true,utc)!=SNR_TIME_OK) return false;
       life.last=(long)utc*1000+end%1000;
       A1Candidate c=feed.entry.selected;
-      c.mask=mask; c.alignedMask=aligned; c.developing=dev; c.confirmedMask=conf;
+      c.confirmedAligned=confirmedAligned; c.mask=mask; c.alignedMask=aligned; c.developing=dev; c.confirmedMask=conf;
       double fill=ledger.VWAP()*p.point,pr=MathAbs(fill-p.terms.stop_points*p.point);
-      if(!A1Path(feed.mapped,begin,end,c.direction,fill,pr,life.path)) research.Count("path.unavailable");
+      if(A1Path(feed.mapped,begin,end,c.direction,fill,pr,life.path) && SnrPositive(exitPrice))
+         life.path.Exit(begin,end,exitPrice,c.direction,fill,pr);
+      else { ZeroMemory(life.path); research.Count("path.unavailable"); }
       life.fillSpread=life.path.samples ? life.path.firstSpread : -1;
       long tp=0;
       if(!A1FillTarget(p,ledger.VWAP(),tp)) research.Error("FINAL_TARGET "+sid);
~~~~


### MQL5/Include/SnR/A1/Research.mqh original 088f66f74d8f8fdec12462e79a3f3acd7e0c6c253fd29565bd2927431301dd15

~~~~text
--- results/snapshots/A1-20261217-pre-isolation/MQL5/Include/SnR/A1/Research.mqh
+++ MQL5/Include/SnR/A1/Research.mqh
@@ -14,6 +14,13 @@
 string JMasks(const A1Candidate &c)
 {
    return JI(c.mask)+","+JI(c.alignedMask)+","+JI(c.developing)+","+JI(c.confirmedMask);
+}
+string JContext(const A1Candidate &c)
+{
+   A1Direction d=c.signal.h4.swing;
+   string tag=d==A1_UNKNOWN ? "UNKNOWN" : d==A1_NEUTRAL ? "NEUTRAL" :
+      ((d==A1_BULLISH)==(c.direction>0) ? "ALIGNED" : "OPPOSED");
+   return tag+","+JQ(c.confirmedAligned)+","+(c.family==BREAKOUT_RETEST ? EnumToString(c.breakoutContext.regime) : "");
 }
 struct A1Excursion
 {
@@ -33,6 +40,16 @@
       double levels[5]={.5,1,1.5,2,3};
       for(int i=0;i<5;i++) if(!hits[i] && r+1e-10>=levels[i]) hits[i]=q.time_msc;
    }
+   // Use the actual exit deal as the sole executable observation at the
+   // terminal millisecond. A tick range at that time can include later quotes.
+   void Exit(long first,long last,double price,int side,double fill,double risk)
+   {
+      if(last<first || !SnrPositive(price)) return;
+      MqlTick q={}; q.bid=price; q.ask=price; q.time_msc=last;
+      bool empty=samples==0;
+      Observe(first,last+1,q,side,fill,risk);
+      if(empty) firstSpread=-1;
+   }
    string Fields()
    {
       string s=samples ? JN(mfe)+","+JN(mae) : ",";
@@ -49,12 +66,12 @@
    bool trail;
    A1Excursion path;
 };
-enum A1File { J_META,J_TRADES,J_COUNTS,J_ERRORS,J_DEALS,J_SIGNALS,J_EVENTS,J_DEBUG };
+enum A1File { J_META,J_TRADES,J_COUNTS,J_ERRORS,J_DEALS,J_SIGNALS,J_EVENTS,J_DEBUG,J_CAPITAL };
 class CA1Research
 {
 private:
-   int h[8],location;
-   string buf[8],keys[];
+   int h[9],location;
+   string buf[9],keys[];
    long counts[];
    A1JournalLevel mode;
    bool active,invalid;
@@ -96,9 +113,11 @@
    }
 public:
    string run,dir;
-   bool failed;
+   bool failed,completed;
+   datetime peakStop;
+   int dailyStops;
    long now;
-   CA1Research() { active=false; failed=false; invalid=false; candidates=0; trades=0; admitted=0; net=0; now=0; ArrayInitialize(h,INVALID_HANDLE); }
+   CA1Research() { completed=false; peakStop=0; dailyStops=0; active=false; failed=false; invalid=false; candidates=0; trades=0; admitted=0; net=0; now=0; ArrayInitialize(h,INVALID_HANDLE); }
    bool Open(string id,A1JournalLevel level)
    {
       mode=level; location=MQLInfoInteger(MQL_TESTER) ? FILE_COMMON : 0;
@@ -109,17 +128,18 @@
       active=true;
       Print("A1 CSV ",dir);
       return StartFile(J_META,"run","key,value") &&
-         StartFile(J_TRADES,"trades","run,sid,tid,order,pair,dir,setup,sub,in_ms,out_ms,session,reg,mask,aligned,dev,conf,src,lineage,age,bounces,fill,sl,tp,lots,risk,pr,spread,rr,gross,commission,swap,net,r,mfe,mae,t05,t1,t15,t2,t3,part_net,part_lots,exit,hold_s,left_min,model,target,trail,cut_min,fill_spread") &&
+         StartFile(J_TRADES,"trades","run,sid,tid,order,pair,dir,setup,sub,in_ms,out_ms,session,reg,mask,aligned,dev,conf,src,lineage,age,bounces,fill,sl,tp,lots,risk,pr,spread,rr,gross,commission,swap,net,r,mfe,mae,t05,t1,t15,t2,t3,part_net,part_lots,exit,hold_s,left_min,model,target,trail,cut_min,fill_spread,h4_alignment,confirmed_aligned,pre_break_regime") &&
+         StartFile(J_CAPITAL,"capital","utc,reason,equity,peak,threshold,affected") &&
          StartFile(J_COUNTS,"counts","reason,n") && StartFile(J_ERRORS,"errors","utc,reason") &&
          StartFile(J_DEALS,"deals","run,deal,tid,order,symbol,side,leg,lots,price,gross,commission,swap,server_ms") &&
          (mode==A1_JOURNAL_SUMMARY ||
-         (StartFile(J_SIGNALS,"signals","run,sid,utc,pair,dir,setup,sub,session,left_min,h4_s,h4_ema,h4_regdir,h1_s,h1_ema,h1_regdir,reg,adx,atr_ratio,atr15,src,tf,lineage,ver,lo,hi,age,bounces,visits,compression,opp,o,h,l,c,mask,aligned,dev,conf,mode,entry,inv,sl,tp,spread,ratio,outcome,reason,suppressed,order") &&
+         (StartFile(J_SIGNALS,"signals","run,sid,utc,pair,dir,setup,sub,session,left_min,h4_s,h4_ema,h4_regdir,h1_s,h1_ema,h1_regdir,reg,adx,atr_ratio,atr15,src,tf,lineage,ver,lo,hi,age,bounces,visits,compression,opp,o,h,l,c,mask,aligned,dev,conf,mode,entry,inv,sl,tp,spread,ratio,outcome,reason,suppressed,order,h4_alignment,confirmed_aligned,pre_break_regime,phase") &&
           StartFile(J_EVENTS,"management","run,sid,tid,utc,event,old,new,lots,reason,code,order"))) &&
          (mode!=A1_JOURNAL_DEBUG || StartFile(J_DEBUG,"debug","utc,sid,detail"));
    }
    void Checkpoint()
    {
-      for(int i=0;i<8;i++) if(h[i]!=INVALID_HANDLE) Flush(i);
+      for(int i=0;i<9;i++) if(h[i]!=INVALID_HANDLE) Flush(i);
    }
    void Meta(string key,string value) { Row(J_META,key+","+JQ(value)); }
    void Count(string key)
@@ -146,11 +166,19 @@
       Count("event."+action);
       if(mode!=A1_JOURNAL_SUMMARY) Row(J_EVENTS,run+","+sid+","+(tid ? JI(tid) : "")+","+JI(stamp ? stamp : now)+","+action+","+oldValue+","+newValue+","+JP(lots)+","+JQ(reason)+","+JI(code)+","+(order ? JI(order) : ""));
    }
+   void Capital(datetime stamp,bool peak,double equity,double high,double limit,string affected)
+   {
+      if(peak) peakStop=stamp; else dailyStops++;
+      Row(J_CAPITAL,JI(stamp)+","+(peak ? "PEAK_BREAKER" : "DAILY_LOSS")+","+JN(equity)+","+
+          JN(high)+","+JN(limit)+","+JQ(affected),true);
+   }
    void Signal(const A1Candidate &c,A1EntryMode style,string session,string left,string suppressed,
                string outcome,string reason,double price,double spread,double stop,double target,ulong order)
    {
       if(!active) return;
       candidates++;
+      string phase=peakStop && c.signal.m15.closed>=peakStop ? "POST_PEAK" : "PRE_PEAK";
+      Count("candidates."+phase+"."+EnumToString(c.family));
       if(outcome=="ADMITTED") admitted++;
       Count(outcome+"."+reason);
       if(mode==A1_JOURNAL_SUMMARY) return;
@@ -165,7 +193,7 @@
          JI(z.version)+","+JN(z.lower)+","+JN(z.upper)+","+JI(z.age)+","+JI(z.bounces)+","+JI(z.visits)+","+JN(z.compression)+","+JN(z.opposing_distance)+","+
          JN(f.bar.open)+","+JN(f.bar.high)+","+JN(f.bar.low)+","+JN(f.bar.close)+","+JMasks(c)+","+EnumToString(style)+","+
          JP(price)+","+JN(c.invalidation)+","+JP(stop)+","+JP(target)+","+(spread>=0 ? JN(spread) : "")+","+ratio+","+
-         outcome+","+JQ(reason)+","+suppressed+","+(order ? JI(order) : ""));
+         outcome+","+JQ(reason)+","+suppressed+","+(order ? JI(order) : "")+","+JContext(c)+","+phase);
       Debug(c.id,c.patterns+" break="+c.breakPatterns+" prior_regime="+EnumToString(c.breakoutContext.regime));
    }
    void Trade(const A1Candidate &c,const A1Plan &p,const A1Life &life,ulong tid,ulong order,
@@ -183,7 +211,7 @@
          JN(life.part)+","+JN(life.partLots)+","+life.exitWhy+","+JN((life.last-life.first)/1000.0)+","+JI(life.remaining)+","+
          EnumToString(p.model)+","+EnumToString(p.policy.target)+","+JI(life.trail)+","+
          (c.signal.cutoff ? JI(((long)c.signal.cutoff*1000-life.first)/60000) : "")+","+(life.fillSpread>=0 ? JN(life.fillSpread) : "");
-      Row(J_TRADES,row,true);
+      Row(J_TRADES,row+","+JContext(c),true);
       Checkpoint();
       if(failed) Error("TRADE_WRITE_FAILED "+row);
       trades++; net+=cash;
@@ -221,11 +249,16 @@
    {
       if(!active) return;
       for(int i=0;i<ArraySize(keys);i++) Row(J_COUNTS,JQ(keys[i])+","+JI(counts[i]));
-      for(int i=1;i<8;i++) if(h[i]!=INVALID_HANDLE) Flush(i);
+      for(int i=1;i<9;i++) if(h[i]!=INVALID_HANDLE) Flush(i);
       Meta("candidates",JI(candidates)); Meta("admitted",JI(admitted)); Meta("trades",JI(trades));
+      if(!completed) invalid=true;
+      Meta("peak_shutdown_utc",peakStop ? JI(peakStop) : "");
+      Meta("daily_shutdowns",JI(dailyStops));
+      Meta("status",invalid || failed ? "INVALID" : peakStop ? "COMPLETED_PEAK_BREAKER" :
+           dailyStops ? "COMPLETED_DAILY_PROTECTION" : "COMPLETED");
       Meta("valid",invalid || failed ? "false" : "true");
       Flush(J_META);
-      for(int i=0;i<8;i++) if(h[i]!=INVALID_HANDLE) FileClose(h[i]);
+      for(int i=0;i<9;i++) if(h[i]!=INVALID_HANDLE) FileClose(h[i]);
       active=false;
    }
 };
~~~~


### MQL5/Include/SnR/A1/SetupFeed.mqh original d4f0b0a6a37ce77cfa091312807bc5c6485d2adee422635abb8f978124907503

~~~~text
--- results/snapshots/A1-20261217-pre-isolation/MQL5/Include/SnR/A1/SetupFeed.mqh
+++ MQL5/Include/SnR/A1/SetupFeed.mqh
@@ -65,16 +65,21 @@
    q.receipt_ms=(long)now*1000;
    q.bid=tick.bid; q.ask=tick.ask;
    long trade,orders;
-   q.available=tick.time_msc==latest.time_msc && tick.bid==latest.bid && tick.ask==latest.ask &&
-      !PositionSelect(mapped) && SymbolInfoDouble(mapped,SYMBOL_POINT,q.point) &&
-      SymbolInfoDouble(mapped,SYMBOL_TRADE_TICK_SIZE,q.tick) &&
-      SymbolInfoInteger(mapped,SYMBOL_TRADE_STOPS_LEVEL,q.stops) &&
-      SymbolInfoInteger(mapped,SYMBOL_TRADE_FREEZE_LEVEL,q.freeze) &&
-      SymbolInfoInteger(mapped,SYMBOL_TRADE_MODE,trade) && SymbolInfoInteger(mapped,SYMBOL_ORDER_MODE,orders) &&
-      (trade==SYMBOL_TRADE_MODE_FULL || trade==(entry.selected.direction>0 ? SYMBOL_TRADE_MODE_LONGONLY : SYMBOL_TRADE_MODE_SHORTONLY)) &&
-      (orders & (entry.mode==A1_STOP_CONFIRMATION ? SYMBOL_ORDER_STOP : SYMBOL_ORDER_MARKET))!=0;
-   for(int i=OrdersTotal()-1;i>=0;i--)
-      if(!OrderGetTicket(i) || OrderGetString(ORDER_SYMBOL)==mapped) q.available=false;
+   q.gate="";
+   if(tick.time_msc!=latest.time_msc || tick.bid!=latest.bid || tick.ask!=latest.ask) q.gate="FIRST_QUOTE_SUPERSEDED";
+   else if(PositionSelect(mapped)) q.gate="POSITION_EXISTS";
+   else if(!SymbolInfoDouble(mapped,SYMBOL_POINT,q.point)) q.gate="POINT_UNAVAILABLE";
+   else if(!SymbolInfoDouble(mapped,SYMBOL_TRADE_TICK_SIZE,q.tick)) q.gate="TICK_SIZE_UNAVAILABLE";
+   else if(!SymbolInfoInteger(mapped,SYMBOL_TRADE_STOPS_LEVEL,q.stops)) q.gate="STOPS_UNAVAILABLE";
+   else if(!SymbolInfoInteger(mapped,SYMBOL_TRADE_FREEZE_LEVEL,q.freeze)) q.gate="FREEZE_UNAVAILABLE";
+   else if(!SymbolInfoInteger(mapped,SYMBOL_TRADE_MODE,trade)) q.gate="TRADE_MODE_UNAVAILABLE";
+   else if(!SymbolInfoInteger(mapped,SYMBOL_ORDER_MODE,orders)) q.gate="ORDER_MODE_UNAVAILABLE";
+   else if(trade!=SYMBOL_TRADE_MODE_FULL && trade!=(entry.selected.direction>0 ? SYMBOL_TRADE_MODE_LONGONLY : SYMBOL_TRADE_MODE_SHORTONLY)) q.gate="SIDE_DISABLED";
+   else if((orders & (entry.mode==A1_STOP_CONFIRMATION ? SYMBOL_ORDER_STOP : SYMBOL_ORDER_MARKET))==0) q.gate="ORDER_TYPE_DISABLED";
+   for(int i=OrdersTotal()-1;i>=0 && !StringLen(q.gate);i--)
+      if(!OrderGetTicket(i)) q.gate="ORDER_LOOKUP_FAILED";
+      else if(OrderGetString(ORDER_SYMBOL)==mapped) q.gate="ORDER_EXISTS";
+   q.available=!StringLen(q.gate);
    return true;
 }
 #endif
~~~~


### MQL5/Include/SnR/A1/Setups.mqh original f747e6b16a6be645ada6ef96744ea90cda510edc33a581df5b90dab855ec17c6

~~~~text
--- results/snapshots/A1-20261217-pre-isolation/MQL5/Include/SnR/A1/Setups.mqh
+++ MQL5/Include/SnR/A1/Setups.mqh
@@ -14,7 +14,7 @@
 };
 struct A1Candidate
 {
-   string id,lineage,classification,patterns,breakPatterns,reason;
+   string id,lineage,classification,patterns,breakPatterns,reason,confirmedAligned;
    A1SetupFamily family;
    int direction;
    A1Level zone,originOpposite;
@@ -64,7 +64,7 @@
 bool A1PatternGate(A1Candidate &c,const A1Pattern &patterns[],A1PatternFilter mode,double tolerance)
 {
    c.mask=0; c.alignedMask=0; c.developing=0; c.confirmedMask=0;
-   c.patterns=""; c.geometric=false; c.candle=false;
+   c.confirmedAligned=""; c.patterns=""; c.geometric=false; c.candle=false;
    for(int i=0;i<ArraySize(patterns);i++)
    {
       A1Pattern p=patterns[i];
@@ -95,6 +95,15 @@
          if(mode!=A1_PATTERN_CANDLE_ONLY && ((c.family==REVERSAL && p.family==P6_INSIDE) ||
             (c.family==BREAKOUT_RETEST && p.family==P5_CANDLE))) continue;
          c.candle=true;
+      }
+      if(p.state==CONFIRMED || p.state==BROKEN_OUT)
+      {
+         string subtype=EnumToString(p.family);
+         if(p.family==P1_DOUBLE) subtype=p.direction>0 ? "BOTTOM" : "TOP";
+         if(p.pin) subtype+="/PIN";
+         if(p.engulf) subtype+="/ENGULF";
+         if(p.big_shadow) subtype+="/BIG_SHADOW";
+         c.confirmedAligned+=p.id+"="+subtype+"|";
       }
       c.alignedMask|=bit;
       c.patterns+=p.id;
~~~~


### MQL5/Include/SnR/Journal.mqh original 851e58524254b306733ef51e39385c7e612168911f10d5c23e0c33986ceda318

~~~~text
--- results/snapshots/A1-20261217-pre-isolation/MQL5/Include/SnR/Journal.mqh
+++ MQL5/Include/SnR/Journal.mqh
@@ -113,16 +113,25 @@
    // create_new must be chosen explicitly. A failed recovery never initializes
    // an empty run. Keep the run path stable across manifest changes.
    bool Open(const string run_id,const string manifest_hash,const bool create_new,string &error,
-             const long confirmed_high_water=-1)
+             const long confirmed_high_water=-1,const bool a1_tester=false)
    {
       error="";
       if(file!=INVALID_HANDLE || !SnrId(run_id) || !SnrDigest(manifest_hash) ||
          confirmed_high_water < -1 || (create_new && confirmed_high_water>=0))
       { error="Invalid open parameters or journal already open"; return false; }
       string path="SnR-foundation-"+run_id+".bin";
-      bool exists=FileIsExist(path);
+      // A1 tester agents may discard local files at process shutdown.
+      // All existing callers retain the original local path and access flags.
+      int location=0;
+      if(a1_tester)
+      {
+         if(!MQLInfoInteger(MQL_TESTER)) { error="Tester storage only"; return false; }
+         path="SnR_A1\\state\\"+path;
+         location=FILE_COMMON;
+      }
+      bool exists=FileIsExist(path,location);
       if(exists==create_new) { error="Unexpected journal existence"; return false; }
-      file=FileOpen(path,FILE_BIN|FILE_READ|FILE_WRITE);
+      file=FileOpen(path,FILE_BIN|FILE_READ|FILE_WRITE|location);
       if(file==INVALID_HANDLE) { error="Exclusive journal open failed"; return false; }
       identity=manifest_hash;
       last=-1;
~~~~


## Working A0 to working A1 entry point

~~~~text
--- MQL5/Experts/SnR/SnR_A0.mq5
+++ MQL5/Experts/SnR/SnR_A1.mq5
@@ -1,482 +1,237 @@
 #property strict
-#include <SnR/TesterFeed.mqh>
-#include <SnR/Risk.mqh>
-#include <SnR/Execution.mqh>
-#include <SnR/Admission.mqh>
-#include <SnR/Exploratory.mqh>
-input double RewardToRisk=2.0;
+#include <SnR/A1/Foundation.mqh>
+
+#include <SnR/A1/Broker.mqh>
+
+input string ContextProfileFile=""; // Common Files dated calendar/bar profile
+input bool ExploratoryContextProfile=false;
+input double SwingReversalATR=1.0;
+input double CompressionATRRatio=0.80;
+input double TrendADX=25;
+input double RangeADX=20;
+input double EMASlopeThreshold=0.05;
+CA1ContextFeed context[7];
+SnrOffsetInterval contextOffsets[];
+A1Thresholds thresholds;
+bool contextActive=false;
+
+input bool DetectDoubleTurns=true;
+input bool DetectTriangles=true;
+input bool DetectFlags=true;
+input bool DetectWedges=true;
+input bool DetectCandles=true;
+input bool DetectInsideBars=true;
+input double PatternProximityM15ATR=0.50;
+
+input long FreshnessMs=-1; // Supply verified broker quote age for entry pricing
+input bool ReversalSetup=false;
+input bool BreakoutRetestSetup=false;
+input bool TrendContinuationSetup=false;
+input A1LevelSource LevelSource=A1_LEVEL_SWING;
+input A1RegimeFilter RegimeFilterMode=A1_REGIME_SETUP_SPECIFIC;
+input A1PatternFilter PatternFilterMode=A1_PATTERN_OFF;
+input A1EntryMode EntryMode=A1_MARKET_CONFIRMATION;
+input double StopLossATRBuffer=0.50;
 input double MaxSpreadToStopRatio=0.10;
-input double StopLossATRBuffer=0.50;
-input SnrTrendAlignment TrendAlignmentMode=SNR_ALIGN_STRICT;
-input int FinalEntryCutoffNYMinutes=960; // minutes after NY midnight; capped by mandatory flatten
-input bool ExploratoryMode=false;
-input string ProfileFile="SnR_XM_ZAR.tsv";
-input long Magic=511502;
-input long FreshnessMs=-1;
-input int DeviationPoints=-1;
-input datetime ScoreFromUTC=0;
-input datetime EndUTC=0; // exclusive; schedule includes the final flatten
-const string ea_pairs[7]={"EURUSD","GBPUSD","USDJPY","USDCHF","USDCAD","AUDUSD","NZDUSD"};
-CSnrTesterFeed feeds[7];
-CSnrClosure closures[7];
-CSnrPortfolioRisk ea_risk;
-CSnrAdmission admission;
-SnrOffsetInterval ea_server[],ea_london[],ea_ny[];
-struct Tracked
-{
-   string id,lineage,exit_reason;
-   SnrExecTerms terms;
-   double admission_cap;
-   datetime boundary;
-   bool buy,uncertain;
-   ulong order,position_id,exit_order;
-   datetime flatten;
-   long day;
-   double stop,initial_tp,requested,risk_per_lot,filled;
-   int amend_attempts;
-   long mismatch_ms;
-};
-Tracked ea_owned[7];
-long prior_tick[7];
-bool fault=false,valid=true;
-bool finalizing=false,drift_logged=false;
-int completed=0;
-double net_cash=0;
-void Invalid(const string reason)
-{
-   if(valid) Print("A0 INVALID: ",reason);
-   valid=false; fault=true;
-}
-int Rank(string symbol)
-{ for(int i=0;i<7;i++) if(symbol==ea_pairs[i]) return i; return -1; }
-bool Offset(SnrOffsetInterval &rows[],datetime a,datetime b,int seconds)
-{
-   int n=ArraySize(rows); if(ArrayResize(rows,n+1)!=n+1) return false;
-   rows[n].from_utc=a; rows[n].until_utc=b; rows[n].offset_seconds=seconds; return true;
-}
-bool Load()
-{
-   int f=FileOpen(ProfileFile,FILE_COMMON|FILE_READ|FILE_TXT|FILE_ANSI,0,CP_UTF8);
-   if(f==INVALID_HANDLE) { Print("Missing tester profile: ",ProfileFile); return false; }
-   bool ok=true,exploratory_profile=false;
-   while(ok && !FileIsEnding(f))
-   {
-      string line=FileReadString(f),x[];
-      if(StringLen(line)==0 || StringSubstr(line,0,1)=="#") continue;
-      int n=StringSplit(line,'\t',x);
-      if(n<2) { ok=false; break; }
-      int k=Rank(x[1]);
-      if(x[0]=="X" && n==2 && x[1]=="EXPLORATORY_UNVERIFIED_V1" && !exploratory_profile)
-      { exploratory_profile=true; ok=ExploratoryMode && MQLInfoInteger(MQL_TESTER); }
-      else if(x[0]=="O" && n==7 && SnrCalendarReference(x[6],ExploratoryMode,MQLInfoInteger(MQL_TESTER)))
+input A1TargetMode TargetMode=A1_TARGET_FIXED_R;
+input A1PositionMode PositionManagementMode=M0_FIXED;
+input double FixedTargetR=2.0;
+input double StructuralFallbackR=2.0;
+input double PartialTriggerR=1.0;
+input double PartialFinalR=3.0;
+input string TesterRunId=""; // Empty keeps analytical replay
+input bool CreateTesterRun=false;
+input long A1Magic=511506;
+input long DeviationPoints=-1;
+CA1Broker broker;
+bool testerOrders=false;
+input A1JournalLevel ResearchJournalLevel=A1_JOURNAL_RESEARCH;
+
+double initialBalance;
+bool journalOpen=false;
+void SnapshotInputs()
+{
+   research.Meta("run",research.run);
+   research.Meta("ea","SnR_A1-0.9");
+   research.Meta("spec","A1-Part8");
+   research.Meta("start_server",JI(TimeCurrent()));
+   research.Meta("deposit",JN(initialBalance));
+   research.Meta("currency",AccountInfoString(ACCOUNT_CURRENCY));
+   research.Meta("server",AccountInfoString(ACCOUNT_SERVER));
+   research.Meta("leverage",JI(AccountInfoInteger(ACCOUNT_LEVERAGE)));
+   research.Meta("account_mode",EnumToString((ENUM_ACCOUNT_MARGIN_MODE)AccountInfoInteger(ACCOUNT_MARGIN_MODE)));
+   research.Meta("terminal_build",JI(TerminalInfoInteger(TERMINAL_BUILD)));
+   research.Meta("instruments","EURUSD GBPUSD USDJPY USDCHF USDCAD AUDUSD NZDUSD");
+   research.Meta("classification",ExploratoryContextProfile ? "EXPLORATORY_UNVERIFIED" : "STRICT");
+   research.Meta("limitations",(ExploratoryContextProfile ? "Provisional calendar and costs. " : "")+
+      "Tester ticks only. Missing paths are blank. Dates are observed server timestamps.");
+   research.Meta("input.ContextProfileFile",ContextProfileFile);
+   research.Meta("input.ExploratoryContextProfile",JI(ExploratoryContextProfile));
+   research.Meta("input.SwingReversalATR",JN(SwingReversalATR));
+   research.Meta("input.CompressionATRRatio",JN(CompressionATRRatio));
+   research.Meta("input.TrendADX",JN(TrendADX));
+   research.Meta("input.RangeADX",JN(RangeADX));
+   research.Meta("input.EMASlopeThreshold",JN(EMASlopeThreshold));
+   research.Meta("input.DetectDoubleTurns",JI(DetectDoubleTurns));
+   research.Meta("input.DetectTriangles",JI(DetectTriangles));
+   research.Meta("input.DetectFlags",JI(DetectFlags));
+   research.Meta("input.DetectWedges",JI(DetectWedges));
+   research.Meta("input.DetectCandles",JI(DetectCandles));
+   research.Meta("input.DetectInsideBars",JI(DetectInsideBars));
+   research.Meta("input.PatternProximityM15ATR",JN(PatternProximityM15ATR));
+   research.Meta("input.FreshnessMs",JI(FreshnessMs));
+   research.Meta("input.ReversalSetup",JI(ReversalSetup));
+   research.Meta("input.BreakoutRetestSetup",JI(BreakoutRetestSetup));
+   research.Meta("input.TrendContinuationSetup",JI(TrendContinuationSetup));
+   research.Meta("input.LevelSource",EnumToString(LevelSource));
+   research.Meta("input.RegimeFilterMode",EnumToString(RegimeFilterMode));
+   research.Meta("input.PatternFilterMode",EnumToString(PatternFilterMode));
+   research.Meta("input.EntryMode",EnumToString(EntryMode));
+   research.Meta("input.StopLossATRBuffer",JN(StopLossATRBuffer));
+   research.Meta("input.MaxSpreadToStopRatio",JN(MaxSpreadToStopRatio));
+   research.Meta("input.TargetMode",EnumToString(TargetMode));
+   research.Meta("input.PositionManagementMode",EnumToString(PositionManagementMode));
+   research.Meta("input.FixedTargetR",JN(FixedTargetR));
+   research.Meta("input.StructuralFallbackR",JN(StructuralFallbackR));
+   research.Meta("input.PartialTriggerR",JN(PartialTriggerR));
+   research.Meta("input.PartialFinalR",JN(PartialFinalR));
+   research.Meta("input.TesterRunId",TesterRunId);
+   research.Meta("input.CreateTesterRun",JI(CreateTesterRun));
+   research.Meta("input.A1Magic",JI(A1Magic));
+   research.Meta("input.DeviationPoints",JI(DeviationPoints));
+   research.Meta("input.ResearchJournalLevel",EnumToString(ResearchJournalLevel));
+}
+int OnInit()
+{
+   A1Config c={ReversalSetup,BreakoutRetestSetup,TrendContinuationSetup,LevelSource,
+               RegimeFilterMode,PatternFilterMode,EntryMode,StopLossATRBuffer,
+               MaxSpreadToStopRatio,TargetMode,PositionManagementMode,ResearchJournalLevel};
+   A1PatternOptions patterns={DetectDoubleTurns,DetectTriangles,DetectFlags,DetectWedges,
+                              DetectCandles,DetectInsideBars,PatternProximityM15ATR};
+   A1Policy policy={TargetMode,PositionManagementMode,StopLossATRBuffer,MaxSpreadToStopRatio,
+                    FixedTargetR,StructuralFallbackR,PartialTriggerR,PartialFinalR};
+   string reason;
+   int status=A1InitStatus(c,(bool)MQLInfoInteger(MQL_TESTER),(bool)MQLInfoInteger(MQL_OPTIMIZATION),reason);
+   A1Thresholds selected={SwingReversalATR,CompressionATRRatio,TrendADX,RangeADX,EMASlopeThreshold};
+   thresholds=selected;
+   if(status==INIT_SUCCEEDED && (!A1ThresholdsValid(thresholds) || !A1Measured(patterns.proximity) || patterns.proximity<0 || (ContextProfileFile=="" && ExploratoryContextProfile)))
+   { reason="INVALID_CONTEXT_INPUTS"; status=INIT_PARAMETERS_INCORRECT; }
+   if(status==INIT_SUCCEEDED && (!A1ValidPolicy(policy) || (CreateTesterRun && TesterRunId=="") ||
+      (TesterRunId!="" && (!SnrId(TesterRunId) || A1Magic<=0 || FreshnessMs<=0 || ContextProfileFile=="" || DeviationPoints<0 ||
+       (!c.reversal && !c.breakout_retest && !c.trend_continuation)))))
+   { reason="INVALID_EXECUTION_INPUTS"; status=INIT_PARAMETERS_INCORRECT; }
+   if(status==INIT_SUCCEEDED)
+   {
+      initialBalance=AccountInfoDouble(ACCOUNT_BALANCE);
+      journalOpen=research.Open(TesterRunId,ResearchJournalLevel);
+      if(!journalOpen) { research.Error("CSV_OPEN"); research.Close(); return INIT_FAILED; }
+      SnapshotInputs();
+      research.Checkpoint();
+   }
+   if(status==INIT_SUCCEEDED && ContextProfileFile!="")
+   {
+      if(!A1LoadContext(ContextProfileFile,ExploratoryContextProfile,context,contextOffsets,LevelSource,reason,CreateTesterRun)) status=INIT_FAILED;
+      else
       {
-         datetime a=(datetime)StringToInteger(x[1]),b=(datetime)StringToInteger(x[2]);
-         ok=Offset(ea_server,a,b,(int)StringToInteger(x[3])) && Offset(ea_london,a,b,(int)StringToInteger(x[4])) &&
-            Offset(ea_ny,a,b,(int)StringToInteger(x[5]));
+         for(int i=0;i<7;i++)
+         {
+            datetime firstUTC;
+            if(SnrConvertTime(contextOffsets,TimeCurrent(),true,firstUTC)!=SNR_TIME_OK)
+            { reason="START_CLOCK"; status=INIT_FAILED; break; }
+            context[i].testStart=firstUTC;
+            if(CreateTesterRun && !context[i].Preflight(firstUTC,contextOffsets,reason)) status=INIT_FAILED;
+            string symbol=context[i].mapped;
+            research.Meta("map."+context[i].pair,symbol);
+            research.Meta("terms."+context[i].pair,JN(SymbolInfoDouble(symbol,SYMBOL_TRADE_TICK_SIZE))+"|"+
+               JN(SymbolInfoDouble(symbol,SYMBOL_VOLUME_MIN))+"|"+JN(SymbolInfoDouble(symbol,SYMBOL_VOLUME_STEP))+"|"+
+               JN(context[i].fee)+"|"+JN(context[i].slippage));
+            context[i].EnablePatterns(patterns);
+            context[i].EnableSetups(c,FreshnessMs);
+         }
+         if(status!=INIT_SUCCEEDED) { research.Error(reason); return status; }
+         if((c.reversal || c.breakout_retest || c.trend_continuation) && !EventSetTimer(1))
+         { reason="SETUP_TIMER"; status=INIT_FAILED; }
+         else if(TesterRunId!="" && !broker.Initialize(TesterRunId,CreateTesterRun,A1Magic,DeviationPoints,policy,ContextProfileFile))
+         { reason="TESTER_RUN_OR_JOURNAL"; status=INIT_FAILED; }
+         else { testerOrders=TesterRunId!=""; contextActive=!testerOrders || CreateTesterRun; }
       }
-      else if(k>=0 && x[0]=="P" && n==5)
+   }
+   if(status!=INIT_SUCCEEDED) research.Error("INIT "+reason);
+   if(journalOpen) research.Meta("execution",testerOrders ? "tester" : "disabled");
+   return status;
+}
+
+void PumpA1(bool signals)
+{
+   if(!contextActive && !testerOrders) return;
+   datetime utc;
+   static datetime lastKnown=0;
+   static bool missingClock=false;
+   datetime stamp=TimeTradeServer();
+   if(SnrConvertTime(contextOffsets,stamp,true,utc)!=SNR_TIME_OK)
+   {
+      datetime lo,hi,day;
+      SnrSessionResult first,last;
+      bool closed=SnrTransitionBounds(contextOffsets,stamp,lo,hi);
+      for(int k=0;k<7 && closed;k++)
+         closed=context[k].Session(lo,first,day) && context[k].Session(hi,last,day) &&
+                first.reason=="BROKER_HOLIDAY" && last.reason=="BROKER_HOLIDAY";
+      if(closed && SnrSafetyClock(lo,hi,lastKnown,utc))
       {
-         feeds[k].pair=ea_pairs[k]; feeds[k].mapped=x[2]; feeds[k].fee=StringToDouble(x[3]);
-         feeds[k].slippage=StringToDouble(x[4]);
-         ok=StringLen(x[2])>0 && SnrNonnegative(feeds[k].fee) && SnrNonnegative(feeds[k].slippage);
+         lastKnown=utc;
+         broker.Pump(context,contextOffsets,utc,false);
+         return;
       }
-      else if(k>=0 && x[0]=="B" && n==5)
+      if(!missingClock) research.Error("UNRESOLVED_SERVER_TIME");
+      missingClock=true;
+      broker.Halt("CLOCK_UNRESOLVED");
+      broker.Pump(context,contextOffsets,lastKnown,false);
+      return;
+   }
+   research.now=utc; lastKnown=utc; missingClock=false;
+   if(signals && contextActive)
+   {
+      string why;
+      for(int k=0;k<7;k++)
       {
-         int frame=(int)StringToInteger(x[2]),index=frame==900 ? 0 : (frame==3600 ? 1 : 2);
-         ok=(frame==900 || frame==3600 || frame==14400) &&
-            feeds[k].frames[index].Range((datetime)StringToInteger(x[3]),(int)StringToInteger(x[4]),frame);
+         if(!context[k].Advance(utc,contextOffsets,thresholds,false,why))
+         {
+            PrintFormat("strategy=A1 event=context_fault symbol=%s asof_utc=%I64d reason=%s regime=REG_UNKNOWN",
+                        context[k].pair,(long)utc,why);
+            research.Error(context[k].pair+" "+why);
+            contextActive=false; broker.Halt(why);
+            break;
+         }
+         context[k].PollEntry(utc,contextOffsets);
+         if(!testerOrders && context[k].entry.state==PRICED_INTENT)
+            context[k].Verdict("PRICED","EXECUTION_DISABLED");
       }
-      else if(k>=0 && x[0]=="W" && n==7 && SnrCalendarReference(x[6],ExploratoryMode,MQLInfoInteger(MQL_TESTER)))
-      {
-         SnrTesterWindow w; w.date=(datetime)StringToInteger(x[2]); w.open=(datetime)StringToInteger(x[3]);
-         w.end=(datetime)StringToInteger(x[4]); w.cutoff=(datetime)StringToInteger(x[5]);
-         int at=ArraySize(feeds[k].windows);
-         ok=ArrayResize(feeds[k].windows,at+1,128)==at+1;
-         if(ok) feeds[k].windows[at]=w;
-      }
-      else { Print("A0 profile rejected: invalid row or missing dated calendar evidence: ",line); ok=false; }
-   }
-   FileClose(f);
-   if(!SnrProfileMode(ExploratoryMode,exploratory_profile,MQLInfoInteger(MQL_TESTER),MQLInfoInteger(MQL_OPTIMIZATION)))
-   { Print("A0 profile/mode mismatch: exploratory profile requires explicit tester-only ExploratoryMode"); return false; }
-   if(!ok || !SnrValidIntervals(ea_server) || !SnrValidIntervals(ea_london) || !SnrValidIntervals(ea_ny)) return false;
-   for(int i=0;i<7;i++) if(!feeds[i].Init(ea_server)) return false;
-   return true;
-}
-int OnInit()
-{
-   if(!MQLInfoInteger(MQL_TESTER) || MQLInfoInteger(MQL_OPTIMIZATION) ||
-      AccountInfoString(ACCOUNT_CURRENCY)!="ZAR" || AccountInfoString(ACCOUNT_SERVER)!="[REDACTED]" ||
-      Magic<=0 || FreshnessMs<=0 || DeviationPoints<0 || ScoreFromUTC<=0 || EndUTC<=ScoreFromUTC)
-      return INIT_PARAMETERS_INCORRECT;
-   if(!SnrPositive(RewardToRisk) || !SnrNonnegative(MaxSpreadToStopRatio) ||
-      !SnrNonnegative(StopLossATRBuffer) || TrendAlignmentMode<SNR_ALIGN_STRICT ||
-      TrendAlignmentMode>SNR_ALIGN_H4_ONLY || FinalEntryCutoffNYMinutes<0 || FinalEntryCutoffNYMinutes>1005)
-      return INIT_PARAMETERS_INCORRECT;
-   for(int k=0;k<7;k++)
-   { feeds[k].analytics.alignment=TrendAlignmentMode; feeds[k].entry_cutoff_minutes=FinalEntryCutoffNYMinutes; }
-   PrintFormat("A0 research inputs RR=%.8g spread_ratio=%.8g ATR_buffer=%.8g alignment=%d cutoff_NY_minutes=%d",
-      RewardToRisk,MaxSpreadToStopRatio,StopLossATRBuffer,(int)TrendAlignmentMode,FinalEntryCutoffNYMinutes);
-   if(!Load() || !ea_risk.StartNew("A0-XM-ZAR",AccountInfoDouble(ACCOUNT_EQUITY)) || !EventSetTimer(1))
-      return INIT_FAILED;
-   Print("A0 classification=",ExploratoryMode ? "EXPLORATORY_UNVERIFIED" : "STRICT",
-      " profile=",ProfileFile,"; operational validity is distinct from historical evidence quality");
-   return INIT_SUCCEEDED;
-}
-bool NowUTC(const long ms,long &out)
-{
-   datetime utc;
-   if(ms<=0 || SnrConvertTime(ea_server,(datetime)(ms/1000),true,utc)!=SNR_TIME_OK) return false;
-   out=(long)utc*1000+ms%1000; return true;
-}
-bool PositionFor(int k,ulong &ticket)
-{
-   ticket=0;
-   for(int i=PositionsTotal()-1;i>=0;i--)
-   {
-      ulong t=PositionGetTicket(i); if(!t) return false;
-      if(PositionGetString(POSITION_SYMBOL)!=feeds[k].mapped) continue;
-      if(ticket || PositionGetInteger(POSITION_MAGIC)!=Magic || StringLen(ea_owned[k].id)==0) return false;
-      ulong id=(ulong)PositionGetInteger(POSITION_IDENTIFIER);
-      if(ea_owned[k].position_id!=0 && ea_owned[k].position_id!=id) return false;
-      ea_owned[k].position_id=id; ticket=t;
-   }
-   return ticket==0 || PositionSelectByTicket(ticket);
-}
-bool FillMode(string symbol,ENUM_ORDER_TYPE_FILLING &mode)
-{
-   long flags=SymbolInfoInteger(symbol,SYMBOL_FILLING_MODE);
-   if((flags&SYMBOL_FILLING_FOK)!=0) { mode=ORDER_FILLING_FOK; return true; }
-   if((flags&SYMBOL_FILLING_IOC)!=0) { mode=ORDER_FILLING_IOC; return true; }
-   return false;
-}
-bool Command(MqlTradeRequest &r,MqlTradeResult &z)
-{
-   if(!MQLInfoInteger(MQL_TESTER) || MQLInfoInteger(MQL_OPTIMIZATION)) return false;
-   r.magic=(ulong)Magic; r.deviation=(ulong)DeviationPoints;
-   bool sent=OrderSend(r,z);
-   PrintFormat("A0 command %s action=%d position=%I64u order=%I64u ret=%u price=%.10f volume=%.8f",r.symbol,r.action,r.position,z.order,z.retcode,r.price,r.volume);
-   return sent && (z.retcode==TRADE_RETCODE_DONE || z.retcode==TRADE_RETCODE_DONE_PARTIAL || z.retcode==TRADE_RETCODE_PLACED);
-}
-bool TerminalOrder(ulong id)
-{
-   if(id==0 || !HistoryOrderSelect(id)) return false;
-   ENUM_ORDER_STATE s=(ENUM_ORDER_STATE)HistoryOrderGetInteger(id,ORDER_STATE);
-   return s==ORDER_STATE_FILLED || s==ORDER_STATE_CANCELED || s==ORDER_STATE_EXPIRED || s==ORDER_STATE_REJECTED;
-}
-void ExitPosition(int k,ulong ticket,double lots,MqlTick &t,const string reason)
-{
-   if(ea_owned[k].exit_order!=0 && !TerminalOrder(ea_owned[k].exit_order)) return;
-   MqlTradeRequest r={}; MqlTradeResult z={};
-   r.action=TRADE_ACTION_DEAL; r.symbol=feeds[k].mapped; r.position=ticket; r.volume=lots;
-   r.type=ea_owned[k].buy ? ORDER_TYPE_SELL : ORDER_TYPE_BUY; r.price=ea_owned[k].buy ? t.bid : t.ask;
-   if(!FillMode(r.symbol,r.type_filling)) { Invalid("unsupported exit fill mode"); return; }
-   ea_owned[k].exit_reason=reason;
-   PrintFormat("A0 exit_request %s intent=%s reason=%s lots=%.8f equity=%.2f admission_cap=%.2f open_risk=%.2f reserved=%.2f day_reference=%.2f peak=%.2f",
-      ea_pairs[k],ea_owned[k].id,reason,lots,AccountInfoDouble(ACCOUNT_EQUITY),ea_owned[k].admission_cap,ea_risk.OpenRisk(),ea_risk.ReservedRisk(),ea_risk.DayReference(),ea_risk.Peak());
-   if(Command(r,z)) ea_owned[k].exit_order=z.order;
-   else if(z.retcode==TRADE_RETCODE_TIMEOUT || z.retcode==TRADE_RETCODE_CONNECTION)
-   { ea_owned[k].exit_order=z.order ? z.order : ULONG_MAX; Invalid("ambiguous exit"); }
-}
-void CancelResidual(int k,const string reason)
-{
-   if(!ea_owned[k].order || !OrderSelect(ea_owned[k].order)) return;
-   if(OrderGetInteger(ORDER_MAGIC)!=Magic || OrderGetString(ORDER_SYMBOL)!=feeds[k].mapped)
-   { Invalid("residual ownership mismatch"); return; }
-   MqlTradeRequest r={}; MqlTradeResult z={}; r.action=TRADE_ACTION_REMOVE;
-   r.order=ea_owned[k].order; r.symbol=feeds[k].mapped;
-   Print("A0 cancel_residual ",ea_pairs[k]," reason=",reason);
-   Command(r,z); // Retain reservation until terminal evidence; service retries.
-}
-bool CashLoss(int k,double lots,double from,double stop,double &cash)
-{
-   double pnl;
-   if(!OrderCalcProfit(ea_owned[k].buy?ORDER_TYPE_BUY:ORDER_TYPE_SELL,feeds[k].mapped,lots,from,stop,pnl)) return false;
-   cash=MathMax(0,-pnl+lots*(feeds[k].fee+feeds[k].slippage)); return MathIsValidNumber(cash);
-}
-bool ReadLedger(int k,SnrExecutionLedger &ledger,double &fees,datetime &last_exit,string &exit_reason)
-{
-   fees=0; last_exit=0; exit_reason="";
-   bool terminal=TerminalOrder(ea_owned[k].order);
-   if(ea_owned[k].position_id==0 && terminal)
-      ea_owned[k].position_id=(ulong)HistoryOrderGetInteger(ea_owned[k].order,ORDER_POSITION_ID);
-   if(!ea_owned[k].position_id || !HistorySelectByPosition(ea_owned[k].position_id) ||
-      !ledger.Reserve(ea_owned[k].terms) || !ledger.MarkSendAttempt()) return false;
-   for(int i=0;i<HistoryDealsTotal();i++)
-   {
-      ulong d=HistoryDealGetTicket(i);
-      if(!d || HistoryDealGetInteger(d,DEAL_MAGIC)!=Magic) return false;
-      long kind=HistoryDealGetInteger(d,DEAL_ENTRY);
-      if(kind!=DEAL_ENTRY_IN && kind!=DEAL_ENTRY_OUT) return false;
-      SnrExecDeal deal={}; deal.id=d; deal.entry=kind==DEAL_ENTRY_IN;
-      deal.units=(long)MathRound(HistoryDealGetDouble(d,DEAL_VOLUME)/ea_owned[k].terms.volume_unit);
-      deal.price_points=HistoryDealGetDouble(d,DEAL_PRICE)/SymbolInfoDouble(feeds[k].mapped,SYMBOL_POINT);
-      deal.gross=HistoryDealGetDouble(d,DEAL_PROFIT);
-      double cost=HistoryDealGetDouble(d,DEAL_COMMISSION)+HistoryDealGetDouble(d,DEAL_FEE);
-      fees+=cost; deal.fees=cost+HistoryDealGetDouble(d,DEAL_SWAP);
-      if(!ledger.Deal(deal)) return false;
-      if(!deal.entry)
-      {
-         last_exit=(datetime)HistoryDealGetInteger(d,DEAL_TIME);
-         long utc; if(!NowUTC((long)last_exit*1000,utc)) return false;
-         last_exit=(datetime)(utc/1000);
-         ENUM_DEAL_REASON r=(ENUM_DEAL_REASON)HistoryDealGetInteger(d,DEAL_REASON);
-         exit_reason=SnrExitReason(r,(ulong)HistoryDealGetInteger(d,DEAL_ORDER),ea_owned[k].exit_order,ea_owned[k].exit_reason,finalizing);
-         if(last_exit>=ea_owned[k].boundary) Invalid("overnight violation "+ea_pairs[k]);
-         if(exit_reason=="TEST_END_FORCED") Invalid("tester forced liquidation "+ea_pairs[k]);
-      }
-   }
-   return !ledger.HasConflict() && (!terminal || ledger.TerminalEvidence(ledger.FilledUnits()));
-}
-void Finish(int k)
-{
-   if(ea_owned[k].uncertain || !TerminalOrder(ea_owned[k].order)) return;
-   if((ulong)HistoryOrderGetInteger(ea_owned[k].order,ORDER_POSITION_ID)==0)
-   {
-      if(HistoryOrderGetInteger(ea_owned[k].order,ORDER_STATE)==ORDER_STATE_FILLED) { Invalid("filled order missing position identity"); return; }
-      if(!ea_risk.Reconcile(ea_pairs[k],ea_owned[k].id,0,0,0,true)) { Invalid("unfilled release failed"); return; }
-      ZeroMemory(ea_owned[k]); return;
-   }
-   SnrExecutionLedger ledger; double fees,net_r; datetime last_exit; string reason;
-   if(!ReadLedger(k,ledger,fees,last_exit,reason)) { Invalid("missing or inconsistent deal history"); return; }
-   if(ledger.OccupiesSlot() || !ledger.NetR(net_r)) return;
-   feeds[k].analytics.ConfirmFilledLineage(ea_owned[k].lineage,ea_owned[k].day);
-   double lots=ledger.FilledUnits()*ea_owned[k].terms.volume_unit;
-   if(MathAbs(-fees-lots*feeds[k].fee)>0.011*HistoryDealsTotal()) Invalid("tester commission differs from profile");
-   closures[k].Observe(last_exit,true,true,false);
-   if(closures[k].Overnight()>0) Invalid("overnight incident retained "+ea_pairs[k]);
-   completed++; net_cash+=ledger.NetCash();
-   PrintFormat("A0 closed %s intent=%s reason=%s planned_risk=%.2f net_ZAR=%.2f net_R=%.6f flatten_utc=%s exit_utc=%s",
-      ea_pairs[k],ea_owned[k].id,reason,ledger.ExecutedBasis(),ledger.NetCash(),net_r,TimeToString(ea_owned[k].flatten),TimeToString(last_exit));
-   if(!ea_risk.Reconcile(ea_pairs[k],ea_owned[k].id,0,0,0,true)) { Invalid("release failed"); return; }
-   ZeroMemory(ea_owned[k]);
-}
-void Service(int k,long now)
-{
-   ulong ticket;
-   if(!PositionFor(k,ticket)) { Invalid("foreign or mixed position"); return; }
-   if(StringLen(ea_owned[k].id)==0) return;
-   if(now/1000>=ea_owned[k].flatten || fault || ea_risk.NeedsLiquidation()) CancelResidual(k,"EOD_OR_EMERGENCY");
-   if(!ticket) { Finish(k); return; }
-   string symbol=feeds[k].mapped;
-   MqlTick t;
-   if(!SymbolInfoTick(symbol,t)) { Invalid("no liquidation quote"); return; }
-   double lots=PositionGetDouble(POSITION_VOLUME),fill=PositionGetDouble(POSITION_PRICE_OPEN);
-   double sl=PositionGetDouble(POSITION_SL),tp=PositionGetDouble(POSITION_TP);
-   feeds[k].analytics.ConfirmFilledLineage(ea_owned[k].lineage,ea_owned[k].day);
-   double down,point=SymbolInfoDouble(symbol,SYMBOL_POINT),tick=SymbolInfoDouble(symbol,SYMBOL_TRADE_TICK_SIZE);
-   SnrExecutionLedger ledger; double fees; datetime last_exit; string last_reason;
-   bool priced=ReadLedger(k,ledger,fees,last_exit,last_reason) &&
-      MathAbs(ledger.OpenUnits()*ea_owned[k].terms.volume_unit-lots)<1e-8 &&
-      CashLoss(k,lots,ea_owned[k].buy?t.bid:t.ask,ea_owned[k].stop,down);
-   if(!priced || MathAbs(sl-ea_owned[k].stop)>point*.1 || tp<=0) Invalid("position protection or valuation missing");
-   if(priced && !ea_risk.Reconcile(ea_pairs[k],ea_owned[k].id,ledger.OpenRisk(),ledger.ReservedRisk(),down,false))
-      Invalid("risk reconciliation failed");
-   closures[k].Observe((datetime)(now/1000),false,true,
-      ea_owned[k].exit_order!=0 && !TerminalOrder(ea_owned[k].exit_order));
-   if(closures[k].Overnight()>0) Invalid("overnight violation "+symbol);
-   string exit_reason="";
-   if(now/1000>=ea_owned[k].flatten) exit_reason="EOD";
-   else if(ea_risk.PeakLatched()) exit_reason="PEAK_BREAKER";
-   else if(ea_risk.DailyLatched()) exit_reason="DAILY_LOSS";
-   else if(ea_risk.NeedsLiquidation()) exit_reason="OVERDUE_PORTFOLIO";
-   else if(fault) exit_reason="EXECUTION_FAULT";
-   if(exit_reason!="") { ExitPosition(k,ticket,lots,t,exit_reason); return; }
-   // The admission cap and conversion are frozen. Only actual fill price/quantity
-   // changes can require reduction; later equity/FX drift never creates this exit.
-   long cut=ledger.ReductionUnits(ea_owned[k].admission_cap,
-      (long)MathRound(SymbolInfoDouble(symbol,SYMBOL_VOLUME_MIN)/ea_owned[k].terms.volume_unit),1);
-   if(cut>0)
-   { CancelResidual(k,"ADVERSE_FILL_RISK"); ExitPosition(k,ticket,cut*ea_owned[k].terms.volume_unit,t,"ADVERSE_FILL_RISK"); return; }
-   double raw=fill+(ea_owned[k].buy?RewardToRisk:-RewardToRisk)*MathAbs(fill-sl);
-   double target=(ea_owned[k].buy?MathCeil(raw/tick):MathFloor(raw/tick))*tick;
-   if(MathAbs(tp-target)<=point*.1) return;
-   if(MathAbs(tp-ea_owned[k].initial_tp)>point*.1) { Invalid("unexpected TP"); ExitPosition(k,ticket,lots,t,"TP_PROTECTION_FAULT"); return; }
-   if(!ea_owned[k].mismatch_ms) ea_owned[k].mismatch_ms=now;
-   if(now-ea_owned[k].mismatch_ms>=5000 || ea_owned[k].amend_attempts>=2)
-   { Invalid("TP amendment expired"); ExitPosition(k,ticket,lots,t,"TP_PROTECTION_FAULT"); return; }
-   MqlTradeRequest r={}; MqlTradeResult z={};
-   r.action=TRADE_ACTION_SLTP; r.symbol=symbol; r.position=ticket; r.sl=sl; r.tp=target;
-   ea_owned[k].amend_attempts++;
-   if(!Command(r,z) && z.retcode!=TRADE_RETCODE_REQUOTE && z.retcode!=TRADE_RETCODE_PRICE_CHANGED)
-   { Invalid("TP amendment unconfirmed"); ExitPosition(k,ticket,lots,t,"TP_PROTECTION_FAULT"); }
-}
-
-bool FlatSymbol(int k)
-{
-   for(int i=0;i<PositionsTotal();i++)
-      if(PositionGetTicket(i) && PositionGetString(POSITION_SYMBOL)==feeds[k].mapped) return false;
-   for(int i=0;i<OrdersTotal();i++)
-      if(OrderGetTicket(i) && OrderGetString(ORDER_SYMBOL)==feeds[k].mapped) return false;
-   return StringLen(ea_owned[k].id)==0;
-}
-void Submit(int k,MqlTick &quote,SnrSessionResult &session,long day)
-{
-   SnrSignal signal=feeds[k].signal;
-   string symbol=feeds[k].mapped,reason;
-   if(!FlatSymbol(k) || fault || !ea_risk.Ready()) { Print("A0 rejected ",symbol," OWNERSHIP_FAULT_OR_CAPITAL_STATE"); return; }
-   MqlTick fresh;
-   if(!SymbolInfoTick(symbol,fresh) || fresh.bid!=quote.bid || fresh.ask!=quote.ask) { Print("A0 rejected ",symbol," QUOTE_MISSING_OR_CHANGED"); return; }
-   SnrSizingInput p={};
-   p.buy=signal.zone.support;
-   p.point=SymbolInfoDouble(symbol,SYMBOL_POINT);
-   double step=SymbolInfoDouble(symbol,SYMBOL_VOLUME_STEP);
-   if(p.point<=0 || step<=0) { Print("A0 rejected ",symbol," INVALID_SYMBOL_GRID"); return; }
-   p.bid_points=(long)MathRound(fresh.bid/p.point); p.ask_points=(long)MathRound(fresh.ask/p.point);
-   p.tick_points=(long)MathRound(SymbolInfoDouble(symbol,SYMBOL_TRADE_TICK_SIZE)/p.point);
-   p.stops_level_points=SymbolInfoInteger(symbol,SYMBOL_TRADE_STOPS_LEVEL);
-   p.zone_low_points=signal.zone.lower/p.point; p.zone_high_points=signal.zone.upper/p.point;
-   p.atr_points=signal.confirmation_atr/p.point; p.equity=AccountInfoDouble(ACCOUNT_EQUITY);
-   p.volume_unit=step; p.step_units=1;
-   p.min_units=(long)MathCeil(SymbolInfoDouble(symbol,SYMBOL_VOLUME_MIN)/step);
-   p.max_units=(long)MathFloor(SymbolInfoDouble(symbol,SYMBOL_VOLUME_MAX)/step);
-   p.commission_per_lot=feeds[k].fee; p.adverse_slippage_per_lot=feeds[k].slippage;
-   p.free_margin=AccountInfoDouble(ACCOUNT_MARGIN_FREE);
-   ENUM_ORDER_TYPE side=p.buy?ORDER_TYPE_BUY:ORDER_TYPE_SELL;
-   double entry=p.buy?fresh.ask:fresh.bid,raw=p.buy?signal.zone.lower-.5*signal.confirmation_atr:
-         signal.zone.upper+.5*signal.confirmation_atr+fresh.ask-fresh.bid;
-   long stop;
-   if(!SnrOutwardPoints(raw/p.point,p.tick_points,!p.buy,stop)) { Print("A0 rejected ",symbol," INVALID_STOP_GRID"); return; }
-   double pnl;
-   if(!OrderCalcProfit(side,symbol,1,entry,stop*p.point,pnl) || pnl>=0 ||
-      !OrderCalcMargin(side,symbol,1,entry,p.margin_per_lot)) { Print("A0 rejected ",symbol," VALUATION_OR_MARGIN_UNAVAILABLE"); return; }
-   p.cash_per_price_unit_per_lot=-pnl/MathAbs(entry-stop*p.point);
-   SnrSizedTrade sized;
-   if(!SnrSizePlan(p,sized,RewardToRisk,MaxSpreadToStopRatio,StopLossATRBuffer)) { Print("A0 rejected ",symbol," ",sized.reason); return; }
-   MqlTradeRequest request={}; MqlTradeResult result={}; MqlTradeCheckResult check={};
-   request.action=TRADE_ACTION_DEAL; request.symbol=symbol; request.magic=(ulong)Magic;
-   request.type=side; request.volume=sized.lots; request.price=entry;
-   request.sl=sized.stop_points*p.point; request.tp=sized.target_points*p.point;
-   request.deviation=(ulong)DeviationPoints;
-   if(!FillMode(symbol,request.type_filling)) { Print("A0 rejected ",symbol," UNSUPPORTED_FILL_MODE"); return; }
-   if(!OrderCheck(request,check) || (check.retcode!=0 && check.retcode!=TRADE_RETCODE_DONE))
-   { PrintFormat("A0 rejected %s PREFLIGHT retcode=%u %s",symbol,check.retcode,check.comment); return; }
-   long current;
-   if(!NowUTC((long)TimeCurrent()*1000,current) || current-(long)signal.scheduled_close*1000>60000 ||
-      current/1000>=session.cutoff_utc) { Print("A0 rejected ",symbol," CLOCK_OR_DEADLINE"); return; }
-   string id=ea_pairs[k]+"-"+IntegerToString(signal.scheduled_close);
-   closures[k].Reset();
-   if(!closures[k].Arm(session)) { Print("A0 rejected ",symbol," INVALID_CLOSURE_SCHEDULE"); return; }
-   if(!ea_risk.Reserve(ea_pairs[k],p.buy,id,sized.planned_loss,reason)) { Print("A0 rejected ",symbol," ",reason); return; }
-   ea_owned[k].id=id; ea_owned[k].lineage=signal.zone.id; ea_owned[k].buy=p.buy; ea_owned[k].day=day;
-   ea_owned[k].stop=request.sl; ea_owned[k].initial_tp=request.tp; ea_owned[k].requested=sized.lots;
-   ea_owned[k].risk_per_lot=sized.planned_loss/sized.lots; ea_owned[k].flatten=session.flatten_utc;
-   ea_owned[k].boundary=session.boundary_utc;
-   ea_owned[k].admission_cap=0.005*p.equity;
-   SnrExecTerms terms={}; terms.fingerprint=id; terms.buy=p.buy;
-   terms.requested_units=sized.volume_units; terms.volume_unit=step;
-   terms.stop_points=sized.stop_points; terms.provisional_tp=sized.target_points; terms.tick_points=p.tick_points;
-   terms.planned_loss_per_lot=ea_owned[k].risk_per_lot;
-   terms.point_cash_per_lot=p.cash_per_price_unit_per_lot*p.point;
-   terms.fill_cost_per_lot=feeds[k].fee+feeds[k].slippage; ea_owned[k].terms=terms;
-   PrintFormat("A0 admission %s intent=%s planned_risk=%.2f cap=%.2f equity=%.2f flatten_utc=%s boundary_utc=%s",
-      symbol,id,sized.planned_loss,ea_owned[k].admission_cap,p.equity,TimeToString(session.flatten_utc),TimeToString(session.boundary_utc));
-   ea_owned[k].uncertain=true;
-   bool accepted=Command(request,result);
-   ea_owned[k].order=result.order;
-   if(accepted && result.order>0) ea_owned[k].uncertain=false;
-   else { Invalid("entry outcome requires reconciliation"); }
-}
-bool pumping=false;
-datetime last_service_utc=0;
-bool clock_paused=false;
-void Pump(bool allow_entries)
-{
-   if(pumping) return;
-   pumping=true;
-   long now;
-   datetime stamp=TimeTradeServer(),mapped,lower,upper;
-   bool uncertain=SnrConvertTime(ea_server,stamp,true,mapped)!=SNR_TIME_OK;
-   if(uncertain)
-   {
-      bool closed=MQLInfoInteger(MQL_TESTER) && SnrTransitionBounds(ea_server,stamp,lower,upper);
-      for(int k=0;k<7 && closed;k++) closed=feeds[k].ClosedBetween(lower,upper,ea_ny);
-      if(!closed || !SnrSafetyClock(lower,upper,last_service_utc,mapped))
-      { Invalid("unmapped tester clock"); pumping=false; return; }
-      allow_entries=false;
-      if(!clock_paused) Print("A0 clock: closed-calendar DST uncertainty; entries suspended, safety servicing retained");
-   }
-   else if(mapped<last_service_utc)
-   { Invalid("backward tester clock"); pumping=false; return; }
-   if(clock_paused && !uncertain) Print("A0 clock: unique UTC restored; entry processing resumed");
-   clock_paused=uncertain;
-   last_service_utc=mapped;
-   now=(long)mapped*1000;
-   datetime utc=(datetime)(now/1000),local,boundary;
-   if(SnrConvertTime(ea_ny,utc,false,local)!=SNR_TIME_OK) { pumping=false; return; }
-   datetime civil=local-local%86400+17*3600;
-   if(local<civil) civil-=86400;
-   if(SnrConvertTime(ea_ny,civil,true,boundary)!=SNR_TIME_OK) { Invalid("missing day boundary"); pumping=false; return; }
-   bool overdue=false;
-   for(int k=0;k<7;k++) if(StringLen(ea_owned[k].id)>0 && utc>=ea_owned[k].flatten) overdue=true;
-   ea_risk.Observe(now,(long)boundary*1000,AccountInfoDouble(ACCOUNT_EQUITY),true,
-                PositionsTotal()==0 && OrdersTotal()==0,overdue,false);
-   if(utc>=EndUTC && (PositionsTotal()>0 || OrdersTotal()>0 || ea_risk.Slots()>0)) Invalid("unfinished exposure at configured test boundary");
-   for(int k=0;k<7;k++) Service(k,now);
-   bool drift=ea_risk.Drifted();
-   if(drift!=drift_logged)
-   {
-      PrintFormat("A0 portfolio_drift active=%s equity=%.2f initial_risk=%.2f reserved=%.2f",drift?"true":"false",
-         AccountInfoDouble(ACCOUNT_EQUITY),ea_risk.OpenRisk(),ea_risk.ReservedRisk());
-      drift_logged=drift;
-   }
-   if(!allow_entries || fault) { pumping=false; return; }
-   SnrObservation rows[7]; ZeroMemory(rows);
-   MqlTick quotes[7]; SnrSessionResult sessions[7];
-   for(int k=0;k<7;k++)
-   {
-      string why;
-      if(!feeds[k].Advance(utc,(long)boundary,ea_server,why)) { Invalid("history "+ea_pairs[k]+" "+why); break; }
-      if(!SymbolInfoTick(feeds[k].mapped,quotes[k])) continue;
-      long tick;
-      if(!NowUTC(quotes[k].time_msc,tick)) continue;
-      rows[k].candidate=utc>=ScoreFromUTC && feeds[k].signal.reason=="A0_CANDIDATE";
-      rows[k].close_ms=(long)feeds[k].signal.scheduled_close*1000;
-      rows[k].tick_ms=tick; rows[k].receipt_ms=now; rows[k].now_ms=now;
-      rows[k].new_tick=quotes[k].time_msc>prior_tick[k]; rows[k].continuity=true;
-      rows[k].exact_close_proven=false;
-      SnrSessionResult close_session;
-      rows[k].close_session_ok=feeds[k].Session(feeds[k].signal.scheduled_close,ea_london,ea_ny,close_session) && close_session.eligible;
-      rows[k].send_session_ok=feeds[k].Session(utc,ea_london,ea_ny,sessions[k]) && sessions[k].eligible;
-      rows[k].version_ok=feeds[k].analytics.VersionAtSubmission(feeds[k].signal.zone.id,feeds[k].signal.zone.version)=="ACTIVE";
-      rows[k].owned_clear=FlatSymbol(k); rows[k].can_trade=true;
-      rows[k].bid=1; rows[k].ask=2; rows[k].preflight_bid=1; rows[k].preflight_ask=2;
-      prior_tick[k]=quotes[k].time_msc;
-   }
-   SnrAdmission decisions[];
-   if(!fault && admission.Seal(rows,FreshnessMs,999,decisions))
-      for(int i=0;i<ArraySize(decisions);i++)
-      {
-         int k=decisions[i].rank;
-         Print("A0 decision ",ea_pairs[k]," ",decisions[i].reason);
-         if(decisions[i].reason=="QUOTE_ORDER_UNKNOWN")
-            PrintFormat("A0 quote_order %s close_ms=%I64d tick_ms=%I64d receipt_ms=%I64d exact_close_proven=false",
-               ea_pairs[k],rows[k].close_ms,rows[k].tick_ms,rows[k].receipt_ms);
-         if(decisions[i].reason=="OBSERVATION_ACCEPTED") Submit(k,quotes[k],sessions[k],(long)boundary);
-      }
-   pumping=false;
-}
-void OnTick() { Pump(true); }
-void OnTimer() { Pump(true); }
+   }
+   broker.Pump(context,contextOffsets,utc,signals && contextActive);
+}
+void OnTick() { PumpA1(true); }
+void OnTimer() { PumpA1(true); }
 void OnTradeTransaction(const MqlTradeTransaction &transaction,const MqlTradeRequest &request,const MqlTradeResult &result)
-{ Pump(false); }
+{
+   PumpA1(false);
+}
+double OnTester()
+{
+   research.completed=true;
+   research.Meta("equity_dd",JN(TesterStatistics(STAT_EQUITY_DD)));
+   research.Meta("balance_dd",JN(TesterStatistics(STAT_BALANCE_DD)));
+   research.Meta("tester_profit",JN(TesterStatistics(STAT_PROFIT)));
+   return 0;
+}
 void OnDeinit(const int reason)
 {
    EventKillTimer();
-   Print("A0 result classification=",ExploratoryMode ? "EXPLORATORY_UNVERIFIED" : "STRICT");
-   PrintFormat("A0 stopped reason=%d valid=%s completed=%d net_ZAR=%.2f",reason,valid?"true":"false",completed,net_cash);
-}
-double OnTester()
-{
-   Print("A0 tester result classification=",ExploratoryMode ? "EXPLORATORY_UNVERIFIED" : "STRICT");
-   finalizing=true;
-   for(int k=0;k<7;k++)
-   {
-      ulong ticket;
-      if(!PositionFor(k,ticket)) { Invalid("end ownership unknown"); continue; }
-      if(ticket) Invalid("unfinished position at test end");
-      else if(StringLen(ea_owned[k].id)>0) Finish(k);
-   }
-   if(PositionsTotal()>0 || OrdersTotal()>0 || ea_risk.Slots()>0) Invalid("unfinished exposure at test end");
-   return valid ? net_cash : -DBL_MAX;
-}
+   if(!journalOpen) return;
+   for(int k=0;k<7;k++) context[k].Verdict("UNRESOLVED","RUN_END");
+   broker.FinishRun();
+   research.Meta("end_server",JI(TimeCurrent()));
+   research.Meta("deinit",JI(reason));
+   if(testerOrders) research.Account(initialBalance);
+   else research.Meta("reconciliation","NO_EXECUTION");
+   research.Close();
+}
~~~~

