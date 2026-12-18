# A1 strategy specification

Part 1 introduces an experimental MT5 EA with its own entry point and configuration. Initialization accepts an isolated Strategy Tester context with optimisation disabled. It validates the selections and writes a structured journal record. A dated context profile enables analytical replay. Part 5 evaluates selected setups and prices entry intents. Part 6 adds opt-in tester execution and position management.

## Fixed operating contract

Process EURUSD, GBPUSD, USDJPY, USDCHF, USDCAD, AUDUSD and NZDUSD in that order. Use closed bid bars, H4 context, H1 setup and M15 execution. Each symbol and timeframe owns its analytical state. Higher-timeframe decisions use only information available at the decision timestamp.

Inherit the dated London 08:00–17:00 and New York 08:00–16:00 sessions, the 16:00 NY entry cutoff, the 16:45 NY mandatory flatten and earlier broker-safe deadlines. Daily rollover is 17:00 NY. Mandatory closure and owned-exposure reconciliation continue whenever admission is disabled.

Initial risk is capped at 0.5% of current equity. Open and reserved risk together are capped at 1.5%, with 1% per currency per direction, three slots total and one per symbol. Daily loss of 1.5% and peak drawdown of 10% trigger liquidation under normal protection. The tester exception below applies only to peak drawdown. The peak latch survives restart. Require a dedicated account, actual executable bid/ask, cost-aware sizing, downward volume rounding, verified protection and pre-send reservation. Preserve lineage locks and ambiguous-order reconciliation. Overnight holdings, grids, martingale and widening stops are prohibited.

## Responsibility and integration boundaries

| Responsibility | Owner and handoff |
|---|---|
| Market structure | Reuse MarketData.mqh and Structure.mqh for chronological closed bars and confirmed pivots. |
| Market regime | A1 classification consumes timestamped structure. Part 2 applies the priority rules below. |
| Support/resistance | Levels.mqh uses the native A0 pivot book and maintains versioned A1 swing, rolling and session levels. |
| Pattern recognition | Patterns.mqh consumes closed H1 and M15 bars and confirmed S1 swings. It exposes observations for later detectors. |
| Setup detection | Setups.mqh consumes frozen opening levels, confirmed patterns and time-aligned context. |
| Setup arbitration | A1Arbitrate rejects directional conflict and selects at most one B, A or C candidate in that order. |
| Order execution | Entry.mqh and TradePlan.mqh validate the intent. Broker.mqh owns the sole send path and reuses Sizing.mqh and Execution.mqh. |
| Risk management | One CSnrPortfolioRisk across all seven symbols. Risk limits have no strategy input overrides. |
| Position management | Management.mqh handles M0–M3 under shared ownership, protection and Sessions.mqh closure rules. |
| Structured journaling | Research.mqh buffers the CSV files. Lifecycle.mqh aggregates owned transactions. Journal.mqh retains the separate safety checkpoint. |

TesterFeed.mqh currently routes bars into A0 analytics and the broker adapter is embedded in SnR_A0.mq5. A1 now reuses the native closed-bar reader without invoking A0 signal logic. A1 uses its own tester adapter with the shared ledger, protection and risk modules. Keep benchmark sources and archived runs immutable. Master §§2–8 and 11 define the inherited infrastructure contract.


## Part 2 · Market structure and regime

Replay scheduled UTC closes for each symbol, with independent H4 and H1 state. The dated profile supplies symbol mappings, expected bid bars and the broker offset intervals. Read every due bar before publishing a simultaneous batch, then apply H4, H1 and M15 in that order. On a later tester tick, process missed boundaries chronologically at their original decision timestamps. A missing scheduled observation stops publication with a fault. An unresolved broker timestamp produces no snapshot.

