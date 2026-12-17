# Configuration for a reproducible run

Expose a small set of MQL5 inputs selecting a versioned A0 profile, broker/calendar profile, ordered symbol map, instance magic, run/fold ID and evidence destination. Parse once into validated immutable structs. Read changing broker properties again at execution. The following are conceptual field names. Values are Master §2 proposed defaults except the owner-confirmed trade ceiling and constraints identified in §1. Export all effective values including constants.

| Group | Fields and values |
|---|---|
| Universe | Ordered EURUSD, GBPUSD, USDJPY, USDCHF, USDCAD, AUDUSD, NZDUSD. Explicit one-to-one broker mapping, same parameters on every pair. |
| History | Bid bars H4/H1/M15, minimum 250 prior bars each, deterministic replay start. H4 L/R 5/3, H1 3/2. Structure window 100 closed bars. Wilder ATR 14. |
| Zones | H4 half-width 0.35 ATR, H1 0.30 ATR, union width ≤1.5 origin ATR, lifetime 100 origin bars since latest constituent confirmation. H4 context only. |
| Entry | Strict H4+H1 alignment, single M15 ordinary rejection, market order, maximum post-close delay 60 seconds inclusive, one fill per lineage/day. |
| Price plan | SL buffer 0.50 M15 ATR provisional, TP 2 initial price distances, spread ≤10% of executable stop distance. |
| Capital | Per-trade ceiling 0.5% current equity, aggregate 1.5%, directional bucket 1.0%, three positions/reservations total, one per pair. Daily loss 1.5% of day-start equity, latched peak loss 10% of peak. |
| Calendar | London 08:00–17:00 local, NY 08:00–16:00 local, no new admission at/after 16:00 NY. Flatten 16:45 NY or 15 minutes before an earlier broker close, whichever deadline occurs first. Day boundary 17:00 NY. |
| Model ID | A0. News filter off. Scoring, reclaim, role flip, range trades, pending entries, partial targets, trailing and breakeven excluded. |

## Required broker and run inputs

| Supplied or discovered field | Validation before use |
|---|---|
| Account identity, currency, mode, capital, leverage and strategy magic | Match authorized dedicated account/run, unique instance and symbol ownership. Bind checkpoints to identity. |
| Symbol names/base and profit currency | Select all seven, verify correct currencies and bid chart mode, reject duplicates, omissions or guessed suffixes. |
| Commission and fees | Supply units, currency, per-side/round-turn basis, conversion, volume tiers/minimum where applicable. Verify against broker statements/tester deals. Zero requires explicit evidence. |
| Slippage, maximum quote age, permitted deviation | Supply adverse allowance per side in specified units, freshness in milliseconds and broker deviation in points. Convert to price/account currency once. No broker-independent fallback. |
| Trading constraints | Snapshot tick size, point, digits, contract size, minimum/step/maximum/aggregate volume, stops/freeze distances, margin rules, execution/fill/order modes and trade sessions. Validate positive finite scales and legal combinations. |
| Time evidence | Verified historical server-offset intervals, London/NY transitions, dated broker holidays/early closes, coverage dates and source version. Reject overlapping, ambiguous or missing segments. |
| Research inputs | Real-tick history/version, synchronized coverage, split dates, warmup origin, cost scenario and experiment ID. News data optional for A0 tags, unknown recorded explicitly. |
| Runtime settings | Persist/flush locations, timer cadence, broker exit retry pacing and stale-observation criteria recorded in manifest. Calibrate operational settings against 60-second deadline and liquidation tests. |

Normalize units and field order before hashing. Reject incompatible profile overrides under the A0 ID. Changes to a tested parameter require a new research configuration and manifest. Profile changes cannot silently start a new account peak or discard an unresolved intent. Missing required broker evidence prevents credible execution validation. A configuration error during recovery must still allow servicing clearly owned exposure.

## R1 operational policy values · pending owner decision

The Master entry deadline is inclusive at 60,000 ms from scheduled close. Separately, D08 proposes a maximum **60-second** reliable day-reference lag. D07 proposes **two total TP amendment attempts** within **5 seconds** from first mismatch on fill. Treat these last three values as review candidates. Reject a run profile lacking approved limits, supporting latency/clock evidence or required quote, mark and conversion freshness bounds. No independent numerical default is supplied for acceptable clock skew, balance reconciliation error or ATR convergence. Derive precision-specific bounds from data/account units and measured behavior, record and approve them before the corresponding checks. Preserve signed run-start/reset authority and cash-flow handling in account configuration.

## External evidence register · D02/D03

“First block” identifies the earliest evidence-dependent activity. Synthetic design fixtures and generic foundations can be specified without a contracted broker.

| Dependency | Supplier and evidence to retain | First block |
|---|---|---|
| Dedicated broker, server, account mode/currency, equity, leverage, ownership, magic and reset authority | Owner designates account and authorized signer; broker provides account terms/statement; operator verifies exclusive instance | 5.2 binding a real account profile |
| Canonical symbols, suffixes, base/profit currencies, bid bars and conversion instruments | Broker instrument list and dated contract exports, mapped and signed by operator | 5.3 broker-series ingestion |
| Server UTC offsets, London/NY DST transitions, trading breaks, holidays and early closes | Broker dated offset/holiday bulletins and historical session evidence; data steward cross-checks versioned civil-time transitions, ambiguous times and date coverage | 5.2 broker-calendar verification |
| History, seed origin, quote timestamps and same-close ordering | Data steward inventories all seven pairs plus conversion data, real/synthetic flags, gaps, precision, capture/replay provenance and common coverage | 5.3 empirical causal replay |
| Fee tiers, account conversion, swap, margin, tick/point, lot grid/limits, contract size, stops/freeze levels | Broker fee schedule, statements and contract snapshots; execution lead reconciles independent money examples | 5.5 broker sizing and daily-headroom verification |
| Quote/mark freshness, latency, permissible deviation, order/fill modes, SL/TP attachment, cancel/reduction semantics | Broker execution policy plus timestamped broker-specific observations and receipts; execution lead validates feasibility | 5.4 empirical admission timing; 5.5 risk tolerance; 5.6 protection/reconciliation |
| Rollover grace, clock/valuation tolerances, TP amendment bounds | Owner sets limits using operator clock/mark observations and broker latency/freeze evidence | 5.2 broker clock profile; 5.6 TP handling |
| Common split dates, matched controls, costs/stresses, primary inference and holdout custody | Research lead prepares signed pre-results manifest, owner approves and named custodian restricts access | First performance inspection, including exploratory event outcomes |
| Tester tick fidelity, costs and synchronized coverage | Validation lead compares agent reports, raw quote exports and broker deal/fee evidence | 5.7 execution-fidelity sign-off |
| News calendar | Data steward supplies point-in-time version and provenance if a separate experiment is proposed | News experiment only; A0 tags may be unknown |

## Handoff evidence inventory · 2026-12-02

The working tree supplies design records, research inputs and synthetic source fixtures. It supplies no dated broker specification, account selection, seven-symbol tick inventory, verified historical broker offset/session schedule, cost record, split manifest or sealed holdout. Use the dependency table above when evidence arrives. Synthetic calendar vectors verify conversion behavior only. Coverage dates for research cannot yet be frozen.

**Subsequent local synthetic scope, 2026-12-02.** Master §2 defaults and D04/D06–D09 are authorized for local synthetic work. D05 is approved separately. The owner will provide the broker profile. Apply the [decision log](DECISION_LOG.md) when interpreting the earlier proposal labels.
