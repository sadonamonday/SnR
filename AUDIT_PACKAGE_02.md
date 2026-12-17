# 02  Experiment record

## Recorded trades and retrospective variants

The archive distinguishes simulated orders from recalculations of a fixed trade list. The recorded A0 list has 157 closed trades. Session rows subset that list. Target rows use retrospective/target-trades.json and keep original entries. Combined rows use combined-screen/results.json. Changed duration can affect future admissions, risk and cash sizing in the EA. None of these filtered rows reconstructs that feedback. Pair cells show count / net ZAR. The first table joins retrospective/experiments.json with session-analysis/trades.json or target-trades.json. Counts and totals are checked against the saved summaries.

|Variant|Evidence|Total|PF|EURUSD|GBPUSD|USDJPY|USDCHF|USDCAD|AUDUSD|NZDUSD|
|---|---|---|---|---|---|---|---|---|---|---|
|Recorded A0|recorded|157 / 6153.28|1.194|40 / 1321.41|33 / 2109.41|35 / 4386.25|16 / -249.24|16 / -575.22|12 / -925.19|5 / 85.86|
|London including overlap|subset|135 / 6367.00|1.217|35 / 938.84|32 / 1586.28|28 / 4571.67|13 / 88.49|13 / -156.99|10 / -917.01|4 / 255.72|
|NY including overlap|subset|107 / 2910.82|1.158|27 / -192.92|15 / 1200.42|26 / 3428.06|12 / -874.39|14 / -1032.46|9 / 116.70|4 / 265.41|
|London-only|subset|50 / 3242.46|1.244|13 / 1514.33|18 / 908.99|9 / 958.19|4 / 625.15|2 / 457.24|3 / -1041.89|1 / -179.55|
|NY-only|subset|22 / -213.72|0.911|5 / 382.57|1 / 523.13|7 / -185.42|3 / -337.73|3 / -418.23|2 / -8.18|1 / -169.86|
|Overlap-only|subset|85 / 3124.54|1.195|22 / -575.49|14 / 677.29|19 / 3613.48|9 / -536.66|11 / -614.23|7 / 124.88|3 / 435.27|
|NY cutoff 12:00|subset|134 / 6165.69|1.21|34 / 737.53|32 / 1586.28|28 / 4571.67|13 / 88.49|13 / -156.99|10 / -917.01|4 / 255.72|
|NY cutoff 13:00|subset|142 / 7114.20|1.24|36 / 1357.89|33 / 2109.41|31 / 4663.85|13 / 88.49|13 / -156.99|11 / -1034.31|5 / 85.86|
|NY cutoff 14:00|subset|148 / 6759.73|1.223|36 / 1357.89|33 / 2109.41|32 / 4667.04|14 / 39.94|16 / -575.22|12 / -925.19|5 / 85.86|
|NY cutoff 15:00|subset|156 / 6222.80|1.197|39 / 1390.93|33 / 2109.41|35 / 4386.25|16 / -249.24|16 / -575.22|12 / -925.19|5 / 85.86|
|NY cutoff 16:00|subset|157 / 6153.28|1.194|40 / 1321.41|33 / 2109.41|35 / 4386.25|16 / -249.24|16 / -575.22|12 / -925.19|5 / 85.86|
|Target 1R|replay|157 / 5684.80|1.206|40 / -311.69|33 / 1926.38|35 / 3959.49|16 / -1434.51|16 / -84.47|12 / 1544.58|5 / 85.02|
|Target 1.5R|replay|157 / 5693.52|1.183|40 / 281.72|33 / 1855.36|35 / 3558.28|16 / -760.66|16 / -823.99|12 / 1497.79|5 / 85.02|
|Target 2R|replay|157 / 6107.44|1.192|40 / 1300.03|33 / 2104.52|35 / 4378.63|16 / -255.89|16 / -579.36|12 / -925.51|5 / 85.02|
|Target 2.5R|replay|157 / 7514.45|1.237|40 / 2150.75|33 / 2089.61|35 / 4166.58|16 / 249.52|16 / -301.52|12 / -925.51|5 / 85.02|
|Target 3R|replay|157 / 8347.59|1.263|40 / 2750.75|33 / 1994.27|35 / 4021.20|16 / 502.10|16 / -80.24|12 / -925.51|5 / 85.02|


## Combined screen

|ID|Definition|Total|2023|2024|Balance DD|EURUSD|GBPUSD|USDJPY|USDCHF|USDCAD|AUDUSD|NZDUSD|
|---|---|---|---|---|---|---|---|---|---|---|---|---|
|A0|Recorded original A0|157 / 6153.28|107 / -1508.29|50 / 7661.57|7834.53|40 / 1321.41|33 / 2109.41|35 / 4386.25|16 / -249.24|16 / -575.22|12 / -925.19|5 / 85.86|
|2R replay|Replayed fixed-trade 2R control|157 / 6107.44|107 / -1537.47|50 / 7644.91|7851.67|40 / 1300.03|33 / 2104.52|35 / 4378.63|16 / -255.89|16 / -579.36|12 / -925.51|5 / 85.02|
|C1|2.5R; NY cutoff 13:00|142 / 8476.58|95 / -258.29|47 / 8734.87|7088.3|36 / 2187.84|33 / 2089.61|31 / 4444.16|13 / 587.63|13 / 116.99|11 / -1034.67|5 / 85.02|
|C2|3R; NY cutoff 13:00|142 / 9309.72|95 / 1113.81|47 / 8195.91|7088.3|36 / 2787.84|33 / 1994.27|31 / 4298.78|13 / 840.21|13 / 338.27|11 / -1034.67|5 / 85.02|
|C3|2.5R; London-only|50 / 5217.83|35 / 3306.72|15 / 1911.11|4428.45|13 / 2278.09|18 / 890.95|9 / 1668.53|4 / 868.03|2 / 733.47|3 / -1041.75|1 / -179.49|
|C4|3R; London-only|50 / 5257.43|35 / 4430.94|15 / 826.49|4428.45|13 / 2597.83|18 / 795.61|9 / 1275.27|4 / 855.21|2 / 954.75|3 / -1041.75|1 / -179.49|
|C5|3R; London including overlap|135 / 8563.07|92 / 729.34|43 / 7833.73|7088.3|35 / 2368.69|32 / 1471.67|28 / 4206.58|13 / 840.21|13 / 338.27|10 / -917.3|4 / 254.95|
|C6|1R; NY cutoff 13:00|142 / 5616.0|95 / -920.99|47 / 6536.99|4518.79|36 / -1305.53|33 / 1926.38|31 / 4237.07|13 / -1096.4|13 / 334.04|11 / 1435.42|5 / 85.02|


## Recorded selection rationale

The historical report generator (combined-screen/report.py lines 28-30) names C2 first on total profit and recovery, both years positive and less concentration than controls. It reports a 2023 PF of 1.05. It names C3 second on annual PF 1.34 and 1.53, lower drawdown and a ZAR 39.60 difference from C4 over only 35 and 15 trades. C1 trailed C2 overall by ZAR 833.14 despite the opposite ordering in 2024. C4 had 10 positive months versus 12 for C3. C5 overlapped C2. C6 had negative 2023 and 75.45% of total net from USDJPY. These are recorded post-result reasons. An earlier binding selection rule is UNVERIFIED.

C2 has a separate MT5 export in Part 01. Its 3R and 780-minute inputs belong to the A0 research EA. C3 is a London-only subset, not the A1 continuation family C. A separate C3 tester run is UNVERIFIED. A1 does not inherit either selection as its defaults.

## A1 studies and runs

S0-S3 and L0-L3 are analytical comparisons, not portfolio fills. The source reports treated S0 and L0 as benchmarks. A1-00 and 01-05 presets are listed in Part 01. Preset existence does not establish completed tests. No completed 01-05 full-window run verified here. The 0.8 DEV test stopped admitting after the April 21 peak event. The 2024 pass reused state and failed history initialization. See the diagnostic excerpt below. The 0.9 tests are short starts only. The retained failed, interrupted, analytical, market, pending and duplicate attempts appear separately in Part 01. Unarchived experiments and any additional runs outside the reviewed 2023-24 evidence are UNVERIFIED.

results/A1/A1-00-DEV-001-diagnostic.md (historical text, line numbers refer to that version)

~~~~text
1 # SnR_A1 · A1-00-DEV-001 diagnostic · 17 December 2026
2 
3 **113 closed trades, −ZAR 9,768.34.** The completed 2023 pass triggered the persistent peak equity breaker. The 2024 pass was invalid at startup. The two passes cannot support a continuous two-year performance claim. All results are exploratory, with provisional calendar and costs.
4 
5 ## Why trading ended on 21 April 2023
6 
7 At **15:31:16 server time (12:31:16 UTC)** the first latched risk record shows peak **100,261.56** (first observed 27 January 15:08:13 UTC), threshold **90,235.404** and equity **90,231.66**. The decline was **10,029.90 (10.004%)**. The daily reference was 90,693.45 and the daily latch was clear. The peak latch stayed set through year end. A1 continued evaluating signals, with 5,845 subsequent candidates and zero admissions.
8 
9 Both short breakout/retest positions went through SAFETY → EXIT_REQUEST (10009) → FINAL_EXIT with **PEAK_BREAKER** at the same timestamp. MT5 confirms market buys closing GBPUSD #224 (0.090 lots, deal #226 at 1.24043, −61.93) and AUDUSD #225 (0.133 lots, deal #227 at 0.67030, −399.86). Combined loss was 461.79.
10 
11 MT5 reports maximal equity drawdown of 9,957.25 (9.94%), 72.65 less than the checkpoint decline. A1 compares observed account equity to 90% of its own persistent peak (Risk.mqh:144). The HTML lacks the observation series needed to explain the difference. Preserve the latch and log peak, equity, threshold and observation time together for future comparisons.
12 
13 ## Run boundaries and 2024 blockers
14 
15 The HTML header spans 2023–24. The tester log shows a stopped attempt (suffix `-38`, excluded), then one requested two-year test split into 2023 and 2024 agent passes at 22:56:49 and 22:58:54. This is consistent with a forward split despite the intended continuous test. The exact UI selection is unconfirmed.
16 
17 * **State collision at 00:00:00 server time on 1 January 2024.** Both passes used the same agent and TesterRunId. Broker.mqh:641–657 forces recovery when the ID's file exists, even with CreateTesterRun=true. The last 2023 record and first 2024 observations retain peak 100,261.56 and peak latch 1 despite fresh equity of 100,000. Recovery blocks entries pending ownership and lock reconciliation (`RECOVERED_RUN_REQUIRES_RECONCILIATION`).
18 * **Unavailable history at 00:00:01.** The exploratory profile starts EURUSD M15 at UTC 1669586400 (28 November 2022 00:00 server). The 2024 agent's M15 cache begins 2 January 2023 09:00. ContextFeed.mqh:240–249 requires the exact origin and predecessor. The exact lookup failed with `MISSING_ORIGIN` before any candidate. The 2024 journal has valid=false, zero candidates, zero trades and unchanged balance. A fresh ID alone cannot resolve this.
19 * **Corrections to make later.** Verify forward and optimisation off for one continuous development pass. Give each independent test or pass an unused persistent ID, reject collisions on explicit creation and reserve reuse for explicit restart with full reconciliation. Preserve all prior checkpoints and capital latches. Preflight the scheduled origin, predecessor and warmup coverage on all symbols and frames before creating state. For standalone 2024 require an approved, fully covered warmup profile or the requisite history. Fail closed on gaps.
20 
21 ## Configuration and reconciliation
22 
23 All 35 logged inputs match A1-00-All-Setups.set except the intended TesterRunId override. **LevelSource=3 means A1_LEVEL_SWING → L1_SWING** (Foundation.mqh:5, Levels.mqh:276). The enum includes NONE at zero. All signals use L1. All setups and six detectors enabled, setup-specific regime, pattern admission off, market confirmation, 0.50 ATR buffer, spread/stop 0.10, fixed 2R, M0. EURUSD M15 real-tick mode, seven pairs, [REDACTED], ZAR 100,000 at 1:1000. HTML history quality 99% real ticks.
24 
25 The existing a1_report.py reconciled 113 positions to 226 deals against both HTML exports. Gross wins 14,038.67 less losses 23,807.01 = **−9,768.34**. Deal sum, trade net, tester profit and balance change agree to the cent. Final balance **90,231.66**. Run metadata shows TOTAL_MATCH and valid=true for 2023 only.
26 
27 ## Performance by signal context
28 
29 Reversals lost 5,428.08 and breakout/retests lost 4,410.49. Continuation had only two fills. The London-only group lost 10,023.40 across 55 trades. These overlapping group comparisons are descriptive, with no evidence here for changing filters.
30 
31 Candidates include post-breaker signals. N is the executed sample, joined by unique signal ID. PF divides positive net by absolute negative net. Win % counts positive trades. Mean R uses net / original monetary risk. A dash means unavailable or undefined. H1 is signal regime (breakout gating uses pre-break regime), H4 is S1 direction. Session is at signal. Exit rows apply only to closed trades.
32 
33 | Group | Candidates | Trades N | Net ZAR | PF | Win % | Mean R |
34 | --- | ---: | ---: | ---: | ---: | ---: | ---: |
35 | All | 8687 | 113 | -9,768.34 | 0.59 | 41.6 | -0.180 |
36 | Setup · Breakout Retest | 682 | 63 | -4,410.49 | 0.63 | 42.9 | -0.147 |
37 | Setup · Reversal | 7172 | 48 | -5,428.08 | 0.53 | 39.6 | -0.233 |
38 | Setup · Trend Continuation | 833 | 2 | 70.23 | 1.38 | 50.0 | 0.059 |
39 | H1 · Bearish Trend | 1312 | 8 | 169.56 | 1.23 | 50.0 | 0.031 |
40 | H1 · Bullish Trend | 1084 | 8 | -453.29 | 0.68 | 62.5 | -0.119 |
41 | H1 · Compression | 288 | 5 | -103.09 | 0.90 | 20.0 | -0.039 |
42 | H1 · Range | 1687 | 48 | -5,428.08 | 0.53 | 39.6 | -0.233 |
43 | H1 · Transitional | 4316 | 44 | -3,953.44 | 0.56 | 40.9 | -0.188 |
44 | H4 · Bearish | 2661 | 26 | 2,344.27 | 1.67 | 53.8 | 0.199 |
45 | H4 · Bullish | 3056 | 40 | -5,355.91 | 0.43 | 37.5 | -0.281 |
46 | H4 · Neutral | 2970 | 47 | -6,756.70 | 0.39 | 38.3 | -0.304 |
47 | Session · London | 2130 | 55 | -10,023.40 | 0.38 | 27.3 | -0.382 |
48 | Session · New York | 1200 | 13 | -154.31 | 0.92 | 53.8 | -0.026 |
49 | Session · Outside | 2923 | 0 | — | — | — | — |
50 | Session · Overlap | 2434 | 45 | 409.37 | 1.07 | 55.6 | 0.022 |
51 | Source · L1 Swing | 8687 | 113 | -9,768.34 | 0.59 | 41.6 | -0.180 |
52 | Pair · AUDUSD | 1301 | 15 | -1,742.04 | 0.47 | 40.0 | -0.251 |
53 | Pair · EURUSD | 1145 | 20 | -3,503.26 | 0.40 | 30.0 | -0.363 |
54 | Pair · GBPUSD | 1201 | 18 | -537.64 | 0.85 | 50.0 | -0.064 |
55 | Pair · NZDUSD | 1383 | 10 | 1,222.09 | 4.59 | 60.0 | 0.252 |
56 | Pair · USDCAD | 1239 | 15 | -719.23 | 0.77 | 40.0 | -0.092 |
57 | Pair · USDCHF | 1278 | 16 | -861.56 | 0.72 | 37.5 | -0.103 |
58 | Pair · USDJPY | 1140 | 19 | -3,626.70 | 0.20 | 42.1 | -0.403 |
59 | Side · Short | 4282 | 43 | -2,578.35 | 0.68 | 44.2 | -0.126 |
60 | Side · Long | 4405 | 70 | -7,189.99 | 0.54 | 40.0 | -0.213 |
61 | Exit · SL | — | 43 | -20,474.82 | 0.00 | 0.0 | -1.007 |
62 | Exit · TP | — | 6 | 5,551.06 | — | 100.0 | 2.011 |
63 | Exit · EOD | — | 62 | 5,617.21 | 2.96 | 66.1 | 0.192 |
64 | Exit · PEAK_BREAKER | — | 2 | -461.79 | 0.00 | 0.0 | -0.513 |
65 | Pattern · absent | 275 | 7 | -221.93 | 0.84 | 28.6 | -0.069 |
66 | Pattern · present | 8412 | 106 | -9,546.41 | 0.57 | 42.5 | -0.187 |
67 | Family · Double turn | 6651 | 85 | -7,952.15 | 0.57 | 40.0 | -0.193 |
68 | Family · Triangle | 540 | 5 | -528.84 | 0.46 | 40.0 | -0.218 |
69 | Family · Flag | 80 | 1 | -466.36 | 0.00 | 0.0 | -1.001 |
70 | Family · Wedge | 1479 | 18 | 285.60 | 1.10 | 50.0 | 0.041 |
71 | Family · Candle | 5736 | 76 | -5,159.52 | 0.66 | 46.1 | -0.140 |
72 | Family · Inside bar | 4484 | 66 | -5,930.19 | 0.59 | 42.4 | -0.189 |
73 | Confirmed alignment · Certain | 5738 | 57 | -4,488.54 | 0.63 | 45.6 | -0.162 |
74 | Confirmed alignment · Ambiguous | 625 | 1 | -477.13 | 0.00 | 0.0 | -1.008 |
75 | Confirmed alignment · No | 2324 | 55 | -4,802.67 | 0.57 | 38.2 | -0.183 |
76 
77 Pattern families overlap and include developing instances. Confirmed includes broken-out states. Aligned and confirmed masks overlap for 58 trades. One has developing and confirmed instances of the same family, so instance-level alignment is uncertain. The other 57 have unambiguous overlap. Individual pattern IDs and candle subtypes are unavailable in these research CSVs.
78 
79 ## Excursions in initial price R
80 
81 Mean favourable and adverse magnitudes use exit-side ticks from fill to just before closure. Thresholds count nonblank first-hit times, checked against MFE. Six trades closed at TP. None recorded +2R before the exit tick, which is excluded. These paths cannot establish alternative exit results.
82 
83 | Setup | N | Mean MFE | Mean MAE | ≥0.5R | ≥1R | ≥1.5R | ≥2R |
84 | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
85 | Reversal | 48 | 0.670 | 0.700 | 23 | 9 | 7 | 0 |
86 | Breakout Retest | 63 | 0.616 | 0.618 | 30 | 12 | 6 | 0 |
87 | Trend Continuation | 2 | 0.471 | 0.557 | 1 | 0 | 0 | 0 |
88 | All | 113 | 0.637 | 0.651 | 54 | 21 | 13 | 0 |
89 
90 ## Rejection funnel
91 
92 Each rejection row counts the recorded terminal reason once. The rows group related reasons without assuming the order of every broker check. Execution gate and risk/ownership are composite codes. All 768 risk/ownership rejections occurred after the breaker.
93 
94 | Stage or rejection | Reversal | Breakout/retest | Continuation | Total |
95 | --- | ---: | ---: | ---: | ---: |
96 | Identified | 7172 | 682 | 833 | 8687 |
97 | Of which after halt | 4811 | 476 | 558 | 5845 |
98 | Rejected · REGIME | 5689 | 0 | 798 | 6487 |
99 | Rejected · WARMUP | 153 | 41 | 2 | 196 |
100 | Rejected · SESSION | 530 | 38 | 14 | 582 |
101 | Rejected · SUPPRESSED | 61 | 34 | 0 | 95 |
102 | Rejected · SYMBOL_OCCUPIED | 59 | 12 | 0 | 71 |
103 | Rejected · DAILY_LINEAGE_LOCK | 3 | 1 | 0 | 4 |
104 | Rejected · EXECUTION_GATE | 167 | 108 | 3 | 278 |
105 | Rejected · SPREAD_LIMIT | 18 | 18 | 2 | 38 |
106 | Rejected · ADMISSION_HEADROOM | 29 | 24 | 2 | 55 |
107 | Rejected · RISK_OR_OWNERSHIP | 415 | 343 | 10 | 768 |
108 | Admitted | 48 | 63 | 2 | 113 |
109 | ENTRY_REQUEST | 48 | 63 | 2 | 113 |
110 | FILL | 48 | 63 | 2 | 113 |
111 | FINAL_EXIT | 48 | 63 | 2 | 113 |
112 
~~~~


## phase-1-structure-regime/returns.csv

Executable outcomes in ATR units. Phase 1 shows pooled years by pair and overall. Phase 2 includes diagnostic strata.

