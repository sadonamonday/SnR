# 01  Input register and tester runs

A1 names, declaration lines and all literal references are in SnR_A1.mq5. SnapshotInputs logs values, it does not activate them. Lines 104-162 bind the config, policy, thresholds and pattern options. Downstream fields use shorter names. A0 references are in SnR_A0.mq5. Values are raw strings or enum ordinals, see Foundation.mqh 5-20. Blank strings are literal when present. UNVERIFIED means no recorded value. Presets show intent only.


## A1 declarations

|Input|Line|Type|Default|Other references|
|---|---|---|---|---|
|ContextProfileFile|6|string|""|68, 117, 120, 131, 133, 154|
|ExploratoryContextProfile|7|bool|false|65, 66, 69, 117, 133|
|SwingReversalATR|8|double|1.0|70, 115|
|CompressionATRRatio|9|double|0.80|71, 115|
|TrendADX|10|double|25|72, 115|
|RangeADX|11|double|20|73, 115|
|EMASlopeThreshold|12|double|0.05|74, 115|
|DetectDoubleTurns|18|bool|true|75, 109|
|DetectTriangles|19|bool|true|76, 109|
|DetectFlags|20|bool|true|77, 109|
|DetectWedges|21|bool|true|78, 109|
|DetectCandles|22|bool|true|79, 110|
|DetectInsideBars|23|bool|true|80, 110|
|PatternProximityM15ATR|24|double|0.50|81, 110|
|FreshnessMs|26|long|-1|82, 120, 149|
|ReversalSetup|27|bool|false|83, 106|
|BreakoutRetestSetup|28|bool|false|84, 106|
|TrendContinuationSetup|29|bool|false|85, 106|
|LevelSource|30|A1LevelSource|A1_LEVEL_SWING|86, 106, 133|
|RegimeFilterMode|31|A1RegimeFilter|A1_REGIME_SETUP_SPECIFIC|87, 107|
|PatternFilterMode|32|A1PatternFilter|A1_PATTERN_OFF|88, 107|
|EntryMode|33|A1EntryMode|A1_MARKET_CONFIRMATION|89, 107|
|StopLossATRBuffer|34|double|0.50|90, 107, 111|
|MaxSpreadToStopRatio|35|double|0.10|91, 108, 111|
|TargetMode|36|A1TargetMode|A1_TARGET_FIXED_R|92, 108, 111|
|PositionManagementMode|37|A1PositionMode|M0_FIXED|93, 108, 111|
|FixedTargetR|38|double|2.0|94, 112|
|StructuralFallbackR|39|double|2.0|95, 112|
|PartialTriggerR|40|double|1.0|96, 112|
|PartialFinalR|41|double|3.0|97, 112|
|TesterRunId|42|string|""|98, 119, 120, 126, 154, 156|
|CreateTesterRun|43|bool|false|99, 119, 133, 142, 154, 156|
|A1Magic|44|long|511506|100, 120, 154|
|DeviationPoints|45|long|-1|101, 120, 154|
|ResearchJournalLevel|48|A1JournalLevel|A1_JOURNAL_RESEARCH|102, 108, 126|


|Preset|A1-00-All-Setups|A1-01-Reversal|A1-02-Breakout-Retest|A1-03-Trend-Continuation|A1-04-No-Regime-Filter|A1-05-Pattern-Required|
|---|---|---|---|---|---|---|
|ContextProfileFile|SnR_XM_ZAR_EXPLORATORY_2023_2024.tsv|SnR_XM_ZAR_EXPLORATORY_2023_2024.tsv|SnR_XM_ZAR_EXPLORATORY_2023_2024.tsv|SnR_XM_ZAR_EXPLORATORY_2023_2024.tsv|SnR_XM_ZAR_EXPLORATORY_2023_2024.tsv|SnR_XM_ZAR_EXPLORATORY_2023_2024.tsv|
|ExploratoryContextProfile|true|true|true|true|true|true|
|SwingReversalATR|1.0|1.0|1.0|1.0|1.0|1.0|
|CompressionATRRatio|0.80|0.80|0.80|0.80|0.80|0.80|
|TrendADX|25|25|25|25|25|25|
|RangeADX|20|20|20|20|20|20|
|EMASlopeThreshold|0.05|0.05|0.05|0.05|0.05|0.05|
|DetectDoubleTurns|true|true|true|true|true|true|
|DetectTriangles|true|true|true|true|true|true|
|DetectFlags|true|true|true|true|true|true|
|DetectWedges|true|true|true|true|true|true|
|DetectCandles|true|true|true|true|true|true|
|DetectInsideBars|true|true|true|true|true|true|
|PatternProximityM15ATR|0.50|0.50|0.50|0.50|0.50|0.50|
|FreshnessMs|5000|5000|5000|5000|5000|5000|
|ReversalSetup|true|true|false|false|true|true|
|BreakoutRetestSetup|true|false|true|false|true|true|
|TrendContinuationSetup|true|false|false|true|true|true|
|LevelSource|3|3|3|3|3|3|
|RegimeFilterMode|1|1|1|1|0|1|
|PatternFilterMode|0|0|0|0|0|1|
|EntryMode|0|0|0|0|0|0|
|StopLossATRBuffer|0.50|0.50|0.50|0.50|0.50|0.50|
|MaxSpreadToStopRatio|0.10|0.10|0.10|0.10|0.10|0.10|
|TargetMode|0|0|0|0|0|0|
|PositionManagementMode|0|0|0|0|0|0|
|FixedTargetR|2.0|2.0|2.0|2.0|2.0|2.0|
|StructuralFallbackR|2.0|2.0|2.0|2.0|2.0|2.0|
|PartialTriggerR|1.0|1.0|1.0|1.0|1.0|1.0|
|PartialFinalR|3.0|3.0|3.0|3.0|3.0|3.0|
|TesterRunId|A1-00-EXP-001|A1-01-EXP-001|A1-02-EXP-001|A1-03-EXP-001|A1-04-EXP-001|A1-05|
|CreateTesterRun|true|true|true|true|true|true|
|A1Magic|511506|511506|511506|511506|511506|511506|
|DeviationPoints|20|20|20|20|20|20|
|ResearchJournalLevel|1|1|1|1|1|1|


