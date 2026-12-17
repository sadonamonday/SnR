# Technical risks and review evidence

| Failure mode | Consequence | Design response and release evidence |
|---|---|---|
| HTF shift or availability mapped using the current chart | A later trend or expanded zone leaks into an earlier signal | Separate availability time from pivot time, hold immutable opening version and closing bias. Pass U01/U03/U06. |
| Finite warmup misses long-lived merged lineages | IDs, prior visits or locks differ between splits/restarts | Fix causal replay origin, retain constituents/checkpoints and compare with extended replay. 250 bars is a minimum for numerical warmup. |
| Higher-timeframe close missing at boundary | Old bias accepted as current or future geometry admitted | Track expected vs received bars per symbol/timeframe, classify gaps by session evidence, suppress unverifiable decisions. |
| Multi-symbol tick arrivals, coalesced events or long callbacks | First quote missed, order priority changes, intrabar equity low invisible | Timestamp observations, bound event work, audit tick cursor/latency, test D04. Peak is maximum observed equity. Historical quotes cannot recreate missed live orders. |
| Broker DST, ambiguous timestamps or holiday closures | Session drift and missed liquidation | Version historical offset transitions and dated session exceptions. Persist absolute liquidation deadline and test both DST mismatch weeks. Missing coverage blocks validation. |
| Terminal outage, closed market or price gap | Planned stop loss exceeded or overnight carry | Attach server protection, detect overdue exposure on reconnect, cancel/close/reconcile until flat. Record incidents for validation review. No software guarantee of a maximum realized loss. |
| Foreign or mixed net position | Closing by symbol could liquidate another strategy | Dedicated account, magic/ticket/deal reconciliation, quarantine ambiguous inventory. Prove ticket-specific exits on both account modes. |
| Nonlinear costs, quote currency conversion or lot rounding | Understated initial risk or spread counted twice | Cost in account currency, outward SL and downward lots, exact-volume check and independently calculated fixtures. Obtain broker facts before execution tests. |
| Broker accepts request before fill, multiple callbacks or late deal | Duplicate exposure, lost lock or released reserve | Durable intent, unique deal IDs, residual accounting, broker reconciliation. Inject crash and cancellation/fill races. |
| Stops/freeze restrictions, adverse fill or unsupported partial reduction | Missing protection, wrong TP or cap breach | Preflight and verify broker state, never widen SL. Reduce legally or close, latch unresolved protection fault. Resolve D07 on blocked target amendment. |
| Lost peak, cash flow or delayed day reset | Restart quietly restores capacity after a breach | Persist references/latches, check run identity, retain prior checkpoint, reconcile overdue inventory. Fail closed on unknown peak/day. |
| Journal failure, two instances or tester pass collision | Risk admitted twice or recovery evidence corrupted | Enforce one coordinator per dedicated account, exclusive local state ownership and agent-local run namespaces. Account exclusivity across terminals requires operational control. Test competing startup and torn writes. |
| Tester synthetic intervals, fill assumptions or correlated pair observations | Optimistic execution or inflated statistical certainty | Audit coverage/costs, compare opportunity/fill streams, resample synchronized portfolio blocks, disclose unsupported broker behavior and verify with demo. |
| Scope drift from research proposals or repeated holdout selection | A0 evidence becomes uninterpretable | A0 profile identity, immutable manifests, versioned variants, predeclared search and one final holdout. |

**Review priority.** Resolve capital policy and architecture scope with the owner first. Then settle boundary ordering and session semantics before freezing fixtures. Historical broker time, closed-market behavior and account-currency execution costs are the most consequential external dependencies. See [decision owners and deadlines](DECISION_LOG.md) and [planned tests](TESTING_PLAN.md).

## R1 review conditions

- **Admission order and reproducibility (D04).** A timer's poll sequence can change which symbol gets the last slot. Compare sealed observation batches in A1–A3; price histories without receipt evidence cannot establish live priority.
- **Boundary history (D05).** Classifying an ending exit after retirement loses observed outcomes. Rebuilding a long-lived zone from a short ATR window changes its founding key. A4 checks old and new versions separately.
- **Unobserved clock or capital state (D06/D08).** A later account balance can hide an overnight breach, high-water mark or transfer. Preserve chronology, quarantine and require the evidence in A5 before admission. Unknown marks cannot establish safety.
- **Temporary target and unknown broker status (D07/D09).** A bounded provisional target can execute before amendment. Record the actual fill/exit and fees even during cancel or close. A6/A7 test expiry, residual risk and post-restart reservation. Numerical time bounds await evidence.
- **Intraday path loss (D02/D03).** End-of-day marks and equity paths truncated after a breaker understate risk. Retain the synchronized underlying opportunities, executable marks, costs and intraday sequence for both stress paths. Missing evidence makes the estimate inconclusive.

## Foundation recovery and verification · Master §§7, 8, 11

Readback after flush, exclusive access and an intact chain of sequence numbers establish recoverability for the stream presented to the reader. A clean truncation at a complete checkpoint or event looks like a shorter valid history. Before using this ledger for account safety, establish an independent trusted high-water mark and reconcile broker evidence, particularly for peaks and ambiguous sends. An injected short write and lost acknowledgement exercise specific software failure paths. Sudden power loss on the target storage requires separate evidence.