|pair|year|frame|method|population|horizon|priced|exec_atr|
|---|---|---|---|---|---|---|---|
|all|all|3600|S0|native|1h|84010|-0.35323184519430834|
|all|all|3600|S0|native|2h|77504|-0.34998166325983404|
|all|all|3600|S0|native|4h|64799|-0.34615459866900516|
|all|all|3600|S0|native|EOD|63210|-0.20820417207642497|
|all|all|3600|S1|native|1h|92405|-0.36035399962664727|
|all|all|3600|S1|native|2h|84816|-0.3616984112947279|
|all|all|3600|S1|native|4h|70191|-0.3562677932365623|
|all|all|3600|S1|native|EOD|70191|-0.3394658187513076|
|all|all|3600|S2|native|1h|141577|-0.3661102067761903|
|all|all|3600|S2|native|2h|130036|-0.3683522286811122|
|all|all|3600|S2|native|4h|107679|-0.3783413723444252|
|all|all|3600|S2|native|EOD|107013|-0.31583636783451013|
|all|all|3600|S3|native|1h|141577|-0.363470727693683|
|all|all|3600|S3|native|2h|130036|-0.3639345144792007|
|all|all|3600|S3|native|4h|107679|-0.36595008623980063|
|all|all|3600|S3|native|EOD|107013|-0.30194517692739414|
|all|all|3600|S0|common|1h|58928|-0.36045824292121875|
|all|all|3600|S0|common|2h|54131|-0.36604279183103244|
|all|all|3600|S0|common|4h|44930|-0.35828094183240666|
|all|all|3600|S0|common|EOD|44675|-0.21764071295054233|
|all|all|3600|S1|common|1h|58928|-0.35892121422771195|
|all|all|3600|S1|common|2h|54131|-0.3644546836686408|
|all|all|3600|S1|common|4h|44930|-0.36618721106647467|
|all|all|3600|S1|common|EOD|44675|-0.2973027898882778|
|all|all|3600|S2|common|1h|58928|-0.3905941600780784|
|all|all|3600|S2|common|2h|54131|-0.41826322874747907|
|all|all|3600|S2|common|4h|44930|-0.4341819578755225|
|all|all|3600|S2|common|EOD|44675|-0.2944393711484281|
|all|all|3600|S3|common|1h|58928|-0.37376494501544105|
|all|all|3600|S3|common|2h|54131|-0.37983977861717094|
|all|all|3600|S3|common|4h|44930|-0.38099640924494244|
|all|all|3600|S3|common|EOD|44675|-0.2831149077056231|
|all|all|3600|bullish|regime|1h|15536|-0.34437107180687226|
|all|all|3600|bullish|regime|2h|13929|-0.3538683651028902|
|all|all|3600|bullish|regime|4h|10996|-0.35645637641856515|
|all|all|3600|bullish|regime|EOD|11860|-0.2374338680330941|
|all|all|3600|bearish|regime|1h|18947|-0.32936234671638603|
|all|all|3600|bearish|regime|2h|17242|-0.31686973874362934|
|all|all|3600|bearish|regime|4h|14086|-0.2718168750702884|
|all|all|3600|bearish|regime|EOD|14355|-0.21272997878500408|
|all|all|3600|compression|regime|1h|2975|-0.5560122136940373|
|all|all|3600|compression|regime|2h|2946|-0.6028175921235236|
|all|all|3600|compression|regime|4h|2961|-0.4941167141089918|
|all|all|3600|compression|regime|EOD|2304|-0.005824816785285829|
|all|all|3600|ranging|regime|1h|49564|-0.3562978439822393|
|all|all|3600|ranging|regime|2h|45911|-0.3314171038839983|
|all|all|3600|ranging|regime|4h|38852|-0.28480091840098354|
|all|all|3600|ranging|regime|EOD|37458|-0.25862524078274435|
|all|all|3600|uncertain|regime|1h|54555|-0.34144681762907164|
|all|all|3600|uncertain|regime|2h|50008|-0.3440714368617805|
|all|all|3600|uncertain|regime|4h|40784|-0.3803587670494617|
|all|all|3600|uncertain|regime|EOD|41036|-0.2837046513635292|
|all|all|14400|S0|native|1h|86108|-0.3617067484330119|
|all|all|14400|S0|native|2h|79126|-0.36662474842971954|
|all|all|14400|S0|native|4h|65568|-0.3922195625136214|
|all|all|14400|S0|native|EOD|65542|-0.32334041719094353|
|all|all|14400|S1|native|1h|93912|-0.3630913620674853|
|all|all|14400|S1|native|2h|86167|-0.372530295056995|
|all|all|14400|S1|native|4h|71177|-0.38826612359822044|
|all|all|14400|S1|native|EOD|71159|-0.2966065266931272|
|all|all|14400|S2|native|1h|141577|-0.3626182628820653|
|all|all|14400|S2|native|2h|130036|-0.3730020862539205|
|all|all|14400|S2|native|4h|107679|-0.4143010630720096|
|all|all|14400|S2|native|EOD|107013|-0.3387523742258371|
|all|all|14400|S3|native|1h|141577|-0.37332644749065275|
|all|all|14400|S3|native|2h|130036|-0.3891702791734122|
|all|all|14400|S3|native|4h|107679|-0.4236647334558715|
|all|all|14400|S3|native|EOD|107013|-0.3531776026942956|
|all|all|14400|S0|common|1h|62121|-0.37222770759134155|
|all|all|14400|S0|common|2h|57122|-0.3900262114370076|
|all|all|14400|S0|common|4h|47406|-0.4493768129052452|
|all|all|14400|S0|common|EOD|47294|-0.39323012021471365|
|all|all|14400|S1|common|1h|62121|-0.3840877520733596|
|all|all|14400|S1|common|2h|57122|-0.41326966430760625|
|all|all|14400|S1|common|4h|47406|-0.4623954253428163|
|all|all|14400|S1|common|EOD|47294|-0.3777006846993796|
|all|all|14400|S2|common|1h|62121|-0.3756915760685462|
|all|all|14400|S2|common|2h|57122|-0.40864721768796497|
|all|all|14400|S2|common|4h|47406|-0.4704680013809456|
|all|all|14400|S2|common|EOD|47294|-0.43695805427352824|
|all|all|14400|S3|common|1h|62121|-0.38904154164833993|
|all|all|14400|S3|common|2h|57122|-0.4241736497655482|
|all|all|14400|S3|common|4h|47406|-0.49173527986635834|
|all|all|14400|S3|common|EOD|47294|-0.4317795991214532|
|all|all|14400|bullish|regime|1h|19096|-0.3366940711019197|
|all|all|14400|bullish|regime|2h|17470|-0.3063479764688939|
|all|all|14400|bullish|regime|4h|14423|-0.2303203531921026|
|all|all|14400|bullish|regime|EOD|14456|-0.07416007988663066|
|all|all|14400|bearish|regime|1h|18029|-0.3584575045862836|
|all|all|14400|bearish|regime|2h|16570|-0.37484796002619963|
|all|all|14400|bearish|regime|4h|13694|-0.4360422811268071|
|all|all|14400|bearish|regime|EOD|14273|-0.41063416669604624|
|all|all|14400|compression|regime|1h|1192|-0.4387985013094387|
|all|all|14400|compression|regime|2h|1147|-0.4677288512697251|
|all|all|14400|compression|regime|4h|1048|-0.5394216611878192|
|all|all|14400|compression|regime|EOD|848|0.07268829939304794|
|all|all|14400|ranging|regime|1h|47793|-0.35027200880880893|
|all|all|14400|ranging|regime|2h|43975|-0.3391378738442093|
|all|all|14400|ranging|regime|4h|36409|-0.3252950044470425|
|all|all|14400|ranging|regime|EOD|35054|-0.2595757238316789|
|all|all|14400|uncertain|regime|1h|55467|-0.37226354803793105|
|all|all|14400|uncertain|regime|2h|50874|-0.3883204329682054|
|all|all|14400|uncertain|regime|4h|42105|-0.4473796175442456|
|all|all|14400|uncertain|regime|EOD|42382|-0.407899737988895|
|AUDUSD|all|3600|S0|native|1h|11835|-0.3994349893954963|
|AUDUSD|all|3600|S0|native|2h|10859|-0.40941849827492455|
|AUDUSD|all|3600|S0|native|4h|9058|-0.44269948434059325|
|AUDUSD|all|3600|S0|native|EOD|8139|-0.5488814068756944|
|AUDUSD|all|3600|S1|native|1h|13280|-0.389763039170999|
|AUDUSD|all|3600|S1|native|2h|12200|-0.3587639732138536|
|AUDUSD|all|3600|S1|native|4h|10149|-0.26229477101390647|
|AUDUSD|all|3600|S1|native|EOD|9156|-0.3555241263617819|
|AUDUSD|all|3600|S2|native|1h|19954|-0.4102417057960599|
|AUDUSD|all|3600|S2|native|2h|18340|-0.4079459979636137|
|AUDUSD|all|3600|S2|native|4h|15207|-0.4126918240027501|
|AUDUSD|all|3600|S2|native|EOD|13543|-0.3055221262348788|
|AUDUSD|all|3600|S3|native|1h|19954|-0.39706396245242326|
|AUDUSD|all|3600|S3|native|2h|18340|-0.3863835338328081|
|AUDUSD|all|3600|S3|native|4h|15207|-0.34798289670376353|
|AUDUSD|all|3600|S3|native|EOD|13543|-0.22697620788704678|
|AUDUSD|all|3600|S0|common|1h|8720|-0.4126584777110618|
|AUDUSD|all|3600|S0|common|2h|7960|-0.4188193400894015|
|AUDUSD|all|3600|S0|common|4h|6630|-0.40323326700830325|
|AUDUSD|all|3600|S0|common|EOD|5956|-0.5453495018463519|
|AUDUSD|all|3600|S1|common|1h|8720|-0.4018901651073733|
|AUDUSD|all|3600|S1|common|2h|7960|-0.3731787368753598|
|AUDUSD|all|3600|S1|common|4h|6630|-0.27414038677042946|
|AUDUSD|all|3600|S1|common|EOD|5956|-0.36624182872971195|
|AUDUSD|all|3600|S2|common|1h|8720|-0.46927624667363854|
|AUDUSD|all|3600|S2|common|2h|7960|-0.5122478089488854|
|AUDUSD|all|3600|S2|common|4h|6630|-0.518117042039282|
|AUDUSD|all|3600|S2|common|EOD|5956|-0.41488643492902316|
|AUDUSD|all|3600|S3|common|1h|8720|-0.43614407624410745|
|AUDUSD|all|3600|S3|common|2h|7960|-0.4331401226061056|
|AUDUSD|all|3600|S3|common|4h|6630|-0.35433266900005506|
|AUDUSD|all|3600|S3|common|EOD|5956|-0.36974666634281766|
|AUDUSD|all|3600|bullish|regime|1h|1782|-0.5091631046123626|
|AUDUSD|all|3600|bullish|regime|2h|1581|-0.5504617770863388|
|AUDUSD|all|3600|bullish|regime|4h|1256|-0.5719314098788696|
|AUDUSD|all|3600|bullish|regime|EOD|1080|-1.1423856463478097|
|AUDUSD|all|3600|bearish|regime|1h|2988|-0.3226523644685338|
|AUDUSD|all|3600|bearish|regime|2h|2719|-0.2213445575776819|
|AUDUSD|all|3600|bearish|regime|4h|2226|0.06064360963403016|
|AUDUSD|all|3600|bearish|regime|EOD|2112|0.49280929236554166|
|AUDUSD|all|3600|compression|regime|1h|32|-2.273220722518051|
|AUDUSD|all|3600|compression|regime|2h|31|-4.779369275752889|
|AUDUSD|all|3600|compression|regime|4h|32|-4.8614974812656255|
|AUDUSD|all|3600|compression|regime|EOD|32|-6.197081379908813|
|AUDUSD|all|3600|ranging|regime|1h|7010|-0.36590966971358074|
|AUDUSD|all|3600|ranging|regime|2h|6481|-0.3105097532939299|
|AUDUSD|all|3600|ranging|regime|4h|5439|-0.2702233559518802|
|AUDUSD|all|3600|ranging|regime|EOD|4720|-0.07483113708011921|
|AUDUSD|all|3600|uncertain|regime|1h|8142|-0.4094970879687191|
|AUDUSD|all|3600|uncertain|regime|2h|7528|-0.4562576243311905|
|AUDUSD|all|3600|uncertain|regime|4h|6254|-0.5206529931556423|
|AUDUSD|all|3600|uncertain|regime|EOD|5599|-0.7793548729648295|
|AUDUSD|all|14400|S0|native|1h|12294|-0.4145706245348854|
|AUDUSD|all|14400|S0|native|2h|11313|-0.44563698343906344|
|AUDUSD|all|14400|S0|native|4h|9395|-0.5343176331895413|
|AUDUSD|all|14400|S0|native|EOD|8444|-0.3896833553094853|
|AUDUSD|all|14400|S1|native|1h|12655|-0.4129194048814057|
|AUDUSD|all|14400|S1|native|2h|11635|-0.4372709631769563|
|AUDUSD|all|14400|S1|native|4h|9684|-0.47137263838360405|
|AUDUSD|all|14400|S1|native|EOD|8663|-0.33618326896872947|
|AUDUSD|all|14400|S2|native|1h|19954|-0.41019876728226906|
|AUDUSD|all|14400|S2|native|2h|18340|-0.4404124982890532|
|AUDUSD|all|14400|S2|native|4h|15207|-0.5295231275990812|
|AUDUSD|all|14400|S2|native|EOD|13543|-0.48239558730577653|
|AUDUSD|all|14400|S3|native|1h|19954|-0.4262353718089339|
|AUDUSD|all|14400|S3|native|2h|18340|-0.47120935241215506|
|AUDUSD|all|14400|S3|native|4h|15207|-0.5772904569390204|
|AUDUSD|all|14400|S3|native|EOD|13543|-0.4877895497214174|
|AUDUSD|all|14400|S0|common|1h|8618|-0.4022335440978899|
|AUDUSD|all|14400|S0|common|2h|7944|-0.4157149155467363|
|AUDUSD|all|14400|S0|common|4h|6641|-0.4836554358700806|
|AUDUSD|all|14400|S0|common|EOD|5980|-0.3838339516859983|
|AUDUSD|all|14400|S1|common|1h|8618|-0.4327246619689561|
|AUDUSD|all|14400|S1|common|2h|7944|-0.470818690016849|
|AUDUSD|all|14400|S1|common|4h|6641|-0.5142218757836967|
|AUDUSD|all|14400|S1|common|EOD|5980|-0.2854921214028508|
|AUDUSD|all|14400|S2|common|1h|8618|-0.4648659959302305|
|AUDUSD|all|14400|S2|common|2h|7944|-0.5558844119162171|
|AUDUSD|all|14400|S2|common|4h|6641|-0.6874135926571399|
|AUDUSD|all|14400|S2|common|EOD|5980|-0.7030331585006012|
|AUDUSD|all|14400|S3|common|1h|8618|-0.4629531606935343|
|AUDUSD|all|14400|S3|common|2h|7944|-0.5336563252763635|
|AUDUSD|all|14400|S3|common|4h|6641|-0.6806231557254101|
|AUDUSD|all|14400|S3|common|EOD|5980|-0.7880969858591367|
|AUDUSD|all|14400|bullish|regime|1h|1977|-0.45282175281606857|
|AUDUSD|all|14400|bullish|regime|2h|1804|-0.5179160291100455|
|AUDUSD|all|14400|bullish|regime|4h|1498|-0.6135362802431797|
|AUDUSD|all|14400|bullish|regime|EOD|1328|-1.0364392216324583|
|AUDUSD|all|14400|bearish|regime|1h|2395|-0.4516802791429562|
|AUDUSD|all|14400|bearish|regime|2h|2201|-0.5086113551193747|
|AUDUSD|all|14400|bearish|regime|4h|1844|-0.7245628084682203|
|AUDUSD|all|14400|bearish|regime|EOD|1636|0.04719486214624338|
|AUDUSD|all|14400|compression|regime|1h|101|-0.5035849290510267|
|AUDUSD|all|14400|compression|regime|2h|98|-0.4073240613688035|
|AUDUSD|all|14400|compression|regime|4h|91|-0.05301697006358265|
|AUDUSD|all|14400|compression|regime|EOD|8|-4.459268905438007|
|AUDUSD|all|14400|ranging|regime|1h|7720|-0.40298055655157733|
|AUDUSD|all|14400|ranging|regime|2h|7101|-0.4170795577981518|
|AUDUSD|all|14400|ranging|regime|4h|5862|-0.4609231128756041|
|AUDUSD|all|14400|ranging|regime|EOD|4747|-0.40717488337896074|
|AUDUSD|all|14400|uncertain|regime|1h|7761|-0.4292733487823414|
|AUDUSD|all|14400|uncertain|regime|2h|7136|-0.474302229082297|
|AUDUSD|all|14400|uncertain|regime|4h|5912|-0.622818609321564|
|AUDUSD|all|14400|uncertain|regime|EOD|5824|-0.7200619027365208|
|EURUSD|all|3600|S0|native|1h|11379|-0.27761433418940223|
|EURUSD|all|3600|S0|native|2h|10498|-0.2655705426290093|
|EURUSD|all|3600|S0|native|4h|8814|-0.23802227615133187|
|EURUSD|all|3600|S0|native|EOD|7659|-0.18149230093707838|
|EURUSD|all|3600|S1|native|1h|12971|-0.28356721473197777|
|EURUSD|all|3600|S1|native|2h|11926|-0.2824933087657657|
|EURUSD|all|3600|S1|native|4h|9890|-0.22775072173384392|
|EURUSD|all|3600|S1|native|EOD|9263|-0.30678520047015095|
|EURUSD|all|3600|S2|native|1h|20423|-0.2897268723427189|
|EURUSD|all|3600|S2|native|2h|18744|-0.27620443366891784|
|EURUSD|all|3600|S2|native|4h|15497|-0.20956306165821723|
|EURUSD|all|3600|S2|native|EOD|14411|-0.3227110237723833|
|EURUSD|all|3600|S3|native|1h|20423|-0.30575072663068203|
|EURUSD|all|3600|S3|native|2h|18744|-0.30689690101490247|
|EURUSD|all|3600|S3|native|4h|15497|-0.2633481224946173|
|EURUSD|all|3600|S3|native|EOD|14411|-0.40747969428404734|
|EURUSD|all|3600|S0|common|1h|7713|-0.24774410505967037|
|EURUSD|all|3600|S0|common|2h|7093|-0.23376866682969244|
|EURUSD|all|3600|S0|common|4h|5917|-0.21218020743300545|
|EURUSD|all|3600|S0|common|EOD|5251|-0.19189657007355074|
|EURUSD|all|3600|S1|common|1h|7713|-0.22403290524843594|
|EURUSD|all|3600|S1|common|2h|7093|-0.2069643652687371|
|EURUSD|all|3600|S1|common|4h|5917|-0.12880183215669885|
|EURUSD|all|3600|S1|common|EOD|5251|-0.045545906212391074|
|EURUSD|all|3600|S2|common|1h|7713|-0.28836205256696085|
|EURUSD|all|3600|S2|common|2h|7093|-0.28832951543497587|
|EURUSD|all|3600|S2|common|4h|5917|-0.282045933493372|
|EURUSD|all|3600|S2|common|EOD|5251|-0.16737252279897188|
|EURUSD|all|3600|S3|common|1h|7713|-0.26305821274080143|
|EURUSD|all|3600|S3|common|2h|7093|-0.21802721685009366|
|EURUSD|all|3600|S3|common|4h|5917|-0.24371149338013823|
|EURUSD|all|3600|S3|common|EOD|5251|-0.21204338001933012|
|EURUSD|all|3600|bullish|regime|1h|2262|-0.36402303633401994|
|EURUSD|all|3600|bullish|regime|2h|2006|-0.4876415594382646|
|EURUSD|all|3600|bullish|regime|4h|1565|-0.682144911772516|
|EURUSD|all|3600|bullish|regime|EOD|1548|-0.7455066203987056|
|EURUSD|all|3600|bearish|regime|1h|2809|-0.24935455401172563|
|EURUSD|all|3600|bearish|regime|2h|2543|-0.24626360589354743|
|EURUSD|all|3600|bearish|regime|4h|2071|-0.12267261023076145|
|EURUSD|all|3600|bearish|regime|EOD|1992|-0.20586249534272533|
|EURUSD|all|3600|compression|regime|1h|609|-0.6262150396521248|
|EURUSD|all|3600|compression|regime|2h|600|-0.6533635719601348|
|EURUSD|all|3600|compression|regime|4h|617|-0.5443078708662319|
|EURUSD|all|3600|compression|regime|EOD|424|-1.4444209815071258|
|EURUSD|all|3600|ranging|regime|1h|6400|-0.21589943555399913|
|EURUSD|all|3600|ranging|regime|2h|5954|-0.1123996857972076|
|EURUSD|all|3600|ranging|regime|4h|5122|0.12163395550478108|
|EURUSD|all|3600|ranging|regime|EOD|4551|0.08547479471337865|
|EURUSD|all|3600|uncertain|regime|1h|8343|-0.2983246757941056|
|EURUSD|all|3600|uncertain|regime|2h|7641|-0.32331466220060856|
|EURUSD|all|3600|uncertain|regime|4h|6122|-0.4942845257753291|
|EURUSD|all|3600|uncertain|regime|EOD|5896|-0.44862510433544434|
|EURUSD|all|14400|S0|native|1h|13249|-0.32003472191642285|
|EURUSD|all|14400|S0|native|2h|12160|-0.33786440755895686|
|EURUSD|all|14400|S0|native|4h|10086|-0.38216123208923714|
|EURUSD|all|14400|S0|native|EOD|9179|-0.48055605797375245|
|EURUSD|all|14400|S1|native|1h|13025|-0.32277128600578076|
|EURUSD|all|14400|S1|native|2h|11944|-0.34959033348927077|
|EURUSD|all|14400|S1|native|4h|9844|-0.4003702053738944|
|EURUSD|all|14400|S1|native|EOD|9279|-0.13381949498155685|
|EURUSD|all|14400|S2|native|1h|20423|-0.29225659312076846|
|EURUSD|all|14400|S2|native|2h|18744|-0.29041730725158915|
|EURUSD|all|14400|S2|native|4h|15497|-0.26504316489399293|
|EURUSD|all|14400|S2|native|EOD|14411|-0.30079439944153297|
|EURUSD|all|14400|S3|native|1h|20423|-0.3194800537059731|
|EURUSD|all|14400|S3|native|2h|18744|-0.338308175024106|
|EURUSD|all|14400|S3|native|4h|15497|-0.3996326455246785|
|EURUSD|all|14400|S3|native|EOD|14411|-0.4502860154079306|
|EURUSD|all|14400|S0|common|1h|9097|-0.352005377619766|
|EURUSD|all|14400|S0|common|2h|8367|-0.3895765751927214|
|EURUSD|all|14400|S0|common|4h|6950|-0.49375864372408484|
|EURUSD|all|14400|S0|common|EOD|6359|-0.3978845997591189|
|EURUSD|all|14400|S1|common|1h|9097|-0.35871177863211484|
|EURUSD|all|14400|S1|common|2h|8367|-0.4063924996184667|
|EURUSD|all|14400|S1|common|4h|6950|-0.5195718405548592|
|EURUSD|all|14400|S1|common|EOD|6359|-0.20734863350269803|
|EURUSD|all|14400|S2|common|1h|9097|-0.35590330730332276|
|EURUSD|all|14400|S2|common|2h|8367|-0.42355447957829356|
|EURUSD|all|14400|S2|common|4h|6950|-0.5188891899329067|
|EURUSD|all|14400|S2|common|EOD|6359|-0.48629373962738853|
|EURUSD|all|14400|S3|common|1h|9097|-0.37885646850397625|
|EURUSD|all|14400|S3|common|2h|8367|-0.4619835925533914|
|EURUSD|all|14400|S3|common|4h|6950|-0.6510887368997714|
|EURUSD|all|14400|S3|common|EOD|6359|-0.5059519303703567|
|EURUSD|all|14400|bullish|regime|1h|2590|-0.3324182919261364|
|EURUSD|all|14400|bullish|regime|2h|2349|-0.3378367337851916|
|EURUSD|all|14400|bullish|regime|4h|1925|-0.20946515642977334|
|EURUSD|all|14400|bullish|regime|EOD|1968|0.5753554851863909|
|EURUSD|all|14400|bearish|regime|1h|3113|-0.3344601188242399|
|EURUSD|all|14400|bearish|regime|2h|2891|-0.4248661961674868|
|EURUSD|all|14400|bearish|regime|4h|2400|-0.5220690709547733|
|EURUSD|all|14400|bearish|regime|EOD|2243|-0.60014344435703|
|EURUSD|all|14400|compression|regime|1h|148|-0.6790368887857546|
|EURUSD|all|14400|compression|regime|2h|147|-0.7763581398948963|
|EURUSD|all|14400|compression|regime|4h|149|-1.5937576494970251|
|EURUSD|all|14400|compression|regime|EOD|80|-0.28053308189445875|
|EURUSD|all|14400|ranging|regime|1h|6243|-0.23586553027374113|
|EURUSD|all|14400|ranging|regime|2h|5766|-0.20821938284629884|
|EURUSD|all|14400|ranging|regime|4h|4797|-0.23254255110550723|
|EURUSD|all|14400|ranging|regime|EOD|3920|-0.7194182454114048|
|EURUSD|all|14400|uncertain|regime|1h|8329|-0.326923598945079|
|EURUSD|all|14400|uncertain|regime|2h|7591|-0.35840392890298|
|EURUSD|all|14400|uncertain|regime|4h|6226|-0.4484856423254825|
|EURUSD|all|14400|uncertain|regime|EOD|6200|-0.49246712553546296|
|GBPUSD|all|3600|S0|native|1h|12159|-0.27191627384171707|
|GBPUSD|all|3600|S0|native|2h|11230|-0.2598826290980305|
|GBPUSD|all|3600|S0|native|4h|9357|-0.22005635231287604|
|GBPUSD|all|3600|S0|native|EOD|9832|-0.15577356467669462|
|GBPUSD|all|3600|S1|native|1h|13582|-0.26954502141558767|
|GBPUSD|all|3600|S1|native|2h|12435|-0.2878579406126998|
|GBPUSD|all|3600|S1|native|4h|10217|-0.334153767251405|
|GBPUSD|all|3600|S1|native|EOD|11152|-0.46840360860242747|
|GBPUSD|all|3600|S2|native|1h|20733|-0.28859217223175243|
|GBPUSD|all|3600|S2|native|2h|19041|-0.2971012242974452|
|GBPUSD|all|3600|S2|native|4h|15747|-0.2608765321986483|
|GBPUSD|all|3600|S2|native|EOD|17044|-0.3597999102134672|
|GBPUSD|all|3600|S3|native|1h|20733|-0.2833010114178427|
|GBPUSD|all|3600|S3|native|2h|19041|-0.27698702607754794|
|GBPUSD|all|3600|S3|native|4h|15747|-0.25924392387944173|
|GBPUSD|all|3600|S3|native|EOD|17044|-0.25222674376056636|
|GBPUSD|all|3600|S0|common|1h|8470|-0.2608471542680278|
|GBPUSD|all|3600|S0|common|2h|7766|-0.24212878876603947|
|GBPUSD|all|3600|S0|common|4h|6406|-0.17474938723437525|
|GBPUSD|all|3600|S0|common|EOD|6812|-0.1141556857757979|
|GBPUSD|all|3600|S1|common|1h|8470|-0.26834746783868185|
|GBPUSD|all|3600|S1|common|2h|7766|-0.26987025630756717|
|GBPUSD|all|3600|S1|common|4h|6406|-0.30267556163070874|
|GBPUSD|all|3600|S1|common|EOD|6812|-0.42335696969991954|
|GBPUSD|all|3600|S2|common|1h|8470|-0.31344618070498864|
|GBPUSD|all|3600|S2|common|2h|7766|-0.34502234246167013|
|GBPUSD|all|3600|S2|common|4h|6406|-0.3198669052285277|
|GBPUSD|all|3600|S2|common|EOD|6812|-0.4545327184212527|
|GBPUSD|all|3600|S3|common|1h|8470|-0.3047826628644159|
|GBPUSD|all|3600|S3|common|2h|7766|-0.285741483080006|
|GBPUSD|all|3600|S3|common|4h|6406|-0.22758273202516358|
|GBPUSD|all|3600|S3|common|EOD|6812|-0.24851268436204485|
|GBPUSD|all|3600|bullish|regime|1h|2412|-0.17219249548895327|
|GBPUSD|all|3600|bullish|regime|2h|2188|-0.12417446405328551|
|GBPUSD|all|3600|bullish|regime|4h|1752|-0.05206813293860169|
|GBPUSD|all|3600|bullish|regime|EOD|2088|-0.3851761118295007|
|GBPUSD|all|3600|bearish|regime|1h|2522|-0.2804719967629972|
|GBPUSD|all|3600|bearish|regime|2h|2252|-0.32725008165682223|
|GBPUSD|all|3600|bearish|regime|4h|1761|-0.5241570339885879|
|GBPUSD|all|3600|bearish|regime|EOD|2080|-0.5243363956941871|
|GBPUSD|all|3600|compression|regime|1h|552|-0.20564968736207018|
|GBPUSD|all|3600|compression|regime|2h|543|-0.09327733851030036|
|GBPUSD|all|3600|compression|regime|4h|547|0.5144639194443431|
|GBPUSD|all|3600|compression|regime|EOD|484|1.3844215312672854|
|GBPUSD|all|3600|ranging|regime|1h|7132|-0.2651418356806709|
|GBPUSD|all|3600|ranging|regime|2h|6607|-0.2356066602077197|
|GBPUSD|all|3600|ranging|regime|4h|5620|-0.24982223555518368|
|GBPUSD|all|3600|ranging|regime|EOD|5904|-0.09325658713608201|
|GBPUSD|all|3600|uncertain|regime|1h|8115|-0.24861285421704055|
|GBPUSD|all|3600|uncertain|regime|2h|7451|-0.24149428263891393|
|GBPUSD|all|3600|uncertain|regime|4h|6067|-0.2557071079047978|
|GBPUSD|all|3600|uncertain|regime|EOD|6488|-0.19730496406519119|
|GBPUSD|all|14400|S0|native|1h|12583|-0.20544872556443436|
|GBPUSD|all|14400|S0|native|2h|11567|-0.12067460136387566|
|GBPUSD|all|14400|S0|native|4h|9576|0.06638096810111808|
|GBPUSD|all|14400|S0|native|EOD|10548|0.10632748547646426|
|GBPUSD|all|14400|S1|native|1h|13883|-0.258815524551183|
|GBPUSD|all|14400|S1|native|2h|12728|-0.2602627111721639|
|GBPUSD|all|14400|S1|native|4h|10453|-0.292338438805896|
|GBPUSD|all|14400|S1|native|EOD|11228|-0.38403586021219843|
|GBPUSD|all|14400|S2|native|1h|20733|-0.27168350695413496|
|GBPUSD|all|14400|S2|native|2h|19041|-0.27306279629708596|
|GBPUSD|all|14400|S2|native|4h|15747|-0.2970128193987951|
|GBPUSD|all|14400|S2|native|EOD|17044|-0.5491380460914257|
|GBPUSD|all|14400|S3|native|1h|20733|-0.27923541395688656|
|GBPUSD|all|14400|S3|native|2h|19041|-0.28474852045695004|
|GBPUSD|all|14400|S3|native|4h|15747|-0.29672291926425015|
|GBPUSD|all|14400|S3|native|EOD|17044|-0.4777512701587351|
|GBPUSD|all|14400|S0|common|1h|9222|-0.211395603122591|
|GBPUSD|all|14400|S0|common|2h|8467|-0.14522971008080143|
|GBPUSD|all|14400|S0|common|4h|6973|-0.03894331194480294|
|GBPUSD|all|14400|S0|common|EOD|7720|-0.03582842179416194|
|GBPUSD|all|14400|S1|common|1h|9222|-0.25239306018895175|
|GBPUSD|all|14400|S1|common|2h|8467|-0.2499133178534675|
|GBPUSD|all|14400|S1|common|4h|6973|-0.26412819428671347|
|GBPUSD|all|14400|S1|common|EOD|7720|-0.30364371001401796|
|GBPUSD|all|14400|S2|common|1h|9222|-0.2265689417876501|
|GBPUSD|all|14400|S2|common|2h|8467|-0.2004798043945779|
|GBPUSD|all|14400|S2|common|4h|6973|-0.17111938008224925|
|GBPUSD|all|14400|S2|common|EOD|7720|-0.33702427206671093|
|GBPUSD|all|14400|S3|common|1h|9222|-0.2480587413718259|
|GBPUSD|all|14400|S3|common|2h|8467|-0.20980723083675254|
|GBPUSD|all|14400|S3|common|4h|6973|-0.13088819697540716|
|GBPUSD|all|14400|S3|common|EOD|7720|-0.29277988736229227|
|GBPUSD|all|14400|bullish|regime|1h|2761|-0.1811583351269741|
|GBPUSD|all|14400|bullish|regime|2h|2527|-0.09552958082552036|
|GBPUSD|all|14400|bullish|regime|4h|2055|0.015017566302887952|
|GBPUSD|all|14400|bullish|regime|EOD|2124|-0.24758953428784683|
|GBPUSD|all|14400|bearish|regime|1h|2500|-0.2628573258994044|
|GBPUSD|all|14400|bearish|regime|2h|2289|-0.25659346654477705|
|GBPUSD|all|14400|bearish|regime|4h|1849|-0.36891286082403907|
|GBPUSD|all|14400|bearish|regime|EOD|2216|-0.6859173650834562|
|GBPUSD|all|14400|compression|regime|1h|48|-1.0315528768974176|
|GBPUSD|all|14400|compression|regime|2h|48|-1.7458397599995845|
|GBPUSD|all|14400|compression|regime|4h|47|-2.7946677960392394|
|GBPUSD|all|14400|compression|regime|EOD|48|-1.5080890677851198|
|GBPUSD|all|14400|ranging|regime|1h|7044|-0.2246986437715747|
|GBPUSD|all|14400|ranging|regime|2h|6471|-0.15770391006685633|
|GBPUSD|all|14400|ranging|regime|4h|5351|-0.01560902676344588|
|GBPUSD|all|14400|ranging|regime|EOD|6044|0.13479764133249134|
|GBPUSD|all|14400|uncertain|regime|1h|8380|-0.26740761613653263|
|GBPUSD|all|14400|uncertain|regime|2h|7706|-0.27758681961309284|
|GBPUSD|all|14400|uncertain|regime|4h|6445|-0.35369749361819247|
|GBPUSD|all|14400|uncertain|regime|EOD|6612|-0.38519165671089645|
|NZDUSD|all|3600|S0|native|1h|12178|-0.5452853990843153|
|NZDUSD|all|3600|S0|native|2h|11215|-0.5565857467998228|
|NZDUSD|all|3600|S0|native|4h|9435|-0.5549183135738928|
|NZDUSD|all|3600|S0|native|EOD|7934|-0.14792624862907602|
|NZDUSD|all|3600|S1|native|1h|12675|-0.5375980022544993|
|NZDUSD|all|3600|S1|native|2h|11596|-0.5570260780432778|
|NZDUSD|all|3600|S1|native|4h|9541|-0.6303179095421124|
|NZDUSD|all|3600|S1|native|EOD|8286|-0.6118465674584086|
|NZDUSD|all|3600|S2|native|1h|19139|-0.5504484175156725|
|NZDUSD|all|3600|S2|native|2h|17514|-0.549079741213716|
|NZDUSD|all|3600|S2|native|4h|14531|-0.5594409959001412|
|NZDUSD|all|3600|S2|native|EOD|12561|-0.44829908590729683|
|NZDUSD|all|3600|S3|native|1h|19139|-0.5352439629996101|
|NZDUSD|all|3600|S3|native|2h|17514|-0.522503993494618|
|NZDUSD|all|3600|S3|native|4h|14531|-0.49769193183739424|
|NZDUSD|all|3600|S3|native|EOD|12561|-0.4416476660739068|
|NZDUSD|all|3600|S0|common|1h|8776|-0.5578050732433619|
|NZDUSD|all|3600|S0|common|2h|8057|-0.6058570994945923|
|NZDUSD|all|3600|S0|common|4h|6687|-0.7068375905137977|
|NZDUSD|all|3600|S0|common|EOD|5758|-0.2867509629498441|
|NZDUSD|all|3600|S1|common|1h|8776|-0.5280514323450946|
|NZDUSD|all|3600|S1|common|2h|8057|-0.540979619151473|
|NZDUSD|all|3600|S1|common|4h|6687|-0.6389722599324417|
|NZDUSD|all|3600|S1|common|EOD|5758|-0.5802159225607774|
|NZDUSD|all|3600|S2|common|1h|8776|-0.5779940933670066|
|NZDUSD|all|3600|S2|common|2h|8057|-0.628990580337489|
|NZDUSD|all|3600|S2|common|4h|6687|-0.7159426491426406|
|NZDUSD|all|3600|S2|common|EOD|5758|-0.5888291514318806|
|NZDUSD|all|3600|S3|common|1h|8776|-0.5639843092951441|
|NZDUSD|all|3600|S3|common|2h|8057|-0.6213059708735359|
|NZDUSD|all|3600|S3|common|4h|6687|-0.7360491038372665|
|NZDUSD|all|3600|S3|common|EOD|5758|-0.5985882084381379|
|NZDUSD|all|3600|bullish|regime|1h|1743|-0.6154812109654789|
|NZDUSD|all|3600|bullish|regime|2h|1560|-0.7143660307048186|
|NZDUSD|all|3600|bullish|regime|4h|1203|-0.8277675314975802|
|NZDUSD|all|3600|bullish|regime|EOD|1144|-0.8047295106654284|
|NZDUSD|all|3600|bearish|regime|1h|3022|-0.5010756068199181|
|NZDUSD|all|3600|bearish|regime|2h|2769|-0.517872702985726|
|NZDUSD|all|3600|bearish|regime|4h|2330|-0.560706294548393|
|NZDUSD|all|3600|bearish|regime|EOD|1900|0.09341303693874686|
|NZDUSD|all|3600|compression|regime|1h|87|-0.9332009028773095|
|NZDUSD|all|3600|compression|regime|2h|89|-1.8532971868361439|
|NZDUSD|all|3600|compression|regime|4h|91|-2.6125521124653543|
|NZDUSD|all|3600|compression|regime|EOD|60|-2.4974263992065384|
|NZDUSD|all|3600|ranging|regime|1h|7050|-0.5119961993069851|
|NZDUSD|all|3600|ranging|regime|2h|6491|-0.44495975786095165|
|NZDUSD|all|3600|ranging|regime|4h|5432|-0.3563541628021807|
|NZDUSD|all|3600|ranging|regime|EOD|4843|-0.35980458580109187|
|NZDUSD|all|3600|uncertain|regime|1h|7237|-0.545576080974381|
|NZDUSD|all|3600|uncertain|regime|2h|6605|-0.5990728387220815|
|NZDUSD|all|3600|uncertain|regime|4h|5475|-0.7468263842632284|
|NZDUSD|all|3600|uncertain|regime|EOD|4614|-1.0141348711826361|
|NZDUSD|all|14400|S0|native|1h|11558|-0.5446518065129011|
|NZDUSD|all|14400|S0|native|2h|10552|-0.5604796569064301|
|NZDUSD|all|14400|S0|native|4h|8743|-0.5986415870209716|
|NZDUSD|all|14400|S0|native|EOD|7663|-0.5920670415981925|
|NZDUSD|all|14400|S1|native|1h|12728|-0.5752823455039547|
|NZDUSD|all|14400|S1|native|2h|11614|-0.6076175143457951|
|NZDUSD|all|14400|S1|native|4h|9568|-0.6896613311753325|
|NZDUSD|all|14400|S1|native|EOD|8229|-0.7073870498652046|
|NZDUSD|all|14400|S2|native|1h|19139|-0.5393406575730051|
|NZDUSD|all|14400|S2|native|2h|17514|-0.5551000718440964|
|NZDUSD|all|14400|S2|native|4h|14531|-0.61359611750427|
|NZDUSD|all|14400|S2|native|EOD|12561|-0.4303455857029145|
|NZDUSD|all|14400|S3|native|1h|19139|-0.5662251024582954|
|NZDUSD|all|14400|S3|native|2h|17514|-0.6061666130238541|
|NZDUSD|all|14400|S3|native|4h|14531|-0.6880267726793836|
|NZDUSD|all|14400|S3|native|EOD|12561|-0.5507232322641546|
|NZDUSD|all|14400|S0|common|1h|8449|-0.566848306668343|
|NZDUSD|all|14400|S0|common|2h|7705|-0.6021494502014039|
|NZDUSD|all|14400|S0|common|4h|6390|-0.6854166969541965|
|NZDUSD|all|14400|S0|common|EOD|5351|-0.7444298901420098|
|NZDUSD|all|14400|S1|common|1h|8449|-0.5801587016362365|
|NZDUSD|all|14400|S1|common|2h|7705|-0.620290405866666|
|NZDUSD|all|14400|S1|common|4h|6390|-0.7098595655504311|
|NZDUSD|all|14400|S1|common|EOD|5351|-1.0893259276190415|
|NZDUSD|all|14400|S2|common|1h|8449|-0.5321406217566853|
|NZDUSD|all|14400|S2|common|2h|7705|-0.543577712175392|
|NZDUSD|all|14400|S2|common|4h|6390|-0.5495769938799203|
|NZDUSD|all|14400|S2|common|EOD|5351|-0.6916674771790967|
|NZDUSD|all|14400|S3|common|1h|8449|-0.5652681050201774|
|NZDUSD|all|14400|S3|common|2h|7705|-0.6023958554142417|
|NZDUSD|all|14400|S3|common|4h|6390|-0.6511509918398182|
|NZDUSD|all|14400|S3|common|EOD|5351|-0.7289298658889172|
|NZDUSD|all|14400|bullish|regime|1h|2075|-0.6580255971213628|
|NZDUSD|all|14400|bullish|regime|2h|1890|-0.7340544486218094|
|NZDUSD|all|14400|bullish|regime|4h|1582|-0.9180968652973186|
|NZDUSD|all|14400|bullish|regime|EOD|892|-1.3872057208362685|
|NZDUSD|all|14400|bearish|regime|1h|2313|-0.5754648154077262|
|NZDUSD|all|14400|bearish|regime|2h|2091|-0.5453810388148713|
|NZDUSD|all|14400|bearish|regime|4h|1731|-0.5849541341761313|
|NZDUSD|all|14400|bearish|regime|EOD|1606|-0.36211583690682114|
|NZDUSD|all|14400|compression|regime|1h|0||
|NZDUSD|all|14400|compression|regime|2h|0||
|NZDUSD|all|14400|compression|regime|4h|0||
|NZDUSD|all|14400|compression|regime|EOD|0||
|NZDUSD|all|14400|ranging|regime|1h|7138|-0.5445706340556954|
|NZDUSD|all|14400|ranging|regime|2h|6538|-0.564523800792055|
|NZDUSD|all|14400|ranging|regime|4h|5420|-0.6080259106764683|
|NZDUSD|all|14400|ranging|regime|EOD|5095|-0.7299417937000399|
|NZDUSD|all|14400|uncertain|regime|1h|7613|-0.5091181270795313|
|NZDUSD|all|14400|uncertain|regime|2h|6995|-0.47929723948140185|
|NZDUSD|all|14400|uncertain|regime|4h|5798|-0.47326716793079526|
|NZDUSD|all|14400|uncertain|regime|EOD|4968|-0.696976276763917|
|USDCAD|all|3600|S0|native|1h|11958|-0.4390001882862381|
|USDCAD|all|3600|S0|native|2h|11099|-0.46912420758611834|
|USDCAD|all|3600|S0|native|4h|9267|-0.5335088690066022|
|USDCAD|all|3600|S0|native|EOD|9160|-0.34999516858433305|
|USDCAD|all|3600|S1|native|1h|13202|-0.4134159277135124|
|USDCAD|all|3600|S1|native|2h|12102|-0.39862148702584843|
|USDCAD|all|3600|S1|native|4h|10045|-0.302321418379698|
|USDCAD|all|3600|S1|native|EOD|10084|-0.18893699039159204|
|USDCAD|all|3600|S2|native|1h|20572|-0.4390764974856212|
|USDCAD|all|3600|S2|native|2h|18937|-0.4775618578776974|
|USDCAD|all|3600|S2|native|4h|15730|-0.6260808565229151|
|USDCAD|all|3600|S2|native|EOD|15656|-0.6344143200913896|
|USDCAD|all|3600|S3|native|1h|20572|-0.4479521478143111|
|USDCAD|all|3600|S3|native|2h|18937|-0.4859860124611242|
|USDCAD|all|3600|S3|native|4h|15730|-0.6068680583324999|
|USDCAD|all|3600|S3|native|EOD|15656|-0.561747002107319|
|USDCAD|all|3600|S0|common|1h|8143|-0.433386004150386|
|USDCAD|all|3600|S0|common|2h|7496|-0.4635995518889625|
|USDCAD|all|3600|S0|common|4h|6174|-0.451120511650967|
|USDCAD|all|3600|S0|common|EOD|6388|-0.25858402778207074|
|USDCAD|all|3600|S1|common|1h|8143|-0.45888728749591|
|USDCAD|all|3600|S1|common|2h|7496|-0.5052645626641369|
|USDCAD|all|3600|S1|common|4h|6174|-0.49412572913851177|
|USDCAD|all|3600|S1|common|EOD|6388|-0.36207137221220986|
|USDCAD|all|3600|S2|common|1h|8143|-0.46600174294084723|
|USDCAD|all|3600|S2|common|2h|7496|-0.5290408406541958|
|USDCAD|all|3600|S2|common|4h|6174|-0.6806846456481007|
|USDCAD|all|3600|S2|common|EOD|6388|-0.5202661814906322|
|USDCAD|all|3600|S3|common|1h|8143|-0.4593072233074685|
|USDCAD|all|3600|S3|common|2h|7496|-0.5037768754971063|
|USDCAD|all|3600|S3|common|4h|6174|-0.5154970260403279|
|USDCAD|all|3600|S3|common|EOD|6388|-0.4274369907853403|
|USDCAD|all|3600|bullish|regime|1h|2651|-0.3018515632333764|
|USDCAD|all|3600|bullish|regime|2h|2367|-0.1888544034460911|
|USDCAD|all|3600|bullish|regime|4h|1875|-0.034441633637451556|
|USDCAD|all|3600|bullish|regime|EOD|1956|0.5581529402718053|
|USDCAD|all|3600|bearish|regime|1h|2280|-0.40329973294010074|
|USDCAD|all|3600|bearish|regime|2h|2066|-0.4539001589426569|
|USDCAD|all|3600|bearish|regime|4h|1637|-0.3863199182852519|
|USDCAD|all|3600|bearish|regime|EOD|1796|-0.46730253873061883|
|USDCAD|all|3600|compression|regime|1h|601|-0.7482903359601252|
|USDCAD|all|3600|compression|regime|2h|600|-0.9034092288053382|
|USDCAD|all|3600|compression|regime|4h|609|-1.063116491183066|
|USDCAD|all|3600|compression|regime|EOD|424|-2.243228142384556|
|USDCAD|all|3600|ranging|regime|1h|7938|-0.4068252109176901|
|USDCAD|all|3600|ranging|regime|2h|7390|-0.4039306561215362|
|USDCAD|all|3600|ranging|regime|4h|6277|-0.36796391773710596|
|USDCAD|all|3600|ranging|regime|EOD|5916|-0.6194246995847241|
|USDCAD|all|3600|uncertain|regime|1h|7102|-0.41022360058060653|
|USDCAD|all|3600|uncertain|regime|2h|6514|-0.4152906763767908|
|USDCAD|all|3600|uncertain|regime|4h|5332|-0.33845780226220795|
|USDCAD|all|3600|uncertain|regime|EOD|5564|-0.054999946192655566|
|USDCAD|all|14400|S0|native|1h|11500|-0.4478373971018152|
|USDCAD|all|14400|S0|native|2h|10603|-0.47687194986479486|
|USDCAD|all|14400|S0|native|4h|8792|-0.5476902879750354|
|USDCAD|all|14400|S0|native|EOD|8852|-0.4446276676043848|
|USDCAD|all|14400|S1|native|1h|13436|-0.4064052538611894|
|USDCAD|all|14400|S1|native|2h|12368|-0.3836897304738109|
|USDCAD|all|14400|S1|native|4h|10237|-0.3032598479612961|
|USDCAD|all|14400|S1|native|EOD|10364|-0.14570421311465215|
|USDCAD|all|14400|S2|native|1h|20572|-0.43772953507043966|
|USDCAD|all|14400|S2|native|2h|18937|-0.4630670735586071|
|USDCAD|all|14400|S2|native|4h|15730|-0.5640126319936931|
|USDCAD|all|14400|S2|native|EOD|15656|-0.3969417044702283|
|USDCAD|all|14400|S3|native|1h|20572|-0.43453786709276593|
|USDCAD|all|14400|S3|native|2h|18937|-0.44376777634559605|
|USDCAD|all|14400|S3|native|4h|15730|-0.49370386134947414|
|USDCAD|all|14400|S3|native|EOD|15656|-0.3787535134858641|
|USDCAD|all|14400|S0|common|1h|8573|-0.45772568717237344|
|USDCAD|all|14400|S0|common|2h|7920|-0.494081103946288|
|USDCAD|all|14400|S0|common|4h|6577|-0.5615273281216964|
|USDCAD|all|14400|S0|common|EOD|6608|-0.6440138600905058|
|USDCAD|all|14400|S1|common|1h|8573|-0.4421185831022106|
|USDCAD|all|14400|S1|common|2h|7920|-0.45122842672121266|
|USDCAD|all|14400|S1|common|4h|6577|-0.4131411253260101|
|USDCAD|all|14400|S1|common|EOD|6608|-0.38016936146608676|
|USDCAD|all|14400|S2|common|1h|8573|-0.4320187859775096|
|USDCAD|all|14400|S2|common|2h|7920|-0.4437809588689701|
|USDCAD|all|14400|S2|common|4h|6577|-0.45191538176895|
|USDCAD|all|14400|S2|common|EOD|6608|-0.6021810497401698|
|USDCAD|all|14400|S3|common|1h|8573|-0.41093473035739797|
|USDCAD|all|14400|S3|common|2h|7920|-0.3924008833816149|
|USDCAD|all|14400|S3|common|4h|6577|-0.3599987184638983|
|USDCAD|all|14400|S3|common|EOD|6608|-0.4871482586125058|
|USDCAD|all|14400|bullish|regime|1h|3950|-0.3679549124526297|
|USDCAD|all|14400|bullish|regime|2h|3636|-0.3075996734430827|
|USDCAD|all|14400|bullish|regime|4h|3004|-0.22276112524174602|
|USDCAD|all|14400|bullish|regime|EOD|3164|-0.28552556187014516|
|USDCAD|all|14400|bearish|regime|1h|2000|-0.41202056345447186|
|USDCAD|all|14400|bearish|regime|2h|1856|-0.4080051585169278|
|USDCAD|all|14400|bearish|regime|4h|1547|-0.4084189880947869|
|USDCAD|all|14400|bearish|regime|EOD|1544|-1.047616449315254|
|USDCAD|all|14400|compression|regime|1h|48|-0.5201734047541748|
|USDCAD|all|14400|compression|regime|2h|48|0.3669633694834164|
|USDCAD|all|14400|compression|regime|4h|48|1.2935260223757996|
|USDCAD|all|14400|compression|regime|EOD|48|-0.22753718750912047|
|USDCAD|all|14400|ranging|regime|1h|5942|-0.38513079410834755|
|USDCAD|all|14400|ranging|regime|2h|5480|-0.33913422828697387|
|USDCAD|all|14400|ranging|regime|4h|4540|-0.18798971674431203|
|USDCAD|all|14400|ranging|regime|EOD|4192|-0.2756251190270416|
|USDCAD|all|14400|uncertain|regime|1h|8632|-0.43934379822248804|
|USDCAD|all|14400|uncertain|regime|2h|7917|-0.47366574890269003|
|USDCAD|all|14400|uncertain|regime|4h|6591|-0.5314507027514266|
|USDCAD|all|14400|uncertain|regime|EOD|6708|-0.42600389984038284|
|USDCHF|all|3600|S0|native|1h|11587|-0.3748533460025012|
|USDCHF|all|3600|S0|native|2h|10719|-0.37113908329729767|
|USDCHF|all|3600|S0|native|4h|9011|-0.2924794136954332|
|USDCHF|all|3600|S0|native|EOD|8851|-0.21890055391658472|
|USDCHF|all|3600|S1|native|1h|13124|-0.4084397933063663|
|USDCHF|all|3600|S1|native|2h|12084|-0.4103492410506127|
|USDCHF|all|3600|S1|native|4h|10050|-0.43520197779128056|
|USDCHF|all|3600|S1|native|EOD|10095|-0.25087248720268446|
|USDCHF|all|3600|S2|native|1h|20045|-0.4114765423242117|
|USDCHF|all|3600|S2|native|2h|18427|-0.4332941593170496|
|USDCHF|all|3600|S2|native|4h|15237|-0.4641019634594028|
|USDCHF|all|3600|S2|native|EOD|15399|-0.385102522469072|
|USDCHF|all|3600|S3|native|1h|20045|-0.3922560870622926|
|USDCHF|all|3600|S3|native|2h|18427|-0.40552966561290127|
|USDCHF|all|3600|S3|native|4h|15237|-0.45282405501933704|
|USDCHF|all|3600|S3|native|EOD|15399|-0.3669834033298245|
|USDCHF|all|3600|S0|common|1h|7940|-0.39858511205635805|
|USDCHF|all|3600|S0|common|2h|7339|-0.4015354123998302|
|USDCHF|all|3600|S0|common|4h|6178|-0.36681767634059964|
|USDCHF|all|3600|S0|common|EOD|6163|-0.21871446118300783|
|USDCHF|all|3600|S1|common|1h|7940|-0.39807273138406185|
|USDCHF|all|3600|S1|common|2h|7339|-0.40875216967589756|
|USDCHF|all|3600|S1|common|4h|6178|-0.4726501282386442|
|USDCHF|all|3600|S1|common|EOD|6163|-0.2436469426918457|
|USDCHF|all|3600|S2|common|1h|7940|-0.40766909736876783|
|USDCHF|all|3600|S2|common|2h|7339|-0.4184602735975182|
|USDCHF|all|3600|S2|common|4h|6178|-0.4461802553808907|
|USDCHF|all|3600|S2|common|EOD|6163|-0.273437804575262|
|USDCHF|all|3600|S3|common|1h|7940|-0.40014588413288826|
|USDCHF|all|3600|S3|common|2h|7339|-0.4077674005718621|
|USDCHF|all|3600|S3|common|4h|6178|-0.4585212440846903|
|USDCHF|all|3600|S3|common|EOD|6163|-0.3307413639923558|
|USDCHF|all|3600|bullish|regime|1h|2027|-0.4299295679545164|
|USDCHF|all|3600|bullish|regime|2h|1814|-0.5141029916183716|
|USDCHF|all|3600|bullish|regime|4h|1417|-0.7034277206225448|
|USDCHF|all|3600|bullish|regime|EOD|1520|-0.696182676124705|
|USDCHF|all|3600|bearish|regime|1h|2653|-0.3552995126004085|
|USDCHF|all|3600|bearish|regime|2h|2428|-0.2529030867740401|
|USDCHF|all|3600|bearish|regime|4h|1997|-0.12697542103232748|
|USDCHF|all|3600|bearish|regime|EOD|2055|-0.24640000365226256|
|USDCHF|all|3600|compression|regime|1h|631|-0.40763170223719764|
|USDCHF|all|3600|compression|regime|2h|633|-0.14075689554185647|
|USDCHF|all|3600|compression|regime|4h|639|-0.007380343705495279|
|USDCHF|all|3600|compression|regime|EOD|440|1.0999702655218782|
|USDCHF|all|3600|ranging|regime|1h|7206|-0.46075211327660315|
|USDCHF|all|3600|ranging|regime|2h|6678|-0.5222053399631075|
|USDCHF|all|3600|ranging|regime|4h|5624|-0.5780841605195557|
|USDCHF|all|3600|ranging|regime|EOD|5580|-0.7119405892251499|
|USDCHF|all|3600|uncertain|regime|1h|7528|-0.3525626035277017|
|USDCHF|all|3600|uncertain|regime|2h|6874|-0.30481033110728695|
|USDCHF|all|3600|uncertain|regime|4h|5560|-0.29451422420390116|
|USDCHF|all|3600|uncertain|regime|EOD|5804|-0.14566364042194918|
|USDCHF|all|14400|S0|native|1h|12028|-0.4363774550840827|
|USDCHF|all|14400|S0|native|2h|11094|-0.4861655632719634|
|USDCHF|all|14400|S0|native|4h|9201|-0.6364497417480105|
|USDCHF|all|14400|S0|native|EOD|9240|-0.6428824986162234|
|USDCHF|all|14400|S1|native|1h|13616|-0.40116987433546164|
|USDCHF|all|14400|S1|native|2h|12499|-0.4229216400579571|
|USDCHF|all|14400|S1|native|4h|10321|-0.41794309438430094|
|USDCHF|all|14400|S1|native|EOD|10624|-0.4245343215983807|
|USDCHF|all|14400|S2|native|1h|20045|-0.4107907001796939|
|USDCHF|all|14400|S2|native|2h|18427|-0.4534379237077283|
|USDCHF|all|14400|S2|native|4h|15237|-0.5424187320234292|
|USDCHF|all|14400|S2|native|EOD|15399|-0.4689497574792265|
|USDCHF|all|14400|S3|native|1h|20045|-0.3815217511945768|
|USDCHF|all|14400|S3|native|2h|18427|-0.3784196278073639|
|USDCHF|all|14400|S3|native|4h|15237|-0.3465277136604659|
|USDCHF|all|14400|S3|native|EOD|15399|-0.24971781712038416|
|USDCHF|all|14400|S0|common|1h|8892|-0.4453619630051255|
|USDCHF|all|14400|S0|common|2h|8222|-0.5077012405962459|
|USDCHF|all|14400|S0|common|4h|6860|-0.6750049703952156|
|USDCHF|all|14400|S0|common|EOD|6928|-0.6382737404366264|
|USDCHF|all|14400|S1|common|1h|8892|-0.4485590521931574|
|USDCHF|all|14400|S1|common|2h|8222|-0.5175895680697027|
|USDCHF|all|14400|S1|common|4h|6860|-0.6130293851528523|
|USDCHF|all|14400|S1|common|EOD|6928|-0.4782462015709825|
|USDCHF|all|14400|S2|common|1h|8892|-0.4578288048813444|
|USDCHF|all|14400|S2|common|2h|8222|-0.5451775443603982|
|USDCHF|all|14400|S2|common|4h|6860|-0.7558564404344504|
|USDCHF|all|14400|S2|common|EOD|6928|-0.5886633756667411|
|USDCHF|all|14400|S3|common|1h|8892|-0.4161252706879513|
|USDCHF|all|14400|S3|common|2h|8222|-0.4535277002521506|
|USDCHF|all|14400|S3|common|4h|6860|-0.5374899829243183|
|USDCHF|all|14400|S3|common|EOD|6928|-0.3980772163680309|
|USDCHF|all|14400|bullish|regime|1h|2533|-0.39726549765159175|
|USDCHF|all|14400|bullish|regime|2h|2312|-0.37409301886876484|
|USDCHF|all|14400|bullish|regime|4h|1915|-0.23651820094646925|
|USDCHF|all|14400|bullish|regime|EOD|2068|-0.037665316806347555|
|USDCHF|all|14400|bearish|regime|1h|2876|-0.37793717476417765|
|USDCHF|all|14400|bearish|regime|2h|2655|-0.4057320733223946|
|USDCHF|all|14400|bearish|regime|4h|2198|-0.4622508449771127|
|USDCHF|all|14400|bearish|regime|EOD|2212|-0.18964047749011806|
|USDCHF|all|14400|compression|regime|1h|148|-0.4487218455931656|
|USDCHF|all|14400|compression|regime|2h|145|-0.5332517294159498|
|USDCHF|all|14400|compression|regime|4h|137|-0.8861965269033658|
|USDCHF|all|14400|compression|regime|EOD|64|-2.3708887555351468|
|USDCHF|all|14400|ranging|regime|1h|7135|-0.4367770791152421|
|USDCHF|all|14400|ranging|regime|2h|6569|-0.50831806008384|
|USDCHF|all|14400|ranging|regime|4h|5426|-0.675804780451567|
|USDCHF|all|14400|ranging|regime|EOD|5612|-0.5280422120368807|
|USDCHF|all|14400|uncertain|regime|1h|7353|-0.3952344195340199|
|USDCHF|all|14400|uncertain|regime|2h|6746|-0.3908357936062168|
|USDCHF|all|14400|uncertain|regime|4h|5561|-0.40722768463148046|
|USDCHF|all|14400|uncertain|regime|EOD|5443|-0.357303864274558|
|USDJPY|all|3600|S0|native|1h|12914|-0.1741532577968786|
|USDJPY|all|3600|S0|native|2h|11884|-0.1300490837269001|
|USDJPY|all|3600|S0|native|4h|9857|-0.14693023282367254|
|USDJPY|all|3600|S0|native|EOD|11635|0.04688153656726002|
|USDJPY|all|3600|S1|native|1h|13571|-0.23218714527685208|
|USDJPY|all|3600|S1|native|2h|12473|-0.24936353896199145|
|USDJPY|all|3600|S1|native|4h|10299|-0.31593335923141647|
|USDJPY|all|3600|S1|native|EOD|12155|-0.24675598523529343|
|USDJPY|all|3600|S2|native|1h|20711|-0.1897825825197411|
|USDJPY|all|3600|S2|native|2h|19033|-0.15439276654254908|
|USDJPY|all|3600|S2|native|4h|15730|-0.13089535564238444|
|USDJPY|all|3600|S2|native|EOD|18399|0.14216948283712566|
|USDJPY|all|3600|S3|native|1h|20711|-0.19776808895558645|
|USDJPY|all|3600|S3|native|2h|19033|-0.17783753637722605|
|USDJPY|all|3600|S3|native|4h|15730|-0.14445437743062106|
|USDJPY|all|3600|S3|native|EOD|18399|0.05035311083689575|
|USDJPY|all|3600|S0|common|1h|9166|-0.21092629172352872|
|USDJPY|all|3600|S0|common|2h|8420|-0.1946040150741047|
|USDJPY|all|3600|S0|common|4h|6938|-0.1832186052362957|
|USDJPY|all|3600|S0|common|EOD|8347|-0.004652660680449048|
|USDJPY|all|3600|S1|common|1h|9166|-0.23058718982874696|
|USDJPY|all|3600|S1|common|2h|8420|-0.2432321800853219|
|USDJPY|all|3600|S1|common|4h|6938|-0.24367372356925612|
|USDJPY|all|3600|S1|common|EOD|8347|-0.0985030860933424|
|USDJPY|all|3600|S2|common|1h|9166|-0.21184782269282876|
|USDJPY|all|3600|S2|common|2h|8420|-0.20598602331399812|
|USDJPY|all|3600|S2|common|4h|6938|-0.08766057660149927|
|USDJPY|all|3600|S2|common|EOD|8347|0.2026201636981524|
|USDJPY|all|3600|S3|common|1h|9166|-0.1903495361016647|
|USDJPY|all|3600|S3|common|2h|8420|-0.18681682361201357|
|USDJPY|all|3600|S3|common|4h|6938|-0.1342784580763071|
|USDJPY|all|3600|S3|common|EOD|8347|0.06898984844294984|
|USDJPY|all|3600|bullish|regime|1h|2659|-0.17285161067209984|
|USDJPY|all|3600|bullish|regime|2h|2413|-0.1304755427728007|
|USDJPY|all|3600|bullish|regime|4h|1928|0.007609530666852956|
|USDJPY|all|3600|bullish|regime|EOD|2524|0.5004611211566887|
|USDJPY|all|3600|bearish|regime|1h|2673|-0.1841273169869304|
|USDJPY|all|3600|bearish|regime|2h|2465|-0.20795972091485254|
|USDJPY|all|3600|bearish|regime|4h|2064|-0.2879304148795308|
|USDJPY|all|3600|bearish|regime|EOD|2420|-0.5891370579694906|
|USDJPY|all|3600|compression|regime|1h|463|-0.6444559643048455|
|USDJPY|all|3600|compression|regime|2h|450|-0.8644096423794934|
|USDJPY|all|3600|compression|regime|4h|426|-0.852556933556735|
|USDJPY|all|3600|compression|regime|EOD|440|1.6914729563710371|
|USDJPY|all|3600|ranging|regime|1h|6828|-0.24350324211676855|
|USDJPY|all|3600|ranging|regime|2h|6310|-0.25623255385167765|
|USDJPY|all|3600|ranging|regime|4h|5338|-0.24686735897880302|
|USDJPY|all|3600|ranging|regime|EOD|5944|0.03480626129596538|
|USDJPY|all|3600|uncertain|regime|1h|8088|-0.15717808787086798|
|USDJPY|all|3600|uncertain|regime|2h|7395|-0.10066937161488396|
|USDJPY|all|3600|uncertain|regime|4h|5974|-0.02476945155974664|
|USDJPY|all|3600|uncertain|regime|EOD|7071|0.35035806076292597|
|USDJPY|all|14400|S0|native|1h|12896|-0.1961731091417194|
|USDJPY|all|14400|S0|native|2h|11837|-0.1773936772559573|
|USDJPY|all|14400|S0|native|4h|9775|-0.16093438299103222|
|USDJPY|all|14400|S0|native|EOD|11616|-0.017159219296257654|
|USDJPY|all|14400|S1|native|1h|14569|-0.19431157284186956|
|USDJPY|all|14400|S1|native|2h|13379|-0.1820463090978761|
|USDJPY|all|14400|S1|native|4h|11070|-0.18582167021674142|
|USDJPY|all|14400|S1|native|EOD|12772|-0.0625417562450272|
|USDJPY|all|14400|S2|native|1h|20711|-0.19265205083566334|
|USDJPY|all|14400|S2|native|2h|19033|-0.15430772383007477|
|USDJPY|all|14400|S2|native|4h|15730|-0.10945410496759894|
|USDJPY|all|14400|S2|native|EOD|18399|0.15315398154299834|
|USDJPY|all|14400|S3|native|1h|20711|-0.22265028885261315|
|USDJPY|all|14400|S3|native|2h|19033|-0.22108185603528852|
|USDJPY|all|14400|S3|native|4h|15730|-0.18637090857578814|
|USDJPY|all|14400|S3|native|EOD|18399|0.007402993903103084|
|USDJPY|all|14400|S0|common|1h|9270|-0.19757101767329094|
|USDJPY|all|14400|S0|common|2h|8497|-0.20717751482535926|
|USDJPY|all|14400|S0|common|4h|7015|-0.24013045294290256|
|USDJPY|all|14400|S0|common|EOD|8348|-0.09994085827267916|
|USDJPY|all|14400|S1|common|1h|9270|-0.20057105536790482|
|USDJPY|all|14400|S1|common|2h|8497|-0.20496832282081387|
|USDJPY|all|14400|S1|common|4h|7015|-0.22722259142116977|
|USDJPY|all|14400|S1|common|EOD|8348|-0.10046023367158344|
|USDJPY|all|14400|S2|common|1h|9270|-0.18708556396020024|
|USDJPY|all|14400|S2|common|2h|8497|-0.17653248555774975|
|USDJPY|all|14400|S2|common|4h|7015|-0.18092337264638733|
|USDJPY|all|14400|S2|common|EOD|8348|0.11875877495861244|
|USDJPY|all|14400|S3|common|1h|9270|-0.2637308191306668|
|USDJPY|all|14400|S3|common|2h|8497|-0.33779534161479324|
|USDJPY|all|14400|S3|common|4h|7015|-0.4472824645979881|
|USDJPY|all|14400|S3|common|EOD|8348|-0.04224927760776534|
|USDJPY|all|14400|bullish|regime|1h|3210|-0.10842408514156511|
|USDJPY|all|14400|bullish|regime|2h|2952|-0.0040306618667671264|
|USDJPY|all|14400|bullish|regime|4h|2444|0.22261138994620222|
|USDJPY|all|14400|bullish|regime|EOD|2912|0.6581717044525957|
|USDJPY|all|14400|bearish|regime|1h|2832|-0.155543734965243|
|USDJPY|all|14400|bearish|regime|2h|2587|-0.11645864164472909|
|USDJPY|all|14400|bearish|regime|4h|2125|-0.018624183942956465|
|USDJPY|all|14400|bearish|regime|EOD|2816|-0.1610493824513197|
|USDJPY|all|14400|compression|regime|1h|699|-0.3301782282107878|
|USDJPY|all|14400|compression|regime|2h|661|-0.36147506855914274|
|USDJPY|all|14400|compression|regime|4h|576|-0.22977500928545977|
|USDJPY|all|14400|compression|regime|EOD|600|0.5913390271478973|
|USDJPY|all|14400|ranging|regime|1h|6571|-0.1951388897012149|
|USDJPY|all|14400|ranging|regime|2h|6050|-0.13923265810879745|
|USDJPY|all|14400|ranging|regime|4h|5013|-0.02529693212755346|
|USDJPY|all|14400|ranging|regime|EOD|5444|0.4917232104734429|
|USDJPY|all|14400|uncertain|regime|1h|7399|-0.24036202537313459|
|USDJPY|all|14400|uncertain|regime|2h|6783|-0.26121046085060534|
|USDJPY|all|14400|uncertain|regime|4h|5572|-0.282048716290489|
|USDJPY|all|14400|uncertain|regime|EOD|6627|0.11637761806598906|