S1 uses the Phase 1 first-positive-ATR seed. A close at or above the open starts a high search, otherwise a low search. A strictly more extreme high or low replaces the candidate and freezes the current originating ATR times the reversal multiplier. A completed close reaching the reversal threshold confirms the candidate. Record the extreme bar open and confirmation close, then seed the opposite search from the lowest low after a high or highest high after a low, strictly after the extreme bar through confirmation. Freeze its own bar threshold. Retain intervening bars for subsequent turns. If confirmation is on the extreme bar, seed at that close. CLOSE_LEGACY always seeds at the confirmation close. Never confirm retrospectively. Equal extremes retain the first candidate. Each bar confirms at most one swing. Both latest highs and both latest lows must originate within the last 100 frame bars. Strictly rising pairs are bullish, strictly falling pairs bearish, mixed or equal pairs neutral, and missing pairs unknown.

ATR14 uses the verified origin predecessor close and a 14-TR arithmetic seed. EMA20 starts with the first close. Its slope is the four-bar EMA change divided by four times current ATR14. OLS fits the latest 20 closes on indices 0–19 and exports both price per bar and slope divided by current ATR. ADX14 uses Wilder-smoothed directional movement with exclusive dominance, zero DX for zero summed movement, then 14-DX seeding and Wilder updates. ATR ratio divides current ATR by the mean of the preceding 20 ATR values. A zero denominator leaves the measurement unavailable.

Apply the following priority on each completed frame. H1 supplies the setup regime. H4 supplies context only.

1. UNKNOWN while any classifier input is unavailable or invalid.
2. COMPRESSION when ATR ratio is at or below 0.80.
3. BULLISH TREND when ADX is at least 25 and normalised EMA slope is at least +0.05.
4. BEARISH TREND when ADX is at least 25 and normalised EMA slope is at most -0.05.
5. RANGE when ADX is below 20 and absolute normalised EMA slope is below 0.05.
6. TRANSITIONAL otherwise.

Frame views retain the individual measurements and immutable confirmations. Research output samples context at candidate decisions. Swing and regression direction are independent context features.

## Part 3 · Support and resistance

Each symbol maintains one selected source and completed L3 context. A coincident level supplies context only. The engine assigns no score, counts no confirmations across sources and generates no entry.

| Source | Publication and retirement |
|---|---|
| L0 | SnrFrame and CSnrZoneBook own the original pivot, merge, break and expiry decisions. A separate M15 record can track a breakout while the native zone awaits its originating close. |
| L1 | Confirmed Part 2 lows create support and highs create resistance. Half-width is 0.30 H1 or 0.35 H4 ATR14 at confirmation. Originating closes through the far edge invalidate. Expire after 100 originating closes from the latest confirmation. |
| L2 | At each H1 close use the latest 24 completed H1 highs and lows. Replace each side only when its price changes. An unchanged broken extreme stays retired. H1 closes through the far edge invalidate. |
| L3 | Use scheduled M15 bids for the weekday-ending 17:00 NY FX day and complete local London 08–17 and NY 08–16 sessions. Skip the partial initial day and sessions missing any of 36 or 32 bars. FX days allow verified closures. Replace each period independently. M15 closes through the far edge invalidate. |

L2 and L3 freeze half-width at 0.30 of the latest completed H1 ATR at publication. A replacement has a new lineage and increments its source-side version. L0 and L1 merge only overlapping same-side levels within their own symbol and frame, subject to a union width of at most 1.5 current originating ATR. Nearest centre wins, then earliest creation and stable ID. A merge preserves lineage, publishes new immutable bounds and resets visit history. The lineage creation time and the version confirmation time remain distinct.

Observe a closing M15 bar against its opening versions before publishing H4, H1 and completed period changes. A visit starts on intersection from a prior close strictly outside the near edge. Inside closes continue that visit. A favourable close beyond the near edge counts as a bounce unless a far-edge pierce made it a reclaim. A close beyond the far edge records penetration. Retirement censors unfinished visits. Touch count never retires a level.

