# Decision log · Phase 5.1 review

The Master §§1–2 distinguish owner-confirmed constraints from proposed defaults. Architecture proposals below await review. Record approval date, owner, affected Master section, chosen rule, justification and fixture before closing any open item.

## Baseline dispositions

| Origin | Disposition in the proposed design |
|---|---|
| Research modules 1–4 and audit 8.1 | Keep confirmed pivots, ATR zones and strict closed-bar alignment. Log visits, age and overlap. Scoring, exponential decay, mandatory confluence, shortened H4 horizon and trend persistence remain independent hypotheses. |
| Research module 5 and audit 8.2 | Use A0 ordinary rejection and market order. Piercing/reclaim, pending stop entries, range setups, role reversal and candlestick patterns have separate experiment IDs under §9. |
| Research module 6 and audit 8.3 | Follow §§6–8 for 2R exit, risk buckets, NY closure and persistent peak breaker. Split/trailing exits, correlations and news filtering have no baseline command path. |
| Research module 7 and audit 8.4 | Use §10 dependence-aware portfolio validation and untouched holdout. Universal per-pair sample floors and hard WFE threshold were rejected. Report uncertainty and all attempted variants. |
| Engineering proposal | One chart coordinator, concrete modules, deterministic replay, write-ahead reservations and broker reconciliation. Current deliverables are design only. |

## Owner decision register · P51-R1 · status at issue (see signed disposition below)

| Finding / decision | Master | Revised document | Acceptance example (unexecuted) | Remaining owner choice |
|---|---|---|---|---|
| D01 · authorization | §§1–2, 12 | [Sign-off](OWNER_SIGN_OFF.md) | Signed revision and named permitted milestone | Review 0.50 ATR, 10% persistent breaker and provisional policy. Specify accepted items and scope. |
| D02 · broker evidence | §§6–8, 12 | [Configuration](CONFIGURATION.md) | A5/A7 and independent size/fee reconciliation require dated evidence | Designate broker/account, evidence leads and operational tolerances. |
| D03 · validation custody | §§9–12 | [Testing plan](TESTING_PLAN.md) | Intraday 10.1% crossing despite recovered close | Choose dataset, dates, primary procedure/block length, search correction, gates and holdout custodian before results. |
| D04 · admission contention | §5 | [Module contracts](MODULE_SPECIFICATIONS.md) | A1–A3: GBP first across batches, EUR first within a common batch, replay-only tick suppressed | Accept observed-batch priority and strict preflight price-change rejection as proposed Master change, or revise. |
| D05 · shared boundary | §§3–5 | [Module contracts](MODULE_SPECIFICATIONS.md) | A4: S/v2 → S/v3, old counts 3/3, new 0/0; 290-bar lineage remains S/v4 | Accept seed/origin, visit ordering, inclusive overlap, expiry precedence and ID rules. |
| D06 · cutoff | §8 | [Module contracts](MODULE_SPECIFICATIONS.md) | A5: 13:30 admission cutoff and 13:45 flatten | Accept formula and dated calendar evidence requirement. |
| D07 · protection | §6 | [Module contracts](MODULE_SPECIFICATIONS.md) | A6: missing SL closes immediately, verified bracket allows bounded TP repair | Approve two attempts total, five seconds and expiry action subject to broker evidence. |
| D08 · recovery | §§7–8 | [Module contracts](MODULE_SPECIFICATIONS.md) | A5: late Friday restart, Sunday reference, Monday eligibility conditional | Approve reliable-snapshot criteria, 60-second grace, cash-flow quarantine and named reset authority. |
| D09 · fill ledger | §§5–7, 11 | [Data contracts](DATA_STRUCTURES.md), [module contracts](MODULE_SPECIFICATIONS.md) | A7: cancel race, USD 52 breach, USD 39 remaining, net 1.5591R | Approve residual, VWAP, forced reduction accounting, denominator and quarantine evidence. |

Record owner, signature date, accepted IDs/wording, any exceptions, evidence still due and milestone scope on the [review form](OWNER_SIGN_OFF.md). Until then the [Master](../Strategy_V1_Master_Specification.md) governs and every R1 policy is proposed. The [proposed Master comparison](PROPOSED_MASTER_WORDING.md) is a separate document.

## Signed disposition · 2026-12-02 09:26 SAST

bb.kumalo approved D01 for generic Phase 5.2 foundations only against the exact verified P51-R1 ZIP. [Editable signed record](OWNER_SIGN_OFF.md). D02–D09, revised risk settings and validation policy remain pending. Capital resets require the EA owner. No reset was requested. The original review table above describes the decision requests at issue.

