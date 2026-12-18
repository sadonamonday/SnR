# Handoff and verification progress

**2026-12-02 · D01 approved by bb.kumalo at 09:26 SAST for Phase 5.2 generic foundations only.** The archive SHA-256 and every one of the 13 manifest hashes matched before implementation. The editable baseline and unsigned form also matched. See the [signed disposition](OWNER_SIGN_OFF.md). Capital-reset authority is reserved to the EA owner.

| Scope | Delivered source and static review boundary |
|---|---|
| Shared records | [Types](../MQL5/Include/SnR/Types.mqh) defines synthetic configuration, provenance, offset intervals and replay records. |
| Configuration and manifest | [Config](../MQL5/Include/SnR/Config.mqh) checks synthetic identity, unique ordered series, schema, coverage, actual supplied content fingerprints and canonical UTF-8 SHA-256 identity. |
| Time primitives | [Clock](../MQL5/Include/SnR/Clock.mqh) converts against explicit half-open UTC offset intervals. Missing coverage, overlaps and ambiguous inverse mappings are represented explicitly. |
| Durable journal | [Journal](../MQL5/Include/SnR/Journal.mqh) stores bounded, versioned SHA-256 frames under exclusive access. Sequence zero binds manifest identity. Flush and readback precede acknowledgement. Full-state checkpoints are append-only, prior generations retained. Recovery scans the entire stream, then offers the latest checkpoint and suffix. A corrupt/torn frame blocks append and requires investigation. Detecting removal of a complete valid suffix requires an independent trusted high-water mark. |
| Runner scaffold | [FoundationRunner](../MQL5/Scripts/SnRTests/FoundationRunner.mq5) uses constant synthetic inputs, named assertions and a failure count. No terminal entry point for trading. |

**Due before Phase 5.3 analytical fixtures:** carry the [corrected D05 example](MODULE_SPECIFICATIONS.md) into fixture review. Confirmations 20/110/200/290 follow seed bars 1–14. Observation 310 gives S/v4, 290 bars since founding and 20 since last merge. D05 policy adoption remains pending.

**Unexecuted acceptance criteria:** compilation, valid/invalid manifests, UTC gap/fold round trips, independent byte-format vectors, checkpoint replay equivalence, exclusive writer, interrupted append/flush and restart recovery. Static inspection covers source, call sites, paths, failure branches and scope only. Filesystem crash durability and MQL5 behavior require separate authorized verification.

**At the end of the original 5.2 static review:** D02–D09 and their broker, data, clock, operational and research evidence in the [decision register](DECISION_LOG.md) and [configuration register](CONFIGURATION.md). Stop after static review. Further implementation, compilation, fixture execution, broker/terminal access, backtests, demo and deployment require separate authorization.

## 2026-12-02 · local verification handoff

The [owner handoff](OWNER_HANDOFF.md) superseded the earlier static-review stop. The [decision log](DECISION_LOG.md) records the subsequent D05 approval. Archive CRC checking passed for the older 12-member ZIP and the working Master matched its signed digest. The separate signed R1 archive was unavailable in the workspace.

Phase 5.2.1 review corrected two defects: manifest end dates outside the clock domain and lossy journal UTF-8 decoding despite a matching frame checksum. Added native assertions for canonical hashes, ordered inputs, malformed manifests, UTC coverage, London and New York DST gaps/folds and mismatch weeks, exclusive writer, checkpoint and prefix replay, wrong identity, earlier corruption, short writes and a lost flush acknowledgement.

Independent checks reproduced four configuration/hash vectors, the six-frame 665-byte journal digest 62C29C6738899C80767D2F6ED2145B802823EE06E3323339862CC93102445AFD, seven torn-prefix rejections and two invalid-stream rejections. Windows TimeZoneInfo verified the transition expectations. Source includes and local documentation links resolved. These checks exercise the reference values independently of the MT5 runner.

A4 uses the corrected post-seed indices in the [testing plan](TESTING_PLAN.md). Hand-calculated and independently enumerated U01/U02/U06 vectors cover H1/H4 confirmation, 100-bar pivot-window expiry, mirrored structure, true-range gaps, future mutations and restart. Native analytical implementation and empirical testing remain downstream of foundation acceptance.

**Phase 5.2.1 accepted, 2026-12-02 19:50 SAST.** Portable MetaEditor compiled the final FoundationRunner with 0 errors and 0 warnings; executable SHA-256 46997A75A529A71E9C730E43A7275F14AFFC5EE601EB5D011E20ADFB3D9ABEA5. MT5 x64 build 6230 ran it on a packaged default EURUSD H1 chart, with no account credentials and automated trading disabled. All 60 assertions passed, including scratch cleanup. Source fixture inputs are synthetic. No historical performance was evaluated. [Compiler output](evidence/FoundationRunner-build.log) and [runtime assertion log](evidence/FoundationRunner-runtime.log). An actual storage power failure and clean rollback to an older valid journal remain distinct recovery scenarios.

