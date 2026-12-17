# A1 Phase 1 · Market structure and regimes

**Keep S0 as the benchmark. S1 merits investigation for earlier swing confirmation and S3 for direction persistence. Neither demonstrated a standalone directional return advantage after spread.** All four methods had negative mean executable returns at every horizon on both frames. At the primary two-hour horizon, all 112 method × frame × pair × year means were negative.

### Coverage and returns

The frozen calendar and warmup produced 152,656 eligible M15 decisions, 21,808 per pair. There were 69,832 decisions in 2023 and 82,824 in 2024. The first eligible close was March 1, 2023 at 08:00 UTC and the last was December 23, 2024 at 20:45 UTC. Only 28,040 decisions had aligned, directional A0 structure. The wider population includes neutral, disagreeing and non-trade observations.

| Frame | Method | Directional decisions | Priced at 2h | 2h gross | 1h executable | 2h executable | 4h executable | EOD executable |
|---|---|---:|---:|---:|---:|---:|---:|---:|
| H1 | S0 fixed swings | 90,508 | 77,504 | +.011 | −.353 | −.350 | −.346 | −.208 |
| H1 | S1 directional change | 99,656 | 84,816 | −.003 | −.360 | −.362 | −.356 | −.339 |
| H1 | S2 EMA slope | 152,656 | 130,036 | −.008 | −.366 | −.368 | −.378 | −.316 |
| H1 | S3 regression slope | 152,656 | 130,036 | −.004 | −.363 | −.364 | −.366 | −.302 |
| H4 | S0 fixed swings | 92,896 | 79,126 | −.007 | −.362 | −.367 | −.392 | −.323 |
| H4 | S1 directional change | 101,164 | 86,167 | −.015 | −.363 | −.373 | −.388 | −.297 |
| H4 | S2 EMA slope | 152,656 | 130,036 | −.013 | −.363 | −.373 | −.414 | −.339 |
| H4 | S3 regression slope | 152,656 | 130,036 | −.029 | −.373 | −.389 | −.424 | −.353 |

Returns are means per priced directional observation in decision-time M15 ATR units. Gross measures signed midpoint movement. Executable measures crossing the observed spread at entry and exit. On the same 54,131 priced H1 timestamps where every method had a direction, two-hour executable means were −.366, −.364, −.418 and −.380 for S0 through S3. On the equivalent 57,122 H4 timestamps they were −.390, −.413, −.409 and −.424. These common rows permit different direction calls.

Every method/frame had a more negative pooled two-hour executable mean in 2024. H1 S0 moved from −.272 to −.415 and H4 S3 from −.303 to −.461. Across pair-level two-year means the range was −.121 (GBPUSD, H4 S0) to −.608 (NZDUSD, H4 S1). The complete gross/executable breakdown includes every pair and year. [Return tables](returns.csv)

### Confirmation and persistence

| Frame | Method | Mean confirmation delay, bars | Direction changes | Mean completed directional run, bars | Direction lost within two bars |
|---|---|---:|---:|---:|---:|
| H1 | S0 | 2.00 | 10,044 | 9.88 | 12.2% |
| H1 | S1 | 1.35 | 8,362 | 13.22 | 14.8% |
| H1 | S2 | — | 5,668 | 15.01 | 14.9% |
| H1 | S3 | — | 4,384 | 19.42 | 7.4% |
| H4 | S0 | 3.00 | 1,546 | 15.40 | 5.4% |
| H4 | S1 | 1.37 | 1,925 | 13.70 | 10.5% |
| H4 | S2 | — | 1,325 | 15.04 | 14.7% |
| H4 | S3 | — | 1,030 | 19.25 | 6.3% |

Changes include transitions into and out of neutral. The last column measures loss of a newly established direction, including a move to neutral. It describes label stability. Counts use 85,260 warmed H1 and 20,062 warmed H4 observations throughout the broker day. S2 and S3 produce continuous slope estimates with no discrete swing to confirm.

**S1** reduced mean H4 confirmation time from 19.40 to 7.89 elapsed hours including closures. It identified 3,782 H4 swings versus S0’s 3,191, so the delay comparison describes two different swing populations. Its H4 false-transition rate nearly doubled. **S3** held its direction longest on both frames and reversed less often than S2. Retain S3 as a persistence comparator. S2 offers little incremental evidence here. [Swing delays](delays.csv) · [Transition denominators](transitions.csv)

### Regimes and limitations

The frozen classifier assigned 16,820 bullish and 20,564 bearish H1 observations. Their two-hour executable means were −.354 and −.317. On H4 the corresponding counts were 20,440 and 19,508, with means of −.306 and −.375. Compression was uncommon (3,100 H1 and 1,244 H4 observations). Ranging accounted for 53,336 H1 and 51,644 H4 observations. The rest were uncertain. The three non-directional labels use a long-side reference in the tables. Retain the regime features for description. The trend labels did not establish a profitable entry filter. [Frozen rules](protocol.md)

Twelve decisions lacked a fresh entry. Valid price pairs numbered 141,577 at 1h, 130,036 at 2h, 107,679 at 4h and 107,013 at EOD. At 2h, 15,362 targets exceeded the day's flatten time and 7,246 had stale endpoints. At EOD, 45,631 endpoints were stale. EOD means therefore describe a narrower population and varying holding periods. The broker calendar is provisional. Spread-only returns omit commission, slippage and depth. Adjacent observations overlap, pairs share currency exposures and a single higher-timeframe state can span many decisions. These development means do not establish independent-trade significance or portfolio performance. [Coverage by reason](coverage.csv)

### Evidence and reproduction

Run `features.py`, `quotes.py`, then `evaluate.py` from this directory with Python, pandas and NumPy. Only quote extraction needs the MetaTrader5 Python package, the existing XMGlobal-MT5 2 terminal and its local tick archives. Saved labels permit offline evaluation. Run `check_fixtures.py` for focused S1 threshold/availability and bid/ask endpoint checks.

* `features.csv.gz` contains every H1/H4 bar state and its availability time. `swings.csv.gz` records the extreme bar open, confirmed price, frozen S1 threshold, confirmation time and delay. S1 can confirm on the extreme bar when its final close proves the reversal.
* `opportunities.csv.gz` identifies each decision's exact H1/H4 source closes. Join `labels.csv.gz` on pair and decision UTC seconds. Label timestamps are UTC milliseconds. Short gross equals the negative of long gross. Entry and exit quotes permit recalculation of either side.
* All 14 truncated frame replays through year-end 2023 reproduced the full replay prefix exactly, including swing records. The A0 alignment intersection reproduced every native direction, timestamp, ATR (within export precision) and deadline. All 89,935 previously priced horizon comparisons matched availability and executable return within 0.000000041 ATR. The initial parity reader selected the wrong native deadline columns and stopped before evaluating outcomes. Correcting the field indices allowed the parity checks to pass.
* Local reads covered 154 pair/month tick archives and 322,721,431 records. Archive digests were checked before and after each read. Input hashes, tick inventory and verification counts are saved alongside the datasets. [Verification](verification.json) · [Tick inventory](tick-inventory.json) · [Replay inputs](source-hashes.json)