**D05 follow-up due before 5.3 analytical fixtures.** Use the corrected post-seed indices 20, 110, 200, 290 and observation 310 in the [worked example](MODULE_SPECIFICATIONS.md). Confirm those indices in the future fixture specification. The 90-bar merge intervals, 290-bar lineage age, latest age 20 and S/v4 expectation are unchanged. This editorial correction does not adopt D05.

## Owner handoff · 2026-12-02 SAST

The EA owner extended local development and verification authority in the [master project handoff](OWNER_HANDOFF.md), SHA-256 9B98524508C950D95D742EF709928A450BC91A051817513F0087D04C545C6FB7. This is a subsequent instruction. The 09:26 signature and its exact review scope remain historical evidence. Local compilation, isolated synthetic MT5 execution, defect correction, approved-rule implementation and progression after acceptance are authorized. Historical testing requires the pre-results evidence freeze. Explicit permission is still required for broker/account choice, purchases, material policy, demo/live use, deployment and capital resets.

| Decision | Engineering disposition under the handoff | Outstanding owner scope |
|---|---|---|
| D01 | Advance verified local milestones using the handoff roadmap. | Revised stop buffer, peak threshold and proposed portfolio risk limits require explicit acceptance. |
| D02/D03 | Inventory dated evidence and prepare the pre-results freeze without inspecting returns. | Select broker/account and approve material gates and holdout custody before performance access. |
| D04 | Persist dispatch, quote, receipt and preflight timestamps separately. | Batch priority and rejection on any repricing affect which trades enter. |
| D05 | Use stable identities, origin-indexed replay and corrected A4 fixture indices. | Accept proposed shared-boundary ordering, seed and touching-zone semantics before adopting them where they affect signals. |
| D06/D08 | Preserve dated deadlines, incident history and latch state across restart. | Confirm earlier entry cutoff, reliable day-reference tolerance and external-flow recovery policy. |
| D07/D09 | Deduplicate broker deals, keep unresolved reservations, reconcile on restart and preserve actual fees. | Confirm amendment/forced-close limits, residual revaluation and reduction/reporting policy against broker evidence. |

This entry records no authorization for material R1 policy changes. Project owner is the sole capital-reset authority.

### Subsequent D05 decision · 2026-12-02 SAST

The EA owner answered “Approve D05 as written” to the handoff question identifying the ATR seed, shared-close ordering and touching-zone rules in PROPOSED_MASTER_WORDING.md. Adopt the D05 rows for Master §§3–5 as a separately approved amendment: fixed causal origin and predecessor close, first 14 valid true ranges averaged for the Wilder seed, full replay or equivalent checkpoint, ending-bar visits on opening versions, H4 then H1 invalidation/expiry/pivots, inclusive overlap, ranking on opening geometry with closing trends, rejection of a changed winner and new-version counters starting at zero. Use the corresponding A4 examples and corrected indices in TESTING_PLAN.md. This decision applies to D05 only.

### Synthetic A0 scope · subsequent owner decision 2026-12-02 SAST

The owner selected “Approve §2 A0 defaults and D04/D06–D09 as written for local synthetic work” and “I will provide a broker profile.” Use the exact Master §2 settings and corresponding P51-R1 policy text in isolated synthetic fixtures. D05 already has separate approval. D02 remains open for the actual broker/server/account profile. D03 validation thresholds, datasets, splits and custody remain pending. This scope excludes historical performance evaluation without prerequisites, demo/live use, deployment and breaker reset.

## 2026-12-03 · remaining owner evidence

The owner will supply a broker profile (D02). For the inventory, identify the broker and server, account mode and currency, canonical symbol mappings and dated sources for contract/volume grids, commissions, execution restrictions, historical UTC offsets, holidays/early closures and real tick coverage. No login secret is needed for review. The proposed primary D03 procedure in [the testing plan](TESTING_PLAN.md) remains unsigned. Freeze dates, thresholds, candidate set and holdout custody only after coverage is established and before results are viewed.

## 2026-12-04 · lean MVP and broker selection

The owner designated XMGlobal-MT5 2, demo, ZAR for first-test preparation. The local MT5 data directory contains this server and cached directories for all seven baseline pairs and USDZAR. Cache presence does not establish historical coverage, dated costs or account login state. The owner requested a tester EA and one frozen regression; performance testing and deployment were not requested in this handoff.