## 2026-12-03 · synthetic component verification

MetaEditor and isolated MT5 verified StructureRunner (36 passing assertions), ZoneRunner (24), AnalyticsRunner (16), AdmissionRunner (11), SizingRunner (21) and ExecutionRunner (29). The updated RiskRunner passed its complete suite after the first run failed 24 assertions. Empty risk slots must be recognized by string length after MQL5 zero-initialization. The initial analytical replay generated zero qualifying signals; the revised synthetic fixture produced eight on the 4,400-bar prefix and preserved that prefix when future inputs changed. An initial sizing fixture emitted a conversion warning, corrected before acceptance. Both unsuccessful and successful runs are retained in [native evidence](evidence).

Local checks cover Master §§3–8 and §§10–11, including A4, A6 and A7. A0 opportunities in a synthetic series are test cases, with no evidence of returns. First integrated portfolio run failed both fresh-journal setup cases; retain this run and verify the correction before accepting portfolio recovery. Remaining integration includes dated sessions, broker-calendar gap ingestion, coordinated admission and owned-exit handling. The owner will supply the broker profile. Data coverage, cost and validation freeze remain outstanding.

## 2026-12-04 · EA event loop integration

Connected OnTick/OnTimer polling and OnTradeTransaction safety servicing to the existing tester feed, admission, sizing and central risk manager. Added preflight OrderCheck, reservation before submission, seven-pair dispatch and final exposure validity reporting. MetaEditor build evidence is in evidence/A0-event-loop-final-build.log. Historical integration execution remains pending the dated XM profile and tester inputs. This source is tester-only. Consolidated regression remains the next milestone.

## 2026-12-04 · baseline history repair

Root cause of NZDUSD warm-up failure: the adapter drove H1/H4 consumption exclusively from M15 closes. The profile contains an H1 close at 2022-12-26 23:00 UTC without an M15 close; NextDue rejected the overdue H1 at the next M15 event. Unequal total symbol history counts are not compared. TesterFeed now merges the three scheduled close streams chronologically. Higher-only events update analytical state without fabricating an M15 candle or entry signal. Exact timestamps, declared gaps, OHLC and closed-bar checks remain enforced (Master closed-bar/causality requirements). Eight HistoryGapRunner assertions pass; EA compilation has zero errors/warnings. Same historical baseline rerun in progress; no result claimed yet.

## 2026-12-05 · targeted A0 safety corrections (Master §§6–8,11)

EA now rebuilds the existing execution ledger from owned deals with frozen admission cap/conversion, retains adverse-fill reductions and current remaining-downside marks, logs cap drift without a new liquidation rule, and emits admission risk, exit/rejection reasons and net R. Existing closure tracker is connected; overnight incidents and tester-forced liquidation invalidate the run. Final history is reconciled before checking remaining reservations. Timer servicing uses simulated server time; this cannot substitute for a verified trading calendar. Final MetaEditor build: 0 errors, 0 warnings (A0-safety-fixes-final-build.log).

Calendar remains BLOCKED: no dated XMGlobal-MT5 2 2023–2024 offset/session/holiday evidence supplied. Owner does not know these details. Do not derive early closes from future bar/tick gaps. Legacy assumed profile is deliberately not promoted: O and W rows now require a seventh, nonempty evidence-reference field, populated only from verified applicable sources. Current six-field profile fails initialization. XMTrading's 2024 holiday notice is not proven applicable to this server. No historical test launched. Synthetic safety and session evidence is under docs/evidence.
Final targeted verification: 17 safety assertions and 25 session assertions passed. Compiled binary installed in the existing MT5 SnR Experts folder with matching SHA-256. Historical calendar blocker remains; do not rerun with the old six-field profile.

## 2026-12-05 · exploratory manual test ready

Added explicit ExploratoryMode=false default; strict mode rejects provisional references/marked profiles, and both initialization and command paths remain tester-only. Profile v1 uses provisional European GMT+2/+3 transitions, independently predefined holidays and Friday 16:30 NY liquidation. Existing observed bar stamps are remapped consistently; future price availability does not set calendar decisions. Safety latches, risk, 2R and seven-pair strategy unchanged. Logs label results EXPLORATORY_UNVERIFIED. Build: 0 errors/warnings; eight mode-guard assertions and offline profile checks passed. No historical backtest run. Calendar/cost provenance limitations and exact inputs: results/exploratory/README.md.

