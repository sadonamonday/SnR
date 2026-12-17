# A1 | Synthetic fixture

Synthetic, no actual orders

Reconciled 2 lifecycles against 5 deals.

Cash in ZAR. An asterisk marks fewer than 30 observations. Descriptive only.

| Trades | Net | Net R | PF | Cash/trade | R/trade | Win % | Avg win | Avg loss | Longest loss streak |
|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| 2* | 21.00 | 0.42 | 1.40 | 10.50 | 0.21 | 50.00 | 73.00 | -52.00 | 1 |

Closed-balance max drawdown from booked deals 52.00. MT5 equity max drawdown unavailable.

## Admission

3 candidates, 2 admitted, 2 completed.

- ADMITTED.MARKET 2*
- REJECTED.SUPPRESSED 1*
- event.PARTIAL_RESULT 1*

## Entry path and exits

- Mean MFE R 0.75 (n=2*)
- Mean MAE R 0.35 (n=2*)
- Mean holding seconds 120.00 (n=2*)
- Mean +0.5R seconds 60.00 (n=2*)
- Mean +1R seconds 60.00 (n=1*)
- Mean +1.5R seconds n/a (n=0*)
- Mean +2R seconds n/a (n=0*)
- Mean +3R seconds n/a (n=0*)
- Partial exit cash 24.50 (n=1*), included in net.

## Diagnostic groups

Each dimension partitions the same trades. Pattern family counts below overlap.

| Dimension | Group | n | Net | Net R | Mean R | Win % |
|---|---|---:|---:|---:|---:|---:|
| age | 0-9 | 1* | 73.00 | 1.46 | 1.46 | 100.0 |
| age | 30+ | 1* | -52.00 | -1.04 | -1.04 | 0.0 |
| alignment | aligned | 1* | 73.00 | 1.46 | 1.46 | 100.0 |
| alignment | none | 1* | -52.00 | -1.04 | -1.04 | 0.0 |
| bounces | 0 | 1* | 73.00 | 1.46 | 1.46 | 100.0 |
| bounces | 2+ | 1* | -52.00 | -1.04 | -1.04 | 0.0 |
| entry cutoff | <=60 min | 1* | -52.00 | -1.04 | -1.04 | 0.0 |
| entry cutoff | >180 min | 1* | 73.00 | 1.46 | 1.46 | 100.0 |
| exit | DEAL_REASON_SL | 1* | -52.00 | -1.04 | -1.04 | 0.0 |
| exit | EOD | 1* | 73.00 | 1.46 | 1.46 | 100.0 |
| flatten | <=60 min | 1* | -52.00 | -1.04 | -1.04 | 0.0 |
| flatten | >180 min | 1* | 73.00 | 1.46 | 1.46 | 100.0 |
| model | M0_FIXED | 1* | -52.00 | -1.04 | -1.04 | 0.0 |
| model | M2_PARTIAL_BE_TRAIL | 1* | 73.00 | 1.46 | 1.46 | 100.0 |
| pair | EURUSD | 1* | 73.00 | 1.46 | 1.46 | 100.0 |
| pair | GBPUSD | 1* | -52.00 | -1.04 | -1.04 | 0.0 |
| partial | no | 1* | -52.00 | -1.04 | -1.04 | 0.0 |
| partial | yes | 1* | 73.00 | 1.46 | 1.46 | 100.0 |
| reg | REG_RANGE | 1* | -52.00 | -1.04 | -1.04 | 0.0 |
| reg | REG_TRANSITIONAL | 1* | 73.00 | 1.46 | 1.46 | 100.0 |
| session | LONDON | 1* | 73.00 | 1.46 | 1.46 | 100.0 |
| session | NY | 1* | -52.00 | -1.04 | -1.04 | 0.0 |
| setup | BREAKOUT_RETEST | 1* | 73.00 | 1.46 | 1.46 | 100.0 |
| setup | REVERSAL | 1* | -52.00 | -1.04 | -1.04 | 0.0 |
| src | L1_SWING | 2* | 21.00 | 0.42 | 0.21 | 50.0 |
| state | confirmed | 1* | 73.00 | 1.46 | 1.46 | 100.0 |
| state | developing | 1* | -52.00 | -1.04 | -1.04 | 0.0 |
| sub | BOUNCE | 1* | -52.00 | -1.04 | -1.04 | 0.0 |
| sub | RETEST | 1* | 73.00 | 1.46 | 1.46 | 100.0 |
| target | A1_TARGET_FIXED_R | 2* | 21.00 | 0.42 | 0.21 | 50.0 |
| trail | active | 1* | 73.00 | 1.46 | 1.46 | 100.0 |
| trail | inactive | 1* | -52.00 | -1.04 | -1.04 | 0.0 |
| year | 2024 | 2* | 21.00 | 0.42 | 0.21 | 50.0 |

Pattern presence across trades (non-additive)

- Multiple families n=1*
- P1 n=1*
- P2 n=1*
- P5 n=1*
