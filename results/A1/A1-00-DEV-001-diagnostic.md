# SnR_A1 · A1-00-DEV-001 diagnostic · 17 December 2026

**113 closed trades, −ZAR 9,768.34.** The completed 2023 pass triggered the persistent peak equity breaker. The 2024 pass was invalid at startup. The two passes cannot support a continuous two-year performance claim. All results are exploratory, with provisional calendar and costs.

## Why trading ended on 21 April 2023

At **15:31:16 server time (12:31:16 UTC)** the first latched risk record shows peak **100,261.56** (first observed 27 January 15:08:13 UTC), threshold **90,235.404** and equity **90,231.66**. The decline was **10,029.90 (10.004%)**. The daily reference was 90,693.45 and the daily latch was clear. The peak latch stayed set through year end. A1 continued evaluating signals, with 5,845 subsequent candidates and zero admissions.

Both short breakout/retest positions went through SAFETY → EXIT_REQUEST (10009) → FINAL_EXIT with **PEAK_BREAKER** at the same timestamp. MT5 confirms market buys closing GBPUSD #224 (0.090 lots, deal #226 at 1.24043, −61.93) and AUDUSD #225 (0.133 lots, deal #227 at 0.67030, −399.86). Combined loss was 461.79.

MT5 reports maximal equity drawdown of 9,957.25 (9.94%), 72.65 less than the checkpoint decline. A1 compares observed account equity to 90% of its own persistent peak (Risk.mqh:144). The HTML lacks the observation series needed to explain the difference. Preserve the latch and log peak, equity, threshold and observation time together for future comparisons.

## Run boundaries and 2024 blockers

The HTML header spans 2023–24. The tester log shows a stopped attempt (suffix `-38`, excluded), then one requested two-year test split into 2023 and 2024 agent passes at 22:56:49 and 22:58:54. This is consistent with a forward split despite the intended continuous test. The exact UI selection is unconfirmed.

* **State collision at 00:00:00 server time on 1 January 2024.** Both passes used the same agent and TesterRunId. Broker.mqh:641–657 forces recovery when the ID's file exists, even with CreateTesterRun=true. The last 2023 record and first 2024 observations retain peak 100,261.56 and peak latch 1 despite fresh equity of 100,000. Recovery blocks entries pending ownership and lock reconciliation (`RECOVERED_RUN_REQUIRES_RECONCILIATION`).
* **Unavailable history at 00:00:01.** The exploratory profile starts EURUSD M15 at UTC 1669586400 (28 November 2022 00:00 server). The 2024 agent's M15 cache begins 2 January 2023 09:00. ContextFeed.mqh:240–249 requires the exact origin and predecessor. The exact lookup failed with `MISSING_ORIGIN` before any candidate. The 2024 journal has valid=false, zero candidates, zero trades and unchanged balance. A fresh ID alone cannot resolve this.
* **Corrections to make later.** Verify forward and optimisation off for one continuous development pass. Give each independent test or pass an unused persistent ID, reject collisions on explicit creation and reserve reuse for explicit restart with full reconciliation. Preserve all prior checkpoints and capital latches. Preflight the scheduled origin, predecessor and warmup coverage on all symbols and frames before creating state. For standalone 2024 require an approved, fully covered warmup profile or the requisite history. Fail closed on gaps.

## Configuration and reconciliation

All 35 logged inputs match A1-00-All-Setups.set except the intended TesterRunId override. **LevelSource=3 means A1_LEVEL_SWING → L1_SWING** (Foundation.mqh:5, Levels.mqh:276). The enum includes NONE at zero. All signals use L1. All setups and six detectors enabled, setup-specific regime, pattern admission off, market confirmation, 0.50 ATR buffer, spread/stop 0.10, fixed 2R, M0. EURUSD M15 real-tick mode, seven pairs, XMGlobal-MT5 2 hedging, ZAR 100,000 at 1:1000. HTML history quality 99% real ticks.

The existing a1_report.py reconciled 113 positions to 226 deals against both HTML exports. Gross wins 14,038.67 less losses 23,807.01 = **−9,768.34**. Deal sum, trade net, tester profit and balance change agree to the cent. Final balance **90,231.66**. Run metadata shows TOTAL_MATCH and valid=true for 2023 only.

## Performance by signal context