## 2026-12-05 · targeted DST clock repair (Master §8)
Pump now distinguishes contiguous one-hour offset transitions from missing calendar coverage. Only explicit full-day closures for all seven pairs permit monotonic bounded safety time; signals/entries remain suspended until unique UTC returns. Strict tick/bar conversion is unchanged. Overdue closure, overnight invalidation and equity protection continue. DstRunner: 52 assertions passed across spring/autumn 2023/2024; initial fixture's four daily-baseline setup failures retained, corrected before acceptance. MetaEditor: zero errors/warnings (evidence/A0-dst-build.log). Installed EX5 SHA256 5C9276068B62322DA3DF437C0E73CED0E9DECF7FA84C9F0CA8F9CB90DCD32202. No historical backtest run; provisional-calendar limitations remain.

## 2026-12-06 � research inputs ready (Master ��2,5,6,8)
Successful baseline frozen in results/snapshots/A0-20261206-pre-research with source, matching installed EX5/profile, preset, report, full tester log and SHA256 manifest. Added five tester inputs with unchanged A0 defaults; initial and fill-reconciled targets use RewardToRisk, spread/ATR enter sizing, alignment enters closed-bar signal evaluation, cutoff enters both signal/submission session checks. ResearchRunner: 22 assertions pass, MetaEditor 0 errors/warnings (A0-research-build.log). No historical backtest/optimization run.
QUOTE_ORDER_UNKNOWN: Admission.Seal rejects new quotes before close, or at close without exact_close_proven. Pump always supplies false for that proof and consumes the first rejected observation; multi-symbol timer polling can see pre-close cached quotes. Logs confirm 390 rejections but omit quote milliseconds, so past/equal split is unavailable. Guard unchanged; added close/tick/receipt timestamp logging. A pre-close quote must not execute; equal-time rejection is conservative because adapter event-order proof is absent. Cannot infer how many could safely execute from existing evidence.

## 2026-12-06 · Phase 6.3 preliminary event study complete
Saved read-only native exporter, frozen inputs/ticks, 28,040 opportunity rows and 1,067 S/R events under results/entry-edge-study/. Builds 0 errors/warnings; physically truncated 2023 replay exactly matches 12,816-row full prefix. All 144 baseline executions after study warmup recovered. Primary 2h: 962 valid S/R observations; gross mean -0.01265 ATR, executable spread-adjusted mean -0.36478 ATR; day-block 95% mean interval [-0.60313,-0.13142]. 48 exceed EOD and 57 have stale endpoints. No control experiment, trading backtest, optimization or A0 modification. Early 2023 used for warmup; broker calendar remains provisional. See report.html for coverage, EOD selection limitations and overlap flags.

## 2026-12-06 · Phase 6.4 matched controls complete
Frozen same-day caliper matching used pre-confirmation cached quotes only. 2h all-S/R vs non-S/R trend: 798 complete pairs, net difference +0.14165 ATR, weekly 95% CI [0.05627,0.22537]; non-overlap sensitivity 469 pairs, +0.08960, CI [-0.03647,0.21263]. A0 spread pass/fail=357/710; qualified vs trend 287 pairs, +0.00321, CI [-0.14053,0.14191]. No robust positive executable 2h edge established. Results/protocol/coverage/adjusted inference under results/matched-control-study/. No EA changes, data downloads, backtests or new parameter searches.

## 2026-12-10 - C2 calendar extension
Prepared separate extended exploratory profile through 2026-12-10 and C2-2025 preset. Original P/B/W rows and historical offsets preserved; seven daily calendars, four new EU DST transitions, monotonic/unique bar-clock conversion and Easter fixtures passed offline. Current-day history is partial. No EA changes or backtests. See results/exploratory/extended-2026-12-10/README.txt.

2026-12-10: User's 2025 test failed at history EURUSD because extended profile retained 2022 replay origin while tester preloaded only 2024. Created separate 2025_WARMUP2024 profile with common 2024-01-02 02:00 UTC origin and preceding M15 bar; all 21 frames have over 250 bars before 2025. Installed corrected preset; EA and calendar rules unchanged. No test executed; runtime confirmation remains user's next run.

## 2026-12-13 · A1 Phase 1 structure and regimes (Master §§2,3,8–11)
Saved the isolated protocol, replay, datasets and report under results/A1/phase-1-structure-regime/. All seven pairs contributed 21,808 eligible M15 decisions each. Truncated 2023 features and swings matched all 14 full frame prefixes. Native A0 alignment recovered all 28,040 prior rows. S1 shortened H4 swing delay, S3 had the longest directional runs, and all 112 primary pair/year/method/frame executable means were negative. Spread-only development diagnostics. No A0 source, execution, portfolio or subsequent phase changes.