|run.csv|R1|R2|R3|R4|
|---|---|---|---|---|
|ContextProfileFile|SnR_XM_ZAR_EXPLORATORY_2023_2024.tsv|SnR_XM_ZAR_EXPLORATORY_2023_2024.tsv|SnR_XM_ZAR_EXPLORATORY_2023_2024.tsv|SnR_XM_ZAR_EXPLORATORY_2023_2024.tsv|
|ExploratoryContextProfile|1|1|1|1|
|SwingReversalATR|1|1|1|1|
|CompressionATRRatio|0.8|0.8|0.8|0.8|
|TrendADX|25|25|25|25|
|RangeADX|20|20|20|20|
|EMASlopeThreshold|0.05|0.05|0.05|0.05|
|DetectDoubleTurns|1|1|1|1|
|DetectTriangles|1|1|1|1|
|DetectFlags|1|1|1|1|
|DetectWedges|1|1|1|1|
|DetectCandles|1|1|1|1|
|DetectInsideBars|1|1|1|1|
|PatternProximityM15ATR|0.5|0.5|0.5|0.5|
|FreshnessMs|5000|5000|5000|5000|
|ReversalSetup|1|1|1|1|
|BreakoutRetestSetup|1|1|1|1|
|TrendContinuationSetup|1|1|1|1|
|LevelSource|A1_LEVEL_SWING|A1_LEVEL_SWING|A1_LEVEL_SWING|A1_LEVEL_SWING|
|RegimeFilterMode|A1_REGIME_SETUP_SPECIFIC|A1_REGIME_SETUP_SPECIFIC|A1_REGIME_SETUP_SPECIFIC|A1_REGIME_SETUP_SPECIFIC|
|PatternFilterMode|A1_PATTERN_OFF|A1_PATTERN_OFF|A1_PATTERN_OFF|A1_PATTERN_OFF|
|EntryMode|A1_MARKET_CONFIRMATION|A1_MARKET_CONFIRMATION|A1_MARKET_CONFIRMATION|A1_MARKET_CONFIRMATION|
|StopLossATRBuffer|0.5|0.5|0.5|0.5|
|MaxSpreadToStopRatio|0.1|0.1|0.1|0.1|
|TargetMode|A1_TARGET_FIXED_R|A1_TARGET_FIXED_R|A1_TARGET_FIXED_R|A1_TARGET_FIXED_R|
|PositionManagementMode|M0_FIXED|M0_FIXED|M0_FIXED|M0_FIXED|
|FixedTargetR|2|2|2|2|
|StructuralFallbackR|2|2|2|2|
|PartialTriggerR|1|1|1|1|
|PartialFinalR|3|3|3|3|
|TesterRunId|A1-00|A1-00|A1-00-DEV-001|A1-00-DEV-001|
|CreateTesterRun|1|1|1|1|
|A1Magic|511506|511506|511506|511506|
|DeviationPoints|20|20|20|20|
|ResearchJournalLevel|A1_JOURNAL_RESEARCH|A1_JOURNAL_RESEARCH|A1_JOURNAL_RESEARCH|A1_JOURNAL_RESEARCH|


|run.csv|R5|R6|R7|R8|
|---|---|---|---|---|
|ContextProfileFile|SnR_XM_ZAR_EXPLORATORY_2023_2024.tsv|SnR_XM_ZAR_EXPLORATORY_2023_2024.tsv|SnR_XM_ZAR_EXPLORATORY_2023_2024.tsv|SnR_XM_ZAR_EXPLORATORY_2023_2024.tsv|
|ExploratoryContextProfile|1|1|1|1|
|SwingReversalATR|1|1|1|1|
|CompressionATRRatio|0.8|0.8|0.8|0.8|
|TrendADX|25|25|25|25|
|RangeADX|20|20|20|20|
|EMASlopeThreshold|0.05|0.05|0.05|0.05|
|DetectDoubleTurns|1|1|1|1|
|DetectTriangles|1|1|1|1|
|DetectFlags|1|1|1|1|
|DetectWedges|1|1|1|1|
|DetectCandles|1|1|1|1|
|DetectInsideBars|1|1|1|1|
|PatternProximityM15ATR|0.5|0.5|0.5|0.5|
|FreshnessMs|5000|5000|5000|5000|
|ReversalSetup|1|1|1|1|
|BreakoutRetestSetup|1|1|1|1|
|TrendContinuationSetup|1|1|1|1|
|LevelSource|A1_LEVEL_SWING|A1_LEVEL_SWING|A1_LEVEL_SWING|A1_LEVEL_SWING|
|RegimeFilterMode|A1_REGIME_SETUP_SPECIFIC|A1_REGIME_SETUP_SPECIFIC|A1_REGIME_SETUP_SPECIFIC|A1_REGIME_SETUP_SPECIFIC|
|PatternFilterMode|A1_PATTERN_OFF|A1_PATTERN_OFF|A1_PATTERN_OFF|A1_PATTERN_OFF|
|EntryMode|A1_MARKET_CONFIRMATION|A1_MARKET_CONFIRMATION|A1_MARKET_CONFIRMATION|A1_MARKET_CONFIRMATION|
|StopLossATRBuffer|0.5|0.5|0.5|0.5|
|MaxSpreadToStopRatio|0.1|0.1|0.1|0.1|
|TargetMode|A1_TARGET_FIXED_R|A1_TARGET_FIXED_R|A1_TARGET_FIXED_R|A1_TARGET_FIXED_R|
|PositionManagementMode|M0_FIXED|M0_FIXED|M0_FIXED|M0_FIXED|
|FixedTargetR|2|2|2|2|
|StructuralFallbackR|2|2|2|2|
|PartialTriggerR|1|1|1|1|
|PartialFinalR|3|3|3|3|
|TesterRunId|A1-00-DEV-001|A1iso231217|A1iso241217a|A1iso241217b|
|CreateTesterRun|1|1|1|1|
|A1Magic|511506|511506|511506|511506|
|DeviationPoints|20|20|20|20|
|ResearchJournalLevel|A1_JOURNAL_RESEARCH|A1_JOURNAL_RESEARCH|A1_JOURNAL_RESEARCH|A1_JOURNAL_RESEARCH|


|run.csv|R9|R10|R11|R12|
|---|---|---|---|---|
|ContextProfileFile|SnR_XM_ZAR_EXPLORATORY_2023_2024.tsv|A1pending222954.tsv|A1smoke222634.tsv|A1smoke222719.tsv|
|ExploratoryContextProfile|1|1|1|1|
|SwingReversalATR|1|1|1|1|
|CompressionATRRatio|0.8|0.8|0.8|0.8|
|TrendADX|25|25|25|25|
|RangeADX|20|20|20|20|
|EMASlopeThreshold|0.05|0.05|0.05|0.05|
|DetectDoubleTurns|1|1|1|1|
|DetectTriangles|1|1|1|1|
|DetectFlags|1|1|1|1|
|DetectWedges|1|1|1|1|
|DetectCandles|1|1|1|1|
|DetectInsideBars|1|1|1|1|
|PatternProximityM15ATR|0.5|0.5|0.5|0.5|
|FreshnessMs|5000|5000|5000|5000|
|ReversalSetup|1|1|1|1|
|BreakoutRetestSetup|1|1|1|1|
|TrendContinuationSetup|1|1|1|1|
|LevelSource|A1_LEVEL_SWING|A1_LEVEL_SWING|A1_LEVEL_SWING|A1_LEVEL_SWING|
|RegimeFilterMode|A1_REGIME_SETUP_SPECIFIC|A1_REGIME_SETUP_SPECIFIC|A1_REGIME_SETUP_SPECIFIC|A1_REGIME_SETUP_SPECIFIC|
|PatternFilterMode|A1_PATTERN_OFF|A1_PATTERN_OFF|A1_PATTERN_OFF|A1_PATTERN_OFF|
|EntryMode|A1_MARKET_CONFIRMATION|A1_STOP_CONFIRMATION|A1_MARKET_CONFIRMATION|A1_MARKET_CONFIRMATION|
|StopLossATRBuffer|0.5|0.5|0.5|0.5|
|MaxSpreadToStopRatio|0.1|0.1|0.1|0.1|
|TargetMode|A1_TARGET_FIXED_R|A1_TARGET_FIXED_R|A1_TARGET_FIXED_R|A1_TARGET_FIXED_R|
|PositionManagementMode|M0_FIXED|M2_PARTIAL_BE_TRAIL|M0_FIXED|M0_FIXED|
|FixedTargetR|2|2|2|2|
|StructuralFallbackR|2|2|2|2|
|PartialTriggerR|1|1|1|1|
|PartialFinalR|3|3|3|3|
|TesterRunId|A1iso241217b|A1pending222954|A1smoke222634|A1smoke222719|
|CreateTesterRun|1|1|1|1|
|A1Magic|511506|511506|511506|511506|
|DeviationPoints|20|20|20|20|
|ResearchJournalLevel|A1_JOURNAL_RESEARCH|A1_JOURNAL_RESEARCH|A1_JOURNAL_RESEARCH|A1_JOURNAL_RESEARCH|