Reversals lost 5,428.08 and breakout/retests lost 4,410.49. Continuation had only two fills. The London-only group lost 10,023.40 across 55 trades. These overlapping group comparisons are descriptive, with no evidence here for changing filters.

Candidates include post-breaker signals. N is the executed sample, joined by unique signal ID. PF divides positive net by absolute negative net. Win % counts positive trades. Mean R uses net / original monetary risk. A dash means unavailable or undefined. H1 is signal regime (breakout gating uses pre-break regime), H4 is S1 direction. Session is at signal. Exit rows apply only to closed trades.

| Group | Candidates | Trades N | Net ZAR | PF | Win % | Mean R |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| All | 8687 | 113 | -9,768.34 | 0.59 | 41.6 | -0.180 |
| Setup · Breakout Retest | 682 | 63 | -4,410.49 | 0.63 | 42.9 | -0.147 |
| Setup · Reversal | 7172 | 48 | -5,428.08 | 0.53 | 39.6 | -0.233 |
| Setup · Trend Continuation | 833 | 2 | 70.23 | 1.38 | 50.0 | 0.059 |
| H1 · Bearish Trend | 1312 | 8 | 169.56 | 1.23 | 50.0 | 0.031 |
| H1 · Bullish Trend | 1084 | 8 | -453.29 | 0.68 | 62.5 | -0.119 |
| H1 · Compression | 288 | 5 | -103.09 | 0.90 | 20.0 | -0.039 |
| H1 · Range | 1687 | 48 | -5,428.08 | 0.53 | 39.6 | -0.233 |
| H1 · Transitional | 4316 | 44 | -3,953.44 | 0.56 | 40.9 | -0.188 |
| H4 · Bearish | 2661 | 26 | 2,344.27 | 1.67 | 53.8 | 0.199 |
| H4 · Bullish | 3056 | 40 | -5,355.91 | 0.43 | 37.5 | -0.281 |
| H4 · Neutral | 2970 | 47 | -6,756.70 | 0.39 | 38.3 | -0.304 |
| Session · London | 2130 | 55 | -10,023.40 | 0.38 | 27.3 | -0.382 |
| Session · New York | 1200 | 13 | -154.31 | 0.92 | 53.8 | -0.026 |
| Session · Outside | 2923 | 0 | — | — | — | — |
| Session · Overlap | 2434 | 45 | 409.37 | 1.07 | 55.6 | 0.022 |
| Source · L1 Swing | 8687 | 113 | -9,768.34 | 0.59 | 41.6 | -0.180 |
| Pair · AUDUSD | 1301 | 15 | -1,742.04 | 0.47 | 40.0 | -0.251 |
| Pair · EURUSD | 1145 | 20 | -3,503.26 | 0.40 | 30.0 | -0.363 |
| Pair · GBPUSD | 1201 | 18 | -537.64 | 0.85 | 50.0 | -0.064 |
| Pair · NZDUSD | 1383 | 10 | 1,222.09 | 4.59 | 60.0 | 0.252 |
| Pair · USDCAD | 1239 | 15 | -719.23 | 0.77 | 40.0 | -0.092 |
| Pair · USDCHF | 1278 | 16 | -861.56 | 0.72 | 37.5 | -0.103 |
| Pair · USDJPY | 1140 | 19 | -3,626.70 | 0.20 | 42.1 | -0.403 |
| Side · Short | 4282 | 43 | -2,578.35 | 0.68 | 44.2 | -0.126 |
| Side · Long | 4405 | 70 | -7,189.99 | 0.54 | 40.0 | -0.213 |
| Exit · SL | — | 43 | -20,474.82 | 0.00 | 0.0 | -1.007 |
| Exit · TP | — | 6 | 5,551.06 | — | 100.0 | 2.011 |
| Exit · EOD | — | 62 | 5,617.21 | 2.96 | 66.1 | 0.192 |
| Exit · PEAK_BREAKER | — | 2 | -461.79 | 0.00 | 0.0 | -0.513 |
| Pattern · absent | 275 | 7 | -221.93 | 0.84 | 28.6 | -0.069 |
| Pattern · present | 8412 | 106 | -9,546.41 | 0.57 | 42.5 | -0.187 |
| Family · Double turn | 6651 | 85 | -7,952.15 | 0.57 | 40.0 | -0.193 |
| Family · Triangle | 540 | 5 | -528.84 | 0.46 | 40.0 | -0.218 |
| Family · Flag | 80 | 1 | -466.36 | 0.00 | 0.0 | -1.001 |
| Family · Wedge | 1479 | 18 | 285.60 | 1.10 | 50.0 | 0.041 |
| Family · Candle | 5736 | 76 | -5,159.52 | 0.66 | 46.1 | -0.140 |
| Family · Inside bar | 4484 | 66 | -5,930.19 | 0.59 | 42.4 | -0.189 |
| Confirmed alignment · Certain | 5738 | 57 | -4,488.54 | 0.63 | 45.6 | -0.162 |
| Confirmed alignment · Ambiguous | 625 | 1 | -477.13 | 0.00 | 0.0 | -1.008 |
| Confirmed alignment · No | 2324 | 55 | -4,802.67 | 0.57 | 38.2 | -0.183 |

