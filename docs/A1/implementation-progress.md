# A1 implementation progress

## 2026-12-13 · Part 1 complete

Added the configuration-only SnR_A1 EA, typed inputs, cross-field validation, structured init/config events and a native configuration fixture. Defaults leave all detectors disabled. Scope and integration boundaries are in [the specification](strategy-spec.md) and [input reference](input-reference.md).

| Target | Native verification |
|---|---|
| SnR_A1.mq5 | [MetaEditor build](../evidence/SnR_A1-Part1-build.log), 0 errors and 0 warnings |
| A1FoundationRunner | [20 passes](../evidence/A1FoundationRunner-20261213-215536-864-runtime.log), including all eight setup masks, alternate selectors, invalid combinations, numeric boundaries and tester/optimizer guards |
| Existing RiskRunner | [30 passes](../evidence/RiskRunner-20261213-215611-955-runtime.log), including reservations, portfolio and currency caps, daily equity floor and peak-latch recovery |

Both fixture builds had 0 errors and 0 warnings. Build logs and source manifests accompany the runtime logs. Checks used synthetic script inputs. The EA was compiled only. Order routing and replay integration remain pending later parts. No portfolio backtest or optimisation ran.

## 2026-12-13 · Part 2 complete

Implemented independent streaming H4/H1 analytical frames, S1 swings, measurements and the specified regime priority (Master §§3, 8, 11). The A1 entry point consumes the existing scheduled closed-bar reader and dated clock map. An explicit profile enables analytical journal output. Order handling remains disabled.

[EA compile](../evidence/SnR_A1-Part2-build.log) and [fixture compile](../evidence/A1ContextRunner-20261213-220849-852-build.log) each finished with 0 errors and 0 warnings. [All 25 native checks passed](../evidence/A1ContextRunner-20261213-220849-852-runtime.log). The fixture uses the first 64 frozen EURUSD H1 bars from results/entry-edge-study/input, the archived Phase 1 swing events and reference measurements. All confirmations matched and a separately truncated 40-bar replay matched every published prefix view. Synthetic cases cover equal extrema, frozen thresholds, close seeding, expiry, missing data, classifier inequalities and H4/H1/M15 publication order. Native verification exercised the engine and simultaneous-batch dispatcher. A full tester feed run was outside scope.

## 2026-12-14 · Part 3 complete

Implemented the selected L0–L3 source and contextual sessions in Levels.mqh, updated Foundation.mqh, ContextFeed.mqh and SnR_A1.mq5, and added A1LevelRunner.mq5. Master §§3–5, 8 and 11 govern the inherited causal, calendar and evidence conventions. All 41 pre-existing non-A1 native files matched the Part 1 manifest.

| Target | Evidence |
|---|---|
| SnR_A1 | [MetaEditor build](../evidence/SnR_A1-Part3-build.log), 0 errors and 0 warnings |
| Levels | [33/33 passed](../evidence/A1LevelRunner-20261214-194710-905-runtime.log), including native L0 parity at 64 H1 closes, merges, expiry, visits, replacement, session completeness and both break directions |
| Context | [25/25 passed](../evidence/A1ContextRunner-20261214-194711-953-runtime.log) |
| Foundation | [20/20 passed](../evidence/A1FoundationRunner-20261214-194541-512-runtime.log) |

The feed fixture used the archived 64 H1 price rows on synthetic dates and repeated each H1 range on four synthetic M15 bars. Across the first 160 decisions, the 40-hour replay matched the longer run on active IDs, bounds, visits and bounces. Every opening snapshot respected confirmation time. Tests used isolated MT5 scripts. Broker history loading and portfolio performance were outside this check. No setup qualification, trading or optimisation ran.

## 2026-12-14 · Part 4 complete

Added PatternGeometry.mqh, Patterns.mqh and A1PatternRunner.mq5. SnR_A1.mq5 supplies six switches and the proximity multiple. StructureRegime.mqh now accepts M15 frames, and ContextFeed.mqh publishes H1/M15 patterns with level and context observations. Master §§3, 9 and 11 apply to analytical timing, experiment isolation and journaling.

| Native check | Result |
|---|---|
| [EA compiler](../evidence/SnR_A1-Part4-build.log) | 0 errors, 0 warnings |
| [Pattern fixture](../evidence/A1PatternRunner-20261214-200641-341-runtime.log) | 52/52 passed |
| [Context regression](../evidence/A1ContextRunner-20261214-200637-106-runtime.log) | 25/25 passed |
| [Level regression](../evidence/A1LevelRunner-20261214-200636-531-runtime.log) | 33/33 passed |

