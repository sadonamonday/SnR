# Phase 5.1 architecture for A0

**Review status** — Proposed. The sole strategy authority is the [Master Specification](../Strategy_V1_Master_Specification.md), §§1–12. This design describes one multi-currency EA on one chart and a dedicated account. A chart receives events for the coordinator. Every market-data read and broker request names its target symbol explicitly.

## Runtime and ownership

One CPortfolioEA owns an ordered array of CSymbolState, one calendar, one risk ledger, one execution service and one journal. Each symbol owns H4, H1 and M15 chronological series. H4 and H1 each own their own structure and zone book. M15 owns open-boundary snapshots, decisions and visits keyed by source zone/version. Stateless calculations take explicit immutable inputs. Only the coordinator admits entries. Only execution sends broker commands.

| Trigger | Work in priority order |
|---|---|
| OnInit | Identify account/run and single writer, load durable safety state, enumerate broker exposure, start safety scheduling, validate maps and calendars, preload histories and replay through last complete boundary. Keep entry disabled while recovering. |
| OnTick or OnTimer | Sample equity and clock, reconcile dirty broker state, service latches/overdue liquidation first, then advance each symbol and process eligible candidates. Timer covers quiet host chart and other pairs. Bound catch-up work per dispatch so exits receive service. |
| OnTradeTransaction | Capture identifying details, mark ledger dirty, check equity/protection promptly. Reconcile from orders, positions and deal history before further admission. Deduplicate deals and tolerate reordered or missing notifications. |
| OnDeinit | Stop timer, flush durable state and research output, release resources. Recovery must also work after an unclean stop. |

The design uses one serialized event loop. The broker can change state between calls. Re-read exposure, price and equity immediately before submission. A successful OrderSend return alone does not establish a fill. [OrderSend](https://www.mql5.com/en/docs/trading/ordersend) · [OnTradeTransaction](https://www.mql5.com/en/docs/event_handlers/ontradetransaction)

## One causal boundary

1. Read each series oldest first via CopyRates. Validate synchronization, count, monotonic times and a completed bar at or before the as-of boundary. Use actual broker series and verified trading sessions to distinguish holidays from missing data. Never fetch shift 1 today to answer yesterday's query. Track scheduled close even if the first subsequent tick is late.
2. For a common close T, retain the H1 geometry and prior visit features captured at the opening of the ending M15 candle. Stage ending-bar visit outcomes on the old versions before retirement, preserving the opening feature counts. Apply H4 then H1 closes through T, including origin-bar invalidation, expiry and pivot confirmation. Future bars and quotes cannot enter this state.
3. Evaluate the closed M15 candle using those opening records and the closing H4/H1 trend states. Rank qualifying frozen zones once. A selected zone that has changed version or retired fails. Censor visits interrupted by version changes. Commit completed visits after feature extraction. Freeze the next candle's opening snapshot after boundary updates.
4. Under proposed D04, poll each pair once per dispatch, freeze the observation vector, then rank equal-close actionable candidates within that batch. A silent pair never holds a slot. Reject on first observed gate failure, changed bid/ask at preflight, proven missed ticks or late send. Persist the reservation before submission and recheck the inclusive 60-second limit at the command boundary. The [before/after wording](PROPOSED_MASTER_WORDING.md) identifies the §5 change requiring owner acceptance.
5. Replay missed bars for analytical continuity. Suppress historical order submission and never fill from a recovered tick. If continuity cannot be proven, rebuild from a recorded causal origin with trading suppressed. Use actual receipt timestamps to distinguish timely decisions from catch-up.

For example, a zone first confirmed at 10:00 cannot qualify the 09:45–10:00 candle. It may qualify 10:00–10:15 if processed at its open. A 10:00 trend change can affect the earlier candle's closing decision. A merge at 10:00 invalidates a selected older version even if its old bounds would still qualify.

## Safety precedence

Account equity, peak latch, day latch, execution faults and overdue liquidation are independent state. Clearing a daily lock cannot clear a peak or protection fault. Block admissions on unknown risk, clock, ownership, recovery or broker status. Continue ticket-specific safety actions where ownership is established. One cancel/close intent per outstanding exposure, reconciled before retry. No session or spread filter applies to emergency exits.

## Review map

| Master sections | Design and verification |
|---|---|
| §§1–5 | [Decision register](DECISION_LOG.md), [signal and zone contracts](MODULE_SPECIFICATIONS.md), [state keys](DATA_STRUCTURES.md) |
| §§6–8 | [Execution and capital controls](MODULE_SPECIFICATIONS.md), [broker inputs](CONFIGURATION.md), [failure scenarios](TECHNICAL_RISKS.md) |
| §§9–12 | [Fixtures and validation gates](TESTING_PLAN.md), [delivery order](IMPLEMENTATION_ROADMAP.md), [approval status](PROGRESS.md) |

The [project layout](PROJECT_STRUCTURE.md) separates the future terminal tree from research inputs and generated run evidence.

## Synthetic seven-pair dispatch

The replay coordinator accepts closed bars into one frame set per canonical pair, calculates local-calendar eligibility at the close and the simulated send, and ranks one sealed poll. Before dispatch, it writes a manifest-bound record containing every pair's quote and receipt timestamps, quote and preflight prices, result and consumed close. The portfolio writes an independent intent record before invoking its synthetic entry port. A crash after consuming the batch but before dispatch can suppress an entry. Recovery replays reservations and consumed closes without sending the entry again. Separate risk observations and owned transaction reconciliation must continue during entry blocks.

DST timer exception (Master §8): Clock.SnrTransitionBounds and TesterFeed.ClosedBetween gate safety-only monotonic time in Pump for documented closed-day one-hour gaps/folds; strict market timestamps and entry conversion remain unchanged. DstRunner covers 2023/2024 transitions.

Research inputs (2026-12-06): tester OnInit validates five values; optional module arguments retain historical defaults for existing callers. Per-feed alignment/cutoff state remains independent; sizing and actual-fill TP reconciliation receive the same reward multiple. Risk limits and quote-order guards unchanged.
