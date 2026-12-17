# A1 | A1-00-EXP-002-1672531200-492 | RESEARCH ONLY

## Research only

The 10% peak stop was observed without enforcement. Daily protection remained active. No protected comparison was run.

Tester leverage 1:100.
Maximum relative equity drawdown 36.25%. Maximum cash equity drawdown 36320.22 ZAR.

First breach at 2023-04-24T11:44:14+00:00, peak 100261.56, threshold 90235.404, equity 90234.27, balance 90476.75. Equity change through breach -9765.73, from breach to finish -25557.77.

Trade groups use UTC exit time. A trade open at the breach contributes its entire result to the later group. Equity changes above include floating profit and loss.

| Period | Setup | Trades | Win % | Net | PF | Net R | Mean R | Paths | Mean MFE R | Mean MAE R |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| All | Portfolio | 635 | 39.37 | -35323.50 | 0.67 | -86.35 | -0.14 | 635 | 0.62 | 0.65 |
| All | REVERSAL | 327 | 39.14 | -17702.66 | 0.68 | -43.84 | -0.13 | 327 | 0.61 | 0.64 |
| All | BREAKOUT_RETEST | 302 | 39.74 | -17756.22 | 0.66 | -42.89 | -0.14 | 302 | 0.62 | 0.67 |
| All | TREND_CONTINUATION | 6 | 33.33 | 135.38 | 1.48 | 0.38 | 0.06 | 6 | 0.85 | 0.41 |
| Before | Portfolio | 112 | 41.96 | -9523.25 | 0.61 | -19.80 | -0.18 | 112 | 0.65 | 0.66 |
| Before | REVERSAL | 53 | 39.62 | -5464.26 | 0.56 | -11.21 | -0.21 | 53 | 0.64 | 0.68 |
| Before | BREAKOUT_RETEST | 57 | 43.86 | -4127.01 | 0.64 | -8.71 | -0.15 | 57 | 0.68 | 0.64 |
| Before | TREND_CONTINUATION | 2 | 50.00 | 68.02 | 1.37 | 0.12 | 0.06 | 2 | 0.47 | 0.56 |
| At or after | Portfolio | 523 | 38.81 | -25800.25 | 0.69 | -66.56 | -0.13 | 523 | 0.61 | 0.65 |
| At or after | REVERSAL | 274 | 39.05 | -12238.40 | 0.72 | -32.63 | -0.12 | 274 | 0.60 | 0.64 |
| At or after | BREAKOUT_RETEST | 245 | 38.78 | -13629.21 | 0.67 | -34.19 | -0.14 | 245 | 0.61 | 0.67 |
| At or after | TREND_CONTINUATION | 4 | 25.00 | 67.36 | 1.69 | 0.26 | 0.06 | 4 | 1.03 | 0.34 |

### Rejections by entry setup

| Reason | Reversal | Breakout retest | Trend continuation | Total |
|---|---:|---:|---:|---:|
| ADMISSION_HEADROOM | 65 | 94 | 1 | 160 |
| DAILY_LINEAGE_LOCK | 5 | 12 | 0 | 17 |
| FIRST_QUOTE_SUPERSEDED | 276 | 222 | 7 | 505 |
| INVALIDATED | 0 | 1 | 0 | 1 |
| REGIME | 11173 | 0 | 1566 | 12739 |
| SESSION | 1180 | 87 | 28 | 1295 |
| SPREAD_LIMIT | 524 | 430 | 13 | 967 |
| SUPPRESSED | 136 | 73 | 0 | 209 |
| SYMBOL_OCCUPIED | 311 | 106 | 1 | 418 |
| VERSION_INACTIVE | 18 | 0 | 2 | 20 |
| WARMUP | 158 | 41 | 1 | 200 |

Provisional calendar and costs. Tester ticks only. Missing paths are blank. Dates are observed server timestamps.

Reconciled 635 lifecycles against 1270 deals and MT5 HTML.

Cash in ZAR. An asterisk marks fewer than 30 observations. Descriptive only.

| Trades | Net | Net R | PF | Cash/trade | R/trade | Win % | Avg win | Avg loss | Longest loss streak |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 635 | -35323.50 | -86.35 | 0.67 | -55.63 | -0.14 | 39.37 | 293.05 | -284.25 | 8 |

Closed-balance max drawdown from booked deals 36003.31. MT5 equity max drawdown 36320.22.

## Admission

17166 candidates, 635 admitted, 635 completed.

- ADMITTED.MARKET 635
- REJECTED.ADMISSION_HEADROOM 160
- REJECTED.DAILY_LINEAGE_LOCK 17*
- REJECTED.FIRST_QUOTE_SUPERSEDED 505
- REJECTED.INVALIDATED 1*
- REJECTED.REGIME 12739
- REJECTED.SESSION 1295
- REJECTED.SPREAD_LIMIT 967
- REJECTED.SUPPRESSED 209
- REJECTED.SYMBOL_OCCUPIED 418
- REJECTED.VERSION_INACTIVE 20*
- REJECTED.WARMUP 200
- candidates.POST_PEAK.BREAKOUT_RETEST 1166
- candidates.POST_PEAK.REVERSAL 11769
- candidates.POST_PEAK.TREND_CONTINUATION 1356
- candidates.PRE_PEAK.BREAKOUT_RETEST 202
- candidates.PRE_PEAK.REVERSAL 2404
- candidates.PRE_PEAK.TREND_CONTINUATION 269
- event.SAFETY 371

## Entry path and exits

- Mean MFE R 0.62 (n=635)
- Mean MAE R 0.65 (n=635)
- Mean holding seconds 20491.89 (n=635)
- Mean +0.5R seconds 7625.93 (n=283)
- Mean +1R seconds 11094.95 (n=140)
- Mean +1.5R seconds 13038.31 (n=80)
- Mean +2R seconds 13678.31 (n=40)
- Mean +3R seconds n/a (n=0*)
- Partial exit cash 0.00 (n=0*), included in net.