## phase-2-support-resistance/comparisons.csv

Executable outcomes in ATR units. Phase 1 shows pooled years by pair and overall. Phase 2 includes diagnostic strata.

|method|dimension|value|contacts|matched|paired_2h|level_exec_2h|control_exec_2h|diff_2h|
|---|---|---|---|---|---|---|---|---|
|L0|all|all|35212|3772|3182|-0.2806851883812663|-0.18874041195859032|-0.09194477642267597|
|L0|source|H1|25677|3190|2696|-0.321654277801384|-0.16544493791747078|-0.15620933988391314|
|L0|source|H4|9535|582|486|-0.05341633019888525|-0.3179679798903975|0.26455164969151224|
|L0|year|2023|15949|1994|1667|-0.38778530968236385|-0.1419277136928718|-0.24585759598949208|
|L0|year|2024|19263|1778|1515|-0.16283970837537215|-0.24024982978628193|0.07741012141090979|
|L0|pair|AUDUSD|4666|552|460|-0.4310458023344303|-0.13823862631312334|-0.29280717602130696|
|L0|pair|EURUSD|5176|499|432|0.019141641496544116|-0.2045424013302203|0.22368404282676443|
|L0|pair|GBPUSD|5333|637|563|-0.2928765457664539|-0.08584259243970106|-0.2070339533267528|
|L0|pair|NZDUSD|4685|500|376|-0.561903246379549|-0.46019537593090015|-0.10170787044864896|
|L0|pair|USDCAD|5295|562|493|-0.2904862916135002|-0.4411565992323487|0.15067030761884856|
|L0|pair|USDCHF|5573|542|428|-0.6733539896486086|-0.13757158456241025|-0.5357824050861982|
|L0|pair|USDJPY|4484|480|430|0.24288831571726882|0.11421808635880729|0.1286702293584616|
|L0|regime_3600|bearish|3356|213|168|-0.5258134524689583|-0.6068661709494488|0.08105271848049049|
|L0|regime_3600|bullish|2594|183|133|-0.5085445194983795|-0.6312594802436734|0.12271496074529388|
|L0|regime_3600|compression|1246|18|17|-0.9325236914194774|-0.9332598567370884|0.00073616531761103|
|L0|regime_3600|ranging|15821|1607|1366|-0.39045780965271754|-0.17283351120705784|-0.2176242984456597|
|L0|regime_3600|uncertain|12195|1751|1498|-0.12546656714377608|-0.10861479932372968|-0.016851767820046437|
|L0|first_touch|False|26252|3001|2530|-0.3207469046363317|-0.18581594851953628|-0.1349309561167954|
|L0|first_touch|True|8960|771|652|-0.12523098266759233|-0.2000884065917295|0.0748574239241372|
|L0|prior_bounce|False|9889|877|742|-0.14049891997506786|-0.21230692280015173|0.07180800282508386|
|L0|prior_bounce|True|25323|2895|2440|-0.3233156027900365|-0.18157387464529587|-0.14174172814474062|
|L0|compressed|False|22811|2329|2109|-0.3145433316371884|-0.1721127887793515|-0.14243054285783696|
|L0|compressed|True|12401|1443|1073|-0.21413642405066075|-0.22142229200054264|0.007285867949881916|
|L0|near_round|False|29917|3149|2648|-0.2739190634463192|-0.21955380524121454|-0.05436525820510468|
|L0|near_round|True|5295|623|534|-0.3142370588451986|-0.03594291118632651|-0.27829414765887217|
|L0|near_opposing|absent|90|4|3|-0.1912485624213857|0.3325492904618319|-0.5237978528832176|
|L0|near_opposing|beyond|34955|3749|3160|-0.2883323535196522|-0.19576694277669404|-0.09256541074295818|
|L0|near_opposing|within|167|19|19|0.9770375463250424|0.8975737079333242|0.07946383839171813|
|L0|pair_year|AUDUSD-2023|2169|304|253|-0.48063489950526234|0.014212487351059903|-0.49484738685632235|
|L0|pair_year|AUDUSD-2024|2497|248|207|-0.3704369057923022|-0.324567765236014|-0.045869140556288185|
|L0|pair_year|EURUSD-2023|2313|276|235|-0.2723132424643345|-0.036725842129998486|-0.23558740033433612|
|L0|pair_year|EURUSD-2024|2863|223|197|0.3668162492671353|-0.4047296673812463|0.7715459166483818|
|L0|pair_year|GBPUSD-2023|2382|305|264|-0.5490972850226472|0.12184837774289357|-0.6709456627655409|
|L0|pair_year|GBPUSD-2024|2951|332|299|-0.06664820073757428|-0.2692219105942328|0.20257370985665857|
|L0|pair_year|NZDUSD-2023|2143|260|209|-0.7703644887588214|-0.5786301855847483|-0.1917343031740731|
|L0|pair_year|NZDUSD-2024|2542|240|167|-0.3010146256773461|-0.3119745662443476|0.010959940567001615|
|L0|pair_year|USDCAD-2023|2325|260|229|-0.2138872063007734|-0.3463473693102988|0.1324601630095255|
|L0|pair_year|USDCAD-2024|2970|302|264|-0.3569301951612821|-0.5233964236723085|0.1664662285110265|
|L0|pair_year|USDCHF-2023|2508|338|259|-0.6828319841885764|-0.3005390621842344|-0.38229292200434195|
|L0|pair_year|USDCHF-2024|3065|204|169|-0.6588285423950485|0.112183307177545|-0.7710118495725936|
|L0|pair_year|USDJPY-2023|2109|251|218|0.3254937883382585|0.06587255328246705|0.25962123505579143|
|L0|pair_year|USDJPY-2024|2375|229|212|0.15794495236172296|0.1639318892391948|-0.005986936877471867|
|L1|all|all|37372|3547|2997|-0.23938347605142016|-0.15274337221279186|-0.0866401038386283|
|L1|source|H1|25719|2928|2471|-0.2378156206652666|-0.14697939396036094|-0.09083622670490565|
|L1|source|H4|11653|619|526|-0.24674881950994773|-0.1798209202389454|-0.06692789927100232|
|L1|year|2023|17372|1860|1550|-0.32034757365861216|-0.15032353039128143|-0.17002404326733067|
|L1|year|2024|20000|1687|1447|-0.15265621185574116|-0.15533546262284098|0.0026792507670998205|
|L1|pair|AUDUSD|4916|465|378|-0.2870567390454791|-0.27509135174854493|-0.011965387296934148|
|L1|pair|EURUSD|5585|517|438|-0.4395150122074397|-0.09338927814020867|-0.3461257340672312|
|L1|pair|GBPUSD|5707|584|530|-0.08854520707925287|0.05136237268901722|-0.1399075797682701|
|L1|pair|NZDUSD|5065|449|333|-0.33726776532919867|-0.39175094131442467|0.05448317598522591|
|L1|pair|USDCAD|5747|614|545|-0.08067459269527141|-0.15498240720741033|0.07430781451213896|
|L1|pair|USDCHF|5908|532|429|-0.5010774816797038|-0.22024982292947412|-0.2808276587502298|
|L1|pair|USDJPY|4444|386|344|0.005092335017693265|-0.08924203441298974|0.094334369430683|
|L1|regime_3600|bearish|3893|196|165|-0.9659060554652807|-0.18372084225389684|-0.7821852132113839|
|L1|regime_3600|bullish|3005|153|115|-0.49725954038273157|-0.4579404434831302|-0.039319096899601245|
|L1|regime_3600|compression|882|41|38|-1.6080831222278504|-1.0594842355536007|-0.5485988866742497|
|L1|regime_3600|ranging|16142|1506|1287|-0.21018135165164376|-0.21289779688680152|0.002716445235157836|
|L1|regime_3600|uncertain|13450|1651|1392|-0.12159653247844612|-0.04348773779090074|-0.07810879468754546|
|L1|first_touch|False|27154|2848|2377|-0.26847737287881834|-0.16637180004023838|-0.10210557283858|
|L1|first_touch|True|10218|699|620|-0.12784122966637892|-0.10049373842917829|-0.027347491237200722|
|L1|prior_bounce|False|11201|817|727|-0.10256994163631517|-0.15059317589682547|0.04802323426051033|
|L1|prior_bounce|True|26171|2730|2270|-0.2831999692319406|-0.15343200336772908|-0.1297679658642115|
|L1|compressed|False|24074|2209|2011|-0.20786411816693476|-0.08577657086574379|-0.12208754730119097|
|L1|compressed|True|13298|1338|986|-0.30366890070223174|-0.28932576319546294|-0.014343137506768801|
|L1|near_round|False|31374|2968|2505|-0.20817687294569234|-0.17818871348890442|-0.029988159456787965|
|L1|near_round|True|5998|579|492|-0.39827075405924156|-0.023189348032584527|-0.375081406026657|
|L1|near_opposing|absent|30|0|0||||
|L1|near_opposing|beyond|37099|3523|2974|-0.23926045356746226|-0.15842890103831894|-0.08083155252914336|
|L1|near_opposing|within|243|24|23|-0.2552908181075398|0.5824202246184078|-0.8377110427259474|
|L1|pair_year|AUDUSD-2023|2336|264|218|-0.4452203517476812|-0.2691909208836674|-0.17602943086401374|
|L1|pair_year|AUDUSD-2024|2580|201|160|-0.07155881673872874|-0.28313068880194053|0.21157187206321176|
|L1|pair_year|EURUSD-2023|2501|265|223|-0.6683052072123543|0.2424045299006964|-0.9107097371130506|
|L1|pair_year|EURUSD-2024|3084|252|215|-0.20221169366745864|-0.44167773950356615|0.23946604583610742|
|L1|pair_year|GBPUSD-2023|2650|261|238|-0.33226382071347405|0.13913192082813752|-0.4713957415416117|
|L1|pair_year|GBPUSD-2024|3057|323|292|0.1101021560883658|-0.020175820657252076|0.1302779767456179|
|L1|pair_year|NZDUSD-2023|2396|233|180|-0.3803303740337142|-0.4766376809562778|0.09630730692256348|
|L1|pair_year|NZDUSD-2024|2669|216|153|-0.28660587273565097|-0.2918841887945975|0.005278316058946419|
|L1|pair_year|USDCAD-2023|2606|296|256|-0.22149187008814136|-0.09431918813032275|-0.12717268195781858|
|L1|pair_year|USDCAD-2024|3141|318|289|0.04406320319599054|-0.20871868431375792|0.25278188750974845|
|L1|pair_year|USDCHF-2023|2766|323|248|-0.28323904715305603|-0.4224033563366302|0.1391643091835741|
|L1|pair_year|USDCHF-2024|3142|209|181|-0.7995522427990887|0.056734023948839196|-0.8562862667479278|
|L1|pair_year|USDJPY-2023|2117|218|187|0.12852843749143392|-0.25021888542150744|0.37874732291294133|
|L1|pair_year|USDJPY-2024|2327|168|157|-0.14193028385230358|0.10249472443155046|-0.24442500828385397|
|L2|all|all|17214|4047|3416|-0.27029407340078715|-0.26458261293446267|-0.0057114604663244875|
|L2|source|H1-24|17214|4047|3416|-0.27029407340078715|-0.26458261293446267|-0.0057114604663244875|
|L2|year|2023|8169|1942|1647|-0.3269099321542232|-0.16000917053206154|-0.16690076162216166|
|L2|year|2024|9045|2105|1769|-0.21758275663034674|-0.36194409379187065|0.1443613371615239|
|L2|pair|AUDUSD|2332|574|453|-0.1878352729049102|-0.06369581710646269|-0.12413945579844747|
|L2|pair|EURUSD|2590|568|487|-0.31934906860055795|-0.11086061094913503|-0.208488457651423|
|L2|pair|GBPUSD|2609|655|600|-0.06114589147010984|-0.3249401941931104|0.26379430272300053|
|L2|pair|NZDUSD|2346|541|402|-0.6880535521221393|-0.46917835264290586|-0.21887519947923353|
|L2|pair|USDCAD|2508|659|572|-0.10542836079180969|-0.3750690731959706|0.26964071240416093|
|L2|pair|USDCHF|2515|584|501|-0.4955919700908531|-0.3166965792386746|-0.17889539085217848|
|L2|pair|USDJPY|2314|466|401|-0.15169705107006093|-0.16008122882215114|0.00838417775209026|
|L2|regime_3600|bearish|2423|268|220|-0.4972678395241478|-0.7554856305794649|0.25821779105531706|
|L2|regime_3600|bullish|1962|223|170|-0.5460018010255473|-1.0316844760385653|0.4856826750130179|
|L2|regime_3600|compression|381|51|49|-0.6090334293997732|0.21510540261455077|-0.8241388320143239|
|L2|regime_3600|ranging|6030|1741|1494|-0.28647707969615616|-0.20835986831544254|-0.07811721138071355|
|L2|regime_3600|uncertain|6418|1764|1483|-0.17752254130868997|-0.1763125607518057|-0.0012099805568842393|
|L2|first_touch|False|8824|2173|1812|-0.27049342958041056|-0.37622595999850833|0.1057325304180978|
|L2|first_touch|True|8390|1874|1604|-0.27006886554699816|-0.13846182435587742|-0.13160704119112074|
|L2|prior_bounce|False|8612|1930|1651|-0.24923930900216393|-0.1427488224296222|-0.10649048657254172|
|L2|prior_bounce|True|8602|2117|1765|-0.2899889266711141|-0.378547252097914|0.08855832542679995|
|L2|compressed|False|10620|2540|2324|-0.284798917608436|-0.3053893000758165|0.020590382467380444|
|L2|compressed|True|6594|1507|1092|-0.23942478957425242|-0.1777376120951713|-0.06168717747908108|
|L2|near_round|False|14417|3404|2895|-0.2890747739619933|-0.28258226868820385|-0.0064925052737894945|
|L2|near_round|True|2797|643|521|-0.16593682172191596|-0.16456533192279144|-0.0013714897991245385|
|L2|near_opposing|beyond|17214|4047|3416|-0.27029407340078715|-0.26458261293446267|-0.0057114604663244875|
|L2|pair_year|AUDUSD-2023|1088|246|198|-0.175795902337263|0.09684225782177715|-0.2726381601590402|
|L2|pair_year|AUDUSD-2024|1244|328|255|-0.19718349005155394|-0.18834891058015482|-0.008834579471399075|
|L2|pair_year|EURUSD-2023|1249|264|222|-0.4011538369197374|0.21205732099351615|-0.6132111579132536|
|L2|pair_year|EURUSD-2024|1341|304|265|-0.25081828155581143|-0.38138053884071443|0.13056225728490295|
|L2|pair_year|GBPUSD-2023|1256|305|284|-0.27965234342655904|-0.3121684219443479|0.03251607851778893|
|L2|pair_year|GBPUSD-2024|1353|350|316|0.1352333248451799|-0.3364186224166817|0.47165194726186144|
|L2|pair_year|NZDUSD-2023|1069|258|192|-0.6906400466898934|-0.07380179392259463|-0.6168382527672988|
|L2|pair_year|NZDUSD-2024|1277|283|210|-0.6856887570887639|-0.8306654920443332|0.14497673495556906|
|L2|pair_year|USDCAD-2023|1263|315|283|-0.2610555674923423|-0.19094724663899235|-0.07010832085335002|
|L2|pair_year|USDCAD-2024|1245|344|289|0.04696783123673963|-0.5553683012777175|0.6023361325144571|
|L2|pair_year|USDCHF-2023|1165|300|251|-0.37272390325654864|-0.35758027855264046|-0.015143624703908252|
|L2|pair_year|USDCHF-2024|1350|284|250|-0.6189515091924948|-0.275649345127453|-0.34330216406504177|
|L2|pair_year|USDJPY-2023|1079|254|217|-0.16175270960238203|-0.38327234651934206|0.22151963691696006|
|L2|pair_year|USDJPY-2024|1235|212|184|-0.13983793204009534|0.10313873063594889|-0.24297666267604418|
|L3|all|all|19297|5210|4418|-0.3524575766199504|-0.273687507278534|-0.07877006934141643|
|L3|source|FXday|5116|1389|1253|-0.40196189471793353|-0.4063424610009808|0.004380566283047361|
|L3|source|London|8253|2140|1663|-0.2279975474140599|-0.18119742473495107|-0.04680012267910884|
|L3|source|NY|5928|1681|1502|-0.44896098407176344|-0.265428086676505|-0.1835328973952584|
|L3|year|2023|8942|2447|2039|-0.44534597844026175|-0.12063057623397609|-0.3247154022062857|
|L3|year|2024|10355|2763|2379|-0.2728445243662242|-0.40486997150714|0.13202544714091577|
|L3|pair|AUDUSD|2349|657|517|-0.13510778247477845|-0.17148622505722996|0.03637844258245144|
|L3|pair|EURUSD|2911|815|728|-0.3388705427057879|-0.0022859772592975047|-0.3365845654464905|
|L3|pair|GBPUSD|3014|847|767|-0.17754635446114392|-0.48868716183455885|0.3111408073734151|
|L3|pair|NZDUSD|2405|656|502|-0.647412878800191|-0.6305009439180408|-0.01691193488215037|
|L3|pair|USDCAD|3083|831|729|-0.4792623618074125|-0.17804332125838043|-0.3012190405490322|
|L3|pair|USDCHF|3217|855|701|-0.46222872545349747|-0.3133160499516261|-0.14891267550187132|
|L3|pair|USDJPY|2318|549|474|-0.22368180917250677|-0.16469657841728783|-0.05898523075521889|
|L3|regime_3600|bearish|1420|168|113|-0.17092518519465735|-0.5666402039813005|0.3957150187866433|
|L3|regime_3600|bullish|1208|198|161|-0.4003249792577302|-0.8530460981197854|0.4527211188620552|
|L3|regime_3600|compression|772|106|95|-1.1689027632518625|0.13640919172264013|-1.305311954974502|
|L3|regime_3600|ranging|8773|2579|2228|-0.419744689647997|-0.2464092190640499|-0.1733354705839471|
|L3|regime_3600|uncertain|7124|2159|1821|-0.2345709911448578|-0.2590553407184725|0.024484349573614707|
|L3|first_touch|False|14310|4170|3508|-0.37120613275529546|-0.3082293798640123|-0.06297675289128322|
|L3|first_touch|True|4987|1040|910|-0.2801829228586423|-0.14053048636660234|-0.13965243649203998|
|L3|prior_bounce|False|5414|1167|1027|-0.30667412008357303|-0.14175214923769508|-0.1649219708458779|
|L3|prior_bounce|True|13883|4043|3391|-0.366323577759101|-0.3136455175138456|-0.05267806024525546|
|L3|compressed|False|11955|3234|2979|-0.3917431269640345|-0.3079674867189619|-0.08377564024507267|
|L3|compressed|True|7342|1976|1439|-0.27112911624814606|-0.2027215178740624|-0.06840759837408368|
|L3|near_round|False|16221|4301|3632|-0.4321160206989209|-0.31548069977693427|-0.11663532092198668|
|L3|near_round|True|3076|909|786|0.01563335072714972|-0.08056680097549374|0.09620015170264347|
|L3|near_opposing|absent|1699|398|369|-0.26017358399124424|0.39056925515337815|-0.6507428391446223|
|L3|near_opposing|beyond|17598|4812|4049|-0.3608677503122183|-0.3342236261566213|-0.026644124155596995|
|L3|pair_year|AUDUSD-2023|1039|295|220|0.07471092350501013|0.00932880082391634|0.06538212268109372|
|L3|pair_year|AUDUSD-2024|1310|362|297|-0.29052904616351083|-0.30542328126548657|0.014894235101975717|
|L3|pair_year|EURUSD-2023|1255|348|313|-0.7312576196736148|0.2068754954056263|-0.938133115079241|
|L3|pair_year|EURUSD-2024|1656|467|415|-0.04292559067945106|-0.16003908796802316|0.11711349728857205|
|L3|pair_year|GBPUSD-2023|1306|349|308|-0.24499290891422612|-0.14886469597096547|-0.0961282129432607|
|L3|pair_year|GBPUSD-2024|1708|498|459|-0.13228810005689698|-0.7167161803225475|0.5844280802656506|
|L3|pair_year|NZDUSD-2023|1186|382|298|-0.49969737259428426|-0.422844954863703|-0.07685241773058131|
|L3|pair_year|NZDUSD-2024|1219|274|204|-0.8631933731597998|-0.9338415553797694|0.07064818221996934|
|L3|pair_year|USDCAD-2023|1424|308|271|-0.4425100189051304|0.3521003971630481|-0.7946104160681784|
|L3|pair_year|USDCAD-2024|1659|523|458|-0.5010088354460992|-0.4917309799749897|-0.00927785547110941|
|L3|pair_year|USDCHF-2023|1539|441|348|-0.46092083820632807|-0.44374933001082373|-0.0171715081955044|
|L3|pair_year|USDCHF-2024|1678|414|353|-0.46351808738555106|-0.18473026677711962|-0.27878782060843144|
|L3|pair_year|USDJPY-2023|1193|324|281|-0.6794481083814362|-0.29148195396184473|-0.3879661544195915|
|L3|pair_year|USDJPY-2024|1125|225|193|0.4398950306083698|0.019897673023232806|0.41999735758513707|


