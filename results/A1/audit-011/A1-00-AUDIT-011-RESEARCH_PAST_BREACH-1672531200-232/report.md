# A1 | A1-00-AUDIT-011-RESEARCH_PAST_BREACH-1672531200-232 | RESEARCH_PAST_BREACH

## Research only

The 10% peak stop was observed without enforcement. Daily protection remained active. No protected comparison was run.

Tester leverage 1:100.
Maximum relative equity drawdown 36.36%. Maximum cash equity drawdown 36429.64 ZAR.

First breach at 2023-03-06T13:29:13+00:00, peak 100261.56, threshold 90235.404, equity 90231.65, balance 90023.54. Equity change through breach -9768.35, from breach to finish -25427.47.

Trade groups use UTC exit time. A trade open at the breach contributes its entire result to the later group. Equity changes above include floating profit and loss.

| Period | Setup | Trades | Win % | Net | PF | Net R | Mean R | Paths | Mean MFE R | Mean MAE R |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| All | Portfolio | 620 | 39.19 | -35195.82 | 0.67 | -85.79 | -0.14 | 620 | 0.62 | 0.65 |
| All | REVERSAL | 315 | 38.73 | -17600.50 | 0.67 | -43.39 | -0.14 | 315 | 0.61 | 0.65 |
| All | BREAKOUT_RETEST | 299 | 39.80 | -17733.41 | 0.66 | -42.78 | -0.14 | 299 | 0.62 | 0.66 |
| All | TREND_CONTINUATION | 6 | 33.33 | 138.09 | 1.49 | 0.38 | 0.06 | 6 | 0.85 | 0.41 |
| Before | Portfolio | 52 | 36.54 | -9976.46 | 0.27 | -21.02 | -0.40 | 52 | 0.52 | 0.74 |
| Before | REVERSAL | 22 | 31.82 | -5072.34 | 0.27 | -10.50 | -0.48 | 22 | 0.55 | 0.82 |
| Before | BREAKOUT_RETEST | 29 | 37.93 | -5158.02 | 0.23 | -11.03 | -0.38 | 29 | 0.48 | 0.70 |
| Before | TREND_CONTINUATION | 1 | 100.00 | 253.90 | n/a | 0.51 | 0.51 | 1 | 0.86 | 0.17 |
| At or after | Portfolio | 568 | 39.44 | -25219.36 | 0.73 | -64.77 | -0.11 | 568 | 0.63 | 0.65 |
| At or after | REVERSAL | 293 | 39.25 | -12528.16 | 0.73 | -32.89 | -0.11 | 293 | 0.61 | 0.63 |
| At or after | BREAKOUT_RETEST | 270 | 40.00 | -12575.39 | 0.72 | -31.75 | -0.12 | 270 | 0.64 | 0.66 |
| At or after | TREND_CONTINUATION | 5 | 20.00 | -115.81 | 0.59 | -0.14 | -0.03 | 5 | 0.84 | 0.46 |

### Rejections by entry setup

| Reason | Reversal | Breakout retest | Trend continuation | Total |
|---|---:|---:|---:|---:|
| ADMISSION_HEADROOM | 59 | 89 | 2 | 150 |
| DAILY_AREA_LOCK | 5 | 4 | 0 | 9 |
| DAILY_LINEAGE_LOCK | 6 | 13 | 0 | 19 |
| FIRST_QUOTE_SUPERSEDED | 274 | 216 | 10 | 500 |
| INVALIDATED | 0 | 1 | 0 | 1 |
| REGIME | 10978 | 0 | 1488 | 12466 |
| SESSION | 1142 | 82 | 27 | 1251 |
| SPREAD_LIMIT | 524 | 427 | 12 | 963 |
| SUPPRESSED | 135 | 71 | 0 | 206 |
| SYMBOL_OCCUPIED | 298 | 101 | 1 | 400 |
| VERSION_INACTIVE | 17 | 0 | 2 | 19 |
| WARMUP | 153 | 41 | 1 | 195 |

Provisional calendar and costs. Tester ticks only. Missing paths are blank. Dates are observed server timestamps.

Reconciled 620 lifecycles against 1240 deals and MT5 HTML.

Cash in ZAR. An asterisk marks fewer than 30 observations. Descriptive only.

| Trades | Net | Net R | PF | Cash/trade | R/trade | Win % | Avg win | Avg loss | Longest loss streak |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 620 | -35195.82 | -85.79 | 0.67 | -56.77 | -0.14 | 39.19 | 293.25 | -284.64 | 7 |

Closed-balance max drawdown from booked deals 36153.18. MT5 equity max drawdown 36429.64.

## Admission

16799 candidates, 620 admitted, 620 completed.

