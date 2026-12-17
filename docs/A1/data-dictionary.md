# A1 Part 7 CSV dictionary

Each tester run creates a unique SnR_A1/<run>/ directory under MT5 Common Files. Isolated script fixtures write in their portable sandbox. The startup message gives its relative path. Keep the directory intact. Files use UTF-8, comma delimiters, a header and decimal points. Empty cells mean unavailable or inapplicable. Times are Unix seconds in UTC except where marked. Prices, spreads and ATR are in quote-price units, amounts in account currency, volumes in lots. Generated identifiers are strings.

## Shared fields

| Columns | Meaning |
|---|---|
| run, sid, tid, order | Directory ID, unique candidate within run, MT5 position identifier and relevant broker order ticket. Join admitted signals to positions through the entry order. |
| pair, dir, setup, sub | Canonical currency pair, +1 long or -1 short, setup family and subtype. |
| session, left_min | London, NY, overlap or outside at signal close or first entry. Whole minutes to the dated mandatory flatten. |
| reg | H1 regime at signal or entry. Breakout admission also uses the earlier pre-break regime. |
| mask, aligned, dev, conf | Active pattern families, setup-aligned subset, developing and confirmed or broken-out families. Bit values 1 double, 2 triangle, 4 flag, 8 wedge, 16 candle, 32 inside. H1 and M15 combined. Families and states can overlap. |
| src, lineage, age, bounces | Level kind, structural lineage, originating bars and prior completed bounces at the frozen setup contact or breakout snapshot. |
| sl, tp, spread | Original protective SL, initial broker TP if applicable, and executable Ask minus Bid at pricing. Trade TP uses fill-based adjustment where applicable. |

## signals.csv

| Columns | Meaning |
|---|---|
| utc | Scheduled M15 decision close, independent of admission completion. |
| h4_s, h1_s, h4_ema, h1_ema, h4_regdir, h1_regdir | S1 swing classifications, normalised four-bar EMA slopes and normalised OLS directions by frame. |
| adx, atr_ratio, atr15 | H1 ADX14, H1 ATR14 relative to preceding 20 values, frozen M15 ATR14. |
| tf, ver, lo, hi, visits | Level timeframe, immutable version, lower and upper bounds and distinct visits. |
| compression, opp | Recent four versus preceding eight M15 mean true range and distance to opposing structure. |
| o, h, l, c | Completed bid trigger open, high, low and close. |
| mode, entry, inv, ratio | Entry mode, intended executable price or stop trigger, unbuffered structural invalidation and spread divided by absolute intended entry to SL. Earlier rejection can leave uncomputed prices blank. |
| outcome, reason, suppressed | ADMITTED, REJECTED, PRICED (orders disabled) or UNRESOLVED, disposition code and pipe-separated suppressed candidate IDs on the selected row. Placement is distinct from filling. |

## trades.csv

One row per fully closed position. Partial deals never add rows.

| Columns | Meaning |
|---|---|
| in_ms, out_ms, hold_s | First entry and final exit in UTC milliseconds and elapsed seconds. |
| fill, lots, risk, pr | Volume-weighted entry, original filled volume, executed initial monetary basis and absolute fill to original SL. |
| rr, fill_spread, cut_min | Planned price reward/risk (reference for no-TP models), observed spread at the first fill millisecond when available, and whole minutes to the entry cutoff at fill. |
| gross, commission, swap, net, r | Signed deal profit, commission including deal fees, swap, their sum and net divided by risk. |
| mfe, mae | Nonnegative favourable and adverse excursion magnitudes in initial price R. Bid for longs, Ask for shorts. Bounded tick replay from first fill through the last millisecond before exit, then only the executed final deal price. A milestone may equal hold_s. No interpolation. |
| t05, t1, t15, t2, t3 | Seconds from first fill to first observed +0.5, +1, +1.5, +2 and +3 price R. Blank when unobserved. Zero is a real immediate observation. |
| part_net, part_lots | Cash including charges on identified partial exit deals and volume. Already included in lifecycle totals. |
| exit, model, target, trail | Final broker reason or EA close cause, effective management after fallback, selected target mode and trailing activation flag. |

## Events, metadata and account evidence

- management.csv records utc, event, old and new prices or risk amounts where applicable, lots, reason, broker return code (code, zero for observed state) and shared IDs. A request alone proves no fill or stop change. Pending orders can lack tid until fill.
- deals.csv records run, unique deal ticket, tid, order, mapped symbol, signed transaction side, entry/exit leg, lots, price, gross, commission, swap and raw broker server_ms. History order supplies the balance sequence.
- run.csv stores key and value pairs. input.* covers every EA input. map.* identifies broker symbols. terms.* stores tick size, minimum lots, step, commission and slippage per lot separated by pipes. start_server and end_server are observed broker clock bounds. equity_dd and balance_dd are MT5 absolute cash drawdown statistics when OnTester runs. valid must be true. TOTAL_MATCH compares account history, net trades and balance change. NO_EXECUTION means orders were disabled.
- counts.csv stores reason and count n. Outcome and event prefixes distinguish admission from subsequent actions. path.unavailable counts missing excursion evidence.
- errors.csv records utc and full reason for each distinct critical failure. Repetitions are counted. debug.csv adds targeted utc, sid and detail for pattern IDs and execution exceptions.

## A1 0.9 additions

- Signals and trades carry h4_alignment (signal S1 relative to side), confirmed_aligned (pipe-separated confirmed or broken-out instance IDs with subtype tags at signal or fill) and pre_break_regime (breakout/retest only). Blank instances mean none observed. The reason column distinguishes the first failed execution check.
- Signal phase uses the decision close relative to peak_shutdown_utc. Counts group PRE_PEAK and POST_PEAK by setup. Daily stops can clear at a valid daily boundary and are separate events.
- capital.csv contains one row per newly triggered latch. UTC is the risk observation clock in seconds. Affected entries list symbol, position identifier and order ticket, with zero for unavailable IDs.
- run.csv records the starting risk state and history coverage. Require valid=true, reconciliation and status COMPLETED, COMPLETED_DAILY_PROTECTION or COMPLETED_PEAK_BREAKER. A completed breaker remains a capital failure. INVALID or missing completion evidence excludes the run.

## Offline analysis

Run `python tools/a1_report.py docs/A1/example` from the project root with Python 3.10 or later. Substitute the run directory and optionally add `--mt5 path/to/ReportTester.html` for an English 13-column Deals table. Redirect stdout to a new Markdown file. The script rejects invalid or unreconciled evidence. Booked-deal balance drawdown includes charged costs and partial exits. True equity drawdown requires the tester statistic. Run `python -B tools/test_a1_report.py` for offline checks.

The [example](example/report.md) uses synthetic prices, deals and account values. It demonstrates the file format and arithmetic only.

A1 0.10 signals.csv logs first_ms, latest_ms and receipt_ms as delays from candle close for FIRST_QUOTE_SUPERSEDED. Receipt uses the whole-second UTC clock. tick_count includes all ticks strictly after close through latest, including invalid quotes.

RESEARCH_PEAK_BREACH records first crossing equity, high, threshold and exposure. run.csv records breach_balance, first_peak_breach_utc, capital_mode and MT5 maximum relative equity drawdown in percent. POST_PEAK starts at breach UTC even when peak_shutdown_utc stays blank.