## Related analytical controls

The entry-edge grid and matched comparisons use observations rather than new EA orders. Saved aggregate fields follow.

~~~~text
{
  "primary_horizon": "2h",
  "grid": {
    "rows": 28040,
    "entry_status": {
      "OK": 28040
    },
    "horizons": {
      "1h": {
        "status": {
          "OK": 26068,
          "STALE_EXIT_QUOTE": 1374,
          "HORIZON_EXCEEDS_TRADING_DAY": 598
        },
        "gross_mid_ATR": {
          "n": 26068,
          "mean": -0.00913429276500722,
          "sample_SD": 1.852231693544864,
          "q05": -2.4742871913929223,
          "q25": -0.8231882043697472,
          "median": 0.006783569119625193,
          "q75": 0.8222295904780671,
          "q95": 2.411903861772066,
          "positive_pct": 50.11124750652141
        },
        "net_executable_ATR": {
          "n": 26068,
          "mean": -0.3662218849451436,
          "sample_SD": 1.8641393250553278,
          "q05": -2.8652521208029293,
          "q25": -1.1864563214390862,
          "median": -0.33209159485575573,
          "q75": 0.4891292878178682,
          "q95": 2.043711315478543,
          "positive_pct": 38.717968390363666
        },
        "overlap_prior_same_pair": 24854,
        "long_silence_gt60s": 450
      },
      "2h": {
        "status": {
          "OK": 24053,
          "STALE_EXIT_QUOTE": 1362,
          "HORIZON_EXCEEDS_TRADING_DAY": 2625
        },
        "gross_mid_ATR": {
          "n": 24053,
          "mean": -0.02996976241794965,
          "sample_SD": 2.6379815980394885,
          "q05": -3.6827644266131108,
          "q25": -1.1855258356274456,
          "median": 0.0,
          "q75": 1.1807092574958307,
          "q95": 3.6307047611252368,
          "positive_pct": 49.88566914729971
        },
        "net_executable_ATR": {
          "n": 24053,
          "mean": -0.3889327840341066,
          "sample_SD": 2.652530325435445,
          "q05": -4.100410420585195,
          "q25": -1.5525363794593843,
          "median": -0.3287144673007753,
          "q75": 0.8480625736295502,
          "q95": 3.2600895955014733,
          "positive_pct": 41.969816654887126
        },
        "overlap_prior_same_pair": 22879,
        "long_silence_gt60s": 596
      },
      "4h": {
        "status": {
          "OK": 20250,
          "HORIZON_EXCEEDS_TRADING_DAY": 6689,
          "STALE_EXIT_QUOTE": 1101
        },
        "gross_mid_ATR": {
          "n": 20250,
          "mean": -0.05905916905746267,
          "sample_SD": 3.8232915024456156,
          "q05": -5.621194441772678,
          "q25": -1.8285693507478284,
          "median": 0.023642876186554015,
          "q75": 1.8488894980481292,
          "q95": 5.5915328166925775,
          "positive_pct": 50.28641975308642
        },
        "net_executable_ATR": {
          "n": 20250,
          "mean": -0.42612478279258104,
          "sample_SD": 3.8355494920624,
          "q05": -6.063068874030453,
          "q25": -2.223139790346609,
          "median": -0.31483281579024014,
          "q75": 1.492946219245024,
          "q95": 5.205650569022036,
          "positive_pct": 44.977777777777774
        },
        "overlap_prior_same_pair": 19183,
        "long_silence_gt60s": 784
      },
      "EOD": {
        "status": {
          "STALE_EXIT_QUOTE": 8476,
          "OK": 19564
        },
        "gross_mid_ATR": {
          "n": 19564,
          "mean": 0.1866762883201999,
          "sample_SD": 4.733310772496764,
          "q05": -7.13294735043435,
          "q25": -1.5093598491512947,
          "median": 0.18950086669422728,
          "q75": 1.9516002043991718,
          "q95": 7.67040873531094,
          "positive_pct": 53.659783275403804
        },
        "net_executable_ATR": {
          "n": 19564,
          "mean": -0.1727317009852951,
          "sample_SD": 4.73931985249288,
          "q05": -7.576122134346696,
          "q25": -1.8493396239561826,
          "median": -0.128734916122936,
          "q75": 1.620315244322238,
          "q95": 7.269757569360299,
          "positive_pct": 47.21938253935801
        },
        "overlap_prior_same_pair": 18763,
        "long_silence_gt60s": 7577
      }
    }
  },
  "sr": {
    "rows": 1067,
    "entry_status": {
      "OK": 1067
    },
    "horizons": {
      "1h": {
        "status": {
          "OK": 1015,
          "STALE_EXIT_QUOTE": 47,
          "HORIZON_EXCEEDS_TRADING_DAY": 5
        },
        "gross_mid_ATR": {
          "n": 1015,
          "mean": -0.04541325515579728,
          "sample_SD": 1.9260669035185216,
          "q05": -2.867817330515739,
          "q25": -0.9575935600600107,
          "median": 0.04854708537786092,
          "q75": 0.9835671015580616,
          "q95": 2.593303898624972,
          "positive_pct": 51.52709359605912
        },
        "net_executable_ATR": {
          "n": 1015,
          "mean": -0.39420547300646713,
          "sample_SD": 1.947927897353185,
          "q05": -3.1853121887667895,
          "q25": -1.3083086486414217,
          "median": -0.2986812059899462,
          "q75": 0.6537153297278298,
          "q95": 2.237655256510519,
          "positive_pct": 41.576354679802954
        },
        "overlap_prior_same_pair": 396,
        "long_silence_gt60s": 5
      },
      "2h": {
        "status": {
          "OK": 962,
          "HORIZON_EXCEEDS_TRADING_DAY": 48,
          "STALE_EXIT_QUOTE": 57
        },
        "gross_mid_ATR": {
          "n": 962,
          "mean": -0.012654819211537311,
          "sample_SD": 2.69431997321546,
          "q05": -3.7970016678028307,
          "q25": -1.2566592574913789,
          "median": 0.09340976971375523,
          "q75": 1.3395376160205392,
          "q95": 4.047408092037713,
          "positive_pct": 51.66320166320166
        },
        "net_executable_ATR": {
          "n": 962,
          "mean": -0.36478383265701064,
          "sample_SD": 2.7186861279289265,
          "q05": -4.206446231523953,
          "q25": -1.665452324545645,
          "median": -0.24218988540229996,
          "q75": 1.0129327877997432,
          "q95": 3.61338255439295,
          "positive_pct": 45.11434511434512
        },
        "overlap_prior_same_pair": 446,
        "long_silence_gt60s": 17
      },
      "4h": {
        "status": {
          "OK": 873,
          "HORIZON_EXCEEDS_TRADING_DAY": 149,
          "STALE_EXIT_QUOTE": 45
        },
        "gross_mid_ATR": {
          "n": 873,
          "mean": 0.05600419882851396,
          "sample_SD": 3.4819949267118995,
          "q05": -5.180208281742368,
          "q25": -1.5661552055670487,
          "median": 0.2467463477608002,
          "q75": 1.8514196920958614,
          "q95": 5.3611624184883695,
          "positive_pct": 53.379152348224515
        },
        "net_executable_ATR": {
          "n": 873,
          "mean": -0.30125403697907793,
          "sample_SD": 3.496349797404887,
          "q05": -5.508194510439174,
          "q25": -1.9106212684185127,
          "median": -0.09273699206267197,
          "q75": 1.5442148387545847,
          "q95": 5.002613865552671,
          "positive_pct": 49.140893470790374
        },
        "overlap_prior_same_pair": 445,
        "long_silence_gt60s": 40
      },
      "EOD": {
        "status": {
          "STALE_EXIT_QUOTE": 295,
          "OK": 772
        },
        "gross_mid_ATR": {
          "n": 772,
          "mean": 0.4865814983409076,
          "sample_SD": 4.5296393661432415,
          "q05": -7.157803416629365,
          "q25": -1.4966504217102485,
          "median": 0.5965250910270787,
          "q75": 2.3984700674782538,
          "q95": 7.924045402201047,
          "positive_pct": 60.23316062176166
        },
        "net_executable_ATR": {
          "n": 772,
          "mean": 0.13491146721556907,
          "sample_SD": 4.536158234014175,
          "q05": -7.586582967009909,
          "q25": -1.7533597662716163,
          "median": 0.24614359928409119,
          "q75": 2.1115789511333865,
          "q95": 7.556488412183401,
          "positive_pct": 55.56994818652849
        },
        "overlap_prior_same_pair": 434,
        "long_silence_gt60s": 324
      }
    }
  },
  "per_pair": {
    "AUDUSD": {
      "grid": 4008,
      "sr": 138,
      "primary_net_ATR": {
        "n": 113,
        "mean": -0.41918577059457107,
        "sample_SD": 3.745189959263101,
        "q05": -3.8170474918237094,
        "q25": -1.5019639854668148,
        "median": -0.1441798515617076,
        "q75": 1.151896623808125,
        "q95": 3.3729132755115736,
        "positive_pct": 44.24778761061947
      }
    },
    "EURUSD": {
      "grid": 3944,
      "sr": 152,
      "primary_net_ATR": {
        "n": 139,
        "mean": -0.5791615481131326,
        "sample_SD": 2.984957362906987,
        "q05": -4.807652449716745,
        "q25": -2.3068561053418057,
        "median": -0.6829191824768883,
        "q75": 0.8583112146001993,
        "q95": 4.273607328811795,
        "positive_pct": 43.884892086330936
      }
    },
    "GBPUSD": {
      "grid": 4160,
      "sr": 151,
      "primary_net_ATR": {
        "n": 146,
        "mean": -0.009837616257223404,
        "sample_SD": 2.283374425260105,
        "q05": -3.3716952631874046,
        "q25": -1.445812201276715,
        "median": 0.043419078389100994,
        "q75": 1.4106815254575278,
        "q95": 3.8798403221027957,
        "positive_pct": 51.369863013698634
      }
    },
    "NZDUSD": {
      "grid": 3800,
      "sr": 154,
      "primary_net_ATR": {
        "n": 136,
        "mean": -0.4314885752324841,
        "sample_SD": 2.5430112784370076,
        "q05": -3.810776817257728,
        "q25": -1.7509097455078049,
        "median": -0.39258115270359983,
        "q75": 1.0616185369629294,
        "q95": 3.0361201870360044,
        "positive_pct": 41.911764705882355
      }
    },
    "USDCAD": {
      "grid": 3760,
      "sr": 168,
      "primary_net_ATR": {
        "n": 162,
        "mean": -0.854792296087856,
        "sample_SD": 2.6452282711398283,
        "q05": -5.496562771668198,
        "q25": -2.108013946913024,
        "median": -0.41917071969157316,
        "q75": 0.6041043267181765,
        "q95": 2.986105856145413,
        "positive_pct": 40.74074074074074
      }
    },
    "USDCHF": {
      "grid": 3936,
      "sr": 168,
      "primary_net_ATR": {
        "n": 146,
        "mean": -0.47066771052349843,
        "sample_SD": 2.2415649636097013,
        "q05": -3.8240648170904037,
        "q25": -1.58966888804465,
        "median": -0.3808288330610362,
        "q75": 0.8441934598055756,
        "q95": 2.397558344362803,
        "positive_pct": 41.78082191780822
      }
    },
    "USDJPY": {
      "grid": 4432,
      "sr": 136,
      "primary_net_ATR": {
        "n": 120,
        "mean": 0.3688498013058634,
        "sample_SD": 2.4035308400482243,
        "q05": -2.6158404724228133,
        "q25": -0.7726597569725047,
        "median": 0.2117955939220239,
        "q75": 1.26958387347809,
        "q95": 4.612361692081391,
        "positive_pct": 53.333333333333336
      }
    }
  },
  "unique_signals": 1067,
  "duplicate_opportunities": 0,
  "first_confirmation_utc": 1677657600,
  "last_confirmation_utc": 1734986700,
  "baseline_reconciliation": {
    "executed_after_warmup_in_grid": 144,
    "executed_after_warmup_in_SR": 144,
    "SR_with_any_baseline_log": 947,
    "recovered_SR_rejections": {
      "SPREAD_LIMIT": 419,
      "QUOTE_ORDER_UNKNOWN": 365,
      "ZONE_SIDE": 3,
      "OWNERSHIP_OR_PERMISSION": 15,
      "DAILY_HEADROOM": 1
    }
  },
  "checks": {
    "valid_return_boundaries_and_cost_identity": 89935,
    "horizon_exclusions_checked": 9912
  },
  "primary_SR_day_block_mean_95CI": [
    -0.6031261080685832,
    -0.13141812500775119
  ],
  "primary_SR_active_days": 277
}
~~~~