|run.csv|R13|R14|
|---|---|---|
|ContextProfileFile|A1smoke222900.tsv||
|ExploratoryContextProfile|1|0|
|SwingReversalATR|1|1|
|CompressionATRRatio|0.8|0.8|
|TrendADX|25|25|
|RangeADX|20|20|
|EMASlopeThreshold|0.05|0.05|
|DetectDoubleTurns|1|1|
|DetectTriangles|1|1|
|DetectFlags|1|1|
|DetectWedges|1|1|
|DetectCandles|1|1|
|DetectInsideBars|1|1|
|PatternProximityM15ATR|0.5|0.5|
|FreshnessMs|5000|-1|
|ReversalSetup|1|0|
|BreakoutRetestSetup|1|0|
|TrendContinuationSetup|1|0|
|LevelSource|A1_LEVEL_SWING|A1_LEVEL_SWING|
|RegimeFilterMode|A1_REGIME_SETUP_SPECIFIC|A1_REGIME_SETUP_SPECIFIC|
|PatternFilterMode|A1_PATTERN_OFF|A1_PATTERN_OFF|
|EntryMode|A1_MARKET_CONFIRMATION|A1_MARKET_CONFIRMATION|
|StopLossATRBuffer|0.5|0.5|
|MaxSpreadToStopRatio|0.1|0.1|
|TargetMode|A1_TARGET_FIXED_R|A1_TARGET_FIXED_R|
|PositionManagementMode|M0_FIXED|M0_FIXED|
|FixedTargetR|2|2|
|StructuralFallbackR|2|2|
|PartialTriggerR|1|1|
|PartialFinalR|3|3|
|TesterRunId|A1smoke222900||
|CreateTesterRun|1|0|
|A1Magic|511506|511506|
|DeviationPoints|20|-1|
|ResearchJournalLevel|A1_JOURNAL_RESEARCH|A1_JOURNAL_RESEARCH|


## A0 declarations

|Input|Line|Type|Default|Other references|
|---|---|---|---|---|
|RewardToRisk|7|double|2.0|112, 119, 291, 345|
|MaxSpreadToStopRatio|8|double|0.10|112, 119, 345|
|StopLossATRBuffer|9|double|0.50|113, 119, 345|
|TrendAlignmentMode|10|SnrTrendAlignment|SNR_ALIGN_STRICT|113, 114, 117, 119|
|FinalEntryCutoffNYMinutes|11|int|960|114, 117, 119|
|ExploratoryMode|12|bool|false|70, 71, 89, 100, 101, 122, 466, 471|
|ProfileFile|13|string|"SnR_XM_ZAR.tsv"|59, 60, 123|
|Magic|14|long|511502|110, 139, 156, 184, 208, 347|
|FreshnessMs|15|long|-1|110, 447|
|DeviationPoints|16|int|-1|110, 156, 350|
|ScoreFromUTC|17|datetime|0|110, 433|
|EndUTC|18|datetime|0|110, 414|


|Preset|A0-baseline|A0-exploratory|A0-research-baseline|C2-3R-NY1300|
|---|---|---|---|---|
|RewardToRisk|UNVERIFIED|UNVERIFIED|2.0|3.0|
|MaxSpreadToStopRatio|UNVERIFIED|UNVERIFIED|0.10|0.10|
|StopLossATRBuffer|UNVERIFIED|UNVERIFIED|0.50|0.50|
|TrendAlignmentMode|UNVERIFIED|UNVERIFIED|0|0|
|FinalEntryCutoffNYMinutes|UNVERIFIED|UNVERIFIED|960|780|
|ExploratoryMode|UNVERIFIED|true|true|true|
|ProfileFile|SnR_XM_ZAR.tsv|SnR_XM_ZAR_EXPLORATORY_2023_2024.tsv|SnR_XM_ZAR_EXPLORATORY_2023_2024.tsv|SnR_XM_ZAR_EXPLORATORY_2023_2024.tsv|
|Magic|511502|511502|511502|511502|
|FreshnessMs|5000|5000|5000|5000|
|DeviationPoints|20|20|20|20|
|ScoreFromUTC|2023.01.01 00:00:00|2023.01.01 00:00:00|2023.01.01 00:00:00|2023.01.01 00:00:00|
|EndUTC|2025.01.01 00:00:00|2025.01.01 00:00:00|2025.01.01 00:00:00|2025.01.01 00:00:00|


## Conditional use and overrides

* No A1 declaration is entirely unreferenced. Empty profile skips the context loop. Empty run ID disables sends. All three families default off. Create with no ID fails. Recovery suppresses context admission. Freshness and deviation defaults are invalid for execution. A1Magic is a trade tag.
* Source selects tradable levels, L3 observations can still exist. Pattern switches populate observations even when PatternFilterMode is off. Proximity also affects C. Regime off still rejects UNKNOWN. Thresholds feed StructureRegime.mqh. Journal summary skips detailed rows, debug opens another file (Research.mqh 121-184).
* TradePlan.mqh 12-19,57-166 validates even dormant policy fields. FixedTargetR drives fixed reference, StructuralFallbackR only the absent-structure fallback. PartialTriggerR matters for half exits, PartialFinalR sets M1 TP. M2 and M3 clear broker TP while retaining a reference. An unsplittable planned half changes M1/M2 to M0. The fixed-R branch skips the 1.2 net ratio. A0 cutoff is an input, A1 inherits Sessions.mqh default 960.
* Hard-coded parameters include 7 symbols, 3 frames, >250 bars, 60 seconds, one-second timer, 14/20 indicator periods, 100-bar swing horizon, geometry constants in Levels, PatternGeometry and Setups, and capital fractions in Risk and Broker. A1 requires a particular server identity (masked), hedging and ZAR for execution. Profile fees and adverse allowance are separate from tester charges. Terms below are tick size, minimum lots, step lots, fee and adverse allowance.

## A1 runs