- ADMITTED.MARKET 620
- L1.AUDUSD.2023.H1 1210
- L1.AUDUSD.2023.H4 322
- L1.AUDUSD.2024.H1 1218
- L1.AUDUSD.2024.H4 317
- L1.EURUSD.2023.H1 1211
- L1.EURUSD.2023.H4 295
- L1.EURUSD.2024.H1 1230
- L1.EURUSD.2024.H4 304
- L1.GBPUSD.2023.H1 1231
- L1.GBPUSD.2023.H4 306
- L1.GBPUSD.2024.H1 1216
- L1.GBPUSD.2024.H4 315
- L1.NZDUSD.2023.H1 1275
- L1.NZDUSD.2023.H4 321
- L1.NZDUSD.2024.H1 1268
- L1.NZDUSD.2024.H4 294
- L1.USDCAD.2023.H1 1253
- L1.USDCAD.2023.H4 293
- L1.USDCAD.2024.H1 1257
- L1.USDCAD.2024.H4 308
- L1.USDCHF.2023.H1 1320
- L1.USDCHF.2023.H4 293
- L1.USDCHF.2024.H1 1268
- L1.USDCHF.2024.H4 301
- L1.USDJPY.2023.H1 1199
- L1.USDJPY.2023.H4 302
- L1.USDJPY.2024.H1 1177
- L1.USDJPY.2024.H4 283
- REJECTED.ADMISSION_HEADROOM 150
- REJECTED.DAILY_AREA_LOCK 9*
- REJECTED.DAILY_LINEAGE_LOCK 19*
- REJECTED.FIRST_QUOTE_SUPERSEDED 500
- REJECTED.INVALIDATED 1*
- REJECTED.REGIME 12466
- REJECTED.SESSION 1251
- REJECTED.SPREAD_LIMIT 963
- REJECTED.SUPPRESSED 206
- REJECTED.SYMBOL_OCCUPIED 400
- REJECTED.VERSION_INACTIVE 19*
- REJECTED.WARMUP 195
- candidates.POST_PEAK.BREAKOUT_RETEST 1226
- candidates.POST_PEAK.REVERSAL 12534
- candidates.POST_PEAK.TREND_CONTINUATION 1416
- candidates.PRE_PEAK.BREAKOUT_RETEST 118
- candidates.PRE_PEAK.REVERSAL 1372
- candidates.PRE_PEAK.TREND_CONTINUATION 133
- event.SAFETY 358
- quote.AUDUSD.FIRST_QUOTE_SUPERSEDED 63
- quote.AUDUSD.INVALIDATED 1*
- quote.AUDUSD.SUCCESS 235
- quote.AUDUSD.VERSION_INACTIVE 1*
- quote.EURUSD.SUCCESS 311
- quote.EURUSD.VERSION_INACTIVE 1*
- quote.GBPUSD.FIRST_QUOTE_SUPERSEDED 87
- quote.GBPUSD.SUCCESS 227
- quote.GBPUSD.VERSION_INACTIVE 3*
- quote.NZDUSD.FIRST_QUOTE_SUPERSEDED 58
- quote.NZDUSD.SUCCESS 275
- quote.NZDUSD.VERSION_INACTIVE 5*
- quote.USDCAD.FIRST_QUOTE_SUPERSEDED 125
- quote.USDCAD.SUCCESS 260
- quote.USDCAD.VERSION_INACTIVE 5*
- quote.USDCHF.FIRST_QUOTE_SUPERSEDED 83
- quote.USDCHF.SUCCESS 266
- quote.USDCHF.VERSION_INACTIVE 2*
- quote.USDJPY.FIRST_QUOTE_SUPERSEDED 84
- quote.USDJPY.SUCCESS 159
- quote.USDJPY.VERSION_INACTIVE 2*
- swing.AUDUSD.2023.H1 1210
- swing.AUDUSD.2023.H4 322
- swing.AUDUSD.2023.M15 5141
- swing.AUDUSD.2024.H1 1218
- swing.AUDUSD.2024.H4 317
- swing.AUDUSD.2024.M15 5177
- swing.EURUSD.2023.H1 1211
- swing.EURUSD.2023.H4 295
- swing.EURUSD.2023.M15 5111
- swing.EURUSD.2024.H1 1230
- swing.EURUSD.2024.H4 304
- swing.EURUSD.2024.M15 5174
- swing.GBPUSD.2023.H1 1231
- swing.GBPUSD.2023.H4 306
- swing.GBPUSD.2023.M15 5277
- swing.GBPUSD.2024.H1 1216
- swing.GBPUSD.2024.H4 315
- swing.GBPUSD.2024.M15 5203
- swing.NZDUSD.2023.H1 1275
- swing.NZDUSD.2023.H4 321
- swing.NZDUSD.2023.M15 5169
- swing.NZDUSD.2024.H1 1268
- swing.NZDUSD.2024.H4 294
- swing.NZDUSD.2024.M15 5195
- swing.USDCAD.2023.H1 1253
- swing.USDCAD.2023.H4 293
- swing.USDCAD.2023.M15 5239
- swing.USDCAD.2024.H1 1257
- swing.USDCAD.2024.H4 308
- swing.USDCAD.2024.M15 5126
- swing.USDCHF.2023.H1 1320
- swing.USDCHF.2023.H4 293
- swing.USDCHF.2023.M15 5100
- swing.USDCHF.2024.H1 1268
- swing.USDCHF.2024.H4 301
- swing.USDCHF.2024.M15 5180
- swing.USDJPY.2023.H1 1199
- swing.USDJPY.2023.H4 302
- swing.USDJPY.2023.M15 5057
- swing.USDJPY.2024.H1 1177
- swing.USDJPY.2024.H4 283
- swing.USDJPY.2024.M15 5141