Pattern families overlap and include developing instances. Confirmed includes broken-out states. Aligned and confirmed masks overlap for 58 trades. One has developing and confirmed instances of the same family, so instance-level alignment is uncertain. The other 57 have unambiguous overlap. Individual pattern IDs and candle subtypes are unavailable in these research CSVs.

## Excursions in initial price R

Mean favourable and adverse magnitudes use exit-side ticks from fill to just before closure. Thresholds count nonblank first-hit times, checked against MFE. Six trades closed at TP. None recorded +2R before the exit tick, which is excluded. These paths cannot establish alternative exit results.

| Setup | N | Mean MFE | Mean MAE | ≥0.5R | ≥1R | ≥1.5R | ≥2R |
| --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| Reversal | 48 | 0.670 | 0.700 | 23 | 9 | 7 | 0 |
| Breakout Retest | 63 | 0.616 | 0.618 | 30 | 12 | 6 | 0 |
| Trend Continuation | 2 | 0.471 | 0.557 | 1 | 0 | 0 | 0 |
| All | 113 | 0.637 | 0.651 | 54 | 21 | 13 | 0 |

## Rejection funnel

Each rejection row counts the recorded terminal reason once. The rows group related reasons without assuming the order of every broker check. Execution gate and risk/ownership are composite codes. All 768 risk/ownership rejections occurred after the breaker.

| Stage or rejection | Reversal | Breakout/retest | Continuation | Total |
| --- | ---: | ---: | ---: | ---: |
| Identified | 7172 | 682 | 833 | 8687 |
| Of which after halt | 4811 | 476 | 558 | 5845 |
| Rejected · REGIME | 5689 | 0 | 798 | 6487 |
| Rejected · WARMUP | 153 | 41 | 2 | 196 |
| Rejected · SESSION | 530 | 38 | 14 | 582 |
| Rejected · SUPPRESSED | 61 | 34 | 0 | 95 |
| Rejected · SYMBOL_OCCUPIED | 59 | 12 | 0 | 71 |
| Rejected · DAILY_LINEAGE_LOCK | 3 | 1 | 0 | 4 |
| Rejected · EXECUTION_GATE | 167 | 108 | 3 | 278 |
| Rejected · SPREAD_LIMIT | 18 | 18 | 2 | 38 |
| Rejected · ADMISSION_HEADROOM | 29 | 24 | 2 | 55 |
| Rejected · RISK_OR_OWNERSHIP | 415 | 343 | 10 | 768 |
| Admitted | 48 | 63 | 2 | 113 |
| ENTRY_REQUEST | 48 | 63 | 2 | 113 |
| FILL | 48 | 63 | 2 | 113 |
| FINAL_EXIT | 48 | 63 | 2 | 113 |

## Evidence locations

* Under `%APPDATA%/MetaQuotes/Terminal/Common/Files/SnR_A1/`, use **A1-00-DEV-001-1672531200-2023/** for signals.csv, trades.csv, management.csv, deals.csv, run.csv, counts.csv and errors.csv. The failed pass is **A1-00-DEV-001-1704067200-272/**.
* Terminal ID `D0E8209F77C8CF37AD8BF550E51FF075` under `%APPDATA%/MetaQuotes/Terminal/` contains `Tester/logs/20261214.log` and `MQL5/Profiles/Tester/ReportTester-169371460A1.html` plus a second export with three spaces before A1.
* Under `%APPDATA%/MetaQuotes/Tester/` use the same terminal ID then `Agent-127.0.0.1-3000/MQL5/Files/SnR-foundation-A1-00-DEV-001.bin`. Checkpoint fields were read directly. No state was changed or test run.