CA1Levels.Active returns copies for the selected source. Pass true to include contextual levels. AtOpen returns the last M15 opening snapshot including context. Broken returns pending records with original geometry, direction, break time, cutoff and elapsed bars. Age is available in seconds and originating closes. Features include prior starts and clean bounces, last bounce time, seconds since bounce, clean exit clearance in exit-time M15 ATR, distance in price to the nearest 100-pip number and opposing same-source centre, and mean TR of the prior four M15 bars divided by the preceding eight-bar mean. Missing ratios and distances use EMPTY_VALUE internally and export as blank CSV cells. Missing bounce age uses -1.

An M15 close at least 0.25 current M15 ATR beyond the resistance upper or support lower edge creates one BROKEN_AWAITING_RETEST record per selected version before the dated entry cutoff. A1-native versions leave the active book on that break. The break bar has elapsed count zero. Expire at the sixteenth subsequent M15 close, the earlier applicable broker or NY cutoff, or a strict close across the opposite edge, whichever comes first. Setup B independently qualifies a retest against the frozen original zone.

## Part 4 · Pattern observations

Each symbol has separate H1 and M15 detectors. Use the Part 2 S1 search, bar indices for slopes and UTC timestamps for availability. At a shared close, publish context and levels before describing either pattern book. An instance key combines symbol, period, family, expected direction and ordered extreme/confirmation references. Candle keys use bar opens. Each new confirmed swing appends once. An old swing sequence cannot be re-evaluated after expiry.

DEVELOPING records an observed second test. CONFIRMED means geometry is available. BROKEN_OUT requires a later completed close. INVALIDATED and EXPIRED remove the instance. A first later candle whose range touches the projected breakout line records a retest timestamp. This observation conveys no setup qualification. Freeze ATR14, anchors, slopes and references at detection. Geometric breakouts require a strict close beyond the projected line by 0.10 frozen ATR. Check invalidation first. The twelfth following close is the last breakout opportunity for P1–P4.

| Family | Rules, mirrored for the opposite side |
|---|---|
| P1 | After confirmed A and B, log the first range intersecting A ±0.50 ATR at separation 4–40 bars with the required intervening move. A confirmed C must be within 0.50 ATR of A and B must clear both by at least 1 ATR. Preserve the developing ID as parent and use its ATR. The neckline is B. Invalidate beyond the outer extreme by 0.25 ATR, using A alone during development. |
| P2 | Four alternating turns spanning 6–40 bars. Ascending highs differ by at most 0.30 ATR and lows rise at least 0.25 ATR. Freeze the mean high as resistance and project the low line. |
| P3 | A pole of at least 2 ATR within ten bars precedes 3–15 consolidation bars. Fit each side by least squares on confirmed turns, including the pole endpoint. Require two points per side, both slopes against the impulse, difference at most 0.10 ATR/bar, positive width and 20–50% observed retracement. Invalidate past half the impulse, on an opposite close through the channel or on width collapse. |
| P4 | Four alternating turns spanning 6–40 bars. Both slopes rise or both fall. The lower slope must exceed the upper. Rising wedges expect a downside break, falling wedges an upside break. |
| P5 | A pin needs a positive range of at least 0.50 ATR and at least two thirds wick on the rejection side. Engulfing requires opposite bodies with inclusive containment. BIG_SHADOW independently requires strict full-range containment and a directional close in the outer third. Candle observations last until the next originating close. |
| P6 | Strict inside high and low freeze the mother range. Direction stays neutral until a subsequent strict close outside it. Allow four M15 closes or one H1 close, including the final opportunity. |

P2 and P4 require positive width and at least 25% narrowing between the later line start and earlier line end. A close beyond the opposite projected line by more than 0.25 frozen ATR or non-positive projected width invalidates them.

The feed exposes current patterns as copies. The confluence interface supplies the minimum price distance from the extreme or projected breakout boundary to an active selected-source zone, intersection flags for that zone, opposing instance IDs, age, and both H4 and H1 swing directions and regimes. Equal distances resolve by zone ID. Proximity uses current M15 ATR. Pattern count has no effect on risk.

[Three synthetic geometry examples](pattern-debug.png)