## Stop and target feasibility

Completed trades. Medians and MFE shares use available measurements.

| Frame | Setup | Count | Median stop ATR | Median reach ratio | TP % | EOD % | MFE ≥1R % | ≥1.5R % | ≥2R % |
|---|---|---:|---:|---:|---:|---:|---:|---:|---:|
| PERIOD_H1 | BREAKOUT_RETEST | 208 | 2.81 | 1.06 | 7.69 | 53.37 | 29.33 | 17.79 | 7.69 |
| PERIOD_H1 | REVERSAL | 173 | 3.54 | 1.23 | 9.83 | 45.66 | 23.12 | 16.18 | 9.83 |
| PERIOD_H1 | TREND_CONTINUATION | 4 | 3.13 | 0.93 | 0.00 | 100.00 | 50.00 | 50.00 | 0.00 |
| PERIOD_H4 | BREAKOUT_RETEST | 91 | 4.44 | 1.59 | 2.20 | 63.74 | 10.99 | 4.40 | 2.20 |
| PERIOD_H4 | REVERSAL | 142 | 5.49 | 1.87 | 3.52 | 73.24 | 16.90 | 6.34 | 3.52 |
| PERIOD_H4 | TREND_CONTINUATION | 2 | 1.85 | 0.76 | 0.00 | 100.00 | 0.00 | 0.00 | 0.00 |

## First quotes

| Symbol | Evaluated | Success | Superseded | Other rejection |
|---|---:|---:|---:|---:|
| EURUSD | 312 | 311 | 0 | 1 |
| GBPUSD | 317 | 227 | 87 | 3 |
| USDJPY | 245 | 159 | 84 | 2 |
| USDCHF | 351 | 266 | 83 | 2 |
| USDCAD | 390 | 260 | 125 | 5 |
| AUDUSD | 300 | 235 | 63 | 2 |
| NZDUSD | 338 | 275 | 58 | 5 |

## P3 evaluations

| Condition | M15 | H1 |
|---|---:|---:|
| CONSOLIDATION_LENGTH | 40695 | 11028 |
| FLAG_OK | 246 | 44 |
| IMPULSE_DURATION | 18014 | 4267 |
| IMPULSE_SIZE | 66299 | 11503 |
| NOT_ENOUGH_SWINGS | 28 | 28 |
| OTHER | 3 | 0 |
| PULLBACK_RANGE | 32843 | 5953 |
| SLOPE_DIRECTION | 4947 | 798 |
| SLOPE_PARALLEL | 54 | 24 |
| WIDTH | 0 | 0 |

## Entry path and exits

- Mean MFE R 0.62 (n=620)
- Mean MAE R 0.65 (n=620)
- Mean holding seconds 20189.96 (n=620)
- Mean +0.5R seconds 7533.05 (n=275)
- Mean +1R seconds 11052.39 (n=137)
- Mean +1.5R seconds 13038.31 (n=80)
- Mean +2R seconds 13678.31 (n=40)
- Mean +3R seconds n/a (n=0*)
- Partial exit cash 0.00 (n=0*), included in net.

## Diagnostic groups

Each dimension partitions the same trades. Pattern family counts below overlap.