### SR_vs_trend

~~~~text
{
  "matched_before_outcomes": 944,
  "horizons": {
    "1h": {
      "n": 867,
      "treatment_gross_mean": 0.027256471538486433,
      "control_gross_mean": -0.14575011839811058,
      "treatment_net_mean": -0.30621887057225894,
      "control_net_mean": -0.48088906064846587,
      "gross_difference": 0.17300658993659704,
      "net_difference": 0.17467019007620685,
      "coverage": {
        "treatment_STALE_EXIT_QUOTE": 38,
        "treatment_only_missing": 37,
        "control_STALE_EXIT_QUOTE": 31,
        "control_only_missing": 34,
        "both_missing": 6,
        "treatment_HORIZON_EXCEEDS_TRADING_DAY": 5,
        "control_HORIZON_EXCEEDS_TRADING_DAY": 9,
        "both_valid": 867
      },
      "day_bootstrap": {
        "blocks": 274,
        "replicates": 20000,
        "gross_95CI": [
          0.08694175411211902,
          0.2622186018279517
        ],
        "net_95CI": [
          0.08851829795687037,
          0.2640078106114042
        ],
        "net_family4_98_75CI": [
          0.06533060642135227,
          0.2896717781552261
        ]
      },
      "week_bootstrap": {
        "blocks": 92,
        "replicates": 20000,
        "gross_95CI": [
          0.08980132491233556,
          0.25250792164572045
        ],
        "net_95CI": [
          0.091610578612743,
          0.25432824971738144
        ],
        "net_family4_98_75CI": [
          0.0698309929348191,
          0.27499150180286414
        ]
      },
      "annual": {
        "2023": {
          "n": 450,
          "treatment_gross_mean": -0.032327146890716155,
          "control_gross_mean": -0.17514502227897608,
          "treatment_net_mean": -0.3083177836320456,
          "control_net_mean": -0.4537988244254363,
          "gross_difference": 0.14281787538825996,
          "net_difference": 0.14548104079339055
        },
        "2024": {
          "n": 417,
          "treatment_gross_mean": 0.09155534034697843,
          "control_gross_mean": -0.11402899910221254,
          "treatment_net_mean": -0.30395385647896395,
          "control_net_mean": -0.5101231285150445,
          "gross_difference": 0.205584339449191,
          "net_difference": 0.20616927203608054
        }
      },
      "pairs": {
        "EURUSD": {
          "n": 127,
          "treatment_gross_mean": -0.054866948711433765,
          "control_gross_mean": -0.3015441539627712,
          "treatment_net_mean": -0.34664623471668626,
          "control_net_mean": -0.6018824589977074,
          "gross_difference": 0.2466772052513373,
          "net_difference": 0.2552362242810213
        },
        "GBPUSD": {
          "n": 134,
          "treatment_gross_mean": 0.11308082989293909,
          "control_gross_mean": 0.00802418260401115,
          "treatment_net_mean": -0.1527709517148982,
          "control_net_mean": -0.2588458645429031,
          "gross_difference": 0.10505664728892777,
          "net_difference": 0.1060749128280049
        },
        "USDJPY": {
          "n": 118,
          "treatment_gross_mean": 0.2911189283645736,
          "control_gross_mean": 0.19700395488130412,
          "treatment_net_mean": 0.08894604822289438,
          "control_net_mean": -0.00209308054470528,
          "gross_difference": 0.09411497348326954,
          "net_difference": 0.0910391287675996
        },
        "USDCHF": {
          "n": 131,
          "treatment_gross_mean": -0.007951489770715376,
          "control_gross_mean": -0.2898705968225827,
          "treatment_net_mean": -0.3943358205570032,
          "control_net_mean": -0.6696668579966482,
          "gross_difference": 0.2819191070518673,
          "net_difference": 0.275331037439645
        },
        "USDCAD": {
          "n": 137,
          "treatment_gross_mean": -0.19308947638199303,
          "control_gross_mean": -0.17995549262133903,
          "treatment_net_mean": -0.5493664057488155,
          "control_net_mean": -0.5390486233303766,
          "gross_difference": -0.013133983760654085,
          "net_difference": -0.0103177824184388
        },
        "AUDUSD": {
          "n": 107,
          "treatment_gross_mean": -0.0036257098738535993,
          "control_gross_mean": -0.1553736102352335,
          "treatment_net_mean": -0.3772747236161497,
          "control_net_mean": -0.5284058547919116,
          "gross_difference": 0.15174790036137994,
          "net_difference": 0.15113113117576185
        },
        "NZDUSD": {
          "n": 113,
          "treatment_gross_mean": 0.07944648618004796,
          "control_gross_mean": -0.29326571039619087,
          "treatment_net_mean": -0.3911719436296583,
          "control_net_mean": -0.7738404219462809,
          "gross_difference": 0.37271219657623883,
          "net_difference": 0.3826684783166225
        }
      },
      "nonoverlap_sensitivity": {
        "n": 559,
        "treatment_gross_mean": -0.02206503380963015,
        "control_gross_mean": -0.22266598952320146,
        "treatment_net_mean": -0.3639613564421517,
        "control_net_mean": -0.5674130700393506,
        "gross_difference": 0.20060095571357134,
        "net_difference": 0.20345171359719888,
        "selected_before_outcomes": 609,
        "coverage": {
          "treatment_STALE_EXIT_QUOTE": 23,
          "treatment_only_missing": 24,
          "control_STALE_EXIT_QUOTE": 22,
          "control_only_missing": 24,
          "treatment_HORIZON_EXCEEDS_TRADING_DAY": 3,
          "control_HORIZON_EXCEEDS_TRADING_DAY": 4,
          "both_missing": 2,
          "both_valid": 559
        },
        "day_bootstrap": {
          "blocks": 271,
          "replicates": 20000,
          "gross_95CI": [
            0.104171415545895,
            0.2997931068933726
          ],
          "net_95CI": [
            0.1068515915925392,
            0.30249321625835535
          ],
          "net_family4_98_75CI": [
            0.07918054852616772,
            0.3280062005819078
          ]
        },
        "week_bootstrap": {
          "blocks": 92,
          "replicates": 20000,
          "gross_95CI": [
            0.10567095203190734,
            0.28956114065912736
          ],
          "net_95CI": [
            0.10917442639614881,
            0.2923359679459081
          ],
          "net_family4_98_75CI": [
            0.08077580226592962,
            0.3200445629729605
          ]
        }
      }
    },
    "2h": {
      "n": 798,
      "treatment_gross_mean": 0.06693933296694489,
      "control_gross_mean": -0.07808739810064794,
      "treatment_net_mean": -0.27112188281717164,
      "control_net_mean": -0.4127698434981982,
      "gross_difference": 0.14502673106759284,
      "net_difference": 0.1416479606810265,
      "coverage": {
        "control_HORIZON_EXCEEDS_TRADING_DAY": 42,
        "control_only_missing": 53,
        "treatment_HORIZON_EXCEEDS_TRADING_DAY": 43,
        "both_missing": 43,
        "control_STALE_EXIT_QUOTE": 54,
        "treatment_STALE_EXIT_QUOTE": 50,
        "treatment_only_missing": 50,
        "both_valid": 798
      },
      "day_bootstrap": {
        "blocks": 264,
        "replicates": 20000,
        "gross_95CI": [
          0.052282193733029544,
          0.23642794735626305
        ],
        "net_95CI": [
          0.04887049669708789,
          0.2334270163682034
        ],
        "net_family4_98_75CI": [
          0.01990640648043263,
          0.2555769140410426
        ]
      },
      "week_bootstrap": {
        "blocks": 91,
        "replicates": 20000,
        "gross_95CI": [
          0.059438997484043805,
          0.22869840110988876
        ],
        "net_95CI": [
          0.05627095072479706,
          0.2253667142959106
        ],
        "net_family4_98_75CI": [
          0.032851473684238686,
          0.24615153990986857
        ]
      },
      "annual": {
        "2023": {
          "n": 405,
          "treatment_gross_mean": -0.10278389270655021,
          "control_gross_mean": -0.21561693940898197,
          "treatment_net_mean": -0.3772560032025542,
          "control_net_mean": -0.488377889896337,
          "gross_difference": 0.11283304670243172,
          "net_difference": 0.11112188669378274
        },
        "2024": {
          "n": 393,
          "treatment_gross_mean": 0.24184494721062308,
          "control_gross_mean": 0.06364151851481077,
          "treatment_net_mean": -0.16174702593147197,
          "control_net_mean": -0.3348531544619482,
          "gross_difference": 0.17820342869581227,
          "net_difference": 0.17310612853047616
        }
      },
      "pairs": {
        "EURUSD": {
          "n": 116,
          "treatment_gross_mean": -0.3766313640968289,
          "control_gross_mean": -0.33203210768566455,
          "treatment_net_mean": -0.6747796344690319,
          "control_net_mean": -0.6248818773078556,
          "gross_difference": -0.04459925641116444,
          "net_difference": -0.049897757161176115
        },
        "GBPUSD": {
          "n": 132,
          "treatment_gross_mean": 0.2981895723048099,
          "control_gross_mean": 0.2466832035907668,
          "treatment_net_mean": 0.03240257940682549,
          "control_net_mean": -0.013556845561447872,
          "gross_difference": 0.051506368714043356,
          "net_difference": 0.04595942496827343
        },
        "USDJPY": {
          "n": 107,
          "treatment_gross_mean": 0.7451837758415659,
          "control_gross_mean": 0.5275888503461251,
          "treatment_net_mean": 0.5422484974237409,
          "control_net_mean": 0.3264994698741284,
          "gross_difference": 0.21759492549544054,
          "net_difference": 0.2157490275496124
        },
        "USDCHF": {
          "n": 121,
          "treatment_gross_mean": 0.09256975145304018,
          "control_gross_mean": -0.24391742155257123,
          "treatment_net_mean": -0.2984534695072258,
          "control_net_mean": -0.6367545909275428,
          "gross_difference": 0.3364871730056113,
          "net_difference": 0.33830112142031704
        },
        "USDCAD": {
          "n": 135,
          "treatment_gross_mean": -0.37123707983904175,
          "control_gross_mean": -0.44499403638676227,
          "treatment_net_mean": -0.7491032761548481,
          "control_net_mean": -0.8143135330462651,
          "gross_difference": 0.07375695654772049,
          "net_difference": 0.06521025689141713
        },
        "AUDUSD": {
          "n": 89,
          "treatment_gross_mean": 0.0677733348673778,
          "control_gross_mean": -0.03851426982681195,
          "treatment_net_mean": -0.30301389104651616,
          "control_net_mean": -0.40525914732963747,
          "gross_difference": 0.10628760469418981,
          "net_difference": 0.10224525628312124
        },
        "NZDUSD": {
          "n": 98,
          "treatment_gross_mean": 0.11117732074314163,
          "control_gross_mean": -0.20200240937894157,
          "treatment_net_mean": -0.36906638980936485,
          "control_net_mean": -0.683696739086278,
          "gross_difference": 0.31317973012208317,
          "net_difference": 0.31463034927691325
        }
      },
      "nonoverlap_sensitivity": {
        "n": 469,
        "treatment_gross_mean": -0.11385206841552224,
        "control_gross_mean": -0.20389224598201927,
        "treatment_net_mean": -0.4636500716036089,
        "control_net_mean": -0.5532514594222313,
        "gross_difference": 0.090040177566497,
        "net_difference": 0.08960138781862256,
        "selected_before_outcomes": 548,
        "coverage": {
          "control_STALE_EXIT_QUOTE": 31,
          "control_only_missing": 31,
          "treatment_HORIZON_EXCEEDS_TRADING_DAY": 18,
          "control_HORIZON_EXCEEDS_TRADING_DAY": 16,
          "both_missing": 16,
          "treatment_STALE_EXIT_QUOTE": 30,
          "treatment_only_missing": 32,
          "both_valid": 469
        },
        "day_bootstrap": {
          "blocks": 259,
          "replicates": 20000,
          "gross_95CI": [
            -0.028033969795846436,
            0.20506807678592376
          ],
          "net_95CI": [
            -0.02832007254667888,
            0.20478199678002337
          ],
          "net_family4_98_75CI": [
            -0.06049277491995697,
            0.23736806663909038
          ]
        },
        "week_bootstrap": {
          "blocks": 91,
          "replicates": 20000,
          "gross_95CI": [
            -0.036609880503836165,
            0.21294654419634168
          ],
          "net_95CI": [
            -0.036466465734156434,
            0.2126271548638409
          ],
          "net_family4_98_75CI": [
            -0.0732911222095365,
            0.24930997893148535
          ]
        }
      }
    },
    "4h": {
      "n": 726,
      "treatment_gross_mean": 0.18764902554513835,
      "control_gross_mean": 0.07147651301865886,
      "treatment_net_mean": -0.15938158599023708,
      "control_net_mean": -0.2705801253966058,
      "gross_difference": 0.11617251252647945,
      "net_difference": 0.11119853940636869,
      "coverage": {
        "treatment_HORIZON_EXCEEDS_TRADING_DAY": 125,
        "control_HORIZON_EXCEEDS_TRADING_DAY": 131,
        "both_missing": 129,
        "control_STALE_EXIT_QUOTE": 51,
        "control_only_missing": 53,
        "treatment_STALE_EXIT_QUOTE": 40,
        "treatment_only_missing": 36,
        "both_valid": 726
      },
      "day_bootstrap": {
        "blocks": 255,
        "replicates": 20000,
        "gross_95CI": [
          -0.015104965879567703,
          0.24816505026556082
        ],
        "net_95CI": [
          -0.022231277235505963,
          0.2445395789193779
        ],
        "net_family4_98_75CI": [
          -0.0667033943763626,
          0.280330744633258
        ]
      },
      "week_bootstrap": {
        "blocks": 92,
        "replicates": 20000,
        "gross_95CI": [
          -0.01957433303114916,
          0.24492152282009078
        ],
        "net_95CI": [
          -0.026879069988878193,
          0.24087295450165241
        ],
        "net_family4_98_75CI": [
          -0.06516655344228804,
          0.27847631885068125
        ]
      },
      "annual": {
        "2023": {
          "n": 366,
          "treatment_gross_mean": -0.23338717913161794,
          "control_gross_mean": -0.33906289506584186,
          "treatment_net_mean": -0.5217448314356542,
          "control_net_mean": -0.6227041160115389,
          "gross_difference": 0.10567571593422395,
          "net_difference": 0.10095928457588463
        },
        "2024": {
          "n": 360,
          "treatment_gross_mean": 0.6157025002998405,
          "control_gross_mean": 0.4888582445712346,
          "treatment_net_mean": 0.20902104687927026,
          "control_net_mean": 0.08741259839524275,
          "gross_difference": 0.12684425572860594,
          "net_difference": 0.12160844848402746
        }
      },
      "pairs": {
        "EURUSD": {
          "n": 104,
          "treatment_gross_mean": 0.07019426025932114,
          "control_gross_mean": 0.055456327167159196,
          "treatment_net_mean": -0.23227806876220244,
          "control_net_mean": -0.24380636691408564,
          "gross_difference": 0.014737933092161896,
          "net_difference": 0.01152829815188313
        },
        "GBPUSD": {
          "n": 119,
          "treatment_gross_mean": 0.12075155979710613,
          "control_gross_mean": 0.12586342421728547,
          "treatment_net_mean": -0.15298813855597124,
          "control_net_mean": -0.14362524694672998,
          "gross_difference": -0.0051118644201793035,
          "net_difference": -0.009362891609241166
        },
        "USDJPY": {
          "n": 88,
          "treatment_gross_mean": 0.9655177378614503,
          "control_gross_mean": 0.449081304387933,
          "treatment_net_mean": 0.752065219723458,
          "control_net_mean": 0.23971649875177492,
          "gross_difference": 0.5164364334735171,
          "net_difference": 0.512348720971683
        },
        "USDCHF": {
          "n": 105,
          "treatment_gross_mean": 0.22046479020816936,
          "control_gross_mean": 0.17809580170631467,
          "treatment_net_mean": -0.18026877384216095,
          "control_net_mean": -0.21206187629824558,
          "gross_difference": 0.04236898850185457,
          "net_difference": 0.031793102456084535
        },
        "USDCAD": {
          "n": 129,
          "treatment_gross_mean": -0.36158078434761726,
          "control_gross_mean": -0.31760149126064263,
          "treatment_net_mean": -0.7386108997162631,
          "control_net_mean": -0.6882841785685019,
          "gross_difference": -0.04397929308697463,
          "net_difference": -0.050326721147761246
        },
        "AUDUSD": {
          "n": 91,
          "treatment_gross_mean": 0.5275876755245806,
          "control_gross_mean": 0.21133501909088348,
          "treatment_net_mean": 0.15309357430299195,
          "control_net_mean": -0.17280761159129093,
          "gross_difference": 0.31625265643369715,
          "net_difference": 0.32590118589428296
        },
        "NZDUSD": {
          "n": 90,
          "treatment_gross_mean": 0.056473696304286475,
          "control_gross_mean": -0.05925961539604294,
          "treatment_net_mean": -0.4361416785543802,
          "control_net_mean": -0.5367589742322911,
          "gross_difference": 0.11573331170032938,
          "net_difference": 0.1006172956779111
        }
      },
      "nonoverlap_sensitivity": {
        "n": 388,
        "treatment_gross_mean": 0.08613318831724144,
        "control_gross_mean": -0.024042961713658266,
        "treatment_net_mean": -0.280822011937067,
        "control_net_mean": -0.38903839559819076,
        "gross_difference": 0.11017615003089967,
        "net_difference": 0.10821638366112382,
        "selected_before_outcomes": 491,
        "coverage": {
          "treatment_HORIZON_EXCEEDS_TRADING_DAY": 56,
          "control_HORIZON_EXCEEDS_TRADING_DAY": 57,
          "both_missing": 55,
          "control_STALE_EXIT_QUOTE": 25,
          "control_only_missing": 27,
          "treatment_STALE_EXIT_QUOTE": 20,
          "treatment_only_missing": 21,
          "both_valid": 388
        },
        "day_bootstrap": {
          "blocks": 248,
          "replicates": 20000,
          "gross_95CI": [
            -0.02973890672197473,
            0.24684637347372893
          ],
          "net_95CI": [
            -0.03248601082222488,
            0.24551601367464188
          ],
          "net_family4_98_75CI": [
            -0.07208201821759927,
            0.28088588871340364
          ]
        },
        "week_bootstrap": {
          "blocks": 92,
          "replicates": 20000,
          "gross_95CI": [
            -0.03802463286516869,
            0.2564791543490529
          ],
          "net_95CI": [
            -0.04046812693168083,
            0.25494232248401566
          ],
          "net_family4_98_75CI": [
            -0.07853090996329724,
            0.2951305087506109
          ]
        }
      }
    },
    "EOD": {
      "n": 684,
      "treatment_gross_mean": 0.5343508573999798,
      "control_gross_mean": 0.3726646559788893,
      "treatment_net_mean": 0.194595332895249,
      "control_net_mean": 0.033629757872988116,
      "gross_difference": 0.16168620142109047,
      "net_difference": 0.1609655750222608,
      "coverage": {
        "treatment_STALE_EXIT_QUOTE": 260,
        "control_STALE_EXIT_QUOTE": 260,
        "both_missing": 260,
        "both_valid": 684
      },
      "day_bootstrap": {
        "blocks": 225,
        "replicates": 20000,
        "gross_95CI": [
          0.08885650807397807,
          0.2334000614493622
        ],
        "net_95CI": [
          0.08785117907247486,
          0.23271764486942093
        ],
        "net_family4_98_75CI": [
          0.06768504749362525,
          0.2514014091806454
        ]
      },
      "week_bootstrap": {
        "blocks": 91,
        "replicates": 20000,
        "gross_95CI": [
          0.08366490886195141,
          0.23712658955312604
        ],
        "net_95CI": [
          0.0828269805660956,
          0.23680661640766987
        ],
        "net_family4_98_75CI": [
          0.06076029482156584,
          0.2585168101009505
        ]
      },
      "annual": {
        "2023": {
          "n": 342,
          "treatment_gross_mean": 0.554857286324552,
          "control_gross_mean": 0.3868565928057381,
          "treatment_net_mean": 0.27432833595727685,
          "control_net_mean": 0.10768702660595078,
          "gross_difference": 0.16800069351881375,
          "net_difference": 0.16664130935132604
        },
        "2024": {
          "n": 342,
          "treatment_gross_mean": 0.5138444284754079,
          "control_gross_mean": 0.35847271915204054,
          "treatment_net_mean": 0.11486232983322107,
          "control_net_mean": -0.040427510859974515,
          "gross_difference": 0.15537170932336716,
          "net_difference": 0.1552898406931956
        }
      },
      "pairs": {
        "EURUSD": {
          "n": 91,
          "treatment_gross_mean": -0.020833099389626346,
          "control_gross_mean": 0.04616277622450629,
          "treatment_net_mean": -0.31719670567143426,
          "control_net_mean": -0.24870031696813125,
          "gross_difference": -0.06699587561413273,
          "net_difference": -0.06849638870330305
        },
        "GBPUSD": {
          "n": 107,
          "treatment_gross_mean": 0.5518228334772244,
          "control_gross_mean": 0.4977512107892334,
          "treatment_net_mean": 0.27467016622990964,
          "control_net_mean": 0.2240522164912602,
          "gross_difference": 0.054071622687990935,
          "net_difference": 0.0506179497386495
        },
        "USDJPY": {
          "n": 110,
          "treatment_gross_mean": 0.6152741604620227,
          "control_gross_mean": 0.326292259231513,
          "treatment_net_mean": 0.3994726240789594,
          "control_net_mean": 0.10934262486796859,
          "gross_difference": 0.28898190123050965,
          "net_difference": 0.2901299992109908
        },
        "USDCHF": {
          "n": 116,
          "treatment_gross_mean": 1.6122863608108868,
          "control_gross_mean": 1.4188237083181459,
          "treatment_net_mean": 1.2225601914803768,
          "control_net_mean": 1.031408239817902,
          "gross_difference": 0.19346265249274092,
          "net_difference": 0.19115195166247487
        },
        "USDCAD": {
          "n": 106,
          "treatment_gross_mean": 0.48452736107723354,
          "control_gross_mean": 0.4267959820668845,
          "treatment_net_mean": 0.10232643078285213,
          "control_net_mean": 0.04706100079311621,
          "gross_difference": 0.057731379010348784,
          "net_difference": 0.05526542998973595
        },
        "AUDUSD": {
          "n": 73,
          "treatment_gross_mean": -0.16126977471924486,
          "control_gross_mean": -0.43182971980311075,
          "treatment_net_mean": -0.5458912170106616,
          "control_net_mean": -0.8152238573992802,
          "gross_difference": 0.2705599450838659,
          "net_difference": 0.2693326403886185
        },
        "NZDUSD": {
          "n": 81,
          "treatment_gross_mean": 0.17350830986928376,
          "control_gross_mean": -0.20679099673026854,
          "treatment_net_mean": -0.2984828833550967,
          "control_net_mean": -0.6850280615261367,
          "gross_difference": 0.3802993065995523,
          "net_difference": 0.38654517817104
        }
      },
      "nonoverlap_sensitivity": {
        "n": 325,
        "treatment_gross_mean": 0.27088721903052304,
        "control_gross_mean": 0.1351034293697589,
        "treatment_net_mean": -0.09214389543688037,
        "control_net_mean": -0.22721402239393085,
        "gross_difference": 0.13578378966076415,
        "net_difference": 0.13507012695705053,
        "selected_before_outcomes": 461,
        "coverage": {
          "treatment_STALE_EXIT_QUOTE": 136,
          "control_STALE_EXIT_QUOTE": 136,
          "both_missing": 136,
          "both_valid": 325
        },
        "day_bootstrap": {
          "blocks": 225,
          "replicates": 20000,
          "gross_95CI": [
            0.04083462266510519,
            0.22824999962875175
          ],
          "net_95CI": [
            0.03974519451548359,
            0.22759655762949554
          ],
          "net_family4_98_75CI": [
            0.01361225013300874,
            0.252483373915663
          ]
        },
        "week_bootstrap": {
          "blocks": 91,
          "replicates": 20000,
          "gross_95CI": [
            0.039973139159763145,
            0.2288388667846203
          ],
          "net_95CI": [
            0.03879078081195208,
            0.2288578956232184
          ],
          "net_family4_98_75CI": [
            0.010013664433529046,
            0.25317405900344936
          ]
        }
      }
    }
  }
}
~~~~