Each R number identifies the directory under Common Files / SnR_A1. Dates are numeric tester clock fields rendered as calendar dates without timezone adjustment. A stopped or invalid file is evidence of that attempt only. A1smoke222719 failed offline milestone validation despite its run flag. A1iso241217a predates the final storage change. Duplicate starts and repeated smoke windows must not be summed. Source for these qualifications is docs/A1/implementation-progress.md.

### R1 · A1-00-1672531200-19

run.csv SHA-256 c4bcbc1fffcb5a552d4ba2da2e5fededb87d28983d8fe065c4e481221a911772

|Field|Value|
|---|---|
|ea|SnR_A1-0.8|
|start_server|1672531200|
|end_server|1735675200|
|deposit|100000|
|currency|ZAR|
|leverage|1000|
|account_mode|ACCOUNT_MARGIN_MODE_RETAIL_HEDGING|
|terminal_build|6380|
|classification|EXPLORATORY_UNVERIFIED|
|execution|tester|
|initial_peak|UNVERIFIED|
|initial_peak_latch|UNVERIFIED|
|status|UNVERIFIED|
|valid|false|
|candidates|17113|
|admitted|0|
|trades|0|
|reconciliation|TOTAL_MATCH|
|tester_profit|0|
|balance_change|0|
|equity_dd|0|
|balance_dd|0|
|terms.EURUSD|1e-05\|0.01\|0.001\|0\|0|
|terms.GBPUSD|1e-05\|0.01\|0.001\|0\|0|
|terms.USDJPY|0.001\|0.01\|0.001\|0\|0|
|terms.USDCHF|1e-05\|0.01\|0.001\|0\|0|
|terms.USDCAD|1e-05\|0.01\|0.001\|0\|0|
|terms.AUDUSD|1e-05\|0.01\|0.001\|0\|0|
|terms.NZDUSD|1e-05\|0.01\|0.001\|0\|0|


No closed rows available. Pair totals are zero if run.csv confirms zero trades, otherwise UNVERIFIED.

First diagnostic fields

~~~~text
{'utc': '0', 'reason': 'RECOVERED_RUN_REQUIRES_RECONCILIATION'}
~~~~


### R2 · A1-00-1712620800-19

run.csv SHA-256 a57bdd2fbd88a3310b304b3929632f299b77f33c4d612dcaafbc94185de527cf

|Field|Value|
|---|---|
|ea|SnR_A1-0.8|
|start_server|1712620800|
|end_server|1712879998|
|deposit|100000|
|currency|ZAR|
|leverage|1000|
|account_mode|ACCOUNT_MARGIN_MODE_RETAIL_HEDGING|
|terminal_build|6380|
|classification|EXPLORATORY_UNVERIFIED|
|execution|tester|
|initial_peak|UNVERIFIED|
|initial_peak_latch|UNVERIFIED|
|status|UNVERIFIED|
|valid|false|
|candidates|0|
|admitted|0|
|trades|0|
|reconciliation|TOTAL_MATCH|
|tester_profit|0|
|balance_change|0|
|equity_dd|0|
|balance_dd|0|
|terms.EURUSD|1e-05\|0.01\|0.001\|0\|0|
|terms.GBPUSD|1e-05\|0.01\|0.001\|0\|0|
|terms.USDJPY|0.001\|0.01\|0.001\|0\|0|
|terms.USDCHF|1e-05\|0.01\|0.001\|0\|0|
|terms.USDCAD|1e-05\|0.01\|0.001\|0\|0|
|terms.AUDUSD|1e-05\|0.01\|0.001\|0\|0|
|terms.NZDUSD|1e-05\|0.01\|0.001\|0\|0|


No closed rows available. Pair totals are zero if run.csv confirms zero trades, otherwise UNVERIFIED.

First diagnostic fields

~~~~text
{'utc': '1712610000', 'reason': 'EURUSD MISSING_ORIGIN'}
~~~~


### R3 · A1-00-DEV-001-1672531200-2023

run.csv SHA-256 3cf32cdbc0495e87c285640df24e0a556bafb6d98f2378efa674af79a9ce6ed8

|Field|Value|
|---|---|
|ea|SnR_A1-0.8|
|start_server|1672531200|
|end_server|1703894279|
|deposit|100000|
|currency|ZAR|
|leverage|1000|
|account_mode|ACCOUNT_MARGIN_MODE_RETAIL_HEDGING|
|terminal_build|6380|
|classification|EXPLORATORY_UNVERIFIED|
|execution|tester|
|initial_peak|UNVERIFIED|
|initial_peak_latch|UNVERIFIED|
|status|UNVERIFIED|
|valid|true|
|candidates|8687|
|admitted|113|
|trades|113|
|reconciliation|TOTAL_MATCH|
|tester_profit|-9768.34|
|balance_change|-9768.34|
|equity_dd|9957.25|
|balance_dd|9768.34|
|terms.EURUSD|1e-05\|0.01\|0.001\|0\|0|
|terms.GBPUSD|1e-05\|0.01\|0.001\|0\|0|
|terms.USDJPY|0.001\|0.01\|0.001\|0\|0|
|terms.USDCHF|1e-05\|0.01\|0.001\|0\|0|
|terms.USDCAD|1e-05\|0.01\|0.001\|0\|0|
|terms.AUDUSD|1e-05\|0.01\|0.001\|0\|0|
|terms.NZDUSD|1e-05\|0.01\|0.001\|0\|0|


|trades.csv|N|Net > 0|Gross|Commission|Swap|Net|Mean entry spread (price)|
|---|---|---|---|---|---|---|---|
|EURUSD|20|6|-3503.26|0.0|0.0|-3503.26|0.000174|
|GBPUSD|18|9|-537.64|0.0|0.0|-537.64|0.00020556|
|USDJPY|19|8|-3626.7|0.0|0.0|-3626.7|0.01678947|
|USDCHF|16|6|-861.56|0.0|0.0|-861.56|0.000215|
|USDCAD|15|6|-719.23|0.0|0.0|-719.23|0.00022533|
|AUDUSD|15|6|-1742.04|0.0|0.0|-1742.04|0.00017467|
|NZDUSD|10|6|1222.09|0.0|0.0|1222.09|0.000265|


### R4 · A1-00-DEV-001-1672531200-38

run.csv SHA-256 c1bed6aeed7d30328e3f3a2aca89b977bd65ef80080c35ad852b1e220bc2c6f8

|Field|Value|
|---|---|
|ea|SnR_A1-0.8|
|start_server|1672531200|
|end_server|UNVERIFIED|
|deposit|100000|
|currency|ZAR|
|leverage|1000|
|account_mode|ACCOUNT_MARGIN_MODE_RETAIL_HEDGING|
|terminal_build|6380|
|classification|EXPLORATORY_UNVERIFIED|
|execution|tester|
|initial_peak|UNVERIFIED|
|initial_peak_latch|UNVERIFIED|
|status|UNVERIFIED|
|valid|UNVERIFIED|
|candidates|UNVERIFIED|
|admitted|UNVERIFIED|
|trades|UNVERIFIED|
|reconciliation|UNVERIFIED|
|tester_profit|UNVERIFIED|
|balance_change|UNVERIFIED|
|equity_dd|UNVERIFIED|
|balance_dd|UNVERIFIED|
|terms.EURUSD|1e-05\|0.01\|0.001\|0\|0|
|terms.GBPUSD|1e-05\|0.01\|0.001\|0\|0|
|terms.USDJPY|0.001\|0.01\|0.001\|0\|0|
|terms.USDCHF|1e-05\|0.01\|0.001\|0\|0|
|terms.USDCAD|1e-05\|0.01\|0.001\|0\|0|
|terms.AUDUSD|1e-05\|0.01\|0.001\|0\|0|
|terms.NZDUSD|1e-05\|0.01\|0.001\|0\|0|