## 2026-12-13 · A1 Phase 2 support and resistance (Master §§3,4,8–11)
Saved isolated L0–L3 replay, frozen contact/barrier/matching rules, datasets and report under results/A1/phase-2-support-resistance/. Across 152,656 eligible M15 opportunities, 109,095 level contacts yielded 16,576 geometry-matched controls. Each primary weekly block interval for the level-minus-control executable 2h difference includes zero. Native parity covers all 1,067 archived A0 candidates; EURUSD truncated 2023 features, grid and retests matched the full replay. Offline contact, matching, overlap and tick-barrier checks passed. Phase 2 concluded without portfolio or execution changes.

## 2026-12-13 · A1 implementation Part 1 (Master §§2–8, 11)

Separate configuration-only EA compiled with 0 errors and 0 warnings. Native A1 configuration fixtures passed 20/20 and existing portfolio risk fixtures passed 30/30. See [A1 implementation progress](A1/implementation-progress.md) for evidence and remaining integration work.

## 2026-12-13 · A1 implementation Part 2 (Master §§3, 8, 11)

Native H4/H1 context engine and ordered M15 snapshots implemented. EA and fixture compiled cleanly. All 25 checks passed, including Phase 1 parity and prefix replay. [Implementation and evidence](A1/implementation-progress.md).

## 2026-12-14 · A1 implementation Part 3 (Master §§3–5, 8, 11)

Added L0–L3 levels with L1 selected by default, independent L3 context, versioned visits and frozen break candidates. EA compiled cleanly. Native levels, context and configuration checks passed 33/33, 25/25 and 20/20. [Scope and evidence](A1/implementation-progress.md).

## 2026-12-14 · A1 implementation Part 4 (Master §§3, 9, 11)

Added P1–P6 H1/M15 observations and confluence. EA compiled cleanly and isolated pattern, context and level checks passed 52/52, 25/25 and 33/33. [Evidence and visual examples](A1/implementation-progress.md).

## 2026-12-14 · A1 implementation Part 5 (Master §§3–8, 11)

Added reversal, breakout-retest and continuation detection, arbitration and market/stop intent pricing. EA compiled without errors or warnings. All 223 isolated checks passed. Broker submission remains pending execution integration. [Implementation and evidence](A1/implementation-progress.md).

## 2026-12-14 · A1 implementation Part 6 (Master §§2–8 and 11)

Implemented costed sizing, three target modes, M0–M3 and tester-only execution with shared risk and protection. Clean EA compile and 326/326 isolated checks passed. Broker dispatch was not exercised. [Implementation and evidence](A1/implementation-progress.md).

## 2026-12-14 · A1 implementation Part 7 (Master §§2–8 and 11)

Added compact CSV journals and a deal-reconciled offline diagnostic report. The EA compiled cleanly. All 239 isolated native and nine Python checks passed. [Evidence](A1/implementation-progress.md) and [synthetic example](A1/example/report.md). No portfolio run.

## 2026-12-14 · A1 Part 8 (Master §§2–8 and 11)

Ready for the [first manual development test](A1/tester-guide.md). A1 and temporary A0 builds compiled cleanly. 456 native and nine offline checks passed. Two corrected three-day tester checks reconciled against MT5 HTML. [Evidence and limitations](A1/implementation-progress.md). No full-period run, optimisation or account deployment.

## 2026-12-17 · A1 controlled experiments

[Isolation, history and journal corrections](A1/implementation-progress.md) installed with presets 00–04. Clean compile, 34 native and 10 offline checks, two short final-build starts and duplicate rejection verified. Original DEV-001 agent state unavailable after MT5 update. No full-period run.

A1 0.10 audit on a1-audit-fixes from tag A1-0.9. SetupRunner covers the post-B confirmation low.

ContextRunner compares A1 0.10 swings against a closed-prefix extrema scan on the frozen 64 bars and a truncated replay.

SetupRunner checks first-quote diagnostics. Admission and reason precedence remain unchanged.

ManagementRunner covers previous FX day targeting and ordinary M15 exclusion in both directions.

A1 0.10 audit complete. [Single research pass and verification](../results/A1/audit-010/README.md). 267 targeted native checks plus breach reporting passed. Effective leverage 1:100 and unintended terminal history sync prevent treating this as a clean baseline.

2026-12-18 | [A1 0.11 audit](A1/implementation-progress.md) · 401 native and 14 offline checks passed. Frozen [single-pass settings](../results/A1/audit-011/A1audit011.ini). No deployment.