The pattern fixture checks mirrored and rejected geometry, developing tests, frozen ATR, projected boundaries, invalidation, expiry, conflicting observations and native precision. The feed comparison reuses 64 archived OHLC rows at synthetic M15 timestamps and aggregates H1 from them. The 40-bar replay matched the full prefix for IDs, states, ATR and extremes. All 41 non-A1 source hashes matched the Part 1 manifest. Verification used offline scripts. No trading, portfolio test or optimisation ran.

[Visual examples from the synthetic fixtures](pattern-debug.png)

## 2026-12-14 · Part 5 setup engine

Added Setups.mqh, Entry.mqh, SetupFeed.mqh and A1SetupRunner.mq5. Updated SnR_A1.mq5, Foundation.mqh, ContextFeed.mqh and Levels.mqh. Master §§3–8 and 11 supply the timing, quote, risk, session and logging contracts. A1 setup rules are documented in [the strategy specification](strategy-spec.md).

| Verification | Result |
|---|---|
| [EA compiler](../evidence/SnR_A1-Part5-build.log) | 0 errors, 0 warnings |
| [Setup and entry fixture](../evidence/A1SetupRunner-20261214-202126-983-runtime.log) | 88/88 passed |
| [Foundation](../evidence/A1FoundationRunner-20261214-202118-869-runtime.log) | 20/20 passed |
| [Levels](../evidence/A1LevelRunner-20261214-202215-870-runtime.log) | 33/33 passed |
| [Patterns](../evidence/A1PatternRunner-20261214-202215-391-runtime.log) | 52/52 passed |
| [Portfolio risk](../evidence/RiskRunner-20261214-202210-164-runtime.log) | 30/30 passed |

The [first setup run](../evidence/A1SetupRunner-20261214-201831-332-runtime.log) exposed ten missed selections. Explicit initialization and length checks fixed the empty rejection reason test. The final synthetic run covered mirrored setups, expiry, invalidation, pattern and regime modes, priority, quote ordering, stop distances, cancellation, risk refusal and daily fill locks. A 137-bar feed replay matched the corresponding candidate, version, invalidation and warmup disposition from a 144-bar run. All 41 non-A1 native source hashes matched the Part 1 manifest.

The EA prices intents and journals the handoff. Reservation, partial-fill locking and cancellation reconciliation were exercised with synthetic risk inputs only. Actual broker dispatch and broker history quote retrieval were not exercised. No portfolio backtest or optimisation ran.

## 2026-12-14 · Part 6 (Master §§2–8 and 11)

Added TradePlan.mqh, Management.mqh, Broker.mqh and A1ManagementRunner.mq5. Updated SnR_A1, Foundation, Setups, Entry and ContextFeed for frozen breakout geometry, costs, trailing data, risk reservations, tester dispatch and safety servicing. All 41 prior non-A1 sources match the Part 1 manifest.

[EA build](../evidence/SnR_A1-Part6-build.log) completed with zero errors and warnings. Seven isolated MT5 fixtures passed 326/326 checks on [one verified source tree](../evidence/A1ManagementRunner-20261214-204937-160-manifest.json).

| Fixture | Passed |
|---|---|
| [A1ManagementRunner](../evidence/A1ManagementRunner-20261214-204937-160-runtime.log) | 113/113 |
| [A1SetupRunner](../evidence/A1SetupRunner-20261214-205006-630-runtime.log) | 88/88 |
| [RiskRunner](../evidence/RiskRunner-20261214-205007-968-runtime.log) | 30/30 |
| [SessionRunner](../evidence/SessionRunner-20261214-205040-434-runtime.log) | 25/25 |
| [ExecutionRunner](../evidence/ExecutionRunner-20261214-205042-305-runtime.log) | 29/29 |
| [SizingRunner](../evidence/SizingRunner-20261214-205046-251-runtime.log) | 21/21 |
| [A1FoundationRunner](../evidence/A1FoundationRunner-20261214-204934-675-runtime.log) | 20/20 |

Checks include both directions, grid and risk limits, target selection, partial refusal and confirmation, adverse fills, verified tightening, peak-latch recovery and mandatory closure. The tester adapter compiled. Synthetic tests did not send orders or exercise an end-to-end MT5 broker event sequence. Recovery is liquidation-only. No portfolio backtest or optimisation ran.