## Part 5 · Setup decisions

The setup engine evaluates completed M15 bars in symbol order. Each candidate copies the signal and preceding candle, prior and current ATR, available H4/H1 context, opening zone version, timestamps, alignment IDs and structural invalidation. A zone published at the opening boundary is available once that boundary has been processed. Only the selected source is eligible. Earlier observations, including completed contacts, stay frozen when newer bars arrive.

| Setup | Bullish qualification | Structural invalidation |
|---|---|---|
| A · REVERSAL | H1 range. Prior close above support. Low reaches the upper edge and penetrates at most 0.50 prior M15 ATR below support. A positive-range candle closes above support in its upper 35%. Classify penetration as SPRING and other contacts as BOUNCE. | Lower of signal low and zone lower edge |
| B · BREAKOUT_RETEST | Pre-break H1 compression or transitional. Previous close at or below resistance upper edge. Bullish body at least half range and close strictly above the edge plus 0.25 pre-break M15 ATR. Freeze that ATR and zone. On bars 1–16 a low reaches the band or approaches within 0.10 frozen ATR. Close above the edge in the upper 40%. Cancel at cutoff or intervening close below the lower edge. | Lower of retest low and original lower edge |
| C · TREND_CONTINUATION | H1 bullish trend. Confirmed M15 S1 low-to-high impulse within 12 bars and at least twice ATR at B confirmation. On bars 2–12 after confirmation require a 20–60% pullback, no breach of A, and an observed support contact within configured proximity. Bullish body at least half range and close above the preceding high. | For retracement, A breach and stop use every low strictly after B through the trigger, including any later confirmation bar. Mirror highs for shorts. |

Shorts mirror all inequalities. A retest wick may traverse the band if the close recovers it. B tracks the breakout independently of the Part 3 diagnostic threshold and consumes a qualified retest once. No breakout-candle entry is generated. C retains prior contact observations, including trigger-bar contact. For A and C the contacted version must remain active at pricing. B retains the original broken geometry.

Use setup-specific H1 regimes by default. Regime-off still requires known analytical inputs. H4 provides context only. Pattern-off records observations without filtering. Aligned mode uses P1/P4/P5 for A, P2/P3/P4/P6 for B and P3/P5/P6 for C. Geometric-only requires appropriate P1–P4 geometry. Candle-only accepts a directional P5 or a broken-out P6. Developing P1 tests are eligible while active. Check the relevant geometric extreme or projected boundary against the candidate zone using decision-time M15 ATR. B records breakout-time IDs separately from the patterns available at the retest.

Reject opposing eligible setups. Same-direction priority is B, A, C. Within a family use nearest centre, earliest creation, then stable ID. Journal suppression before execution checks. Any execution rejection consumes the choice. A and B share the original zone lineage lock. C uses the confirmed A/B swing pair. An owned partial fill locks the key for the FX day and a pending or unresolved intent occupies the symbol until reconciliation.

Market pricing uses the first strictly later executable Ask for buys or Bid for sells. The tester checks tick chronology, session, availability, freshness, version and the 60-second deadline. A missed quote cannot be chased. Stop pricing uses one native tick beyond the signal extreme and checks the broker stop and freeze distances. Missed stops are rejected. Cancel on invalidation, cutoff or the second subsequent completed M15 bar. A cancellation request retains any reservation until the shared risk book receives terminal evidence.

## Part 6 · Risk, targets and management

TradePlan.mqh buffers the Part 5 invalidation outward by 0.50 signal-close M15 ATR and rounds outward to a tick. Check broker distances and cap current Ask minus Bid at 10% of entry-to-stop distance. Use executable Ask/Bid or the pending trigger, OrderCalcProfit in account currency, commission and adverse slippage. Do not add spread again. Size downward to 0.5% equity and reject an unaffordable minimum. Reserve in the shared book and checkpoint before sending. Keep residual exposure until confirmed terminal evidence. Excess fill risk triggers cancellation and grid-safe reduction or liquidation.