## Diagnostic groups

Each dimension partitions the same trades. Pattern family counts below overlap.

| Dimension | Group | n | Net | Net R | Mean R | Win % |
|---|---|---:|---:|---:|---:|---:|
| age | 0-9 | 382 | -15209.25 | -38.15 | -0.10 | 41.1 |
| age | 10-29 | 192 | -18019.63 | -44.67 | -0.23 | 35.4 |
| age | 30+ | 61 | -2094.62 | -3.53 | -0.06 | 41.0 |
| alignment | aligned | 342 | -16352.38 | -41.65 | -0.12 | 40.1 |
| alignment | none | 293 | -18971.12 | -44.71 | -0.15 | 38.6 |
| bounces | 0 | 194 | -7775.71 | -19.12 | -0.10 | 40.2 |
| bounces | 1 | 126 | -4252.00 | -10.83 | -0.09 | 42.9 |
| bounces | 2+ | 315 | -23295.79 | -56.40 | -0.18 | 37.5 |
| entry cutoff | 61-180 min | 29* | -528.32 | -1.96 | -0.07 | 37.9 |
| entry cutoff | <=60 min | 17* | -1130.50 | -2.88 | -0.17 | 29.4 |
| entry cutoff | >180 min | 589 | -33664.68 | -81.51 | -0.14 | 39.7 |
| exit | DEAL_REASON_SL | 224 | -90013.97 | -227.02 | -1.01 | 0.0 |
| exit | DEAL_REASON_TP | 40 | 30891.79 | 80.30 | 2.01 | 100.0 |
| exit | EOD | 371 | 23798.68 | 60.37 | 0.16 | 56.6 |
| flatten | 61-180 min | 31 | -1052.47 | -3.17 | -0.10 | 29.0 |
| flatten | <=60 min | 5* | 35.43 | 0.11 | 0.02 | 60.0 |
| flatten | >180 min | 599 | -34306.46 | -83.29 | -0.14 | 39.7 |
| model | M0_FIXED | 635 | -35323.50 | -86.35 | -0.14 | 39.4 |
| pair | AUDUSD | 63 | -5053.25 | -13.35 | -0.21 | 39.7 |
| pair | EURUSD | 137 | -4828.39 | -10.78 | -0.08 | 40.9 |
| pair | GBPUSD | 132 | -4675.91 | -11.42 | -0.09 | 37.9 |
| pair | NZDUSD | 42 | 49.49 | -0.94 | -0.02 | 40.5 |
| pair | USDCAD | 73 | -5780.41 | -14.66 | -0.20 | 34.2 |
| pair | USDCHF | 85 | -6309.79 | -15.89 | -0.19 | 36.5 |
| pair | USDJPY | 103 | -8725.24 | -19.32 | -0.19 | 44.7 |
| partial | no | 635 | -35323.50 | -86.35 | -0.14 | 39.4 |
| reg | REG_BEARISH_TREND | 28* | -1617.55 | -4.41 | -0.16 | 42.9 |
| reg | REG_BULLISH_TREND | 26* | -372.69 | -0.38 | -0.01 | 50.0 |
| reg | REG_COMPRESSION | 10* | 480.09 | 1.79 | 0.18 | 30.0 |
| reg | REG_RANGE | 336 | -19597.54 | -48.32 | -0.14 | 38.7 |
| reg | REG_TRANSITIONAL | 235 | -14215.81 | -35.03 | -0.15 | 39.1 |
| session | LONDON | 256 | -18485.52 | -43.59 | -0.17 | 36.7 |
| session | NY | 73 | -2699.29 | -7.11 | -0.10 | 34.2 |
| session | OVERLAP | 306 | -14138.69 | -35.65 | -0.12 | 42.8 |
| setup | BREAKOUT_RETEST | 302 | -17756.22 | -42.89 | -0.14 | 39.7 |
| setup | REVERSAL | 327 | -17702.66 | -43.84 | -0.13 | 39.1 |
| setup | TREND_CONTINUATION | 6* | 135.38 | 0.38 | 0.06 | 33.3 |
| src | L1_SWING | 635 | -35323.50 | -86.35 | -0.14 | 39.4 |
| state | both | 161 | -17749.87 | -44.87 | -0.28 | 33.5 |
| state | confirmed | 434 | -17223.88 | -40.28 | -0.09 | 41.0 |
| state | developing | 17* | 1773.84 | 4.09 | 0.24 | 52.9 |
| state | none | 23* | -2123.59 | -5.29 | -0.23 | 39.1 |
| sub | BOUNCE | 321 | -16467.94 | -40.62 | -0.13 | 39.3 |
| sub | PULLBACK | 6* | 135.38 | 0.38 | 0.06 | 33.3 |
| sub | RETEST | 302 | -17756.22 | -42.89 | -0.14 | 39.7 |
| sub | SPRING | 6* | -1234.72 | -3.22 | -0.54 | 33.3 |
| target | A1_TARGET_FIXED_R | 635 | -35323.50 | -86.35 | -0.14 | 39.4 |
| trail | inactive | 635 | -35323.50 | -86.35 | -0.14 | 39.4 |
| year | 2023 | 385 | -24325.50 | -55.22 | -0.14 | 37.9 |
| year | 2024 | 250 | -10998.00 | -31.14 | -0.12 | 41.6 |

Pattern presence across trades (non-additive)

- Multiple families n=454
- P1 n=449
- P2 n=48
- P3 n=8*
- P4 n=107
- P5 n=405
- P6 n=313