|trades.csv|N|Net > 0|Gross|Commission|Swap|Net|Mean entry spread (price)|
|---|---|---|---|---|---|---|---|
|EURUSD|20|6|-3503.26|0.0|0.0|-3503.26|0.000174|
|GBPUSD|18|9|-537.64|0.0|0.0|-537.64|0.00020556|
|USDJPY|19|8|-3626.7|0.0|0.0|-3626.7|0.01678947|
|USDCHF|16|6|-861.56|0.0|0.0|-861.56|0.000215|
|USDCAD|15|6|-719.23|0.0|0.0|-719.23|0.00022533|
|AUDUSD|15|6|-1742.04|0.0|0.0|-1742.04|0.00017467|
|NZDUSD|10|6|1222.09|0.0|0.0|1222.09|0.000265|


### R5 · A1-00-DEV-001-1704067200-272

run.csv SHA-256 e3ecf998938ac33ff7b404fbc31ffbe643163ee8dd7fc2b7025f1f6e110c7e32

|Field|Value|
|---|---|
|ea|SnR_A1-0.8|
|start_server|1704067200|
|end_server|1735675200|
|deposit|100000|
|currency|ZAR|
|leverage|1000|
|account_mode|ACCOUNT_MARGIN_MODE_RETAIL_HEDGING|
|terminal_build|6380|
|classification|EXPLORATORY_UNVERIFIED|
|execution|tester|
|initial_peak|UNVERIFIED|
|initial_peak_latch|UNVERIFIED|
|status|UNVERIFIED|
|valid|false|
|candidates|0|
|admitted|0|
|trades|0|
|reconciliation|TOTAL_MATCH|
|tester_profit|0|
|balance_change|0|
|equity_dd|0|
|balance_dd|0|
|terms.EURUSD|1e-05\|0.01\|0.001\|0\|0|
|terms.GBPUSD|1e-05\|0.01\|0.001\|0\|0|
|terms.USDJPY|0.001\|0.01\|0.001\|0\|0|
|terms.USDCHF|1e-05\|0.01\|0.001\|0\|0|
|terms.USDCAD|1e-05\|0.01\|0.001\|0\|0|
|terms.AUDUSD|1e-05\|0.01\|0.001\|0\|0|
|terms.NZDUSD|1e-05\|0.01\|0.001\|0\|0|


No closed rows available. Pair totals are zero if run.csv confirms zero trades, otherwise UNVERIFIED.

First diagnostic fields

~~~~text
{'utc': '0', 'reason': 'RECOVERED_RUN_REQUIRES_RECONCILIATION'}
~~~~


### R6 · A1iso231217-1672531200-172

run.csv SHA-256 385a85555e50d13c00d2ceb2419767ca6c0de39074d1b74a98f75f516c1b9378

|Field|Value|
|---|---|
|ea|SnR_A1-0.9|
|start_server|1672531200|
|end_server|1672790395|
|deposit|100000|
|currency|ZAR|
|leverage|1000|
|account_mode|ACCOUNT_MARGIN_MODE_RETAIL_HEDGING|
|terminal_build|6410|
|classification|EXPLORATORY_UNVERIFIED|
|execution|tester|
|initial_peak|100000|
|initial_peak_latch|0|
|status|COMPLETED|
|valid|true|
|candidates|57|
|admitted|0|
|trades|0|
|reconciliation|TOTAL_MATCH|
|tester_profit|0|
|balance_change|0|
|equity_dd|0|
|balance_dd|0|
|terms.EURUSD|1e-05\|0.01\|0.001\|0\|0|
|terms.GBPUSD|1e-05\|0.01\|0.001\|0\|0|
|terms.USDJPY|0.001\|0.01\|0.001\|0\|0|
|terms.USDCHF|1e-05\|0.01\|0.001\|0\|0|
|terms.USDCAD|1e-05\|0.01\|0.001\|0\|0|
|terms.AUDUSD|1e-05\|0.01\|0.001\|0\|0|
|terms.NZDUSD|1e-05\|0.01\|0.001\|0\|0|


No closed rows available. Pair totals are zero if run.csv confirms zero trades, otherwise UNVERIFIED.

### R7 · A1iso241217a-1704067200-296

run.csv SHA-256 47fe545a6c3b37cfdc6a245dc3f6bee44dbb71aef5640ad7c0db7de68ef0d6d6

|Field|Value|
|---|---|
|ea|SnR_A1-0.9|
|start_server|1704067200|
|end_server|1704412798|
|deposit|100000|
|currency|ZAR|
|leverage|1000|
|account_mode|ACCOUNT_MARGIN_MODE_RETAIL_HEDGING|
|terminal_build|6410|
|classification|EXPLORATORY_UNVERIFIED|
|execution|tester|
|initial_peak|UNVERIFIED|
|initial_peak_latch|UNVERIFIED|
|status|COMPLETED|
|valid|true|
|candidates|86|
|admitted|2|
|trades|2|
|reconciliation|TOTAL_MATCH|
|tester_profit|78.62|
|balance_change|78.6199999999953|
|equity_dd|443.569999999992|
|balance_dd|0|
|terms.EURUSD|1e-05\|0.01\|0.001\|0\|0|
|terms.GBPUSD|1e-05\|0.01\|0.001\|0\|0|
|terms.USDJPY|0.001\|0.01\|0.001\|0\|0|
|terms.USDCHF|1e-05\|0.01\|0.001\|0\|0|
|terms.USDCAD|1e-05\|0.01\|0.001\|0\|0|
|terms.AUDUSD|1e-05\|0.01\|0.001\|0\|0|
|terms.NZDUSD|1e-05\|0.01\|0.001\|0\|0|


|trades.csv|N|Net > 0|Gross|Commission|Swap|Net|Mean entry spread (price)|
|---|---|---|---|---|---|---|---|
|EURUSD|0|0|0|0|0|0|-|
|GBPUSD|0|0|0|0|0|0|-|
|USDJPY|0|0|0|0|0|0|-|
|USDCHF|1|1|30.59|0.0|0.0|30.59|0.00023|
|USDCAD|0|0|0|0|0|0|-|
|AUDUSD|1|1|48.03|0.0|0.0|48.03|0.00021|
|NZDUSD|0|0|0|0|0|0|-|


### R8 · A1iso241217b-1704067200-120

run.csv SHA-256 1dc297ad525d19d1c69cebab4b32421cd32ed31a398f74c0e4b8f226362fa2a0