Price R is the distance from actual volume-weighted fill to original SL. Monetary R uses the shared ledger's planned cash risk per lot times executed volume. Fixed targets use 2R by default and are corrected for fill price. Structural targets use the closest known opposing H1, H4 or L3 near edge less 0.20 frozen H1 ATR for longs, plus for shorts. Freeze the snapshot at order admission. Only an absent opposing zone permits the logged 2R fallback. Measured moves project the frozen breakout centre-to-centre height from the broken centre, or the impulse from the pullback extreme. Cap at closer valid structure. Reject missing geometry and require net reward of at least 1.2 times cost-inclusive risk for structural and measured targets, including at fill.

| Model | Exit behaviour |
|---|---|
| M0 | Original SL and selected TP |
| M1 | At +1R close half, keep original SL and target +3R |
| M2 | At +1R close half, verify the deal, then tighten to entry. After confirmation trail three completed M15 lows minus 0.20 current ATR, mirrored for shorts. No TP. |
| M3 | At +1R trail the full position using the latest M15 S1 low confirmed after entry minus 0.50 current ATR, mirrored for shorts. No TP. |

The selected target gates admission for all models. M1–M3 override the exit. If either half fails the broker grid, record the reason and select M0 before submission. Use Bid to sell and Ask to buy back. Only verified ticket-specific evidence advances partial and stop states. Never loosen SL. The profile supplies no separate remaining fee for break-even. Entry-price protection can still lose money.

The coordinator services transactions, ticks and timer events. Cancel pending entries on invalidation, expiry, cutoff or a safety stop. Mandatory flatten and capital latches override all models. A recovered journal restores peak, reservations and ownership for cancellation and liquidation only. Unresolved ownership blocks new orders. No automatic restart of admissions or reset of the peak latch.

## Part 7 · Research evidence

Every complete setup that reaches arbitration has a frozen decision snapshot. Rejected and suppressed setups receive one disposition each. Selected candidates wait for the first pricing, admission or terminal decision. An admitted pending order retains its signal ID through fill or cancellation. Routine failures are counted. No preliminary-condition trace, indicator stream or tick log is emitted.

Use the actual position identifier, verified entry order and complete deal history to aggregate a single flat lifecycle. The entry snapshot uses the latest available closed frame and patterns, with the frozen signal snapshot as a fallback if subsequent frames have overtaken the fill. For excursions replay bounded tick slices only while the position was open. Use the actual exit deal price as the sole terminal observation. Exclude other ticks at that millisecond and all later ticks. Missing tick evidence stays blank. Tick completeness depends on tester history.

The offline report verifies the independent account deal extract against each position, recorded charges, net cash and monetary R. It optionally checks the exported MT5 deal table. It keeps equity drawdown separate from the booked balance series. Group counts describe overlapping dimensions of the same portfolio. Use the [CSV dictionary](data-dictionary.md) for measurement definitions and limitations.

## Part 8 · Tester integration

Require the designated hedging tester for simulated orders. The profile origin seeds analytical replay. Earlier closes build state and watches without creating journal candidates, orders or locks before tester start. Convert broker deal prices to integer points before calculating volume-weighted fills. Calculate milestone elapsed times on the same broker tick clock and export lifecycle timestamps in UTC. Tester CSVs go to Common Files. New A1 safety checkpoints use the exclusive Common Files journal under SnR_A1/state. Creation rejects existing IDs. Recovery requires explicit selection. Before creation, verify the scheduled origin, predecessor and closed warmup across all 21 series. Use the first scheduled H4 block at or after 77 days before the scoring year, retaining the first profile block for 2023. The normal 251-bar admission gate still applies.

[Controlled tester instructions](tester-guide.md)

## A1 0.11 · Audit rules · Master §§3–8, 10–11

