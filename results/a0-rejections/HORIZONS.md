# A0 forward moves after spread, 2023–24

The [precommitted addendum](protocol-addendum.json) extends the [original study](protocol.json) using the same 45,499 candidates. These are fixed-horizon marks. A0 has no overnight positions. No strategy tester, stop, target, swap, commission or slippage enters these measurements.

**255 pooled rows and 765 rows including both annual splits.** A clustered SE was estimable for 756 rows. The [complete CSV](horizon-statistics.csv) gives n, NY day count, mean, median, clustered SE and signed two-SE flag. Each annual split uses the signal day. Blank SEs and flags indicate insufficient clusters. A star marks a mean strictly beyond two SEs from zero. The CSV uses + and − for flags in each direction and 0 when the mean is within two SEs. These are descriptive flags without multiple-testing correction.

Both exceeded Counter-trend at all five horizons, but none of the five pooled gaps exceeded two clustered SEs. The Both mean at +5TD changed from +1.434 ATR in 2023 to −0.691 in 2024. Spread-rule passes had a less negative mean than failures at each horizon. Both spread groups had negative means throughout.

All nine unavailable rows concern XAUUSD at NY17. Of 3,196 candidates, 25 lacked an entry, 11 targets were outside the sample and 3,160 had no valid quote in the final five seconds. NY17 spread groups therefore contain FX only.

## Original seven pairs by alignment

Net means use the signal M15 ATR. The H1 and H4 groups each require agreement by that timeframe alone. Neither excludes candidates with both timeframes opposed.

| Group | 4h | EOD | NY17 | +2TD | +5TD |
|---|---:|---:|---:|---:|---:|
| both | -0.2616 | -0.2018 | -0.4816 | -0.0117 | +0.3512 |
| H1 | -0.5353 ★ | -0.5119 ★ | -0.7117 ★ | -1.0720 ★ | -1.1345 ★ |
| H4 | -0.5068 ★ | -0.7301 ★ | -1.1278 ★ | +0.3338 | -0.4588 |
| neither | -0.5545 ★ | -0.6758 ★ | -0.9410 ★ | -0.8183 ★ | -1.1147 ★ |
| counter | -0.6411 ★ | -1.3260 ★ | -1.3417 ★ | -1.0904 | -2.0858 ★ |

## Both minus Counter-trend


| Horizon | Both n | Counter n | Mean gap | Median gap | SE | 2023 gap | 2024 gap |
|---|---:|---:|---:|---:|---:|---:|---:|
| 4h | 1666 | 1901 | +0.3795 | +0.4583 | 0.2073 | +0.2723 | +0.4805 |
| EOD | 1374 | 1526 | +1.1243 | +1.0032 | 0.6127 | +1.5376 | +0.7751 |
| NY17 | 1410 | 1631 | +0.8601 | +0.7875 | 0.5792 | +1.4368 | +0.3739 |
| +2TD | 1813 | 2075 | +1.0787 | +1.7868 | 0.9568 | +1.9466 | +0.2626 |
| +5TD | 1784 | 2063 | +2.4370 | +4.8804 | 1.6298 | +3.9619 | +0.9772 |

The difference uses separate group means and medians. Contrast n counts observations in both groups. For the SE, each NY day contributes its Both residual sum divided by the Both count minus its Counter residual sum divided by the Counter count. Squaring this difference retains shared-day covariance. The contrast can still reflect different mixes of dates, instruments and directions. It does not guarantee cancellation of common market drift.

## All candidates by instrument

| Group | 4h | EOD | NY17 | +2TD | +5TD |
|---|---:|---:|---:|---:|---:|
| EURUSD | -0.3420 ★ | -0.4435 | -0.7173 ★ | -0.1953 | -0.5428 |
| GBPUSD | -0.4763 ★ | -0.4460 | -0.7298 ★ | -0.7177 | -1.9960 ★ |
| USDJPY | -0.3307 ★ | -1.0085 ★ | -1.3765 ★ | -0.7543 | -1.9086 ★ |
| USDCHF | -0.7666 ★ | -0.9635 ★ | -1.3897 ★ | -0.8488 ★ | -1.1357 ★ |
| USDCAD | -0.4580 ★ | -0.3467 | -0.4894 ★ | +0.0920 | +0.3793 |
| AUDUSD | -0.6221 ★ | -0.6203 ★ | -0.8491 ★ | -0.9796 ★ | -0.8380 |
| NZDUSD | -0.6642 ★ | -0.8956 ★ | -0.9544 ★ | -0.4026 | -0.3246 |


| Group | 4h | EOD | NY17 | +2TD | +5TD |
|---|---:|---:|---:|---:|---:|
| EURGBP | -0.8467 ★ | -0.8934 ★ | -0.9736 ★ | -0.6134 ★ | -1.0901 ★ |
| EURJPY | -0.1149 | +0.0673 | -0.1800 | -0.3014 | -0.3657 |
| GBPJPY | -0.2905 ★ | -0.3374 | -0.4435 ★ | -0.0300 | -0.3167 |
| AUDJPY | -0.5795 ★ | -0.5061 ★ | -0.6683 ★ | -0.7069 ★ | -0.4920 |
| CADJPY | -0.5833 ★ | -0.6347 ★ | -0.8248 ★ | -0.4398 | -0.6941 |
| XAUUSD | -0.1035 | -0.0378 | NA | -0.7382 ★ | -1.3469 ★ |

## Standalone A0 spread rule across 13 instruments


