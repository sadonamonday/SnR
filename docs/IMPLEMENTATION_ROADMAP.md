# Implementation sequence

| Stage | Build or review | Exit evidence |
|---|---|---|
| 5.1 · reviewed | Review architecture, source dispositions, proposed defaults and open decisions. | Owner records approved revision and scope in decision log. Stop here pending review. |
| 5.2 · foundations | Define records, manifest validation, clock conversion, journal and fixture runner. Inventory broker history/calendar in parallel with engineering once approved. | Invalid profile fails closed, dated conversion fixtures pass, manifest reproduces inputs, journal survives torn write. |
| 5.3 · causal data | Build multi-symbol bar ingestion, warmup, Wilder ATR and structure. Add zone lifecycle, visits and boundary snapshots. | Prefix-invariance, collision, warmup and restart fixtures match event by event. |
| 5.4 · signal-only | Implement A0 predicates, tie breaks, scheduling and opportunity logging without broker submission. | One decision per symbol/close, causal feature exports and expected rejection reasons on mirrored examples. |
| 5.5 · capital controls | Add broker price/lot planning, reservation ledger, currency buckets, equity guards, day rollover and flatten intents. | Independent calculations agree, cap/ownership fixtures pass, latches persist under crash injection. |
| 5.6 · execution | Wire native requests, attached protection, transaction reconciliation, partial fill and forced reduction/closure. Exercise failure paths in harness then dedicated tester/demo environment as authorized. | No duplicate sends, verified protection or emergency close, no foreign closures, restart traces reconcile. |
| 5.7 · integrated tester | Run seven symbols as one portfolio. Validate data, timing, spread, commission, slippage and journal parity. | Reproducible run manifest and evidence for every row of integration plan. Separate integrity failures from strategy performance. |
| Research validation | Freeze dates/gates, run causal zone study, chronological A0 development, then declared experiments and walk-forward selection. Freeze one candidate before final holdout. | Complete opportunity log, all attempted variants, uncertainty and stress reports, one untouched holdout. |
| Operational review | If gates justify continuation, run frozen demo candidate and investigate execution discrepancies. | At least three months and 50 trades, sufficient evidence and explicit owner deployment decision. |

Each stage depends on the preceding evidence. Resolve open decisions by their individual milestone in [the register](DECISION_LOG.md). Exact broker inputs and research dates can be acquired while deterministic fixtures are built. No calendar dates or expected returns are assumed.

## P51-R1 authorization boundary

The [signed D01 disposition](OWNER_SIGN_OFF.md) released only generic Phase 5.2 foundations on 2026-12-02. Scope: records, manifest/configuration validation, time-conversion primitives, durable journal and deterministic fixture-runner scaffolding. An accepted policy is a design decision. It does not grant authority to implement later-stage signal, risk, execution or research behavior. Stop for separate authorization before 5.3 or any broker connection, compilation, backtest, demo or deployment. All exit evidence listed above is prospective. Use the [dependency register](CONFIGURATION.md) to distinguish generic foundation work from broker-dependent verification.

## Current sequence under the 2026-12-02 owner handoff

The handoff supersedes the milestone authorization paragraph above. The engineering dependencies and exit evidence still apply. Use the following phase numbers in new reports. Older configuration and fixture references use the original stage numbers.

| Handoff phase | Corresponding work packages above | Entry dependency |
|---|---|---|
| 5.2.1 foundation verification | Native compile, synthetic configuration, clock and journal fixtures | Generic foundation source |
| 5.3 analytical engines | Original 5.3 causal data and 5.4 signal-only | Foundation acceptance and relevant D05 decisions for boundary-sensitive outputs |
| 5.4 risk and execution | Original 5.5 capital controls and 5.6 execution | Verified inputs and applicable capital/execution policy |
| 5.5 integration | Original 5.7 integrated tester | Accepted component fixtures and single coordinator |
| 6 research validation | Research validation | Broker evidence and signed pre-results freeze |
| 7 deployment readiness | Operational review | Validation outcome and owner authorization for any demo or deployment |