1. Track the lowest low strictly after a candidate high through confirmation, and the highest high strictly after that low. Mirror for lows. Record price, index and opening time. A replacement clears both counters. A new first counter clears the second. Equal values retain their earliest bar. Publish counter_price, counter_index and counter_time in either seed mode. Zero price means missing.
2. InpA1SwingSeed defaults to EXTREME. Transfer the first counter and its originating threshold to the next candidate and the second counter to its first counter. Keep the remaining suffix for later turns. The close fallback and CLOSE_LEGACY use the confirmation bar threshold. Count confirmed swings by symbol, UTC year and frame, and L1 publications including merged versions, from test start.
3. At B confirmation start C with the counter or B if absent. Drop immediately above 60% or beyond A. When present, substitute the counter for the confirmation low (long) or high (short) against the opening snapshot using the same margin, side and nearest-zone tests. Retain subsequent contacts, age and trigger rules. Use the running extreme for invalidation and stop.
4. P2 geometry takes priority over P4 for identical turns. A qualifying triangle suppresses the wedge even when triangle publication is disabled.
5. InpA1PatternGateV2 defaults to ON. Require the recorded P5 range to intersect the zone widened by existing proximity, on this M15 close or an H1 close at most 30 minutes old. P6 needs a broken boundary within that band and a breakout at most 1,800 seconds old. For enabled filters any nearby opposite confirmed or broken instance meeting the same time and distance tests vetoes with PATTERN_CONFLICT. Developing P1 cannot support its own originating zone on the same frame and turn time. OFF_LEGACY preserves earlier alignment. PatternFilterMode OFF continues to record observations without filtering.
6. A close strictly more than 0.25 ATR through A abandons P1 until the next swing, even before a touch. Use current ATR before detection and frozen ATR during development. Invalidate a live developing instance.
7. Retire L1–L3 on the inclusive 0.25 M15 ATR far-edge break throughout the day. Only selected pre-cutoff breaks create pending diagnostics. Keep existing L0 and independent L3 expiry rules.
8. Structural searches include all three L3 sources regardless of frame. Retain near-edge offset, reward check, fallback and fixed-R pricing.
9. InpA1LockMode defaults to LINEAGE_AND_AREA. On first fill freeze selected bounds, symbol, direction and NY trading day alongside the lineage. Check lineage first. Reject inclusive overlap with the locked interval padded by 0.25 candidate M15 ATR as DAILY_AREA_LOCK. LINEAGE_LEGACY checks only lineage. Both locks live in the per-symbol entry book. Recovery remains liquidation-only.
10. first_quotes.csv captures server milliseconds for signal, first usable tick, latest tick and evaluation (second-resolution tester clock), inclusive CopyTicksRange count from first usable tick, signed point changes, caller, chart membership, outcome and setup ID. No quote by expiry leaves tick fields empty. A pricing success can still fail admission. The gate is unchanged.
11. feasibility.csv records PLAN at evaluation and TRADE at actual fill. Use JPY pip 0.01, otherwise 0.0001, signal M15 ATR, original stop and actual or planned target. Report width in pips and ATR, stop in pips and ATR, target in pips and price R, time remaining in minutes and target distance divided by ATR times the square root of minutes divided by 15 (the entire product is the denominator). Missing geometry stays blank. A rejected plan can use a diagnostic target copy. Summarise completed trades by frame and setup, with median stop ATR and reach ratio, TP, EOD and available-path MFE shares at 1, 1.5 and 2 R.
12. Count the first P3 failure per frame at detection, including insufficient turns and the over-age scan boundary. Keep evaluation order and count successful publications separately.
13. InpA1ResearchPastPeakBreach replaces ResearchContinueAfterPeak and defaults to false. Only a fresh isolated non-optimizing tester run may select it. Keep measuring peak equity. At or below 90% log time, equity and peak once each NY trading day without setting the peak latch, blocking or liquidating for that condition. Keep every other limit. Tag identity, checkpoint filename and summary RESEARCH_PAST_BREACH. Split complete trades and net by UTC exit before versus at or after the first observation. All four controls bind the checkpoint manifest and input snapshot.
