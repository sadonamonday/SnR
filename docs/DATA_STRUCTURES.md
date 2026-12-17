# Data and research contracts

Use native structs, enums and owning arrays in MQL5 headers. Pass large snapshots by const reference. Keep IDs independent of chart shifts, array positions and wall-clock processing order. In persistent files serialize field-by-field with schema version and explicit lengths. Use integer tickets losslessly, millisecond quote times, datetime bar times, double price/lots/account money, and an explicit validity flag for unavailable fields.

| Record and primary key | Essential payload and lifetime |
|---|---|
| RunManifest / run ID | Strategy/source/build hash, full resolved inputs/hash, broker/account currency/mode, universe order and mappings, magic, input file hashes, tester mode, coverage, fold dates, warmup origin, calendar versions, experiment ID. Immutable. |
| SymbolState / canonical pair | Broker symbol, base/profit currencies, live constraints, H4/H1/M15 frame states, tick cursor (millisecond and occurrence within timestamp), availability and last decision key. |
| FrameState / pair + frame | Closed bar ring (time/OHLC), monotonic origin-bar sequence, previous close, ATR seed/state, last processed close, confirmed pivot lists, origin zone book. M15 carries snapshot and visit cursors. |
| Pivot / pair + frame + pivot time + high/low | Price, confirm time/sequence, confirmation ATR, consumption disposition. Availability begins at confirmation. |
| ZoneVersion / lineage + version | Stable lineage from founding pivot, immutable creation time, type, bounds/midpoint, constituent IDs, latest confirmation sequence, valid-from/until, retirement reason, version-specific counters. Deterministic total order on IDs. |
| Visit / zone version + visit start | Prior close, approach side, start/end, age in origin bars, dwell, extreme excursions, pierce flag, exit side/outcome, censor reason and available-at. Preserve retired history. |
| OpeningSnapshot / pair + M15 open | Eligible source IDs, versions/bounds, previously completed counts and recency, constituent count and H4 context as of capture. Immutable. |
| Decision / run + pair + scheduled M15 close | Snapshot key, signal and prior OHLC, trend pivot evidence, decision ATR, as-of and receipt times, ranked winner, session/news tags, all gate results available, first blocking reason and missing-field flags. |
| Intent / decision key | Side, lineage, NY trading-day key, planned entry/SL/TP, requested lots, initial and residual money risk, buckets, magic, intent status, broker request/order IDs and deadlines. One admission per decision. |
| Exposure / broker position identifier | Current ticket(s), deal IDs, filled lots/VWAP, confirmed protection, remaining volume, initial risk allocated to executed lots, fees and conversion, executable MFE/MAE, aggregate P&L and exit reason. Distinguish broker position identifier from ticket. |
| SafetyState / account + strategy instance | Authorized start, peak and observation time, day key/reference/observation time, latches and causes, lineage locks, unresolved intents, owned inventory, per-symbol flatten deadlines and recovery status. |
| EquityObservation / run + sequence | Observed time, equity/balance, reference/peak, remaining downside, portfolio and directional initial risk, slots, latches, drift, external cash flows and missing marks. |

## Command and recovery state

Reservation → send attempted → unresolved or broker working → part filled or filled → managed → closing → flat. A proven zero-fill rejection/cancellation releases the slot. A late fill after a cancel request still creates exposure and locks the lineage. Keep a single logical slot while both fill and residual exist. Terminal outcomes require broker evidence. Unknown outcomes retain reservation and prevent duplicate commands.

Flush intent before sending. On restart use the last complete checksummed checkpoint generation plus valid journal records after its sequence. Retain the previous checkpoint until the new generation verifies. Detect torn tails, gaps and account/profile mismatch. Re-query orders, positions and deal history across a checkpoint overlap, upsert by broker identity, rerun risk/protection and reconstruct locks from executed deals. A crash between intent and send is indistinguishable from a lost response until reconciled. Never convert uncertainty to a fresh entry. A missing peak cannot be inferred from balance history. Rebuild bars from the same replay origin if checkpoints are incompatible, and recover monetary controls separately.

## Outputs

Write run-local, versioned UTF-8 tables for manifest, pivots, zone transitions/constituents, visits, decisions, requests/deals, equity and faults. Every row carries run ID, sequence and event/observation timestamps with time basis. Join by the keys above. Record spread, requested/filled price and slippage with units, response codes, retry counts and actual costs. Gross price R measures signed price change over initial price risk. Net R divides signed account-currency realized P&L including fees by initial planned money risk of executed volume. Preserve original sizing inputs for this denominator after reconciliation. Mark MFE/MAE at liquidation Bid for longs and Ask for shorts from fill to close. Flag incomplete quote coverage. Log signal-only opportunities even when admission fails. Keep research exports rebuildable from run evidence and separate from safety checkpoints.

## R1 evidence fields · pending approval

| Record | Additional fields and invariant |
|---|---|
| RunManifest / dispatch | R1 policy revision, hash of seed/origin and predecessor bar per frame, timezone/schedule versions, observation precision, timer/poll sequence. Store sealed batch ID, per-pair read cursor, receipt sequence, broker tick time, mapped receipt/send times, original and preflight bid/ask, missing-tick and exact-close evidence. Preserve silent members of the poll vector. |
| ZoneVersion / visit | Founding pivot key and effective sequence, old-version ending outcome, counts at opening vs after closing, censor flag and successor ID. Preserve inherited locks independently of version counters. |
| SafetyState | Persist expected and observed 17:00 instant, snapshot lag/quality and reason, verified absolute admission/flatten deadlines, first overdue event, actual flat time and outstanding terminal confirmations. Distinguish cash-flow quarantine, missing peak, peak/day latches and owner reset authorization. |
| Intent / exposure | Write immutable original planned loss per lot, quantity and fingerprint before send. Store residual quantity/risk, filled basis, volume-weighted fill, actual SL, provisional/required/confirmed TP, first mismatch receipt, absolute amendment deadline, attempt count, pending request ID and broker evidence per deal. Crash recovery preserves the timer and unresolved attempts. |
| EquityObservation / research | Store synchronized per-symbol quotes, conversion and exposure events, candidate opportunities including those suppressed by peak latch (counterfactual stream), realized costs and mark-to-market equity intraday. Tag gaps. Preserve full within-day order and NY trading-day key for block resampling. |