|Field|Value|
|---|---|
|ea|SnR_A1-0.9|
|start_server|1704067200|
|end_server|1704067200|
|deposit|100000|
|currency|ZAR|
|leverage|1000|
|account_mode|ACCOUNT_MARGIN_MODE_RETAIL_HEDGING|
|terminal_build|6410|
|classification|EXPLORATORY_UNVERIFIED|
|execution|disabled|
|initial_peak|UNVERIFIED|
|initial_peak_latch|UNVERIFIED|
|status|INVALID|
|valid|false|
|candidates|0|
|admitted|0|
|trades|0|
|reconciliation|NO_EXECUTION|
|tester_profit|UNVERIFIED|
|balance_change|UNVERIFIED|
|equity_dd|UNVERIFIED|
|balance_dd|UNVERIFIED|
|terms.EURUSD|1e-05\|0.01\|0.001\|0\|0|
|terms.GBPUSD|1e-05\|0.01\|0.001\|0\|0|
|terms.USDJPY|0.001\|0.01\|0.001\|0\|0|
|terms.USDCHF|1e-05\|0.01\|0.001\|0\|0|
|terms.USDCAD|1e-05\|0.01\|0.001\|0\|0|
|terms.AUDUSD|1e-05\|0.01\|0.001\|0\|0|
|terms.NZDUSD|1e-05\|0.01\|0.001\|0\|0|


No closed rows available. Pair totals are zero if run.csv confirms zero trades, otherwise UNVERIFIED.

First diagnostic fields

~~~~text
{'utc': '0', 'reason': 'TESTER_RUN_ID_COLLISION A1iso241217b'}
~~~~


### R9 · A1iso241217b-1704067200-133

run.csv SHA-256 ed51dfff0a6b23e1deca9bcef9fdb716ac5485804df0e147b19403ebea1213b8

|Field|Value|
|---|---|
|ea|SnR_A1-0.9|
|start_server|1704067200|
|end_server|1704412798|
|deposit|100000|
|currency|ZAR|
|leverage|1000|
|account_mode|ACCOUNT_MARGIN_MODE_RETAIL_HEDGING|
|terminal_build|6410|
|classification|EXPLORATORY_UNVERIFIED|
|execution|tester|
|initial_peak|100000|
|initial_peak_latch|0|
|status|COMPLETED|
|valid|true|
|candidates|86|
|admitted|2|
|trades|2|
|reconciliation|TOTAL_MATCH|
|tester_profit|78.62|
|balance_change|78.6199999999953|
|equity_dd|443.569999999992|
|balance_dd|0|
|terms.EURUSD|1e-05\|0.01\|0.001\|0\|0|
|terms.GBPUSD|1e-05\|0.01\|0.001\|0\|0|
|terms.USDJPY|0.001\|0.01\|0.001\|0\|0|
|terms.USDCHF|1e-05\|0.01\|0.001\|0\|0|
|terms.USDCAD|1e-05\|0.01\|0.001\|0\|0|
|terms.AUDUSD|1e-05\|0.01\|0.001\|0\|0|
|terms.NZDUSD|1e-05\|0.01\|0.001\|0\|0|


|trades.csv|N|Net > 0|Gross|Commission|Swap|Net|Mean entry spread (price)|
|---|---|---|---|---|---|---|---|
|EURUSD|0|0|0|0|0|0|-|
|GBPUSD|0|0|0|0|0|0|-|
|USDJPY|0|0|0|0|0|0|-|
|USDCHF|1|1|30.59|0.0|0.0|30.59|0.00023|
|USDCAD|0|0|0|0|0|0|-|
|AUDUSD|1|1|48.03|0.0|0.0|48.03|0.00021|
|NZDUSD|0|0|0|0|0|0|-|


### R10 · A1pending222954-1712620800-209

run.csv SHA-256 4d50c094275e8370e6b16d903c317ddb89de55684c1dba7f1c499d5e15eb5845

|Field|Value|
|---|---|
|ea|SnR_A1-0.8|
|start_server|1712620800|
|end_server|1712879998|
|deposit|100000|
|currency|ZAR|
|leverage|1000|
|account_mode|ACCOUNT_MARGIN_MODE_RETAIL_HEDGING|
|terminal_build|6380|
|classification|EXPLORATORY_UNVERIFIED|
|execution|tester|
|initial_peak|UNVERIFIED|
|initial_peak_latch|UNVERIFIED|
|status|UNVERIFIED|
|valid|true|
|candidates|89|
|admitted|4|
|trades|3|
|reconciliation|TOTAL_MATCH|
|tester_profit|1767.12|
|balance_change|1767.12|
|equity_dd|631.819999999992|
|balance_dd|3.5399999999936|
|terms.EURUSD|1e-05\|0.01\|0.001\|0\|0|
|terms.GBPUSD|1e-05\|0.01\|0.001\|0\|0|
|terms.USDJPY|0.001\|0.01\|0.001\|0\|0|
|terms.USDCHF|1e-05\|0.01\|0.001\|0\|0|
|terms.USDCAD|1e-05\|0.01\|0.001\|0\|0|
|terms.AUDUSD|1e-05\|0.01\|0.001\|0\|0|
|terms.NZDUSD|1e-05\|0.01\|0.001\|0\|0|


|trades.csv|N|Net > 0|Gross|Commission|Swap|Net|Mean entry spread (price)|
|---|---|---|---|---|---|---|---|
|EURUSD|1|1|617.12|0.0|0.0|617.12|0.00021|
|GBPUSD|0|0|0|0|0|0|-|
|USDJPY|0|0|0|0|0|0|-|
|USDCHF|0|0|0|0|0|0|-|
|USDCAD|0|0|0|0|0|0|-|
|AUDUSD|2|2|1150.0|0.0|0.0|1150.0|0.000235|
|NZDUSD|0|0|0|0|0|0|-|


### R11 · A1smoke222634-1712620800-93

run.csv SHA-256 f4777ee14a1070be5b2bf8a8479ccf6ad33286a992f45125b34892cbfcf4791c

|Field|Value|
|---|---|
|ea|SnR_A1-0.8|
|start_server|1712620800|
|end_server|1712620800|
|deposit|100000|
|currency|ZAR|
|leverage|1000|
|account_mode|ACCOUNT_MARGIN_MODE_RETAIL_HEDGING|
|terminal_build|6380|
|classification|EXPLORATORY_UNVERIFIED|
|execution|disabled|
|initial_peak|UNVERIFIED|
|initial_peak_latch|UNVERIFIED|
|status|UNVERIFIED|
|valid|false|
|candidates|0|
|admitted|0|
|trades|0|
|reconciliation|NO_EXECUTION|
|tester_profit|UNVERIFIED|
|balance_change|UNVERIFIED|
|equity_dd|UNVERIFIED|
|balance_dd|UNVERIFIED|
|terms.EURUSD|UNVERIFIED|
|terms.GBPUSD|UNVERIFIED|
|terms.USDJPY|UNVERIFIED|
|terms.USDCHF|UNVERIFIED|
|terms.USDCAD|UNVERIFIED|
|terms.AUDUSD|UNVERIFIED|
|terms.NZDUSD|UNVERIFIED|


No closed rows available. Pair totals are zero if run.csv confirms zero trades, otherwise UNVERIFIED.

First diagnostic fields