| Horizon | Rule | n | Mean ATR | Median ATR | SE | Entry spread / ATR | Debit / ATR |
|---|---:|---:|---:|---:|---:|---:|---:|
| 4h | PASS | 11626 | -0.2055 ★ | -0.1601 | 0.0504 | 24.06% | 24.29% |
| 4h | FAIL | 26596 | -0.5975 ★ | -0.5527 | 0.0376 | 61.01% | 56.30% |
| EOD | PASS | 10959 | -0.2324 ★ | -0.2009 | 0.1013 | 23.43% | 24.77% |
| EOD | FAIL | 23164 | -0.6684 ★ | -0.5585 | 0.0896 | 59.36% | 57.10% |
| NY17 | PASS | 8052 | -0.5112 ★ | -0.4205 | 0.1192 | 25.56% | 47.56% |
| NY17 | FAIL | 22449 | -0.9028 ★ | -0.7257 | 0.0998 | 60.42% | 80.60% |
| +2TD | PASS | 13270 | -0.3496 | -0.1697 | 0.1776 | 23.60% | 23.99% |
| +2TD | FAIL | 28882 | -0.5894 ★ | -0.5594 | 0.1327 | 57.39% | 57.00% |
| +5TD | PASS | 13221 | -0.7768 ★ | -0.4601 | 0.2974 | 23.59% | 24.00% |
| +5TD | FAIL | 28648 | -0.8520 ★ | -0.9936 | 0.2192 | 57.30% | 56.86% |

The matched-control spread test requires a positive stop distance and entry spread at most 10% of that distance. This isolates the spread rule before other execution gates. New-instrument tick sizes are inferred from the frozen price grid. See [coverage](horizon-coverage.json) for unclassified entries and quote availability.

### Entry spread as a percentage of ATR

| Group | 4h | EOD | NY17 | +2TD | +5TD |
|---|---:|---:|---:|---:|---:|
| EURUSD | 42.52% | 41.55% | 42.17% | 40.40% | 40.41% |
| GBPUSD | 39.74% | 39.79% | 38.52% | 37.34% | 37.08% |
| USDJPY | 30.76% | 29.89% | 30.80% | 29.46% | 28.93% |
| USDCHF | 59.58% | 56.52% | 58.81% | 55.58% | 55.51% |
| USDCAD | 56.17% | 56.09% | 54.46% | 53.32% | 53.00% |
| AUDUSD | 52.33% | 51.70% | 52.60% | 48.42% | 48.06% |
| NZDUSD | 70.35% | 68.18% | 72.72% | 64.31% | 64.09% |
| EURGBP | 85.96% | 85.40% | 84.74% | 81.95% | 82.05% |
| EURJPY | 35.49% | 35.05% | 35.29% | 34.17% | 33.74% |
| GBPJPY | 36.23% | 35.78% | 36.05% | 34.47% | 34.75% |
| AUDJPY | 54.15% | 52.29% | 53.98% | 49.94% | 49.80% |
| CADJPY | 61.05% | 60.20% | 59.68% | 58.28% | 58.57% |
| XAUUSD | 19.44% | 18.38% | NA | 18.64% | 18.59% |

### Spread cost relative to midpoint prices as a percentage of ATR

| Group | 4h | EOD | NY17 | +2TD | +5TD |
|---|---:|---:|---:|---:|---:|
| EURUSD | 41.15% | 42.21% | 59.36% | 40.22% | 40.44% |
| GBPUSD | 37.64% | 38.90% | 53.09% | 37.16% | 37.01% |
| USDJPY | 29.11% | 31.14% | 52.29% | 29.29% | 28.81% |
| USDCHF | 55.18% | 52.90% | 87.90% | 55.57% | 54.91% |
| USDCAD | 53.68% | 55.01% | 68.97% | 53.08% | 52.86% |
| AUDUSD | 48.66% | 49.48% | 61.35% | 48.54% | 48.15% |
| NZDUSD | 64.54% | 64.01% | 82.26% | 64.46% | 63.72% |
| EURGBP | 80.29% | 82.55% | 107.29% | 81.72% | 81.73% |
| EURJPY | 32.63% | 34.60% | 65.31% | 33.57% | 33.48% |
| GBPJPY | 33.30% | 35.37% | 57.09% | 34.39% | 34.65% |
| AUDJPY | 49.73% | 50.54% | 74.00% | 49.70% | 49.64% |
| CADJPY | 57.67% | 60.14% | 89.94% | 58.07% | 58.44% |
| XAUUSD | 19.04% | 18.46% | NA | 18.65% | 18.55% |

The midpoint cost is half the sum of the entry and exit spreads divided by ATR. A long buys at ask and exits at bid. A short sells at bid and covers at ask. Net moves already include this cost. The CSV expresses both spread measures as fractions. Each uses the same valid observations as its horizon return.

## Coverage and timing


| Horizon | Usable | No entry | Beyond limit | Other missing exits |
|---|---:|---:|---:|---:|
| 4h | 38222 | 154 | 5096 | 2027 |
| EOD | 34123 | 154 | 0 | 11222 |
| NY17 | 30501 | 154 | 75 | 14769 |
| +2TD | 42152 | 154 | 186 | 3007 |
| +5TD | 41869 | 154 | 444 | 3032 |

The 4h calculation excludes targets beyond EOD. EOD uses 16:45 NY or earlier provisional flatten. NY17 uses the first 17:00 NY after entry. The +2TD and +5TD marks use the same NY local entry time on the second and fifth subsequent instrument trading days. Trading days are weekdays labelled by the ending NY 17:00 with observed M15 opens. Only 2023–24 endpoints in both broker and UTC time are eligible.

Entries use the first valid tick strictly after the signal within 60 seconds. Exits use the last valid quote at or before the target within five seconds. Missing quotes remain missing. Coverage varies across horizons, especially at rollover. Day clustering pools all instruments by signal day and uses the finite-sample factor G/(G−1). Overlapping multi-day returns can still be correlated across signal days.
