# Project instructions

Read [the Master Specification](Strategy_V1_Master_Specification.md) first. It defines A0 and identifies which policies still need owner approval. Read [progress](docs/PROGRESS.md) and the [decision log](docs/DECISION_LOG.md) before changing anything. Preserve Reserch.md and audit.md as historical inputs. Their pseudocode, recommendations and study statistics do not amend A0.

The owner's [2026-12-02 handoff](docs/OWNER_HANDOFF.md) authorizes local development, MetaEditor compilation, isolated MT5 tests and progression through verified milestones. Consult the [roadmap](docs/IMPLEMENTATION_ROADMAP.md) and [known issues](docs/KNOWN_ISSUES.md) before resuming. Resolve ordinary engineering decisions, run regression checks and record actual evidence. Historical backtests and predefined experiments require the data, cost and validation freeze first.

Obtain explicit owner decisions for material strategy, risk and validation policy changes, instrument scope, broker/account selection, financial exposure, purchases, demo/live trading, deployment and capital-breaker resets. Record decisions and their scope in the decision log. Complete independent eligible work and group outstanding owner decisions.

- Keep one portfolio coordinator, independent symbol/timeframe state and one broker command path. Use native MQL5, simple structs and concrete modules. Do not introduce shared mutable signal state or dependencies without a documented need.
- Use chronological closed bid bars, confirmed pivot availability and frozen zone versions. Keep decision time, receipt time and execution price distinct. Test a truncated replay against the same prefix of a longer replay.
- Preserve the fixed symbol order, reason-coded decisions and daily lineage locks. Never retry an ambiguous entry. Reserve risk before sending. Keep owned-exposure reconciliation and liquidation running when entry is disabled.
- Keep the dedicated account, ownership checks, 0.5% equity sizing ceiling and emergency latches intact. Never round lots up, widen a stop for acceptance, or clear a peak latch on restart.
- Raise conflicting or missing rules in DECISION_LOG before implementing a discretionary interpretation. Keep experiment IDs, configurations and results separate. No scoring, role reversal, pending entries, news filter or managed exits in A0.
- For changes, identify the Master section and affected fixtures, update the corresponding design and progress documents, and report actual verification. Preserve input provenance and failed research runs. No performance claims without the specified evidence.

## Lean MVP policy · 2026-12-04

Finish the tester baseline in bounded tasks. Read relevant files only, reuse passing components, test modified paths, then run one consolidated regression on a frozen source tree. Keep progress concise. Defer production recovery enhancements, additional models, optimization and advanced validation. Preserve causal signals, price/cost fidelity, ownership, protection, portfolio caps, duplicate suppression and mandatory closure. Stop at first-backtest readiness or a material blocker. No demo/live deployment.