~~~~text
{'utc': '0', 'reason': 'INIT PROFILE_INVALID'}
~~~~


### R12 · A1smoke222719-1712620800-76

run.csv SHA-256 1d2421baa786cd30baa8238f36c3e5ae1ea191dfa5fa307237a009068cebe68e

|Field|Value|
|---|---|
|ea|SnR_A1-0.8|
|start_server|1712620800|
|end_server|1712879998|
|deposit|100000|
|currency|ZAR|
|leverage|1000|
|account_mode|ACCOUNT_MARGIN_MODE_RETAIL_HEDGING|
|terminal_build|6380|
|classification|EXPLORATORY_UNVERIFIED|
|execution|tester|
|initial_peak|UNVERIFIED|
|initial_peak_latch|UNVERIFIED|
|status|UNVERIFIED|
|valid|true|
|candidates|10842|
|admitted|3|
|trades|3|
|reconciliation|TOTAL_MATCH|
|tester_profit|2661.7|
|balance_change|2661.7|
|equity_dd|559.559999999998|
|balance_dd|0|
|terms.EURUSD|1e-05\|0.01\|0.001\|0\|0|
|terms.GBPUSD|1e-05\|0.01\|0.001\|0\|0|
|terms.USDJPY|0.001\|0.01\|0.001\|0\|0|
|terms.USDCHF|1e-05\|0.01\|0.001\|0\|0|
|terms.USDCAD|1e-05\|0.01\|0.001\|0\|0|
|terms.AUDUSD|1e-05\|0.01\|0.001\|0\|0|
|terms.NZDUSD|1e-05\|0.01\|0.001\|0\|0|


|trades.csv|N|Net > 0|Gross|Commission|Swap|Net|Mean entry spread (price)|
|---|---|---|---|---|---|---|---|
|EURUSD|1|1|1016.06|0.0|0.0|1016.06|0.00021|
|GBPUSD|0|0|0|0|0|0|-|
|USDJPY|1|1|639.81|0.0|0.0|639.81|0.027|
|USDCHF|0|0|0|0|0|0|-|
|USDCAD|0|0|0|0|0|0|-|
|AUDUSD|1|1|1005.83|0.0|0.0|1005.83|0.00023|
|NZDUSD|0|0|0|0|0|0|-|


### R13 · A1smoke222900-1712620800-319

run.csv SHA-256 edfb0d7e4f8659b30ff973ad1d6206a31995068f24726d872957616f8d727504

|Field|Value|
|---|---|
|ea|SnR_A1-0.8|
|start_server|1712620800|
|end_server|1712879998|
|deposit|100000|
|currency|ZAR|
|leverage|1000|
|account_mode|ACCOUNT_MARGIN_MODE_RETAIL_HEDGING|
|terminal_build|6380|
|classification|EXPLORATORY_UNVERIFIED|
|execution|tester|
|initial_peak|UNVERIFIED|
|initial_peak_latch|UNVERIFIED|
|status|UNVERIFIED|
|valid|true|
|candidates|89|
|admitted|3|
|trades|3|
|reconciliation|TOTAL_MATCH|
|tester_profit|2659.48|
|balance_change|2659.48|
|equity_dd|559.559999999998|
|balance_dd|0|
|terms.EURUSD|1e-05\|0.01\|0.001\|0\|0|
|terms.GBPUSD|1e-05\|0.01\|0.001\|0\|0|
|terms.USDJPY|0.001\|0.01\|0.001\|0\|0|
|terms.USDCHF|1e-05\|0.01\|0.001\|0\|0|
|terms.USDCAD|1e-05\|0.01\|0.001\|0\|0|
|terms.AUDUSD|1e-05\|0.01\|0.001\|0\|0|
|terms.NZDUSD|1e-05\|0.01\|0.001\|0\|0|


|trades.csv|N|Net > 0|Gross|Commission|Swap|Net|Mean entry spread (price)|
|---|---|---|---|---|---|---|---|
|EURUSD|1|1|1013.84|0.0|0.0|1013.84|0.00021|
|GBPUSD|0|0|0|0|0|0|-|
|USDJPY|1|1|639.81|0.0|0.0|639.81|0.027|
|USDCHF|0|0|0|0|0|0|-|
|USDCAD|0|0|0|0|0|0|-|
|AUDUSD|1|1|1005.83|0.0|0.0|1005.83|0.00023|
|NZDUSD|0|0|0|0|0|0|-|


### R14 · analysis-1712620800-82

run.csv SHA-256 48cd292ca5a6d36367e72637e8cc044d937f72f2587d068b80ee7175bb48ae77

|Field|Value|
|---|---|
|ea|SnR_A1-0.8|
|start_server|1712620800|
|end_server|1712879996|
|deposit|100000|
|currency|ZAR|
|leverage|1000|
|account_mode|ACCOUNT_MARGIN_MODE_RETAIL_HEDGING|
|terminal_build|6380|
|classification|STRICT|
|execution|disabled|
|initial_peak|UNVERIFIED|
|initial_peak_latch|UNVERIFIED|
|status|UNVERIFIED|
|valid|true|
|candidates|0|
|admitted|0|
|trades|0|
|reconciliation|NO_EXECUTION|
|tester_profit|0|
|balance_change|UNVERIFIED|
|equity_dd|0|
|balance_dd|0|
|terms.EURUSD|UNVERIFIED|
|terms.GBPUSD|UNVERIFIED|
|terms.USDJPY|UNVERIFIED|
|terms.USDCHF|UNVERIFIED|
|terms.USDCAD|UNVERIFIED|
|terms.AUDUSD|UNVERIFIED|
|terms.NZDUSD|UNVERIFIED|


No closed rows available. Pair totals are zero if run.csv confirms zero trades, otherwise UNVERIFIED.

## Independent tester exports

Header values and deal sums below come from the archived A0 report, C2 evidence and DEV A1 HTML. Filenames masked. A report percentage is the recorded history quality. Exact tester UI model selection, delay simulation and unreported per-run slippage are UNVERIFIED. Requested real ticks and variable spread are distinct from tick completeness. DEV HTML dates encompass the failed second pass. Two A1 copies are not independent runs. Other A1 runs use the CSV evidence above. A0 inputs absent from an old export cannot be inferred from current defaults.

### A0 · c33642dd8a704ba05ee1864be29baedadecfd12474f41e050355d73bd4465414

|Report|Recorded values|
|---|---|
|Expert:|SnR_A0|
|Period:|M15 (2023.01.01 - 2025.01.01)|
|Inputs:|ExploratoryMode=true|
|Input|ProfileFile=SnR_XM_ZAR_EXPLORATORY_2023_2024.tsv|
|Input|Magic=511502|
|Input|FreshnessMs=5000|
|Input|DeviationPoints=20|
|Input|ScoreFromUTC=1672531200|
|Input|EndUTC=1735689600|
|Currency:|ZAR|
|Initial Deposit:|100 000.00|
|Leverage:|1:1000|
|History Quality:|99% real ticks|
|Bars:|49726 / Ticks: / 52709758 / Symbols: / 7|
|Total Net Profit:|6 153.28 / Balance Drawdown Absolute: / 4 358.06 / Equity Drawdown Absolute: / 4 543.96|
|Gross Profit:|37 877.05 / Balance Drawdown Maximal: / 7 834.53 (7.57%) / Equity Drawdown Maximal: / 8 322.14 (8.02%)|
|Gross Loss:|-31 723.77 / Balance Drawdown Relative: / 7.57% (7 834.53) / Equity Drawdown Relative: / 8.02% (8 322.14)|
|Profit Factor:|1.19 / Expected Payoff: / 39.19 / Margin Level: / 17583.28%|
|Total Trades:|157 / Short Trades (won %): / 76 (50.00%) / Long Trades (won %): / 81 (48.15%)|


