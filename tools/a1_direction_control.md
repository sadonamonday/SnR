| Exit | Actual n | Actual net R | Actual mean R | M15 n | M15 net R | M15 mean R |
|---|---|---|---|---|---|---|
| Target | 40 | +80.3012 | +2.007530 | 41 | +82.0000 | +2.000000 |
| Stop | 222 | -224.9755 | -1.013403 | 221 | -221.0000 | -1.000000 |
| Flatten | 358 | +58.8813 | +0.164473 | 358 | +59.8575 | +0.167200 |
| All | 620 | -85.7929 | -0.138376 | 620 | -79.1425 | -0.127649 |

| Mean difference (M15 − actual) | Absolute limit | Dual touches | Validation |
|---|---|---|---|
| +0.010726R | 0.030000R | 0 | Pass |

| Group | n | Random mean R | P5 | P95 | A1 M15 mean R | Random ≥ A1 | Inside P5–P95 | Inside min–max |
|---|---|---|---|---|---|---|---|---|
| All | 620 | -0.044830 | -0.099652 | +0.008611 | -0.127649 | 99.30% | No | Yes |
| Reversal | 315 | -0.035199 | -0.112211 | +0.041761 | -0.123014 | 96.80% | No | Yes |
| Breakout retest | 299 | -0.052956 | -0.131336 | +0.026728 | -0.136407 | 96.00% | No | Yes |
| H1 | 385 | -0.044667 | -0.119126 | +0.030589 | -0.124758 | 96.10% | No | Yes |
| H4 | 235 | -0.045096 | -0.122384 | +0.031947 | -0.132387 | 96.94% | No | Yes |
| 2023 | 375 | -0.036917 | -0.108729 | +0.035767 | -0.139667 | 99.16% | No | Yes |
| 2024 | 245 | -0.056941 | -0.134995 | +0.024778 | -0.109255 | 85.36% | Yes | Yes |

| Group | Target actual | Target M15 | Target random | Stop actual | Stop M15 | Stop random | Flatten actual | Flatten M15 | Flatten random |
|---|---|---|---|---|---|---|---|---|---|
| All | 6.45% | 6.61% | 7.10% | 35.81% | 35.65% | 31.21% | 57.74% | 57.74% | 61.70% |
| Reversal | 6.98% | 7.30% | 7.45% | 34.92% | 34.60% | 30.17% | 58.10% | 58.10% | 62.38% |
| Breakout retest | 6.02% | 6.02% | 6.87% | 37.46% | 37.46% | 32.60% | 56.52% | 56.52% | 60.53% |
| H1 | 8.57% | 8.83% | 9.36% | 41.04% | 40.78% | 36.74% | 50.39% | 50.39% | 53.90% |
| H4 | 2.98% | 2.98% | 3.39% | 27.23% | 27.23% | 22.14% | 69.79% | 69.79% | 74.47% |
| 2023 | 6.93% | 7.20% | 8.41% | 38.93% | 38.67% | 33.47% | 54.13% | 54.13% | 58.12% |
| 2024 | 5.71% | 5.71% | 5.10% | 31.02% | 31.02% | 27.74% | 63.27% | 63.27% | 67.16% |

| Setting | Value |
|---|---|
| Coins | 5,000 portfolios, independent 50% flips, PCG64 seed 110024 |
| Timing | UTC fill bar included in full, flatten at scheduled M15 open |
| Execution | Same fill and lots, mirrored distances, stop first, long bid / short bid + recorded spread |
| R | Actual journal net R, replay price P&L / initial stop distance, zero fees and swaps, no FX revaluation |