The owner subsequently approved Master §2 and the exact D04/D06–D09 rules for the first historical Strategy Tester run on XMGlobal-MT5 2 in ZAR only. D05 was already approved. This does not authorize optimization, deployment, demo/live orders or a capital reset.

## 2026-12-05 · exploratory tester authorization

Owner explicitly authorized a Strategy Tester-only exploratory mode using documented provisional GMT+2/+3 conventions, predefined holiday exclusions and conservative early-close buffers. This supersedes the calendar blocker only for exploratory diagnostics; it does not approve broker evidence, strict validation, account trading, optimization or deployment. Calendar policy v1 and exact inputs are recorded in results/exploratory/README.md. No strategy or risk parameters changed.

## 2026-12-06 � owner-authorized tester research inputs
Owner authorized configurable reward multiple, spread/stop ratio, ATR buffer, H4/H1 alignment and final entry cutoff, preserving A0 defaults and risk protections. Modes exposed: strict H4+H1, H1-only, H4-only; both timeframes still require warmup. Cutoff is NY civil minutes (0�1005), constrained by broker cutoff and mandatory flatten; NY entry window ends at the configured cutoff. All operation remains Strategy Tester-only. No historical run or optimization authorized for this task.

## 2026-12-06 · Phase 6.3 entry-study authorization
Owner suspended portfolio backtests/optimization and authorized a read-only causal entry exporter plus 1h/2h/4h/EOD returns on 2023–2024. Primary horizon 2h; no matched controls yet. Study protocol lives under results/entry-edge-study/protocol.json. Native A0 modules are copied unchanged; no portfolio/fill-dependent locks are applied to the analytical candidate population. Warmup stays within 2023 and is excluded from event scoring.

## 2026-12-10 - extended exploratory calendar
Owner authorized calendar coverage from 2023 through 10 December 2026 (date explicitly clarified), with manual tests only. Extended the existing provisional policy and bar timestamp inventory; no return analysis, EA changes or test execution. This does not establish verified historical broker sessions.

## 2026-12-13 · A1 Phase 1
Owner authorized isolated read-only S0–S3 structure and regime diagnostics on seven 2023–2024 pairs only. The pre-outcome protocol in results/A1/phase-1-structure-regime/protocol.md defines the proposed research classifications and evaluation conventions. A0 and its policy approvals are unchanged.

## 2026-12-13 · A1 Phase 2
Owner authorized isolated read-only L0–L3 level and contact research on 2023–2024 development inputs. Research-only rules, including contact-time symmetric barriers, frozen controls and censoring, are recorded in results/A1/phase-2-support-resistance/methodology.md. Scope ends at Phase 2.

## 2026-12-13 · A1 implementation Part 1

Owner authorized a separate A1 foundation, the fixed universe and limits in docs/A1/strategy-spec.md, a native compile and targeted checks. Existing A0 sources and evidence remain immutable. Selector alternatives reserve configuration values only. Activation rules, arbitration and management behavior await subsequent specifications. Scope ends at Part 1.

## 2026-12-13 · A1 implementation Part 2

Owner specified the A1 per-bar EMA slope and priority regime classifier. S1 and OLS directions remain independent measurements. Phase 1 initialization, frozen candidate thresholds, extreme-bar timestamps and 100-bar retention carry forward. H4 labels are contextual. No changes to benchmark policy or risk limits.

## 2026-12-14 · A1 implementation Part 3

Owner authorized L0–L3 analytical levels, default L1 with L3 context, and separate M15 break tracking. Phase 2 supplies session completeness, unchanged rolling extreme suppression, swing seeding and visit conventions. The Part 3 four-versus-eight TR ratio and 16-bar/cutoff/wrong-edge expiry supersede the research diagnostics. A0 retains authority over L0 validity. For A1-native levels a qualifying break removes the active version. Keep a single pending record per version, with its creation bar excluded and expiry after the sixteenth subsequent close. Retest qualification remains pending.

## 2026-12-14 · A1 implementation Part 4

Owner authorized P1–P6 analytical recognition only (Master §§3, 9, 11). For unspecified observational details use first intersection of the half-ATR A band after B for a developing P1, retain its detection ATR, and use the explicit four-bar minimum for P1. Fit flags to alternating consolidation swings by least squares, measure pullback from observed post-endpoint extremes, and treat a close through the opposite line as invalidation. Record a retest as the first later range touching the projected breakout line. Four M15 bars equal one H1 bar for P6. These conventions define diagnostics only. Entry qualification and risk policy are outside Part 4.