|Symbol|Out deals|Commission|Swap|Gross|Net|
|---|---|---|---|---|---|
|EURUSD|40|0.0|0.0|1321.41|1321.41|
|GBPUSD|33|0.0|0.0|2109.41|2109.41|
|USDJPY|35|0.0|0.0|4386.25|4386.25|
|USDCHF|16|0.0|0.0|-249.24|-249.24|
|USDCAD|16|0.0|0.0|-575.22|-575.22|
|AUDUSD|12|0.0|0.0|-925.19|-925.19|
|NZDUSD|5|0.0|0.0|85.86|85.86|


### C2 · 8d12e4b738a60e8e1705fa3717a3ed56f95db9b95c8131ee67d5be3c32f605e5

|Report|Recorded values|
|---|---|
|Expert:|SnR_A0_C2_frozen|
|Period:|M15 (2023.01.01 - 2025.01.01)|
|Inputs:|RewardToRisk=3.0|
|Input|MaxSpreadToStopRatio=0.10|
|Input|StopLossATRBuffer=0.50|
|Input|TrendAlignmentMode=0|
|Input|FinalEntryCutoffNYMinutes=780|
|Input|ExploratoryMode=true|
|Input|ProfileFile=SnR_XM_ZAR_EXPLORATORY_2023_2024.tsv|
|Input|Magic=511502|
|Input|FreshnessMs=5000|
|Input|DeviationPoints=20|
|Input|ScoreFromUTC=1672531200|
|Input|EndUTC=1735689600|
|Currency:|ZAR|
|Initial Deposit:|100 000.00|
|Leverage:|1:1000|
|History Quality:|99% real ticks|
|Bars:|49726 / Ticks: / 52709758 / Symbols: / 7|
|Total Net Profit:|9 596.67 / Balance Drawdown Absolute: / 3 212.44 / Equity Drawdown Absolute: / 3 411.33|
|Gross Profit:|39 820.94 / Balance Drawdown Maximal: / 7 114.91 (6.85%) / Equity Drawdown Maximal: / 7 618.47 (7.31%)|
|Gross Loss:|-30 224.27 / Balance Drawdown Relative: / 6.85% (7 114.91) / Equity Drawdown Relative: / 7.31% (7 618.47)|
|Profit Factor:|1.32 / Expected Payoff: / 67.58 / Margin Level: / 17623.99%|
|Total Trades:|142 / Short Trades (won %): / 72 (50.00%) / Long Trades (won %): / 70 (48.57%)|


|Symbol|Out deals|Commission|Swap|Gross|Net|
|---|---|---|---|---|---|
|EURUSD|36|0.0|0.0|2802.62|2802.62|
|GBPUSD|33|0.0|0.0|2099.52|2099.52|
|USDJPY|31|0.0|0.0|4411.06|4411.06|
|USDCHF|13|0.0|0.0|895.48|895.48|
|USDCAD|13|0.0|0.0|356.6|356.6|
|AUDUSD|11|0.0|0.0|-1061.62|-1061.62|
|NZDUSD|5|0.0|0.0|93.01|93.01|


### A1 DEV · 969da2233d6fe31f4d63375df529955e8a63d04f072cf48bb6b00db44acd7d02

|Report|Recorded values|
|---|---|
|Expert:|SnR_A1|
|Period:|M15 (2023.01.01 - 2025.01.01)|
|Inputs:|ContextProfileFile=SnR_XM_ZAR_EXPLORATORY_2023_2024.tsv|
|Input|ExploratoryContextProfile=true|
|Input|SwingReversalATR=1.0|
|Input|CompressionATRRatio=0.80|
|Input|TrendADX=25|
|Input|RangeADX=20|
|Input|EMASlopeThreshold=0.05|
|Input|DetectDoubleTurns=true|
|Input|DetectTriangles=true|
|Input|DetectFlags=true|
|Input|DetectWedges=true|
|Input|DetectCandles=true|
|Input|DetectInsideBars=true|
|Input|PatternProximityM15ATR=0.50|
|Input|FreshnessMs=5000|
|Input|ReversalSetup=true|
|Input|BreakoutRetestSetup=true|
|Input|TrendContinuationSetup=true|
|Input|LevelSource=3|
|Input|RegimeFilterMode=1|
|Input|PatternFilterMode=0|
|Input|EntryMode=0|
|Input|StopLossATRBuffer=0.50|
|Input|MaxSpreadToStopRatio=0.10|
|Input|TargetMode=0|
|Input|PositionManagementMode=0|
|Input|FixedTargetR=2.0|
|Input|StructuralFallbackR=2.0|
|Input|PartialTriggerR=1.0|
|Input|PartialFinalR=3.0|
|Input|TesterRunId=A1-00-DEV-001|
|Input|CreateTesterRun=true|
|Input|A1Magic=511506|
|Input|DeviationPoints=20|
|Input|ResearchJournalLevel=1|
|Currency:|ZAR|
|Initial Deposit:|100 000.00|
|Leverage:|1:1000|
|History Quality:|99% real ticks|
|Bars:|24828 / Ticks: / 25276230 / Symbols: / 7|
|Total Net Profit:|-9 768.34 / Balance Drawdown Absolute: / 9 768.34 / Equity Drawdown Absolute: / 9 768.34|
|Gross Profit:|14 038.67 / Balance Drawdown Maximal: / 9 768.34 (9.77%) / Equity Drawdown Maximal: / 9 957.25 (9.94%)|
|Gross Loss:|-23 807.01 / Balance Drawdown Relative: / 9.77% (9 768.34) / Equity Drawdown Relative: / 9.94% (9 957.25)|
|Profit Factor:|0.59 / Expected Payoff: / -86.45 / Margin Level: / 13564.02%|
|Total Trades:|113 / Short Trades (won %): / 43 (44.19%) / Long Trades (won %): / 70 (40.00%)|


|Symbol|Out deals|Commission|Swap|Gross|Net|
|---|---|---|---|---|---|
|EURUSD|20|0.0|0.0|-3503.26|-3503.26|
|GBPUSD|18|0.0|0.0|-537.64|-537.64|
|USDJPY|19|0.0|0.0|-3626.7|-3626.7|
|USDCHF|16|0.0|0.0|-861.56|-861.56|
|USDCAD|15|0.0|0.0|-719.23|-719.23|
|AUDUSD|15|0.0|0.0|-1742.04|-1742.04|
|NZDUSD|10|0.0|0.0|1222.09|1222.09|