## 2026-12-14 · Part 7 (Master §§2–8 and 11)

Added Research.mqh, Lifecycle.mqh, A1JournalRunner.mq5 and the offline [report generator](../../tools/a1_report.py) and [tests](../../tools/test_a1_report.py). Updated SnR_A1, Foundation, ContextFeed, Setups and Broker. See the [dictionary](data-dictionary.md) and [synthetic Markdown report](example/report.md). The example directory contains native RESEARCH output from the fixture.

The [EA build](../evidence/SnR_A1-Part7-build.log) reported zero errors and warnings. Verified all 35 EA inputs have snapshot entries. All four native manifests matched the same source tree, with 239/239 checks passing. All 41 prior non-A1 source hashes matched the Part 1 manifest.

| Isolated native fixture | Passed |
|---|---|
| [A1ManagementRunner](../evidence/A1ManagementRunner-20261214-210842-281-runtime.log) | 113/113 |
| [A1SetupRunner](../evidence/A1SetupRunner-20261214-211040-075-runtime.log) | 88/88 |
| [A1JournalRunner](../evidence/A1JournalRunner-20261214-210845-866-runtime.log) | 18/18 |
| [A1FoundationRunner](../evidence/A1FoundationRunner-20261214-211026-687-runtime.log) | 20/20 |

The [offline suite](../evidence/A1-Part7-python.log) passed 9/9 checks. The fixture supplied three candidates, two completed positions and five synthetic deals including a partial. The checks exercised the three logging modes, directional quote paths, exclusion at exit, candidate and deal duplication, missing partials, charges, run isolation, late milestones and simulated HTML reconciliation.

No portfolio test, optimisation or broker order ran. Actual tester account extraction, tick-history coverage and real exported HTML remain unverified end to end. The output is diagnostic evidence only.

## 2026-12-14 · Part 8 ready for controlled development testing

Start with the [tester guide](tester-guide.md) and [A1-00](../../results/A1/presets/A1-00-All-Setups.set). A1 integrates causal frames, level and pattern books, arbitration, executable pricing, risk, execution, management and research. Six presets contain all 35 inputs. Only setup/filter choices and independent run IDs differ. No trading-rule change or new policy approval is required.

[MetaEditor A1](../evidence/SnR_A1-Part8-build.log) and [A0](../evidence/SnR_A0-Part8-build.log) both compiled with zero errors and warnings. A0 compiled in a temporary folder. All 41 prior non-A1 source hashes and 46 frozen native/configuration hashes matched. Existing terminal and workspace A0 binaries have different hashes and were left intact. No shared module changed. No A0 historical rerun was made.

[Eleven native fixtures](../evidence/A1-Part8-verification.json) passed 456/456 on one source tree, including prefix and timing checks, L0 parity, expiry, all setups, transaction evidence, risk recovery, partial and trailing rules, and session closure. [Offline tests](../evidence/A1-Part8-python.log) passed 9/9. The installed tester binary, workspace build, two successful smoke binaries, presets, Common Files profile and CSV copies were hash-checked.

### Local Strategy Tester evidence

XMGlobal-MT5 2, hedging, ZAR 100,000, 1:1000, EURUSD M15, seven pairs, real ticks, 2024.04.09 to 2024.04.12 exclusive. Both final checks used the same three days. The [smoke schedule](../../results/A1/smoke/A1-smoke.tsv) excludes B rows before 2023.01.08 22:00 UTC to keep replay within the development period. Manual presets retain the original exploratory profile. No forward testing or optimisation ran.

| Check | Observations |
|---|---|
| [Market M0](../../results/A1/smoke/A1smoke222900/A1smoke222900-1712620800-319/report.md) · [MT5](../../results/A1/smoke/A1smoke222900/A1smoke222900.htm) | 89 in-window candidates across all families, three positions, six deals, two targets and one mandatory flatten. |
| [Stop entry M2](../../results/A1/smoke/A1pending222954/A1pending222954-1712620800-209/report.md) · [MT5](../../results/A1/smoke/A1pending222954/A1pending222954.htm) | Four placements, one confirmed expiry, three positions, seven deals including one adverse-fill reduction. All filled volumes required M0 fallback. |

Both valid runs reconciled to account history and HTML with no remaining exposure. Partial and trailing actions and continuation fills were not observed in these smoke runs. Their rules were exercised in fixtures. These checks do not validate profitability, calendar assumptions or two-year data coverage.

### Retained failures and corrections