## 2026-12-14 · A1 implementation Part 5

Owner authorized three independent setup families, setup-specific H1 regime filtering by default, optional pattern gates, market/stop confirmation and deterministic arbitration. Setup B uses the pre-break M15 ATR and last H1 state available at the breakout open. It can qualify on bars 1–16 inclusive, with strict cutoff. Part 3 diagnostic breaks retain their own current-bar ATR. Use the selected source only, with the Master nearest-centre, oldest, ID tie break within a family. A/B anchor their daily structural key to the originating zone lineage, C to its confirmed impulse. Include the trigger bar in the observed pullback, and retain distinct overlapping impulses. P1 developing tests are active observations. Apply the existing per-symbol and portfolio admission protections before any broker handoff. Part 5 supplies priced intents and cancellation state. Protective prices, executable volume and final broker submission require execution terms.

## 2026-12-14 · A1 implementation Part 6

Owner authorizes A1 structural stops, three target modes and M0–M3 under the existing tester safeguards. The A1 short stop adds the frozen ATR buffer only. Use centre-to-centre breakout height projected from the broken centre, with the origin-side opposite zone frozen from the breakout opening snapshot. Measure structural proceeds and risk net of configured incremental costs. Target mode supplies the admission geometry and M0 exit. M1 replaces the exit with its configured final R, M2 and M3 omit broker TP. A non-exact 50/50 broker split falls back to M0 before sending. Use the actual fill for break-even unless separately evidenced remaining charges exist. Keep the existing XMGlobal-MT5 2 ZAR tester restriction. No performance run, demo/live exposure or latch reset authorized.

Part 6 recovery retains the existing tester sandbox journal and never recreates an existing run. A matching checkpoint restores the risk book and ownership for liquidation only. The adapter cannot safely resume admissions without reconstructing the full daily lock history. Keep simulations disabled by default. Reversal-only measured targets fail configuration validation. Mixed setup configurations reject measured reversal intents without promoting a suppressed setup.

## 2026-12-14 · A1 implementation Part 7

Owner requests compact tester CSV and offline diagnostics. Keep the independent safety checkpoint unchanged. Record complete candidates once with the first admission verdict, then use correlated lifecycle events for asynchronous outcomes. Use actual tester deal identifiers for reconciliation. Restrict excursion replay to the observed open interval, excluding ambiguous exit-millisecond ticks. Flag samples under 30 as descriptive. No strategy or capital policy change.

## 2026-12-14 - A1 Part 8

Owner authorizes integration, six controlled presets and a short isolated tester check within development dates. Retain the A0 exploratory clock, common exclusions, costs, 5000 ms freshness and 20 point deviation. Restrict orders to the designated hedging tester. Keep the historical warmup schedule in the manual profile. Use a separately named smoke schedule with earlier warmup rows removed to keep this check within 2023-24. Keep risk recovery per tester run ID and save research CSVs separately under Common Files. No full test, parameter search, deployment or latch reset.

## 2026-12-17 · A1 tester infrastructure

Owner requests independent tester state, explicit restart, scheduled warmup, capital and research evidence, exit-inclusive excursions and fixed experiments 00–04. New A1 checkpoints use Common Files after observed agent storage loss. Retain the 251-bar admission gate and original 2023 schedule. No capital reset, strategy or A0 policy change.

## 2026-12-17 A1 0.10 audit authorization (Master 3, 5-7, 10-11)
Owner requests five scoped fixes and one exploratory 2023-24 A1-00 pass, forward off, fresh ID, tester-only peak observation enabled. Preserve A0, costs, parameters, other controls and holdout. No normal-protection comparison run or latch reset.

A1 0.10 evidence limitation. MT5 applied 1:100 despite the requested 1000 setting. Its temporary terminal automatically downloaded later history despite proxy configuration. No holdout evaluation, protected comparison, rerun, leverage policy change or deployment authorized by this evidence.

## 2026-12-18 A1 0.11 audit · Master §§3–8, 10–11

Owner authorizes reconciling 0.10 against all 13 [audit rules](A1/strategy-spec.md), including renamed inputs, the tester-only non-latching peak observation and a single 2023–24 A1-00 pass. Freeze existing preset, calendar, costs and thresholds. Use a fresh ID, peak observation on, no optimization, forward split, later market data or post-result changes. No A0 policy change, deployment or reset.