### SR_vs_random_direction

~~~~text
{
  "matched_before_outcomes": 1067,
  "horizons": {
    "1h": {
      "n": 1015,
      "treatment_gross_mean": -0.04541325515579728,
      "control_gross_mean": 0.0,
      "treatment_net_mean": -0.39420547300646713,
      "control_net_mean": -0.34879221785066983,
      "gross_difference": -0.04541325515579728,
      "net_difference": -0.04541325515579728,
      "coverage": {
        "treatment_STALE_EXIT_QUOTE": 47,
        "control_STALE_EXIT_QUOTE": 47,
        "both_missing": 52,
        "treatment_HORIZON_EXCEEDS_TRADING_DAY": 5,
        "control_HORIZON_EXCEEDS_TRADING_DAY": 5,
        "both_valid": 1015
      },
      "day_bootstrap": {
        "blocks": 282,
        "replicates": 20000,
        "gross_95CI": [
          -0.20861689629076918,
          0.11529234791648897
        ],
        "net_95CI": [
          -0.20861689629076918,
          0.11529234791648897
        ],
        "net_family4_98_75CI": [
          -0.26028304058136065,
          0.15686098367209908
        ]
      },
      "week_bootstrap": {
        "blocks": 92,
        "replicates": 20000,
        "gross_95CI": [
          -0.20792884052361504,
          0.110406075954039
        ],
        "net_95CI": [
          -0.20792884052361504,
          0.11040607595403898
        ],
        "net_family4_98_75CI": [
          -0.2546473070919675,
          0.1499043004157578
        ]
      },
      "annual": {
        "2023": {
          "n": 518,
          "treatment_gross_mean": -0.1401733355307942,
          "control_gross_mean": 0.0,
          "treatment_net_mean": -0.42866615562794846,
          "control_net_mean": -0.28849282009715416,
          "gross_difference": -0.1401733355307942,
          "net_difference": -0.1401733355307942
        },
        "2024": {
          "n": 497,
          "treatment_gross_mean": 0.05335077227729813,
          "control_gross_mean": 0.0,
          "treatment_net_mean": -0.35828870520379646,
          "control_net_mean": -0.41163947748109464,
          "gross_difference": 0.05335077227729813,
          "net_difference": 0.05335077227729813
        }
      },
      "pairs": {
        "EURUSD": {
          "n": 149,
          "treatment_gross_mean": -0.07516153418171384,
          "control_gross_mean": 0.0,
          "treatment_net_mean": -0.3722075371079461,
          "control_net_mean": -0.29704600292623223,
          "gross_difference": -0.07516153418171384,
          "net_difference": -0.07516153418171384
        },
        "GBPUSD": {
          "n": 149,
          "treatment_gross_mean": 0.14248709089126488,
          "control_gross_mean": 0.0,
          "treatment_net_mean": -0.12611565373200123,
          "control_net_mean": -0.26860274462326605,
          "gross_difference": 0.14248709089126488,
          "net_difference": 0.14248709089126488
        },
        "USDJPY": {
          "n": 132,
          "treatment_gross_mean": 0.18538849526211457,
          "control_gross_mean": 0.0,
          "treatment_net_mean": -0.025030026754282095,
          "control_net_mean": -0.21041852201639666,
          "gross_difference": 0.18538849526211457,
          "net_difference": 0.18538849526211457
        },
        "USDCHF": {
          "n": 155,
          "treatment_gross_mean": -0.11298446841533455,
          "control_gross_mean": 0.0,
          "treatment_net_mean": -0.5153584456116513,
          "control_net_mean": -0.4023739771963168,
          "gross_difference": -0.11298446841533455,
          "net_difference": -0.11298446841533455
        },
        "USDCAD": {
          "n": 158,
          "treatment_gross_mean": -0.2444744492901552,
          "control_gross_mean": 0.0,
          "treatment_net_mean": -0.6260279454254791,
          "control_net_mean": -0.3815534961353239,
          "gross_difference": -0.2444744492901552,
          "net_difference": -0.2444744492901552
        },
        "AUDUSD": {
          "n": 131,
          "treatment_gross_mean": -0.1644267294667712,
          "control_gross_mean": 0.0,
          "treatment_net_mean": -0.5580576331444107,
          "control_net_mean": -0.3936309036776394,
          "gross_difference": -0.1644267294667712,
          "net_difference": -0.16442672946677114
        },
        "NZDUSD": {
          "n": 141,
          "treatment_gross_mean": -0.02069351883041182,
          "control_gross_mean": 0.0,
          "treatment_net_mean": -0.5011766790489169,
          "control_net_mean": -0.4804831602185051,
          "gross_difference": -0.02069351883041182,
          "net_difference": -0.02069351883041182
        }
      },
      "nonoverlap_sensitivity": {
        "n": 644,
        "treatment_gross_mean": -0.04253222145731858,
        "control_gross_mean": 0.0,
        "treatment_net_mean": -0.3957994888811562,
        "control_net_mean": -0.35326726742383757,
        "gross_difference": -0.04253222145731858,
        "net_difference": -0.04253222145731858,
        "selected_before_outcomes": 677,
        "coverage": {
          "treatment_STALE_EXIT_QUOTE": 30,
          "control_STALE_EXIT_QUOTE": 30,
          "both_missing": 33,
          "treatment_HORIZON_EXCEEDS_TRADING_DAY": 3,
          "control_HORIZON_EXCEEDS_TRADING_DAY": 3,
          "both_valid": 644
        },
        "day_bootstrap": {
          "blocks": 281,
          "replicates": 20000,
          "gross_95CI": [
            -0.19798818891483427,
            0.10592478078718551
          ],
          "net_95CI": [
            -0.19798818891483427,
            0.10592478078718551
          ],
          "net_family4_98_75CI": [
            -0.2421650907596425,
            0.1469572824885346
          ]
        },
        "week_bootstrap": {
          "blocks": 92,
          "replicates": 20000,
          "gross_95CI": [
            -0.1891833969931972,
            0.09945615925721038
          ],
          "net_95CI": [
            -0.1891833969931972,
            0.09945615925721038
          ],
          "net_family4_98_75CI": [
            -0.23199659394573205,
            0.13768072457447522
          ]
        }
      }
    },
    "2h": {
      "n": 962,
      "treatment_gross_mean": -0.012654819211537311,
      "control_gross_mean": 0.0,
      "treatment_net_mean": -0.36478383265701064,
      "control_net_mean": -0.3521290134454733,
      "gross_difference": -0.012654819211537311,
      "net_difference": -0.012654819211537311,
      "coverage": {
        "treatment_HORIZON_EXCEEDS_TRADING_DAY": 48,
        "control_HORIZON_EXCEEDS_TRADING_DAY": 48,
        "both_missing": 105,
        "treatment_STALE_EXIT_QUOTE": 57,
        "control_STALE_EXIT_QUOTE": 57,
        "both_valid": 962
      },
      "day_bootstrap": {
        "blocks": 277,
        "replicates": 20000,
        "gross_95CI": [
          -0.25549455157443063,
          0.22157653971102587
        ],
        "net_95CI": [
          -0.25549455157443063,
          0.22157653971102587
        ],
        "net_family4_98_75CI": [
          -0.31934366720611446,
          0.2903277436905587
        ]
      },
      "week_bootstrap": {
        "blocks": 91,
        "replicates": 20000,
        "gross_95CI": [
          -0.2390666498979099,
          0.19958719784327972
        ],
        "net_95CI": [
          -0.2390666498979099,
          0.19958719784327972
        ],
        "net_family4_98_75CI": [
          -0.30770331680105667,
          0.256196659917252
        ]
      },
      "annual": {
        "2023": {
          "n": 492,
          "treatment_gross_mean": -0.23587655588160042,
          "control_gross_mean": 0.0,
          "treatment_net_mean": -0.526884496423151,
          "control_net_mean": -0.2910079405415506,
          "gross_difference": -0.23587655588160042,
          "net_difference": -0.23587655588160042
        },
        "2024": {
          "n": 470,
          "treatment_gross_mean": 0.22101559449414573,
          "control_gross_mean": 0.0,
          "treatment_net_mean": -0.19509547824649767,
          "control_net_mean": -0.41611107274064346,
          "gross_difference": 0.22101559449414573,
          "net_difference": 0.22101559449414573
        }
      },
      "pairs": {
        "EURUSD": {
          "n": 139,
          "treatment_gross_mean": -0.2788745452627483,
          "control_gross_mean": 0.0,
          "treatment_net_mean": -0.5791615481131326,
          "control_net_mean": -0.3002870028503843,
          "gross_difference": -0.2788745452627483,
          "net_difference": -0.2788745452627483
        },
        "GBPUSD": {
          "n": 146,
          "treatment_gross_mean": 0.25637242892296686,
          "control_gross_mean": 0.0,
          "treatment_net_mean": -0.009837616257223404,
          "control_net_mean": -0.26621004518019026,
          "gross_difference": 0.25637242892296686,
          "net_difference": 0.25637242892296686
        },
        "USDJPY": {
          "n": 120,
          "treatment_gross_mean": 0.5821475760834455,
          "control_gross_mean": 0.0,
          "treatment_net_mean": 0.3688498013058634,
          "control_net_mean": -0.21329777477758205,
          "gross_difference": 0.5821475760834455,
          "net_difference": 0.5821475760834455
        },
        "USDCHF": {
          "n": 146,
          "treatment_gross_mean": -0.0692542424084116,
          "control_gross_mean": 0.0,
          "treatment_net_mean": -0.47066771052349843,
          "control_net_mean": -0.40141346811508694,
          "gross_difference": -0.0692542424084116,
          "net_difference": -0.06925424240841163
        },
        "USDCAD": {
          "n": 162,
          "treatment_gross_mean": -0.46135081842690034,
          "control_gross_mean": 0.0,
          "treatment_net_mean": -0.854792296087856,
          "control_net_mean": -0.3934414776609556,
          "gross_difference": -0.46135081842690034,
          "net_difference": -0.4613508184269004
        },
        "AUDUSD": {
          "n": 113,
          "treatment_gross_mean": -0.02926931610722625,
          "control_gross_mean": 0.0,
          "treatment_net_mean": -0.41918577059457107,
          "control_net_mean": -0.3899164544873448,
          "gross_difference": -0.02926931610722625,
          "net_difference": -0.029269316107226245
        },
        "NZDUSD": {
          "n": 136,
          "treatment_gross_mean": 0.05484504892763963,
          "control_gross_mean": 0.0,
          "treatment_net_mean": -0.4314885752324841,
          "control_net_mean": -0.48633362416012377,
          "gross_difference": 0.05484504892763963,
          "net_difference": 0.05484504892763962
        }
      },
      "nonoverlap_sensitivity": {
        "n": 543,
        "treatment_gross_mean": -0.07061820030687403,
        "control_gross_mean": 0.0,
        "treatment_net_mean": -0.43224567724345425,
        "control_net_mean": -0.3616274769365802,
        "gross_difference": -0.07061820030687403,
        "net_difference": -0.07061820030687403,
        "selected_before_outcomes": 598,
        "coverage": {
          "treatment_HORIZON_EXCEEDS_TRADING_DAY": 23,
          "control_HORIZON_EXCEEDS_TRADING_DAY": 23,
          "both_missing": 55,
          "treatment_STALE_EXIT_QUOTE": 32,
          "control_STALE_EXIT_QUOTE": 32,
          "both_valid": 543
        },
        "day_bootstrap": {
          "blocks": 274,
          "replicates": 20000,
          "gross_95CI": [
            -0.30459181134168173,
            0.1561524054089182
          ],
          "net_95CI": [
            -0.30459181134168173,
            0.1561524054089182
          ],
          "net_family4_98_75CI": [
            -0.36916488576934675,
            0.2204197311912456
          ]
        },
        "week_bootstrap": {
          "blocks": 91,
          "replicates": 20000,
          "gross_95CI": [
            -0.2930871597972514,
            0.14188408755580728
          ],
          "net_95CI": [
            -0.2930871597972514,
            0.14188408755580728
          ],
          "net_family4_98_75CI": [
            -0.3643255353958889,
            0.19368636987968357
          ]
        }
      }
    },
    "4h": {
      "n": 873,
      "treatment_gross_mean": 0.05600419882851396,
      "control_gross_mean": 0.0,
      "treatment_net_mean": -0.30125403697907793,
      "control_net_mean": -0.3572582358075919,
      "gross_difference": 0.05600419882851396,
      "net_difference": 0.05600419882851396,
      "coverage": {
        "treatment_HORIZON_EXCEEDS_TRADING_DAY": 149,
        "control_HORIZON_EXCEEDS_TRADING_DAY": 149,
        "both_missing": 194,
        "treatment_STALE_EXIT_QUOTE": 45,
        "control_STALE_EXIT_QUOTE": 45,
        "both_valid": 873
      },
      "day_bootstrap": {
        "blocks": 264,
        "replicates": 20000,
        "gross_95CI": [
          -0.27965577678190223,
          0.3805334466033696
        ],
        "net_95CI": [
          -0.27965577678190223,
          0.3805334466033696
        ],
        "net_family4_98_75CI": [
          -0.3767539272298179,
          0.4681474364066041
        ]
      },
      "week_bootstrap": {
        "blocks": 92,
        "replicates": 20000,
        "gross_95CI": [
          -0.2806755269373493,
          0.3879800163918737
        ],
        "net_95CI": [
          -0.2806755269373493,
          0.3879800163918737
        ],
        "net_family4_98_75CI": [
          -0.3682049863540744,
          0.4730518199221625
        ]
      },
      "annual": {
        "2023": {
          "n": 446,
          "treatment_gross_mean": -0.4431512364455698,
          "control_gross_mean": 0.0,
          "treatment_net_mean": -0.743110546273289,
          "control_net_mean": -0.2999593098277193,
          "gross_difference": -0.4431512364455698,
          "net_difference": -0.4431512364455698
        },
        "2024": {
          "n": 427,
          "treatment_gross_mean": 0.5773702974988685,
          "control_gross_mean": 0.0,
          "treatment_net_mean": 0.16026353478958286,
          "control_net_mean": -0.41710676270928554,
          "gross_difference": 0.5773702974988685,
          "net_difference": 0.5773702974988685
        }
      },
      "pairs": {
        "EURUSD": {
          "n": 125,
          "treatment_gross_mean": -0.05135051600161051,
          "control_gross_mean": 0.0,
          "treatment_net_mean": -0.35860401059804853,
          "control_net_mean": -0.30725349459643797,
          "gross_difference": -0.05135051600161051,
          "net_difference": -0.05135051600161054
        },
        "GBPUSD": {
          "n": 134,
          "treatment_gross_mean": 0.024846707956903382,
          "control_gross_mean": 0.0,
          "treatment_net_mean": -0.251273840563709,
          "control_net_mean": -0.27612054852061224,
          "gross_difference": 0.024846707956903382,
          "net_difference": 0.024846707956903382
        },
        "USDJPY": {
          "n": 102,
          "treatment_gross_mean": 0.8051382727918367,
          "control_gross_mean": 0.0,
          "treatment_net_mean": 0.5836884567695909,
          "control_net_mean": -0.2214498160222462,
          "gross_difference": 0.8051382727918367,
          "net_difference": 0.8051382727918367
        },
        "USDCHF": {
          "n": 130,
          "treatment_gross_mean": 0.14624928043412846,
          "control_gross_mean": 0.0,
          "treatment_net_mean": -0.2561571350068517,
          "control_net_mean": -0.40240641544098016,
          "gross_difference": 0.14624928043412846,
          "net_difference": 0.14624928043412846
        },
        "USDCAD": {
          "n": 151,
          "treatment_gross_mean": -0.37964009406110977,
          "control_gross_mean": 0.0,
          "treatment_net_mean": -0.7680151141196035,
          "control_net_mean": -0.3883750200584938,
          "gross_difference": -0.37964009406110977,
          "net_difference": -0.37964009406110977
        },
        "AUDUSD": {
          "n": 110,
          "treatment_gross_mean": 0.19869421326830017,
          "control_gross_mean": 0.0,
          "treatment_net_mean": -0.19477956487786802,
          "control_net_mean": -0.3934737781461683,
          "gross_difference": 0.19869421326830017,
          "net_difference": 0.19869421326830017
        },
        "NZDUSD": {
          "n": 121,
          "treatment_gross_mean": -0.1131090770762027,
          "control_gross_mean": 0.0,
          "treatment_net_mean": -0.6061019751522634,
          "control_net_mean": -0.4929928980760608,
          "gross_difference": -0.1131090770762027,
          "net_difference": -0.1131090770762027
        }
      },
      "nonoverlap_sensitivity": {
        "n": 434,
        "treatment_gross_mean": -0.02406139124643537,
        "control_gross_mean": 0.0,
        "treatment_net_mean": -0.39473057398924855,
        "control_net_mean": -0.37066918274281313,
        "gross_difference": -0.02406139124643537,
        "net_difference": -0.02406139124643537,
        "selected_before_outcomes": 521,
        "coverage": {
          "treatment_HORIZON_EXCEEDS_TRADING_DAY": 66,
          "control_HORIZON_EXCEEDS_TRADING_DAY": 66,
          "both_missing": 87,
          "treatment_STALE_EXIT_QUOTE": 21,
          "control_STALE_EXIT_QUOTE": 21,
          "both_valid": 434
        },
        "day_bootstrap": {
          "blocks": 263,
          "replicates": 20000,
          "gross_95CI": [
            -0.3749789625692718,
            0.3138295995539345
          ],
          "net_95CI": [
            -0.3749789625692718,
            0.3138295995539345
          ],
          "net_family4_98_75CI": [
            -0.46955389581386026,
            0.41386687287714125
          ]
        },
        "week_bootstrap": {
          "blocks": 92,
          "replicates": 20000,
          "gross_95CI": [
            -0.38643932289218813,
            0.3356781818897337
          ],
          "net_95CI": [
            -0.38643932289218813,
            0.3356781818897337
          ],
          "net_family4_98_75CI": [
            -0.4861794835002148,
            0.4298970350469045
          ]
        }
      }
    },
    "EOD": {
      "n": 772,
      "treatment_gross_mean": 0.4865814983409076,
      "control_gross_mean": 0.0,
      "treatment_net_mean": 0.13491146721556907,
      "control_net_mean": -0.3516700311253386,
      "gross_difference": 0.4865814983409076,
      "net_difference": 0.4865814983409076,
      "coverage": {
        "treatment_STALE_EXIT_QUOTE": 295,
        "control_STALE_EXIT_QUOTE": 295,
        "both_missing": 295,
        "both_valid": 772
      },
      "day_bootstrap": {
        "blocks": 231,
        "replicates": 20000,
        "gross_95CI": [
          -0.06650963711544597,
          1.0323312544706302
        ],
        "net_95CI": [
          -0.06650963711544597,
          1.0323312544706302
        ],
        "net_family4_98_75CI": [
          -0.21748164697879974,
          1.1867812850703072
        ]
      },
      "week_bootstrap": {
        "blocks": 91,
        "replicates": 20000,
        "gross_95CI": [
          0.003743730397221907,
          0.9744382051164298
        ],
        "net_95CI": [
          0.003743730397221907,
          0.9744382051164298
        ],
        "net_family4_98_75CI": [
          -0.12350733280397028,
          1.1109871192616552
        ]
      },
      "annual": {
        "2023": {
          "n": 386,
          "treatment_gross_mean": 0.41762755595339357,
          "control_gross_mean": 0.0,
          "treatment_net_mean": 0.12624082192842737,
          "control_net_mean": -0.29138673402496634,
          "gross_difference": 0.41762755595339357,
          "net_difference": 0.41762755595339357
        },
        "2024": {
          "n": 386,
          "treatment_gross_mean": 0.5555354407284216,
          "control_gross_mean": 0.0,
          "treatment_net_mean": 0.14358211250271086,
          "control_net_mean": -0.4119533282257109,
          "gross_difference": 0.5555354407284216,
          "net_difference": 0.5555354407284216
        }
      },
      "pairs": {
        "EURUSD": {
          "n": 105,
          "treatment_gross_mean": 0.05804243665742561,
          "control_gross_mean": 0.0,
          "treatment_net_mean": -0.24623798987352813,
          "control_net_mean": -0.30428042653095355,
          "gross_difference": 0.05804243665742561,
          "net_difference": 0.05804243665742561
        },
        "GBPUSD": {
          "n": 113,
          "treatment_gross_mean": 0.6922849595046802,
          "control_gross_mean": 0.0,
          "treatment_net_mean": 0.4126660940842307,
          "control_net_mean": -0.2796188654204493,
          "gross_difference": 0.6922849595046802,
          "net_difference": 0.6922849595046802
        },
        "USDJPY": {
          "n": 120,
          "treatment_gross_mean": 0.5211961691542422,
          "control_gross_mean": 0.0,
          "treatment_net_mean": 0.29646150796121934,
          "control_net_mean": -0.22473466119302288,
          "gross_difference": 0.5211961691542422,
          "net_difference": 0.5211961691542422
        },
        "USDCHF": {
          "n": 130,
          "treatment_gross_mean": 1.5841778231965449,
          "control_gross_mean": 0.0,
          "treatment_net_mean": 1.1862765167277296,
          "control_net_mean": -0.3979013064688152,
          "gross_difference": 1.5841778231965449,
          "net_difference": 1.5841778231965449
        },
        "USDCAD": {
          "n": 123,
          "treatment_gross_mean": 0.34808763671006754,
          "control_gross_mean": 0.0,
          "treatment_net_mean": -0.054051633167744466,
          "control_net_mean": -0.4021392698778119,
          "gross_difference": 0.34808763671006754,
          "net_difference": 0.34808763671006754
        },
        "AUDUSD": {
          "n": 86,
          "treatment_gross_mean": -0.5020383424272116,
          "control_gross_mean": 0.0,
          "treatment_net_mean": -0.8996783274734912,
          "control_net_mean": -0.39763998504627973,
          "gross_difference": -0.5020383424272116,
          "net_difference": -0.5020383424272116
        },
        "NZDUSD": {
          "n": 95,
          "treatment_gross_mean": 0.2441275922680437,
          "control_gross_mean": 0.0,
          "treatment_net_mean": -0.23573966412607048,
          "control_net_mean": -0.4798672563941143,
          "gross_difference": 0.2441275922680437,
          "net_difference": 0.2441275922680437
        }
      },
      "nonoverlap_sensitivity": {
        "n": 338,
        "treatment_gross_mean": 0.20527352970755702,
        "control_gross_mean": 0.0,
        "treatment_net_mean": -0.16851762982747462,
        "control_net_mean": -0.3737911595350315,
        "gross_difference": 0.20527352970755702,
        "net_difference": 0.20527352970755702,
        "selected_before_outcomes": 478,
        "coverage": {
          "treatment_STALE_EXIT_QUOTE": 140,
          "control_STALE_EXIT_QUOTE": 140,
          "both_missing": 140,
          "both_valid": 338
        },
        "day_bootstrap": {
          "blocks": 231,
          "replicates": 20000,
          "gross_95CI": [
            -0.36092803707336696,
            0.7523018075999054
          ],
          "net_95CI": [
            -0.360928037073367,
            0.7523018075999054
          ],
          "net_family4_98_75CI": [
            -0.5105965214100441,
            0.9077508469725577
          ]
        },
        "week_bootstrap": {
          "blocks": 91,
          "replicates": 20000,
          "gross_95CI": [
            -0.30737775075128027,
            0.7247069167263699
          ],
          "net_95CI": [
            -0.30737775075128027,
            0.7247069167263699
          ],
          "net_family4_98_75CI": [
            -0.45859196604767066,
            0.8636681531477844
          ]
        }
      }
    }
  }
}
~~~~