The [initial attempt](../../results/A1/smoke/A1smoke222634/A1smoke222634-1712620800-93/errors.csv) failed at profile load. Explicit string length checks fixed initialization and parser errors now identify the row. The [second attempt](../../results/A1/smoke/A1smoke222719/A1smoke222719-1712620800-76/run.csv) matched account totals but failed offline milestone validation. Discard it for analysis. The final version computes elapsed times on one clock, excludes pre-test candidates, converts fills to integer points before averaging, checks the hedging mode and persists research output in Common Files.

## 17 December 2026 · Controlled experiments · Master §§2–8 and 11

[Diagnostic](../../results/A1/A1-00-DEV-001-diagnostic.md) · [Pre-change snapshot](../../results/snapshots/A1-20261217-pre-isolation/sha256.csv) · [Settings](tester-guide.md) · [Installed hashes](../../results/A1/verification-20261217/installed.csv)

A1 0.9 uses explicit create/recover, durable checkpoints, full scheduled warmup preflight, capital events, setup counts by shutdown phase, detailed gates, pattern instances, H4 alignment, pre-break regimes and the exit deal in excursions. The shared journal has an optional tester storage argument. A0 retains its local path and flags. No strategy, calendar, cost, A0 EA or benchmark preset changes.

- [Compile](../../results/A1/verification-20261217/compile-final.log) clean. [34 native checks](../evidence/A1JournalRunner-20261217-025222-251-runtime.log) and 10 offline checks passed. The recorded April peak/equity pair reproduced the latch synthetically. Explicit restore retained it and independent capital started clean.
- [January 2024](../../results/A1/verification-20261217/A1iso241217b-1704067200-133/report.md) · 1–5 January exclusive, 295 prior H4 bars, zero initial locks on capital, slots and reservations, 86 candidates, two trades, four deals reconciled. [Duplicate](../../results/A1/verification-20261217/A1iso241217b-1704067200-120/errors.csv) rejected after relaunch with identical checkpoint hash.
- [January 2023](../../results/A1/verification-20261217/A1iso231217-1672531200-172/report.md) · 1–4 January exclusive, 144 prior H4 bars, 57 candidates, 40 regime and 17 warmup rejections. No orders expected. Both tests verified 21 series and matched HTML. The earlier 2024 check used agent-local storage before the durable fix.
- The original DEV-001 agent checkpoint was present before the MT5 update/restart (SHA-256 543B905695C92A598F139EC17226051B7B8CABFA2D4D98FD0E9B4E8201A5FDE4). It was absent afterward. The cause is unconfirmed. No deletion or reset was requested by the implementation. Its CSV evidence remains, but the binary cannot be recovered from those CSVs. Retire that ID. New Common Files checkpoints survived separate launches. No full replay, optimisation or deployment. Calendar and costs remain exploratory.

## 18 December 2026 · A1 0.11 · Master §§3–8, 10–11

[Audit rules 1–13](strategy-spec.md#a1-011--audit-rules--master-38-1011) and [frozen test configuration](../../results/A1/audit-011/A1audit011.ini).

- 1–3. Both counter extrema now follow strict bar order. EXTREME transfers origin ATR and falls back to close on self-confirmation. CLOSE_LEGACY follows main. Added yearly swing and L1 counts, immediate depth and A checks, opening-zone counter contact and mirrored stop tests.
- 4–6. P2 excludes P4. V2 adds P5 range and age, P6 boundary and age, confirmed opposition veto and the P1 self-origin exclusion. P1 failure before first touch abandons the leg. Legacy alignment and pattern-off remain available.
- 7–9. L1–L3 retire after cutoff too. All L3 sessions qualify for structural targets. Added direction-specific daily filled-area protection and lineage-only comparison. Recovery still forbids admission.
- 10–12. Added quote outcomes, caller and tick differences, separate plan and fill measurements, grouped feasibility and P3 failure counts. Pricing and threshold rules unchanged.
- 13. Replaced the earlier opt-in latch bypass with daily non-latching tester observations, tagged filenames, checkpoint binding and first-breach exit groups. Normal protection stays enabled by default.
- Initial management fixture build failed because its A1 research declaration was missing. Enabled the same compile guard as the EA. Frozen EA and all seven runners compiled cleanly. Context 28, pattern 55, level 35, setup 107, management 121, journal 35 and foundation 20 passed (401 total). All 14 offline checks passed. One isolated 2023–24 A1-00 pass authorized, with the preset pattern filter off and no optimization or forward split. No post-result changes.