| Dimension | Group | n | Net | Net R | Mean R | Win % |
|---|---|---:|---:|---:|---:|---:|
| age | 0-9 | 373 | -15792.73 | -38.97 | -0.10 | 40.5 |
| age | 10-29 | 189 | -17834.16 | -44.59 | -0.24 | 36.0 |
| age | 30+ | 58 | -1568.93 | -2.23 | -0.04 | 41.4 |
| alignment | aligned | 298 | -14318.43 | -35.79 | -0.12 | 40.6 |
| alignment | none | 322 | -20877.39 | -50.00 | -0.16 | 37.9 |
| bounces | 0 | 193 | -8611.10 | -20.84 | -0.11 | 39.9 |
| bounces | 1 | 123 | -4455.08 | -11.21 | -0.09 | 42.3 |
| bounces | 2+ | 304 | -22129.64 | -53.74 | -0.18 | 37.5 |
| entry cutoff | 61-180 min | 30 | -1090.02 | -3.38 | -0.11 | 36.7 |
| entry cutoff | <=60 min | 17* | -1116.35 | -2.89 | -0.17 | 29.4 |
| entry cutoff | >180 min | 573 | -32989.45 | -79.52 | -0.14 | 39.6 |
| exit | DEAL_REASON_SL | 222 | -88626.73 | -224.98 | -1.01 | 0.0 |
| exit | DEAL_REASON_TP | 40 | 30558.85 | 80.30 | 2.01 | 100.0 |
| exit | EOD | 358 | 22872.06 | 58.88 | 0.16 | 56.7 |
| flatten | 61-180 min | 31 | -1002.17 | -3.19 | -0.10 | 29.0 |
| flatten | <=60 min | 5* | 34.13 | 0.10 | 0.02 | 60.0 |
| flatten | >180 min | 584 | -34227.78 | -82.71 | -0.14 | 39.6 |
| model | M0_FIXED | 620 | -35195.82 | -85.79 | -0.14 | 39.2 |
| pair | AUDUSD | 60 | -5325.24 | -13.84 | -0.23 | 38.3 |
| pair | EURUSD | 134 | -4595.55 | -10.04 | -0.07 | 41.0 |
| pair | GBPUSD | 133 | -5121.21 | -12.40 | -0.09 | 37.6 |
| pair | NZDUSD | 39 | -276.19 | -1.72 | -0.04 | 41.0 |
| pair | USDCAD | 75 | -5751.04 | -14.98 | -0.20 | 34.7 |
| pair | USDCHF | 81 | -6094.94 | -15.19 | -0.19 | 37.0 |
| pair | USDJPY | 98 | -8031.65 | -17.63 | -0.18 | 43.9 |
| partial | no | 620 | -35195.82 | -85.79 | -0.14 | 39.2 |
| reg | REG_BEARISH_TREND | 29* | -2496.43 | -6.40 | -0.22 | 37.9 |
| reg | REG_BULLISH_TREND | 27* | -301.50 | -0.23 | -0.01 | 51.9 |
| reg | REG_COMPRESSION | 8* | 1106.76 | 3.18 | 0.40 | 37.5 |
| reg | REG_RANGE | 324 | -19475.31 | -47.86 | -0.15 | 38.3 |
| reg | REG_TRANSITIONAL | 232 | -14029.34 | -34.49 | -0.15 | 39.2 |
| session | LONDON | 245 | -17905.26 | -42.04 | -0.17 | 36.7 |
| session | NY | 75 | -3410.16 | -8.96 | -0.12 | 33.3 |
| session | OVERLAP | 300 | -13880.40 | -34.80 | -0.12 | 42.7 |
| setup | BREAKOUT_RETEST | 299 | -17733.41 | -42.78 | -0.14 | 39.8 |
| setup | REVERSAL | 315 | -17600.50 | -43.39 | -0.14 | 38.7 |
| setup | TREND_CONTINUATION | 6* | 138.09 | 0.38 | 0.06 | 33.3 |
| src | L1_SWING | 620 | -35195.82 | -85.79 | -0.14 | 39.2 |
| state | both | 147 | -16410.41 | -41.64 | -0.28 | 33.3 |
| state | confirmed | 434 | -18175.09 | -42.26 | -0.10 | 40.8 |
| state | developing | 17* | 1752.97 | 4.09 | 0.24 | 52.9 |
| state | none | 22* | -2363.29 | -5.99 | -0.27 | 36.4 |
| sub | BOUNCE | 309 | -16384.32 | -40.17 | -0.13 | 38.8 |
| sub | PULLBACK | 6* | 138.09 | 0.38 | 0.06 | 33.3 |
| sub | RETEST | 299 | -17733.41 | -42.78 | -0.14 | 39.8 |
| sub | SPRING | 6* | -1216.18 | -3.22 | -0.54 | 33.3 |
| target | A1_TARGET_FIXED_R | 620 | -35195.82 | -85.79 | -0.14 | 39.2 |
| trail | inactive | 620 | -35195.82 | -85.79 | -0.14 | 39.2 |
| year | 2023 | 375 | -25159.48 | -57.32 | -0.15 | 37.3 |
| year | 2024 | 245 | -10036.34 | -28.48 | -0.12 | 42.0 |

Pattern presence across trades (non-additive)

- Multiple families n=435
- P1 n=432
- P2 n=47
- P3 n=9*
- P4 n=86
- P5 n=393
- P6 n=309