### qualified_SR_vs_trend

~~~~text
{
  "matched_before_outcomes": 336,
  "horizons": {
    "1h": {
      "n": 316,
      "treatment_gross_mean": 0.013013500981713805,
      "control_gross_mean": -0.08279050038381025,
      "treatment_net_mean": -0.2056962600328832,
      "control_net_mean": -0.30460699128984586,
      "gross_difference": 0.0958040013655241,
      "net_difference": 0.0989107312569627,
      "coverage": {
        "treatment_STALE_EXIT_QUOTE": 8,
        "treatment_only_missing": 8,
        "control_STALE_EXIT_QUOTE": 10,
        "control_only_missing": 11,
        "both_missing": 1,
        "control_HORIZON_EXCEEDS_TRADING_DAY": 2,
        "treatment_HORIZON_EXCEEDS_TRADING_DAY": 1,
        "both_valid": 316
      },
      "day_bootstrap": {
        "blocks": 144,
        "replicates": 20000,
        "gross_95CI": [
          -0.02601551907554581,
          0.21856315455416403
        ],
        "net_95CI": [
          -0.023711861013228912,
          0.2217023489808142
        ],
        "net_family4_98_75CI": [
          -0.05829698568730978,
          0.2572566983395054
        ]
      },
      "week_bootstrap": {
        "blocks": 74,
        "replicates": 20000,
        "gross_95CI": [
          0.0025923138124778534,
          0.18956239354023624
        ],
        "net_95CI": [
          0.005528011712893246,
          0.19359238253194613
        ],
        "net_family4_98_75CI": [
          -0.021014414258147752,
          0.22296107705268323
        ]
      },
      "annual": {
        "2023": {
          "n": 211,
          "treatment_gross_mean": -0.05558955663442611,
          "control_gross_mean": -0.18673220177031416,
          "treatment_net_mean": -0.2629620957877158,
          "control_net_mean": -0.3970964471956364,
          "gross_difference": 0.13114264513588803,
          "net_difference": 0.13413435140792068
        },
        "2024": {
          "n": 105,
          "treatment_gross_mean": 0.1508729786674807,
          "control_gross_mean": 0.12608282335478316,
          "treatment_net_mean": -0.09061919961126709,
          "control_net_mean": -0.11874722751725714,
          "gross_difference": 0.02479015531269753,
          "net_difference": 0.028128027905990047
        }
      },
      "pairs": {
        "EURUSD": {
          "n": 55,
          "treatment_gross_mean": -0.2401396814587338,
          "control_gross_mean": -0.2557885182984152,
          "treatment_net_mean": -0.46355603652602423,
          "control_net_mean": -0.4721496312197024,
          "gross_difference": 0.015648836839681365,
          "net_difference": 0.008593594693678108
        },
        "GBPUSD": {
          "n": 71,
          "treatment_gross_mean": -0.00042261971895712826,
          "control_gross_mean": -0.09278583053503707,
          "treatment_net_mean": -0.22192886181675012,
          "control_net_mean": -0.32314566193428756,
          "gross_difference": 0.0923632108160799,
          "net_difference": 0.10121680011753766
        },
        "USDJPY": {
          "n": 97,
          "treatment_gross_mean": 0.37324918072652613,
          "control_gross_mean": 0.2728694291408586,
          "treatment_net_mean": 0.20973543041401602,
          "control_net_mean": 0.1065600187262133,
          "gross_difference": 0.1003797515856675,
          "net_difference": 0.1031754116878027
        },
        "USDCHF": {
          "n": 26,
          "treatment_gross_mean": -0.3885426303866525,
          "control_gross_mean": -0.6115984195359624,
          "treatment_net_mean": -0.6784364955098626,
          "control_net_mean": -0.9012420676124214,
          "gross_difference": 0.22305578914930985,
          "net_difference": 0.2228055721025587
        },
        "USDCAD": {
          "n": 35,
          "treatment_gross_mean": -0.3731576854268412,
          "control_gross_mean": -0.44965763783270746,
          "treatment_net_mean": -0.6310816447135832,
          "control_net_mean": -0.7172199105333293,
          "gross_difference": 0.07649995240586616,
          "net_difference": 0.08613826581974612
        },
        "AUDUSD": {
          "n": 27,
          "treatment_gross_mean": 0.24253879507933773,
          "control_gross_mean": 0.008325202265588453,
          "treatment_net_mean": -0.01440746988529046,
          "control_net_mean": -0.2509620524627951,
          "gross_difference": 0.23421359281374918,
          "net_difference": 0.2365545825775047
        },
        "NZDUSD": {
          "n": 5,
          "treatment_gross_mean": -0.4482271654249709,
          "control_gross_mean": -0.11183490052759384,
          "treatment_net_mean": -0.7951231174990724,
          "control_net_mean": -0.47391866130619514,
          "gross_difference": -0.33639226489737695,
          "net_difference": -0.32120445619287735
        }
      },
      "nonoverlap_sensitivity": {
        "n": 221,
        "treatment_gross_mean": -0.0014706248646665023,
        "control_gross_mean": -0.055920270245700204,
        "treatment_net_mean": -0.2285183856596771,
        "control_net_mean": -0.2873839569706164,
        "gross_difference": 0.0544496453810337,
        "net_difference": 0.0588655713109394,
        "selected_before_outcomes": 234,
        "coverage": {
          "treatment_STALE_EXIT_QUOTE": 5,
          "treatment_only_missing": 5,
          "control_STALE_EXIT_QUOTE": 7,
          "control_only_missing": 8,
          "control_HORIZON_EXCEEDS_TRADING_DAY": 1,
          "both_valid": 221
        },
        "day_bootstrap": {
          "blocks": 143,
          "replicates": 20000,
          "gross_95CI": [
            -0.08342558147061352,
            0.19417355480197449
          ],
          "net_95CI": [
            -0.0805718746565252,
            0.19904937987106774
          ],
          "net_family4_98_75CI": [
            -0.11416923894084287,
            0.24148478315949193
          ]
        },
        "week_bootstrap": {
          "blocks": 74,
          "replicates": 20000,
          "gross_95CI": [
            -0.05516552323843668,
            0.1656545142188581
          ],
          "net_95CI": [
            -0.05167508017039392,
            0.17108901949721186
          ],
          "net_family4_98_75CI": [
            -0.08012250224566828,
            0.20252443414937094
          ]
        }
      }
    },
    "2h": {
      "n": 287,
      "treatment_gross_mean": 0.016345976654789637,
      "control_gross_mean": 0.01241472706184183,
      "treatment_net_mean": -0.20359451779251647,
      "control_net_mean": -0.2068040910628499,
      "gross_difference": 0.003931249592947868,
      "net_difference": 0.0032095732703333844,
      "coverage": {
        "control_HORIZON_EXCEEDS_TRADING_DAY": 18,
        "control_only_missing": 19,
        "treatment_HORIZON_EXCEEDS_TRADING_DAY": 15,
        "both_missing": 15,
        "control_STALE_EXIT_QUOTE": 16,
        "treatment_STALE_EXIT_QUOTE": 15,
        "treatment_only_missing": 15,
        "both_valid": 287
      },
      "day_bootstrap": {
        "blocks": 139,
        "replicates": 20000,
        "gross_95CI": [
          -0.15142224536679283,
          0.15497856589504297
        ],
        "net_95CI": [
          -0.1522240817628445,
          0.15447951927701067
        ],
        "net_family4_98_75CI": [
          -0.19589138063652548,
          0.1929070132100689
        ]
      },
      "week_bootstrap": {
        "blocks": 72,
        "replicates": 20000,
        "gross_95CI": [
          -0.13950284458615328,
          0.14197958935314822
        ],
        "net_95CI": [
          -0.14053356340867088,
          0.14191256175340655
        ],
        "net_family4_98_75CI": [
          -0.18239080384479814,
          0.17700217721576422
        ]
      },
      "annual": {
        "2023": {
          "n": 192,
          "treatment_gross_mean": -0.21033952013583676,
          "control_gross_mean": -0.24518589569242724,
          "treatment_net_mean": -0.42176431029307043,
          "control_net_mean": -0.45587642239942,
          "gross_difference": 0.03484637555659049,
          "net_difference": 0.034112112106349526
        },
        "2024": {
          "n": 95,
          "treatment_gross_mean": 0.47448929648426613,
          "control_gross_mean": 0.5330391435757328,
          "treatment_net_mean": 0.2373381154717612,
          "control_net_mean": 0.29658419963842886,
          "gross_difference": -0.05854984709146673,
          "net_difference": -0.059246084166667615
        }
      },
      "pairs": {
        "EURUSD": {
          "n": 48,
          "treatment_gross_mean": -0.7309781565555857,
          "control_gross_mean": -0.22993567950766136,
          "treatment_net_mean": -0.9529930599845979,
          "control_net_mean": -0.448511424514671,
          "gross_difference": -0.5010424770479243,
          "net_difference": -0.5044816354699271
        },
        "GBPUSD": {
          "n": 72,
          "treatment_gross_mean": 0.23594733314418115,
          "control_gross_mean": 0.058207262388641504,
          "treatment_net_mean": 0.011508479720633699,
          "control_net_mean": -0.1624039816959816,
          "gross_difference": 0.17774007075553963,
          "net_difference": 0.17391246141661534
        },
        "USDJPY": {
          "n": 86,
          "treatment_gross_mean": 0.776728751695751,
          "control_gross_mean": 0.6511308237141895,
          "treatment_net_mean": 0.6049681850271832,
          "control_net_mean": 0.48674186803384345,
          "gross_difference": 0.12559792798156147,
          "net_difference": 0.1182263169933397
        },
        "USDCHF": {
          "n": 22,
          "treatment_gross_mean": -0.3479726701361517,
          "control_gross_mean": -0.2876955729977561,
          "treatment_net_mean": -0.637306013746795,
          "control_net_mean": -0.6012335713523597,
          "gross_difference": -0.060277097138395616,
          "net_difference": -0.036072442394435494
        },
        "USDCAD": {
          "n": 34,
          "treatment_gross_mean": -1.0529758220096634,
          "control_gross_mean": -1.035180606712453,
          "treatment_net_mean": -1.3068652013907798,
          "control_net_mean": -1.2976330970642938,
          "gross_difference": -0.017795215297210384,
          "net_difference": -0.009232104326485871
        },
        "AUDUSD": {
          "n": 21,
          "treatment_gross_mean": -0.05434719196899197,
          "control_gross_mean": -0.27247955111640426,
          "treatment_net_mean": -0.3036750826147917,
          "control_net_mean": -0.5209388499715609,
          "gross_difference": 0.21813235914741216,
          "net_difference": 0.21726376735676922
        },
        "NZDUSD": {
          "n": 4,
          "treatment_gross_mean": 0.14730847626245913,
          "control_gross_mean": 0.41481983983309423,
          "treatment_net_mean": -0.17812707369706954,
          "control_net_mean": 0.07385999805177826,
          "gross_difference": -0.2675113635706351,
          "net_difference": -0.25198707174884777
        }
      },
      "nonoverlap_sensitivity": {
        "n": 186,
        "treatment_gross_mean": -0.01729155847694077,
        "control_gross_mean": 0.06837809303428342,
        "treatment_net_mean": -0.2467968296091628,
        "control_net_mean": -0.16516327967141384,
        "gross_difference": -0.08566965151122424,
        "net_difference": -0.081633549937749,
        "selected_before_outcomes": 214,
        "coverage": {
          "control_STALE_EXIT_QUOTE": 11,
          "control_only_missing": 12,
          "treatment_HORIZON_EXCEEDS_TRADING_DAY": 6,
          "control_HORIZON_EXCEEDS_TRADING_DAY": 7,
          "both_missing": 6,
          "treatment_STALE_EXIT_QUOTE": 10,
          "treatment_only_missing": 10,
          "both_valid": 186
        },
        "day_bootstrap": {
          "blocks": 138,
          "replicates": 20000,
          "gross_95CI": [
            -0.25636274609161636,
            0.07768179155049908
          ],
          "net_95CI": [
            -0.25044836175545954,
            0.08034955875212352
          ],
          "net_family4_98_75CI": [
            -0.2992797164209307,
            0.12030888688894584
          ]
        },
        "week_bootstrap": {
          "blocks": 72,
          "replicates": 20000,
          "gross_95CI": [
            -0.2540381330892913,
            0.07550264275193984
          ],
          "net_95CI": [
            -0.24892278942696142,
            0.07843033354834011
          ],
          "net_family4_98_75CI": [
            -0.2960395401010698,
            0.12254482291432554
          ]
        }
      }
    },
    "4h": {
      "n": 255,
      "treatment_gross_mean": 0.2575738666217038,
      "control_gross_mean": 0.22258407383998097,
      "treatment_net_mean": 0.031370315818108174,
      "control_net_mean": -0.006417193939686135,
      "gross_difference": 0.03498979278172283,
      "net_difference": 0.0377875097577943,
      "coverage": {
        "treatment_HORIZON_EXCEEDS_TRADING_DAY": 52,
        "control_HORIZON_EXCEEDS_TRADING_DAY": 53,
        "both_missing": 50,
        "treatment_STALE_EXIT_QUOTE": 12,
        "treatment_only_missing": 14,
        "control_STALE_EXIT_QUOTE": 14,
        "control_only_missing": 17,
        "both_valid": 255
      },
      "day_bootstrap": {
        "blocks": 126,
        "replicates": 20000,
        "gross_95CI": [
          -0.1159889721206216,
          0.18437769418161878
        ],
        "net_95CI": [
          -0.11362114641567381,
          0.18735567974037703
        ],
        "net_family4_98_75CI": [
          -0.15537564050441438,
          0.2234229784899194
        ]
      },
      "week_bootstrap": {
        "blocks": 69,
        "replicates": 20000,
        "gross_95CI": [
          -0.11438786681116773,
          0.1712516437902048
        ],
        "net_95CI": [
          -0.11232185320027752,
          0.17418809838159907
        ],
        "net_family4_98_75CI": [
          -0.14973185024563473,
          0.21240786981017998
        ]
      },
      "annual": {
        "2023": {
          "n": 168,
          "treatment_gross_mean": -0.11147950099833588,
          "control_gross_mean": -0.2191309500495063,
          "treatment_net_mean": -0.3254418107006322,
          "control_net_mean": -0.4358505581512497,
          "gross_difference": 0.10765144905117052,
          "net_difference": 0.11040874745061742
        },
        "2024": {
          "n": 87,
          "treatment_gross_mean": 0.9702286454741942,
          "control_gross_mean": 1.0755510165231292,
          "treatment_net_mean": 0.7203868359922275,
          "control_net_mean": 0.8228334403998848,
          "gross_difference": -0.10532237104893481,
          "net_difference": -0.10244660440765724
        }
      },
      "pairs": {
        "EURUSD": {
          "n": 42,
          "treatment_gross_mean": -0.38265838056300394,
          "control_gross_mean": -0.01500399212057896,
          "treatment_net_mean": -0.6141681958058641,
          "control_net_mean": -0.24660194923656148,
          "gross_difference": -0.36765438844242504,
          "net_difference": -0.36756624656930265
        },
        "GBPUSD": {
          "n": 63,
          "treatment_gross_mean": 0.2549250432343174,
          "control_gross_mean": 0.1721826163355819,
          "treatment_net_mean": 0.03041987206677174,
          "control_net_mean": -0.054709096598922265,
          "gross_difference": 0.08274242689873547,
          "net_difference": 0.08512896866569396
        },
        "USDJPY": {
          "n": 70,
          "treatment_gross_mean": 1.2030077827481511,
          "control_gross_mean": 0.9554982167711421,
          "treatment_net_mean": 1.0264374644848058,
          "control_net_mean": 0.7825174852168356,
          "gross_difference": 0.24750956597700946,
          "net_difference": 0.24391997926797032
        },
        "USDCHF": {
          "n": 21,
          "treatment_gross_mean": 0.40333288870316536,
          "control_gross_mean": 0.3821055368873288,
          "treatment_net_mean": 0.11182511367334069,
          "control_net_mean": 0.08590314457001752,
          "gross_difference": 0.0212273518158365,
          "net_difference": 0.02592196910332317
        },
        "USDCAD": {
          "n": 32,
          "treatment_gross_mean": -0.9319373998266169,
          "control_gross_mean": -0.8423225993063035,
          "treatment_net_mean": -1.1884394567680614,
          "control_net_mean": -1.0998895947173701,
          "gross_difference": -0.08961480052031341,
          "net_difference": -0.08854986205069125
        },
        "AUDUSD": {
          "n": 24,
          "treatment_gross_mean": 0.037982642399410294,
          "control_gross_mean": -0.10731266997642024,
          "treatment_net_mean": -0.21156807822052456,
          "control_net_mean": -0.38490255322973094,
          "gross_difference": 0.14529531237583057,
          "net_difference": 0.1733344750092064
        },
        "NZDUSD": {
          "n": 3,
          "treatment_gross_mean": 0.6408627233824925,
          "control_gross_mean": 0.38744582591325716,
          "treatment_net_mean": 0.2622631366837503,
          "control_net_mean": 0.007169602122751639,
          "gross_difference": 0.2534168974692354,
          "net_difference": 0.25509353456099865
        }
      },
      "nonoverlap_sensitivity": {
        "n": 154,
        "treatment_gross_mean": 0.4072792465861429,
        "control_gross_mean": 0.3817958601831851,
        "treatment_net_mean": 0.16377984797723738,
        "control_net_mean": 0.1343082183634405,
        "gross_difference": 0.02548338640295795,
        "net_difference": 0.029471629613796863,
        "selected_before_outcomes": 196,
        "coverage": {
          "treatment_HORIZON_EXCEEDS_TRADING_DAY": 24,
          "control_HORIZON_EXCEEDS_TRADING_DAY": 24,
          "both_missing": 23,
          "treatment_STALE_EXIT_QUOTE": 9,
          "treatment_only_missing": 10,
          "control_STALE_EXIT_QUOTE": 8,
          "control_only_missing": 9,
          "both_valid": 154
        },
        "day_bootstrap": {
          "blocks": 121,
          "replicates": 20000,
          "gross_95CI": [
            -0.15905540177554947,
            0.20770340471768403
          ],
          "net_95CI": [
            -0.1556087185236801,
            0.21175664351288223
          ],
          "net_family4_98_75CI": [
            -0.20731972127118453,
            0.26235651077452854
          ]
        },
        "week_bootstrap": {
          "blocks": 68,
          "replicates": 20000,
          "gross_95CI": [
            -0.16721027532695168,
            0.21851906720382755
          ],
          "net_95CI": [
            -0.16351422872019472,
            0.22264650270658468
          ],
          "net_family4_98_75CI": [
            -0.2217053153807883,
            0.27264209204773027
          ]
        }
      }
    },
    "EOD": {
      "n": 248,
      "treatment_gross_mean": 0.4610721499712638,
      "control_gross_mean": 0.3677207746321175,
      "treatment_net_mean": 0.23753997292006437,
      "control_net_mean": 0.145212924415267,
      "gross_difference": 0.0933513753391463,
      "net_difference": 0.09232704850479732,
      "coverage": {
        "treatment_STALE_EXIT_QUOTE": 88,
        "control_STALE_EXIT_QUOTE": 88,
        "both_missing": 88,
        "both_valid": 248
      },
      "day_bootstrap": {
        "blocks": 115,
        "replicates": 20000,
        "gross_95CI": [
          -0.037494132502611924,
          0.22360432207783418
        ],
        "net_95CI": [
          -0.03872604795110622,
          0.22246337933931448
        ],
        "net_family4_98_75CI": [
          -0.07437757883195326,
          0.2565253037375079
        ]
      },
      "week_bootstrap": {
        "blocks": 65,
        "replicates": 20000,
        "gross_95CI": [
          -0.029828161807297943,
          0.21608800008920293
        ],
        "net_95CI": [
          -0.031049115442818326,
          0.21483344857340939
        ],
        "net_family4_98_75CI": [
          -0.062476331277419854,
          0.2507303123282415
        ]
      },
      "annual": {
        "2023": {
          "n": 162,
          "treatment_gross_mean": 0.38324106512580147,
          "control_gross_mean": 0.24445579178149227,
          "treatment_net_mean": 0.1706892072251275,
          "control_net_mean": 0.033377601081636975,
          "gross_difference": 0.13878527334430923,
          "net_difference": 0.13731160614349058
        },
        "2024": {
          "n": 86,
          "treatment_gross_mean": 0.6076841935173671,
          "control_gross_mean": 0.5999176027925978,
          "treatment_net_mean": 0.36346815946168937,
          "control_net_mean": 0.35587946371815143,
          "gross_difference": 0.007766590724769554,
          "net_difference": 0.007588695743537911
        }
      },
      "pairs": {
        "EURUSD": {
          "n": 38,
          "treatment_gross_mean": -0.7853299530997535,
          "control_gross_mean": -0.3699101210069302,
          "treatment_net_mean": -1.0195290168062803,
          "control_net_mean": -0.6028027900956742,
          "gross_difference": -0.41541983209282324,
          "net_difference": -0.416726226710606
        },
        "GBPUSD": {
          "n": 56,
          "treatment_gross_mean": 0.7364128624943982,
          "control_gross_mean": 0.6838591888170982,
          "treatment_net_mean": 0.5074939775286317,
          "control_net_mean": 0.4568790101967048,
          "gross_difference": 0.05255367367729991,
          "net_difference": 0.05061496733192701
        },
        "USDJPY": {
          "n": 89,
          "treatment_gross_mean": 0.8140485211375456,
          "control_gross_mean": 0.5968526663650006,
          "treatment_net_mean": 0.6328399564865825,
          "control_net_mean": 0.4161296225184197,
          "gross_difference": 0.217195854772545,
          "net_difference": 0.21671033396816275
        },
        "USDCHF": {
          "n": 18,
          "treatment_gross_mean": 1.3365904957905526,
          "control_gross_mean": 1.1117611526082878,
          "treatment_net_mean": 1.0259214250751763,
          "control_net_mean": 0.798587865376988,
          "gross_difference": 0.22482934318226486,
          "net_difference": 0.22733355969818808
        },
        "USDCAD": {
          "n": 28,
          "treatment_gross_mean": 0.4783998030490955,
          "control_gross_mean": 0.593623623093318,
          "treatment_net_mean": 0.2161088460768619,
          "control_net_mean": 0.3325318198609965,
          "gross_difference": -0.1152238200442225,
          "net_difference": -0.11642297378413471
        },
        "AUDUSD": {
          "n": 18,
          "treatment_gross_mean": -0.7146525095735683,
          "control_gross_mean": -1.5827102248230098,
          "treatment_net_mean": -0.9502611628747091,
          "control_net_mean": -1.8144664222716882,
          "gross_difference": 0.8680577152494415,
          "net_difference": 0.8642052593969792
        },
        "NZDUSD": {
          "n": 1,
          "treatment_gross_mean": 5.908914492455831,
          "control_gross_mean": 5.690956680038049,
          "treatment_net_mean": 5.49666464414484,
          "control_net_mean": 5.273473371463711,
          "gross_difference": 0.21795781241778212,
          "net_difference": 0.22319127268112826
        }
      },
      "nonoverlap_sensitivity": {
        "n": 136,
        "treatment_gross_mean": 0.46813630442870413,
        "control_gross_mean": 0.44330238547579115,
        "treatment_net_mean": 0.21949684459216062,
        "control_net_mean": 0.19443985652486137,
        "gross_difference": 0.024833918952912915,
        "net_difference": 0.025056988067299252,
        "selected_before_outcomes": 186,
        "coverage": {
          "treatment_STALE_EXIT_QUOTE": 50,
          "control_STALE_EXIT_QUOTE": 50,
          "both_missing": 50,
          "both_valid": 136
        },
        "day_bootstrap": {
          "blocks": 115,
          "replicates": 20000,
          "gross_95CI": [
            -0.12773167188045606,
            0.1740517624512568
          ],
          "net_95CI": [
            -0.12795440955289988,
            0.1738092127077289
          ],
          "net_family4_98_75CI": [
            -0.17071824829454232,
            0.21656993344165326
          ]
        },
        "week_bootstrap": {
          "blocks": 65,
          "replicates": 20000,
          "gross_95CI": [
            -0.1174446936169795,
            0.15985610120276908
          ],
          "net_95CI": [
            -0.11747735657128695,
            0.15987758065299273
          ],
          "net_family4_98_75CI": [
            -0.15572749354356302,
            0.19380034459846404
          ]
        }
      }
    }
  }
}
~~~~


### qualified_vs_rejected_SR

~~~~text
{
  "matched_before_outcomes": 51,
  "horizons": {
    "1h": {
      "n": 47,
      "treatment_gross_mean": -0.18390353455935843,
      "control_gross_mean": 0.29067340666136426,
      "treatment_net_mean": -0.4439738900584727,
      "control_net_mean": 0.019955260572890893,
      "gross_difference": -0.4745769412207227,
      "net_difference": -0.46392915063136353,
      "coverage": {
        "treatment_STALE_EXIT_QUOTE": 4,
        "treatment_only_missing": 3,
        "control_STALE_EXIT_QUOTE": 1,
        "both_missing": 1,
        "both_valid": 47
      },
      "day_bootstrap": {
        "blocks": 41,
        "replicates": 20000,
        "gross_95CI": [
          -0.8817767110296572,
          -0.06413635914289355
        ],
        "net_95CI": [
          -0.8688462064689189,
          -0.05530355287892989
        ],
        "net_family4_98_75CI": [
          -0.9772618988279252,
          0.06404895577163196
        ]
      },
      "week_bootstrap": {
        "blocks": 34,
        "replicates": 20000,
        "gross_95CI": [
          -0.8753167856610325,
          -0.08984562486514733
        ],
        "net_95CI": [
          -0.8621368029090299,
          -0.08074508511503717
        ],
        "net_family4_98_75CI": [
          -0.962506964694843,
          0.02781615050999585
        ]
      },
      "annual": {
        "2023": {
          "n": 29,
          "treatment_gross_mean": -0.1760810201893698,
          "control_gross_mean": 0.2609088811879741,
          "treatment_net_mean": -0.40875049702284866,
          "control_net_mean": 0.020731589869565945,
          "gross_difference": -0.43698990137734384,
          "net_difference": -0.4294820868924147
        },
        "2024": {
          "n": 18,
          "treatment_gross_mean": -0.19650647437767352,
          "control_gross_mean": 0.33862736436849294,
          "treatment_net_mean": -0.5007226899492004,
          "control_net_mean": 0.018704507817136555,
          "gross_difference": -0.5351338387461663,
          "net_difference": -0.5194271977663371
        }
      },
      "pairs": {
        "EURUSD": {
          "n": 13,
          "treatment_gross_mean": 0.4443022268985383,
          "control_gross_mean": 0.7328613863874488,
          "treatment_net_mean": 0.20717365271418514,
          "control_net_mean": 0.48781249420363226,
          "gross_difference": -0.2885591594889105,
          "net_difference": -0.2806388414894471
        },
        "GBPUSD": {
          "n": 13,
          "treatment_gross_mean": -0.22961634916222573,
          "control_gross_mean": 0.5844050766188006,
          "treatment_net_mean": -0.4821996296260146,
          "control_net_mean": 0.31926696101925817,
          "gross_difference": -0.8140214257810265,
          "net_difference": -0.8014665906452726
        },
        "USDJPY": {
          "n": 2,
          "treatment_gross_mean": -0.5787962597656542,
          "control_gross_mean": -0.4351731631497259,
          "treatment_net_mean": -0.7937846222527338,
          "control_net_mean": -0.6530401716781842,
          "gross_difference": -0.14362309661592831,
          "net_difference": -0.14074445057454965
        },
        "USDCHF": {
          "n": 6,
          "treatment_gross_mean": -0.3676973605676191,
          "control_gross_mean": -0.17106816639354827,
          "treatment_net_mean": -0.7001411371656593,
          "control_net_mean": -0.5184764175352051,
          "gross_difference": -0.19662919417407076,
          "net_difference": -0.18166471963045416
        },
        "USDCAD": {
          "n": 9,
          "treatment_gross_mean": -1.1417414367922067,
          "control_gross_mean": -0.3559448161040456,
          "treatment_net_mean": -1.3869416602066846,
          "control_net_mean": -0.6134904002577382,
          "gross_difference": -0.7857966206881611,
          "net_difference": -0.7734512599489463
        },
        "AUDUSD": {
          "n": 3,
          "treatment_gross_mean": 1.094234215865505,
          "control_gross_mean": 0.7122335511216186,
          "treatment_net_mean": 0.8182921287364361,
          "control_net_mean": 0.4276257938307841,
          "gross_difference": 0.3820006647438863,
          "net_difference": 0.39066633490565206
        },
        "NZDUSD": {
          "n": 1,
          "treatment_gross_mean": -1.0776355683915406,
          "control_gross_mean": -0.49925588976482654,
          "treatment_net_mean": -1.4754205097441613,
          "control_net_mean": -0.8986606015768145,
          "gross_difference": -0.5783796786267141,
          "net_difference": -0.5767599081673468
        }
      },
      "nonoverlap_sensitivity": {
        "n": 44,
        "treatment_gross_mean": -0.16669468294233744,
        "control_gross_mean": 0.3073848325298791,
        "treatment_net_mean": -0.4262852869048265,
        "control_net_mean": 0.03732842862190719,
        "gross_difference": -0.47407951547221655,
        "net_difference": -0.46361371552673347,
        "selected_before_outcomes": 47,
        "coverage": {
          "treatment_STALE_EXIT_QUOTE": 3,
          "treatment_only_missing": 2,
          "control_STALE_EXIT_QUOTE": 1,
          "both_missing": 1,
          "both_valid": 44
        },
        "day_bootstrap": {
          "blocks": 41,
          "replicates": 20000,
          "gross_95CI": [
            -0.903730482997132,
            -0.04591144764962534
          ],
          "net_95CI": [
            -0.8903786260069327,
            -0.03717982527806208
          ],
          "net_family4_98_75CI": [
            -1.0007478888881332,
            0.07276297098399206
          ]
        },
        "week_bootstrap": {
          "blocks": 34,
          "replicates": 20000,
          "gross_95CI": [
            -0.876241832032541,
            -0.07613362416278052
          ],
          "net_95CI": [
            -0.863316166318295,
            -0.06872694445547135
          ],
          "net_family4_98_75CI": [
            -0.9836491749727025,
            0.03752241980132435
          ]
        }
      }
    },
    "2h": {
      "n": 48,
      "treatment_gross_mean": -0.10117523177075745,
      "control_gross_mean": 0.2650572031803762,
      "treatment_net_mean": -0.36496255937890315,
      "control_net_mean": -0.001676917778310268,
      "gross_difference": -0.3662324349511336,
      "net_difference": -0.36328564160059296,
      "coverage": {
        "control_STALE_EXIT_QUOTE": 1,
        "control_only_missing": 1,
        "treatment_HORIZON_EXCEEDS_TRADING_DAY": 1,
        "treatment_only_missing": 2,
        "treatment_STALE_EXIT_QUOTE": 1,
        "both_valid": 48
      },
      "day_bootstrap": {
        "blocks": 41,
        "replicates": 20000,
        "gross_95CI": [
          -0.6490551174706269,
          -0.049072047657923376
        ],
        "net_95CI": [
          -0.6446883615094744,
          -0.04709822769822802
        ],
        "net_family4_98_75CI": [
          -0.7231056706177083,
          0.046036613685346735
        ]
      },
      "week_bootstrap": {
        "blocks": 35,
        "replicates": 20000,
        "gross_95CI": [
          -0.6763946088723284,
          -0.0319655482910948
        ],
        "net_95CI": [
          -0.6720778357206023,
          -0.0295994885398168
        ],
        "net_family4_98_75CI": [
          -0.7540151781278451,
          0.06203931972165922
        ]
      },
      "annual": {
        "2023": {
          "n": 30,
          "treatment_gross_mean": -0.18071745525428048,
          "control_gross_mean": 0.39049418296966204,
          "treatment_net_mean": -0.4167362362971053,
          "control_net_mean": 0.15087120277007451,
          "gross_difference": -0.5712116382239426,
          "net_difference": -0.5676074390671796
        },
        "2024": {
          "n": 18,
          "treatment_gross_mean": 0.03139514070178089,
          "control_gross_mean": 0.055995570198233015,
          "treatment_net_mean": -0.27867309784856664,
          "control_net_mean": -0.25592378535895155,
          "gross_difference": -0.02460042949645216,
          "net_difference": -0.02274931248961513
        }
      },
      "pairs": {
        "EURUSD": {
          "n": 13,
          "treatment_gross_mean": 0.08504960910823768,
          "control_gross_mean": 0.09521277236197291,
          "treatment_net_mean": -0.14627864815709565,
          "control_net_mean": -0.14675769599897437,
          "gross_difference": -0.010163163253735341,
          "net_difference": 0.00047904784187866246
        },
        "GBPUSD": {
          "n": 13,
          "treatment_gross_mean": 0.5225085391430703,
          "control_gross_mean": 0.7170923120367912,
          "treatment_net_mean": 0.26892942671875103,
          "control_net_mean": 0.4637757689387937,
          "gross_difference": -0.19458377289372092,
          "net_difference": -0.1948463422200428
        },
        "USDJPY": {
          "n": 2,
          "treatment_gross_mean": -0.5272804792919792,
          "control_gross_mean": -1.1730704104389122,
          "treatment_net_mean": -0.7447790122779614,
          "control_net_mean": -1.384160529539231,
          "gross_difference": 0.6457899311469331,
          "net_difference": 0.6393815172612695
        },
        "USDCHF": {
          "n": 6,
          "treatment_gross_mean": -0.5264126695962036,
          "control_gross_mean": 0.09244411218526886,
          "treatment_net_mean": -0.8612438951321932,
          "control_net_mean": -0.2579452761666425,
          "gross_difference": -0.6188567817814724,
          "net_difference": -0.6032986189655506
        },
        "USDCAD": {
          "n": 11,
          "treatment_gross_mean": -0.9758322223049967,
          "control_gross_mean": -0.22889781752072802,
          "treatment_net_mean": -1.2441654972341725,
          "control_net_mean": -0.4875190666402158,
          "gross_difference": -0.7469344047842686,
          "net_difference": -0.7566464305939569
        },
        "AUDUSD": {
          "n": 2,
          "treatment_gross_mean": 1.7869614918840102,
          "control_gross_mean": 2.558504333303336,
          "treatment_net_mean": 1.4974487711728777,
          "control_net_mean": 2.2534962880005427,
          "gross_difference": -0.7715428414193258,
          "net_difference": -0.7560475168276652
        },
        "NZDUSD": {
          "n": 1,
          "treatment_gross_mean": -1.3813986145152346,
          "control_gross_mean": 1.3551231293616721,
          "treatment_net_mean": -1.7647186489096454,
          "control_net_mean": 0.9699828715430598,
          "gross_difference": -2.7365217438769065,
          "net_difference": -2.734701520452705
        }
      },
      "nonoverlap_sensitivity": {
        "n": 43,
        "treatment_gross_mean": -0.10545157586077762,
        "control_gross_mean": 0.18011427239123476,
        "treatment_net_mean": -0.37242789791443714,
        "control_net_mean": -0.0880798445823534,
        "gross_difference": -0.2855658482520123,
        "net_difference": -0.2843480533320837,
        "selected_before_outcomes": 46,
        "coverage": {
          "control_STALE_EXIT_QUOTE": 1,
          "control_only_missing": 1,
          "treatment_HORIZON_EXCEEDS_TRADING_DAY": 1,
          "treatment_only_missing": 2,
          "treatment_STALE_EXIT_QUOTE": 1,
          "both_valid": 43
        },
        "day_bootstrap": {
          "blocks": 41,
          "replicates": 20000,
          "gross_95CI": [
            -0.5990878498709447,
            0.04536874225284647
          ],
          "net_95CI": [
            -0.5964440240827075,
            0.04421686944490899
          ],
          "net_family4_98_75CI": [
            -0.6746074140608681,
            0.12489438214601666
          ]
        },
        "week_bootstrap": {
          "blocks": 35,
          "replicates": 20000,
          "gross_95CI": [
            -0.6237048449733255,
            0.06413037579102976
          ],
          "net_95CI": [
            -0.6210424108472937,
            0.06309031876195188
          ],
          "net_family4_98_75CI": [
            -0.7039090654822431,
            0.15796322619976266
          ]
        }
      }
    },
    "4h": {
      "n": 43,
      "treatment_gross_mean": 0.044136497370547007,
      "control_gross_mean": 0.5179440758420896,
      "treatment_net_mean": -0.2241953264700106,
      "control_net_mean": 0.23463574737765816,
      "gross_difference": -0.4738075784715426,
      "net_difference": -0.4588310738476688,
      "coverage": {
        "treatment_STALE_EXIT_QUOTE": 2,
        "treatment_only_missing": 3,
        "control_STALE_EXIT_QUOTE": 2,
        "control_only_missing": 3,
        "treatment_HORIZON_EXCEEDS_TRADING_DAY": 3,
        "control_HORIZON_EXCEEDS_TRADING_DAY": 3,
        "both_missing": 2,
        "both_valid": 43
      },
      "day_bootstrap": {
        "blocks": 36,
        "replicates": 20000,
        "gross_95CI": [
          -0.8020038243583261,
          -0.12883849376297826
        ],
        "net_95CI": [
          -0.7862774406302955,
          -0.11352166379105011
        ],
        "net_family4_98_75CI": [
          -0.8781458670746235,
          -0.01323865057596642
        ]
      },
      "week_bootstrap": {
        "blocks": 29,
        "replicates": 20000,
        "gross_95CI": [
          -0.8104056449530596,
          -0.12461409926730072
        ],
        "net_95CI": [
          -0.7940881599599261,
          -0.10985463246879788
        ],
        "net_family4_98_75CI": [
          -0.8937822696097285,
          -0.009121603206587982
        ]
      },
      "annual": {
        "2023": {
          "n": 27,
          "treatment_gross_mean": -0.09118820581989476,
          "control_gross_mean": 0.41424689693778105,
          "treatment_net_mean": -0.33496233639391587,
          "control_net_mean": 0.15979572840533618,
          "gross_difference": -0.5054351027576759,
          "net_difference": -0.49475806479925216
        },
        "2024": {
          "n": 16,
          "treatment_gross_mean": 0.2724969340044173,
          "control_gross_mean": 0.6929330652431097,
          "treatment_net_mean": -0.037275997223420065,
          "control_net_mean": 0.36092827939345157,
          "gross_difference": -0.42043613123869245,
          "net_difference": -0.39820427661687174
        }
      },
      "pairs": {
        "EURUSD": {
          "n": 10,
          "treatment_gross_mean": 2.11024193362572,
          "control_gross_mean": 2.258274233764728,
          "treatment_net_mean": 1.8628853802909586,
          "control_net_mean": 1.9868603284005821,
          "gross_difference": -0.14803230013900806,
          "net_difference": -0.12397494810962306
        },
        "GBPUSD": {
          "n": 10,
          "treatment_gross_mean": -0.5884662885808218,
          "control_gross_mean": 0.3831057535811794,
          "treatment_net_mean": -0.8501501988380744,
          "control_net_mean": 0.10263092328545842,
          "gross_difference": -0.9715720421620013,
          "net_difference": -0.9527811221235328
        },
        "USDJPY": {
          "n": 2,
          "treatment_gross_mean": -0.6991719014350641,
          "control_gross_mean": -1.0479937469481049,
          "treatment_net_mean": -0.9098955868046271,
          "control_net_mean": -1.2523069766203898,
          "gross_difference": 0.34882184551304063,
          "net_difference": 0.3424113898157627
        },
        "USDCHF": {
          "n": 6,
          "treatment_gross_mean": -1.5874011044870624,
          "control_gross_mean": -1.0445262128645656,
          "treatment_net_mean": -1.9210881943999443,
          "control_net_mean": -1.3985572293562758,
          "gross_difference": -0.5428748916224967,
          "net_difference": -0.5225309650436684
        },
        "USDCAD": {
          "n": 11,
          "treatment_gross_mean": -0.7729318154294755,
          "control_gross_mean": -0.4500329237201658,
          "treatment_net_mean": -1.0276578902009428,
          "control_net_mean": -0.7101431234014232,
          "gross_difference": -0.3228988917093098,
          "net_difference": -0.31751476679951973
        },
        "AUDUSD": {
          "n": 3,
          "treatment_gross_mean": 1.4660847716415406,
          "control_gross_mean": 2.2654235766249364,
          "treatment_net_mean": 1.1888332487589823,
          "control_net_mean": 1.9730657340355806,
          "gross_difference": -0.7993388049833955,
          "net_difference": -0.7842324852765983
        },
        "NZDUSD": {
          "n": 1,
          "treatment_gross_mean": 1.706859021076645,
          "control_gross_mean": 2.375031589881389,
          "treatment_net_mean": 1.3163065332030488,
          "control_net_mean": 1.9827591050662472,
          "gross_difference": -0.668172568804744,
          "net_difference": -0.6664525718631984
        }
      },
      "nonoverlap_sensitivity": {
        "n": 38,
        "treatment_gross_mean": -0.08116464955641255,
        "control_gross_mean": 0.4541188532277543,
        "treatment_net_mean": -0.35341188082273645,
        "control_net_mean": 0.16624144675421937,
        "gross_difference": -0.5352835027841668,
        "net_difference": -0.5196533275769559,
        "selected_before_outcomes": 46,
        "coverage": {
          "treatment_STALE_EXIT_QUOTE": 2,
          "treatment_only_missing": 3,
          "control_STALE_EXIT_QUOTE": 2,
          "control_only_missing": 3,
          "treatment_HORIZON_EXCEEDS_TRADING_DAY": 3,
          "control_HORIZON_EXCEEDS_TRADING_DAY": 3,
          "both_missing": 2,
          "both_valid": 38
        },
        "day_bootstrap": {
          "blocks": 36,
          "replicates": 20000,
          "gross_95CI": [
            -0.9044310720000045,
            -0.14529721615441887
          ],
          "net_95CI": [
            -0.8890756312628122,
            -0.12870579271383273
          ],
          "net_family4_98_75CI": [
            -0.9962138285700264,
            -0.0171418458834173
          ]
        },
        "week_bootstrap": {
          "blocks": 29,
          "replicates": 20000,
          "gross_95CI": [
            -0.9124591213624064,
            -0.1394408948783849
          ],
          "net_95CI": [
            -0.8972888894372063,
            -0.12289688724015282
          ],
          "net_family4_98_75CI": [
            -1.003077847765506,
            -0.004200244770475513
          ]
        }
      }
    },
    "EOD": {
      "n": 32,
      "treatment_gross_mean": 0.9731758441483289,
      "control_gross_mean": 1.5188443632407733,
      "treatment_net_mean": 0.7009124940435612,
      "control_net_mean": 1.2361147254339189,
      "gross_difference": -0.5456685190924444,
      "net_difference": -0.5352022313903574,
      "coverage": {
        "treatment_STALE_EXIT_QUOTE": 19,
        "control_STALE_EXIT_QUOTE": 19,
        "both_missing": 19,
        "both_valid": 32
      },
      "day_bootstrap": {
        "blocks": 29,
        "replicates": 20000,
        "gross_95CI": [
          -0.8472722308927678,
          -0.231410905312645
        ],
        "net_95CI": [
          -0.8362180380063562,
          -0.22097486961780147
        ],
        "net_family4_98_75CI": [
          -0.9163034535383972,
          -0.1236075375771239
        ]
      },
      "week_bootstrap": {
        "blocks": 25,
        "replicates": 20000,
        "gross_95CI": [
          -0.8875807772656182,
          -0.18659709391612492
        ],
        "net_95CI": [
          -0.8756623348082122,
          -0.17645527425035784
        ],
        "net_family4_98_75CI": [
          -0.9609582112973571,
          -0.08104308211289031
        ]
      },
      "annual": {
        "2023": {
          "n": 18,
          "treatment_gross_mean": 0.3865809904219665,
          "control_gross_mean": 1.0508329232705522,
          "treatment_net_mean": 0.14913739881103585,
          "control_net_mean": 0.8046808097797391,
          "gross_difference": -0.6642519328485859,
          "net_difference": -0.6555434109687034
        },
        "2024": {
          "n": 14,
          "treatment_gross_mean": 1.727369227510795,
          "control_gross_mean": 2.1205733574882,
          "treatment_net_mean": 1.4103376164853798,
          "control_net_mean": 1.7908154741321494,
          "gross_difference": -0.39320412997740545,
          "net_difference": -0.38047785764676967
        }
      },
      "pairs": {
        "EURUSD": {
          "n": 8,
          "treatment_gross_mean": 1.6535596736404707,
          "control_gross_mean": 2.2341382416096742,
          "treatment_net_mean": 1.4169020597431046,
          "control_net_mean": 1.9855623853643913,
          "gross_difference": -0.580578567969203,
          "net_difference": -0.5686603256212865
        },
        "GBPUSD": {
          "n": 9,
          "treatment_gross_mean": 0.9757067943121975,
          "control_gross_mean": 1.6195413057250898,
          "treatment_net_mean": 0.7077440337446338,
          "control_net_mean": 1.3360196298477829,
          "gross_difference": -0.6438345114128924,
          "net_difference": -0.6282755961031489
        },
        "USDJPY": {
          "n": 2,
          "treatment_gross_mean": -4.542749256467944,
          "control_gross_mean": -5.420998890233737,
          "treatment_net_mean": -4.788102843801533,
          "control_net_mean": -5.66470374995513,
          "gross_difference": 0.8782496337657937,
          "net_difference": 0.8766009061535978
        },
        "USDCHF": {
          "n": 4,
          "treatment_gross_mean": 4.031601282037038,
          "control_gross_mean": 4.601880756482956,
          "treatment_net_mean": 3.6549828020488664,
          "control_net_mean": 4.212231723697708,
          "gross_difference": -0.5702794744459175,
          "net_difference": -0.5572489216488418
        },
        "USDCAD": {
          "n": 8,
          "treatment_gross_mean": -0.47725407910688933,
          "control_gross_mean": 0.2301787443768299,
          "treatment_net_mean": -0.7270128921237278,
          "control_net_mean": -0.025742688194712815,
          "gross_difference": -0.7074328234837192,
          "net_difference": -0.7012702039290148
        },
        "AUDUSD": {
          "n": 0
        },
        "NZDUSD": {
          "n": 1,
          "treatment_gross_mean": 5.908914492455831,
          "control_gross_mean": 6.747086738822559,
          "treatment_net_mean": 5.49666464414484,
          "control_net_mean": 6.333417573017353,
          "gross_difference": -0.838172246366728,
          "net_difference": -0.8367529288725137
        }
      },
      "nonoverlap_sensitivity": {
        "n": 30,
        "treatment_gross_mean": 0.9749574243462077,
        "control_gross_mean": 1.5139952984857215,
        "treatment_net_mean": 0.6994237691861005,
        "control_net_mean": 1.228377932976395,
        "gross_difference": -0.5390378741395137,
        "net_difference": -0.5289541637902947,
        "selected_before_outcomes": 46,
        "coverage": {
          "treatment_STALE_EXIT_QUOTE": 16,
          "control_STALE_EXIT_QUOTE": 16,
          "both_missing": 16,
          "both_valid": 30
        },
        "day_bootstrap": {
          "blocks": 29,
          "replicates": 20000,
          "gross_95CI": [
            -0.8606852508406522,
            -0.20627708447187343
          ],
          "net_95CI": [
            -0.849048719871875,
            -0.19668424719663966
          ],
          "net_family4_98_75CI": [
            -0.9379114267602195,
            -0.09479317228616835
          ]
        },
        "week_bootstrap": {
          "blocks": 25,
          "replicates": 20000,
          "gross_95CI": [
            -0.9047594242655267,
            -0.1689859820075046
          ],
          "net_95CI": [
            -0.8913128808142076,
            -0.15848322485138497
          ],
          "net_family4_98_75CI": [
            -0.9782039523788107,
            -0.05105672564385181
          ]
        }
      }
    }
  }
}
~~~~


## Screen source · results\combined-screen\analyse.py

~~~~text
   1  from pathlib import Path
   2  from datetime import datetime,timezone
   3  from collections import Counter
   4  import json,statistics,hashlib
   5  ROOT=Path(__file__).resolve().parents[2];OUT=ROOT/'results/combined-screen';UTC=timezone.utc
   6  paths=[ROOT/'results/session-analysis/trades.json',ROOT/'results/retrospective/target-trades.json',ROOT/'results/retrospective/experiments.json']
   7  trades=json.loads(paths[0].read_text());replays=json.loads(paths[1].read_text());source={t['intent']:t for t in trades}
   8  def period(r,fmt):return datetime.fromtimestamp(r['exit_utc_ms']/1000,UTC).strftime(fmt)
   9  def metrics(rows,start=100000):
  10   rows=sorted(rows,key=lambda r:(r['exit_utc_ms'],int(source[r['intent']]['entry_order'])))
  11   cents=[round(r['net']*100) for r in rows];bal=peak=round(start*100);dd=ddpct=0;streak=maxstreak=0
  12   for c in cents:
  13    bal+=c;peak=max(peak,bal);dd=max(dd,peak-bal);ddpct=max(ddpct,100*(peak-bal)/peak)
  14    streak=streak+1 if c<0 else 0;maxstreak=max(maxstreak,streak)
  15   gain=sum(max(c,0) for c in cents);loss=-sum(min(c,0) for c in cents);net=sum(cents)/100;n=len(rows)
  16   return {'n':n,'net':net,'pf':gain/loss if loss else None,'win_pct':100*sum(c>0 for c in cents)/n if n else None,'expectancy_R':statistics.mean(r['R'] for r in rows) if n else None,'dd_ZAR':dd/100,'dd_pct':ddpct,'recovery':sum(cents)/dd if dd else None,'max_consecutive_losses':maxstreak}
  17  def build(name,label,rows):
  18   d={'name':name,'label':label,**metrics(rows),'annual':{},'monthly':{},'pairs':{}}
  19   balance=100000
  20   for year in ['2023','2024']:
  21    a=[r for r in rows if period(r,'%Y')==year];d['annual'][year]=metrics(a,balance);balance+=d['annual'][year]['net']
  22   balance=100000
  23   for year in [2023,2024]:
  24    for month in range(1,13):
  25     key=f'{year}-{month:02}';a=[r for r in rows if period(r,'%Y-%m')==key]
  26     d['monthly'][key]=metrics(a,balance);balance+=d['monthly'][key]['net']
  27   for pair in ['EURUSD','GBPUSD','USDJPY','USDCHF','USDCAD','AUDUSD','NZDUSD']:
  28    a=[r for r in rows if source[r['intent']]['pair']==pair];d['pairs'][pair]=metrics(a)
  29   best=max(d['pairs'],key=lambda k:d['pairs'][k]['net']);bestnet=d['pairs'][best]['net'];positive=sum(max(v['net'],0) for v in d['pairs'].values())
  30   d['concentration']={'top_pair':best,'top_pair_net':bestnet,'share_of_total_net_pct':100*bestnet/d['net'] if d['net'] else None,'share_of_positive_pair_net_pct':100*bestnet/positive if positive else None,'net_excluding_top_pair':round(d['net']-bestnet,2)}
  31   d['positive_months']=sum(v['net']>0 for v in d['monthly'].values());d['negative_months']=sum(v['net']<0 for v in d['monthly'].values());d['inactive_months']=sum(v['n']==0 for v in d['monthly'].values())
  32   assert round(sum(v['net'] for v in d['annual'].values()),2)==d['net'];assert round(sum(v['net'] for v in d['monthly'].values()),2)==d['net'];assert round(sum(v['net'] for v in d['pairs'].values()),2)==d['net']
  33   return d
  34  original=[dict(intent=t['intent'],net=t['net'],R=t['realised_R'],exit_utc_ms=int(datetime.fromisoformat(t['exit_utc']).timestamp()*1000)) for t in trades]
  35  configs=[('C1','2.5R; NY cutoff 13:00',2.5,lambda t:t['entry_hour_NY']<13),('C2','3R; NY cutoff 13:00',3,lambda t:t['entry_hour_NY']<13),('C3','2.5R; London-only',2.5,lambda t:t['session']=='London-only'),('C4','3R; London-only',3,lambda t:t['session']=='London-only'),('C5','3R; London including overlap',3,lambda t:t['session'] in ['London-only','Overlap']),('C6','1R; NY cutoff 13:00',1,lambda t:t['entry_hour_NY']<13)]
  36  results=[build('A0','Recorded original A0',original),build('2R replay','Replayed fixed-trade 2R control',[r for r in replays if r['rr']==2])]
  37  for name,label,rr,pred in configs:results.append(build(name,label,[r for r in replays if r['rr']==rr and pred(source[r['intent']])]))
  38  (OUT/'results.json').write_text(json.dumps(results,indent=2))
  39  (OUT/'input-hashes.json').write_text(json.dumps({str(p.relative_to(ROOT)):hashlib.sha256(p.read_bytes()).hexdigest() for p in paths},indent=2))
  40  for d in results:
  41   print(d['name'],d['n'],d['net'],'PF',round(d['pf'],3),'win',round(d['win_pct'],2),'R',round(d['expectancy_R'],4),'DD',d['dd_ZAR'],round(d['dd_pct'],2),'recovery',round(d['recovery'],3),'streak',d['max_consecutive_losses'],'annual',[(y,v['n'],v['net'],round(v['pf'],2)) for y,v in d['annual'].items()],'months +/-/inactive',d['positive_months'],d['negative_months'],d['inactive_months'],'top',d['concentration'])
  42  print('MONTHLY')
  43  for month in results[0]['monthly']:print(month,*[d['monthly'][month]['net'] for d in results])
  44  print('PAIRS')
  45  for pair in results[0]['pairs']:print(pair,*[d['pairs'][pair]['net'] for d in results])
~~~~

