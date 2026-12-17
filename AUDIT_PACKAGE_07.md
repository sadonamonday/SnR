# 07  Rule and clock evidence

## Intended contract

docs/A1/strategy-spec.md · original wording with line numbers. References inside this historical text are repository references.

~~~~text
   1  # A1 strategy specification
   2  
   3  Part 1 introduces an experimental MT5 EA with its own entry point and configuration. Initialization accepts an isolated Strategy Tester context with optimisation disabled. It validates the selections and writes a structured journal record. A dated context profile enables analytical replay. Part 5 evaluates selected setups and prices entry intents. Part 6 adds opt-in tester execution and position management.
   4  
   5  ## Fixed operating contract
   6  
   7  Process EURUSD, GBPUSD, USDJPY, USDCHF, USDCAD, AUDUSD and NZDUSD in that order. Use closed bid bars, H4 context, H1 setup and M15 execution. Each symbol and timeframe owns its analytical state. Higher-timeframe decisions use only information available at the decision timestamp.
   8  
   9  Inherit the dated London 08:00–17:00 and New York 08:00–16:00 sessions, the 16:00 NY entry cutoff, the 16:45 NY mandatory flatten and earlier broker-safe deadlines. Daily rollover is 17:00 NY. Mandatory closure and owned-exposure reconciliation continue whenever admission is disabled.
  10  
  11  Initial risk is capped at 0.5% of current equity. Open and reserved risk together are capped at 1.5%, with 1% per currency per direction, three slots total and one per symbol. Daily loss of 1.5% and peak drawdown of 10% trigger liquidation. The peak latch survives restart. Require a dedicated account, actual executable bid/ask, cost-aware sizing, downward volume rounding, verified protection and pre-send reservation. Preserve lineage locks and ambiguous-order reconciliation. Overnight holdings, grids, martingale and widening stops are prohibited.
  12  
  13  ## Responsibility and integration boundaries
  14  
  15  | Responsibility | Owner and handoff |
  16  |---|---|
  17  | Market structure | Reuse MarketData.mqh and Structure.mqh for chronological closed bars and confirmed pivots. |
  18  | Market regime | A1 classification consumes timestamped structure. Part 2 applies the priority rules below. |
  19  | Support/resistance | Levels.mqh uses the native A0 pivot book and maintains versioned A1 swing, rolling and session levels. |
  20  | Pattern recognition | Patterns.mqh consumes closed H1 and M15 bars and confirmed S1 swings. It exposes observations for later detectors. |
  21  | Setup detection | Setups.mqh consumes frozen opening levels, confirmed patterns and time-aligned context. |
  22  | Setup arbitration | A1Arbitrate rejects directional conflict and selects at most one B, A or C candidate in that order. |
  23  | Order execution | Entry.mqh and TradePlan.mqh validate the intent. Broker.mqh owns the sole send path and reuses Sizing.mqh and Execution.mqh. |
  24  | Risk management | One CSnrPortfolioRisk across all seven symbols. Risk limits have no strategy input overrides. |
  25  | Position management | Management.mqh handles M0–M3 under shared ownership, protection and Sessions.mqh closure rules. |
  26  | Structured journaling | Research.mqh buffers the CSV files. Lifecycle.mqh aggregates owned transactions. Journal.mqh retains the separate safety checkpoint. |
  27  
  28  TesterFeed.mqh currently routes bars into A0 analytics and the broker adapter is embedded in SnR_A0.mq5. A1 now reuses the native closed-bar reader without invoking A0 signal logic. A1 uses its own tester adapter with the shared ledger, protection and risk modules. Keep benchmark sources and archived runs immutable. Master §§2–8 and 11 define the inherited infrastructure contract.
  29  
  30  
  31  ## Part 2 · Market structure and regime
  32  
  33  Replay scheduled UTC closes for each symbol, with independent H4 and H1 state. The dated profile supplies symbol mappings, expected bid bars and the broker offset intervals. Read every due bar before publishing a simultaneous batch, then apply H4, H1 and M15 in that order. On a later tester tick, process missed boundaries chronologically at their original decision timestamps. A missing scheduled observation stops publication with a fault. An unresolved broker timestamp produces no snapshot.
  34  
  35  S1 uses the Phase 1 first-positive-ATR seed. A close at or above the open starts a high search, otherwise a low search. A strictly more extreme high or low replaces the candidate and freezes the current originating ATR times the reversal multiplier. A completed close reaching the reversal threshold confirms the candidate. Record the extreme bar open and confirmation close, then seed the opposite search at the confirmation close. Equal extremes retain the first candidate. Each bar confirms at most one swing. Both latest highs and both latest lows must originate within the last 100 frame bars. Strictly rising pairs are bullish, strictly falling pairs bearish, mixed or equal pairs neutral, and missing pairs unknown.
  36  
  37  ATR14 uses the verified origin predecessor close and a 14-TR arithmetic seed. EMA20 starts with the first close. Its slope is the four-bar EMA change divided by four times current ATR14. OLS fits the latest 20 closes on indices 0–19 and exports both price per bar and slope divided by current ATR. ADX14 uses Wilder-smoothed directional movement with exclusive dominance, zero DX for zero summed movement, then 14-DX seeding and Wilder updates. ATR ratio divides current ATR by the mean of the preceding 20 ATR values. A zero denominator leaves the measurement unavailable.
  38  
  39  Apply the following priority on each completed frame. H1 supplies the setup regime. H4 supplies context only.
  40  
  41  1. UNKNOWN while any classifier input is unavailable or invalid.
  42  2. COMPRESSION when ATR ratio is at or below 0.80.
  43  3. BULLISH TREND when ADX is at least 25 and normalised EMA slope is at least +0.05.
  44  4. BEARISH TREND when ADX is at least 25 and normalised EMA slope is at most -0.05.
  45  5. RANGE when ADX is below 20 and absolute normalised EMA slope is below 0.05.
  46  6. TRANSITIONAL otherwise.
  47  
  48  Frame views retain the individual measurements and immutable confirmations. Research output samples context at candidate decisions. Swing and regression direction are independent context features.
  49  
  50  ## Part 3 · Support and resistance
  51  
  52  Each symbol maintains one selected source and completed L3 context. A coincident level supplies context only. The engine assigns no score, counts no confirmations across sources and generates no entry.
  53  
  54  | Source | Publication and retirement |
  55  |---|---|
  56  | L0 | SnrFrame and CSnrZoneBook own the original pivot, merge, break and expiry decisions. A separate M15 record can track a breakout while the native zone awaits its originating close. |
  57  | L1 | Confirmed Part 2 lows create support and highs create resistance. Half-width is 0.30 H1 or 0.35 H4 ATR14 at confirmation. Originating closes through the far edge invalidate. Expire after 100 originating closes from the latest confirmation. |
  58  | L2 | At each H1 close use the latest 24 completed H1 highs and lows. Replace each side only when its price changes. An unchanged broken extreme stays retired. H1 closes through the far edge invalidate. |
  59  | L3 | Use scheduled M15 bids for the weekday-ending 17:00 NY FX day and complete local London 08–17 and NY 08–16 sessions. Skip the partial initial day and sessions missing any of 36 or 32 bars. FX days allow verified closures. Replace each period independently. M15 closes through the far edge invalidate. |
  60  
  61  L2 and L3 freeze half-width at 0.30 of the latest completed H1 ATR at publication. A replacement has a new lineage and increments its source-side version. L0 and L1 merge only overlapping same-side levels within their own symbol and frame, subject to a union width of at most 1.5 current originating ATR. Nearest centre wins, then earliest creation and stable ID. A merge preserves lineage, publishes new immutable bounds and resets visit history. The lineage creation time and the version confirmation time remain distinct.
  62  
  63  Observe a closing M15 bar against its opening versions before publishing H4, H1 and completed period changes. A visit starts on intersection from a prior close strictly outside the near edge. Inside closes continue that visit. A favourable close beyond the near edge counts as a bounce unless a far-edge pierce made it a reclaim. A close beyond the far edge records penetration. Retirement censors unfinished visits. Touch count never retires a level.
  64  
  65  CA1Levels.Active returns copies for the selected source. Pass true to include contextual levels. AtOpen returns the last M15 opening snapshot including context. Broken returns pending records with original geometry, direction, break time, cutoff and elapsed bars. Age is available in seconds and originating closes. Features include prior starts and clean bounces, last bounce time, seconds since bounce, clean exit clearance in exit-time M15 ATR, distance in price to the nearest 100-pip number and opposing same-source centre, and mean TR of the prior four M15 bars divided by the preceding eight-bar mean. Missing ratios and distances use EMPTY_VALUE internally and export as blank CSV cells. Missing bounce age uses -1.
  66  
  67  An M15 close at least 0.25 current M15 ATR beyond the resistance upper or support lower edge creates one BROKEN_AWAITING_RETEST record per selected version before the dated entry cutoff. A1-native versions leave the active book on that break. The break bar has elapsed count zero. Expire at the sixteenth subsequent M15 close, the earlier applicable broker or NY cutoff, or a strict close across the opposite edge, whichever comes first. Setup B independently qualifies a retest against the frozen original zone.
  68  
  69  ## Part 4 · Pattern observations
  70  
  71  Each symbol has separate H1 and M15 detectors. Use the Part 2 S1 search, bar indices for slopes and UTC timestamps for availability. At a shared close, publish context and levels before describing either pattern book. An instance key combines symbol, period, family, expected direction and ordered extreme/confirmation references. Candle keys use bar opens. Each new confirmed swing appends once. An old swing sequence cannot be re-evaluated after expiry.
  72  
  73  DEVELOPING records an observed second test. CONFIRMED means geometry is available. BROKEN_OUT requires a later completed close. INVALIDATED and EXPIRED remove the instance. A first later candle whose range touches the projected breakout line records a retest timestamp. This observation conveys no setup qualification. Freeze ATR14, anchors, slopes and references at detection. Geometric breakouts require a strict close beyond the projected line by 0.10 frozen ATR. Check invalidation first. The twelfth following close is the last breakout opportunity for P1–P4.
  74  
  75  | Family | Rules, mirrored for the opposite side |
  76  |---|---|
  77  | P1 | After confirmed A and B, log the first range intersecting A ±0.50 ATR at separation 4–40 bars with the required intervening move. A confirmed C must be within 0.50 ATR of A and B must clear both by at least 1 ATR. Preserve the developing ID as parent and use its ATR. The neckline is B. Invalidate beyond the outer extreme by 0.25 ATR, using A alone during development. |
  78  | P2 | Four alternating turns spanning 6–40 bars. Ascending highs differ by at most 0.30 ATR and lows rise at least 0.25 ATR. Freeze the mean high as resistance and project the low line. |
  79  | P3 | A pole of at least 2 ATR within ten bars precedes 3–15 consolidation bars. Fit each side by least squares on confirmed turns, including the pole endpoint. Require two points per side, both slopes against the impulse, difference at most 0.10 ATR/bar, positive width and 20–50% observed retracement. Invalidate past half the impulse, on an opposite close through the channel or on width collapse. |
  80  | P4 | Four alternating turns spanning 6–40 bars. Both slopes rise or both fall. The lower slope must exceed the upper. Rising wedges expect a downside break, falling wedges an upside break. |
  81  | P5 | A pin needs a positive range of at least 0.50 ATR and at least two thirds wick on the rejection side. Engulfing requires opposite bodies with inclusive containment. BIG_SHADOW independently requires strict full-range containment and a directional close in the outer third. Candle observations last until the next originating close. |
  82  | P6 | Strict inside high and low freeze the mother range. Direction stays neutral until a subsequent strict close outside it. Allow four M15 closes or one H1 close, including the final opportunity. |
  83  
  84  P2 and P4 require positive width and at least 25% narrowing between the later line start and earlier line end. A close beyond the opposite projected line by more than 0.25 frozen ATR or non-positive projected width invalidates them.
  85  
  86  The feed exposes current patterns as copies. The confluence interface supplies the minimum price distance from the extreme or projected breakout boundary to an active selected-source zone, intersection flags for that zone, opposing instance IDs, age, and both H4 and H1 swing directions and regimes. Equal distances resolve by zone ID. Proximity uses current M15 ATR. Pattern count has no effect on risk.
  87  
  88  [Three synthetic geometry examples](pattern-debug.png)
  89  
  90  ## Part 5 · Setup decisions
  91  
  92  The setup engine evaluates completed M15 bars in symbol order. Each candidate copies the signal and preceding candle, prior and current ATR, available H4/H1 context, opening zone version, timestamps, alignment IDs and structural invalidation. A zone published at the opening boundary is available once that boundary has been processed. Only the selected source is eligible. Earlier observations, including completed contacts, stay frozen when newer bars arrive.
  93  
  94  | Setup | Bullish qualification | Structural invalidation |
  95  |---|---|---|
  96  | A · REVERSAL | H1 range. Prior close above support. Low reaches the upper edge and penetrates at most 0.50 prior M15 ATR below support. A positive-range candle closes above support in its upper 35%. Classify penetration as SPRING and other contacts as BOUNCE. | Lower of signal low and zone lower edge |
  97  | B · BREAKOUT_RETEST | Pre-break H1 compression or transitional. Previous close at or below resistance upper edge. Bullish body at least half range and close strictly above the edge plus 0.25 pre-break M15 ATR. Freeze that ATR and zone. On bars 1–16 a low reaches the band or approaches within 0.10 frozen ATR. Close above the edge in the upper 40%. Cancel at cutoff or intervening close below the lower edge. | Lower of retest low and original lower edge |
  98  | C · TREND_CONTINUATION | H1 bullish trend. Confirmed M15 S1 low-to-high impulse within 12 bars and at least twice ATR at B confirmation. On bars 2–12 after confirmation require a 20–60% pullback, no breach of A, and an observed support contact within configured proximity. Bullish body at least half range and close above the preceding high. | Lowest observed pullback price including the trigger |
  99  
 100  Shorts mirror all inequalities. A retest wick may traverse the band if the close recovers it. B tracks the breakout independently of the Part 3 diagnostic threshold and consumes a qualified retest once. No breakout-candle entry is generated. C retains prior contact observations, including trigger-bar contact. For A and C the contacted version must remain active at pricing. B retains the original broken geometry.
 101  
 102  Use setup-specific H1 regimes by default. Regime-off still requires known analytical inputs. H4 provides context only. Pattern-off records observations without filtering. Aligned mode uses P1/P4/P5 for A, P2/P3/P4/P6 for B and P3/P5/P6 for C. Geometric-only requires appropriate P1–P4 geometry. Candle-only accepts a directional P5 or a broken-out P6. Developing P1 tests are eligible while active. Check the relevant geometric extreme or projected boundary against the candidate zone using decision-time M15 ATR. B records breakout-time IDs separately from the patterns available at the retest.
 103  
 104  Reject opposing eligible setups. Same-direction priority is B, A, C. Within a family use nearest centre, earliest creation, then stable ID. Journal suppression before execution checks. Any execution rejection consumes the choice. A and B share the original zone lineage lock. C uses the confirmed A/B swing pair. An owned partial fill locks the key for the FX day and a pending or unresolved intent occupies the symbol until reconciliation.
 105  
 106  Market pricing uses the first strictly later executable Ask for buys or Bid for sells. The tester checks tick chronology, session, availability, freshness, version and the 60-second deadline. A missed quote cannot be chased. Stop pricing uses one native tick beyond the signal extreme and checks the broker stop and freeze distances. Missed stops are rejected. Cancel on invalidation, cutoff or the second subsequent completed M15 bar. A cancellation request retains any reservation until the shared risk book receives terminal evidence.
 107  
 108  ## Part 6 · Risk, targets and management
 109  
 110  TradePlan.mqh buffers the Part 5 invalidation outward by 0.50 signal-close M15 ATR and rounds outward to a tick. Check broker distances and cap current Ask minus Bid at 10% of entry-to-stop distance. Use executable Ask/Bid or the pending trigger, OrderCalcProfit in account currency, commission and adverse slippage. Do not add spread again. Size downward to 0.5% equity and reject an unaffordable minimum. Reserve in the shared book and checkpoint before sending. Keep residual exposure until confirmed terminal evidence. Excess fill risk triggers cancellation and grid-safe reduction or liquidation.
 111  
 112  Price R is the distance from actual volume-weighted fill to original SL. Monetary R uses the shared ledger's planned cash risk per lot times executed volume. Fixed targets use 2R by default and are corrected for fill price. Structural targets use the closest known opposing H1/H4 near edge less 0.20 frozen H1 ATR for longs, plus for shorts. Freeze the snapshot at order admission. Only an absent opposing zone permits the logged 2R fallback. Measured moves project the frozen breakout centre-to-centre height from the broken centre, or the impulse from the pullback extreme. Cap at closer valid structure. Reject missing geometry and require net reward of at least 1.2 times cost-inclusive risk for structural and measured targets, including at fill.
 113  
 114  | Model | Exit behaviour |
 115  |---|---|
 116  | M0 | Original SL and selected TP |
 117  | M1 | At +1R close half, keep original SL and target +3R |
 118  | M2 | At +1R close half, verify the deal, then tighten to entry. After confirmation trail three completed M15 lows minus 0.20 current ATR, mirrored for shorts. No TP. |
 119  | M3 | At +1R trail the full position using the latest M15 S1 low confirmed after entry minus 0.50 current ATR, mirrored for shorts. No TP. |
 120  
 121  The selected target gates admission for all models. M1–M3 override the exit. If either half fails the broker grid, record the reason and select M0 before submission. Use Bid to sell and Ask to buy back. Only verified ticket-specific evidence advances partial and stop states. Never loosen SL. The profile supplies no separate remaining fee for break-even. Entry-price protection can still lose money.
 122  
 123  The coordinator services transactions, ticks and timer events. Cancel pending entries on invalidation, expiry, cutoff or a safety stop. Mandatory flatten and capital latches override all models. A recovered journal restores peak, reservations and ownership for cancellation and liquidation only. Unresolved ownership blocks new orders. No automatic restart of admissions or reset of the peak latch.
 124  
 125  ## Part 7 · Research evidence
 126  
 127  Every complete setup that reaches arbitration has a frozen decision snapshot. Rejected and suppressed setups receive one disposition each. Selected candidates wait for the first pricing, admission or terminal decision. An admitted pending order retains its signal ID through fill or cancellation. Routine failures are counted. No preliminary-condition trace, indicator stream or tick log is emitted.
 128  
 129  Use the actual position identifier, verified entry order and complete deal history to aggregate a single flat lifecycle. The entry snapshot uses the latest available closed frame and patterns, with the frozen signal snapshot as a fallback if subsequent frames have overtaken the fill. For excursions replay bounded tick slices only while the position was open. Use the actual exit deal price as the sole terminal observation. Exclude other ticks at that millisecond and all later ticks. Missing tick evidence stays blank. Tick completeness depends on tester history.
 130  
 131  The offline report verifies the independent account deal extract against each position, recorded charges, net cash and monetary R. It optionally checks the exported MT5 deal table. It keeps equity drawdown separate from the booked balance series. Group counts describe overlapping dimensions of the same portfolio. Use the [CSV dictionary](data-dictionary.md) for measurement definitions and limitations.
 132  
 133  ## Part 8 · Tester integration
 134  
 135  Require the designated hedging tester for simulated orders. The profile origin seeds analytical replay. Earlier closes build state and watches without creating journal candidates, orders or locks before tester start. Convert broker deal prices to integer points before calculating volume-weighted fills. Calculate milestone elapsed times on the same broker tick clock and export lifecycle timestamps in UTC. Tester CSVs go to Common Files. New A1 safety checkpoints use the exclusive Common Files journal under SnR_A1/state. Creation rejects existing IDs. Recovery requires explicit selection. Before creation, verify the scheduled origin, predecessor and closed warmup across all 21 series. Use the first scheduled H4 block at or after 77 days before the scoring year, retaining the first profile block for 2023. The normal 251-bar admission gate still applies.
 136  
 137  [Controlled tester instructions](tester-guide.md)
~~~~


## Dated exploratory profile

SnR_XM_ZAR_EXPLORATORY_2023_2024.tsv · SHA-256 c9750957b62dcb7f4640f455e3493842655333dc595be9d8ad482fed39c0be25

Offset fields are seconds relative to UTC. The first numeric column is the interval start. Identifying labels are omitted. Intervals shown intersect 2023-24. Application to actual broker history is UNVERIFIED.

|Line|UTC begin|UTC end|Clock offset|London|NY|
|---|---|---|---|---|---|
|5|2022-11-06 06:00:00|2023-03-12 07:00:00|7200|0|-18000|
|6|2023-03-12 07:00:00|2023-03-26 01:00:00|7200|0|-14400|
|7|2023-03-26 01:00:00|2023-10-29 01:00:00|10800|3600|-14400|
|8|2023-10-29 01:00:00|2023-11-05 06:00:00|7200|0|-14400|
|9|2023-11-05 06:00:00|2024-03-10 07:00:00|7200|0|-18000|
|10|2024-03-10 07:00:00|2024-03-31 01:00:00|7200|0|-14400|
|11|2024-03-31 01:00:00|2024-10-27 01:00:00|10800|3600|-14400|
|12|2024-10-27 01:00:00|2024-11-03 06:00:00|7200|0|-14400|
|13|2024-11-03 06:00:00|2025-01-02 00:00:00|7200|0|-18000|


### Calendar by date

W date is the civil date label. Hours are UTC. A zero end represents exclusion. Pair schedules are compared below. The rows share a single date listing when identical.

#### EURUSD

|Line|Date|Day|Open UTC|End UTC|Earlier cutoff UTC|
|---|---|---|---|---|---|
|470|2023-01-01|Sun|-|-|-|
|471|2023-01-02|Mon|-|-|-|
|472|2023-01-03|Tue|-|-|-|
|473|2023-01-04|Wed|05:00|22:00|-|
|474|2023-01-05|Thu|05:00|22:00|-|
|475|2023-01-06|Fri|05:00|21:45|-|
|476|2023-01-07|Sat|-|-|-|
|477|2023-01-08|Sun|-|-|-|
|478|2023-01-09|Mon|05:00|22:00|-|
|479|2023-01-10|Tue|05:00|22:00|-|
|480|2023-01-11|Wed|05:00|22:00|-|
|481|2023-01-12|Thu|05:00|22:00|-|
|482|2023-01-13|Fri|05:00|21:45|-|
|483|2023-01-14|Sat|-|-|-|
|484|2023-01-15|Sun|-|-|-|
|485|2023-01-16|Mon|-|-|-|
|486|2023-01-17|Tue|05:00|22:00|-|
|487|2023-01-18|Wed|05:00|22:00|-|
|488|2023-01-19|Thu|05:00|22:00|-|
|489|2023-01-20|Fri|05:00|21:45|-|
|490|2023-01-21|Sat|-|-|-|
|491|2023-01-22|Sun|-|-|-|
|492|2023-01-23|Mon|05:00|22:00|-|
|493|2023-01-24|Tue|05:00|22:00|-|
|494|2023-01-25|Wed|05:00|22:00|-|
|495|2023-01-26|Thu|-|-|-|
|496|2023-01-27|Fri|05:00|21:45|-|
|497|2023-01-28|Sat|-|-|-|
|498|2023-01-29|Sun|-|-|-|
|499|2023-01-30|Mon|05:00|22:00|-|
|500|2023-01-31|Tue|05:00|22:00|-|
|501|2023-02-01|Wed|05:00|22:00|-|
|502|2023-02-02|Thu|05:00|22:00|-|
|503|2023-02-03|Fri|05:00|21:45|-|
|504|2023-02-04|Sat|-|-|-|
|505|2023-02-05|Sun|-|-|-|
|506|2023-02-06|Mon|-|-|-|
|507|2023-02-07|Tue|05:00|22:00|-|
|508|2023-02-08|Wed|05:00|22:00|-|
|509|2023-02-09|Thu|05:00|22:00|-|
|510|2023-02-10|Fri|05:00|21:45|-|
|511|2023-02-11|Sat|-|-|-|
|512|2023-02-12|Sun|-|-|-|
|513|2023-02-13|Mon|05:00|22:00|-|
|514|2023-02-14|Tue|05:00|22:00|-|
|515|2023-02-15|Wed|05:00|22:00|-|
|516|2023-02-16|Thu|05:00|22:00|-|
|517|2023-02-17|Fri|05:00|21:45|-|
|518|2023-02-18|Sat|-|-|-|
|519|2023-02-19|Sun|-|-|-|
|520|2023-02-20|Mon|-|-|-|
|521|2023-02-21|Tue|05:00|22:00|-|
|522|2023-02-22|Wed|05:00|22:00|-|
|523|2023-02-23|Thu|05:00|22:00|-|
|524|2023-02-24|Fri|05:00|21:45|-|
|525|2023-02-25|Sat|-|-|-|
|526|2023-02-26|Sun|-|-|-|
|527|2023-02-27|Mon|05:00|22:00|-|
|528|2023-02-28|Tue|05:00|22:00|-|
|529|2023-03-01|Wed|05:00|22:00|-|
|530|2023-03-02|Thu|05:00|22:00|-|
|531|2023-03-03|Fri|05:00|21:45|-|
|532|2023-03-04|Sat|-|-|-|
|533|2023-03-05|Sun|-|-|-|
|534|2023-03-06|Mon|05:00|22:00|-|
|535|2023-03-07|Tue|05:00|22:00|-|
|536|2023-03-08|Wed|05:00|22:00|-|
|537|2023-03-09|Thu|05:00|22:00|-|
|538|2023-03-10|Fri|05:00|21:45|-|
|539|2023-03-11|Sat|-|-|-|
|540|2023-03-12|Sun|-|-|-|
|541|2023-03-13|Mon|04:00|21:00|-|
|542|2023-03-14|Tue|04:00|21:00|-|
|543|2023-03-15|Wed|04:00|21:00|-|
|544|2023-03-16|Thu|04:00|21:00|-|
|545|2023-03-17|Fri|04:00|20:45|-|
|546|2023-03-18|Sat|-|-|-|
|547|2023-03-19|Sun|-|-|-|
|548|2023-03-20|Mon|04:00|21:00|-|
|549|2023-03-21|Tue|04:00|21:00|-|
|550|2023-03-22|Wed|04:00|21:00|-|
|551|2023-03-23|Thu|04:00|21:00|-|
|552|2023-03-24|Fri|04:00|20:45|-|
|553|2023-03-25|Sat|-|-|-|
|554|2023-03-26|Sun|-|-|-|
|555|2023-03-27|Mon|04:00|21:00|-|
|556|2023-03-28|Tue|04:00|21:00|-|
|557|2023-03-29|Wed|04:00|21:00|-|
|558|2023-03-30|Thu|04:00|21:00|-|
|559|2023-03-31|Fri|04:00|20:45|-|
|560|2023-04-01|Sat|-|-|-|
|561|2023-04-02|Sun|-|-|-|
|562|2023-04-03|Mon|04:00|21:00|-|
|563|2023-04-04|Tue|04:00|21:00|-|
|564|2023-04-05|Wed|04:00|21:00|-|
|565|2023-04-06|Thu|04:00|21:00|-|
|566|2023-04-07|Fri|-|-|-|
|567|2023-04-08|Sat|-|-|-|
|568|2023-04-09|Sun|-|-|-|
|569|2023-04-10|Mon|-|-|-|
|570|2023-04-11|Tue|04:00|21:00|-|
|571|2023-04-12|Wed|04:00|21:00|-|
|572|2023-04-13|Thu|04:00|21:00|-|
|573|2023-04-14|Fri|04:00|20:45|-|
|574|2023-04-15|Sat|-|-|-|
|575|2023-04-16|Sun|-|-|-|
|576|2023-04-17|Mon|04:00|21:00|-|
|577|2023-04-18|Tue|04:00|21:00|-|
|578|2023-04-19|Wed|04:00|21:00|-|
|579|2023-04-20|Thu|04:00|21:00|-|
|580|2023-04-21|Fri|04:00|20:45|-|
|581|2023-04-22|Sat|-|-|-|
|582|2023-04-23|Sun|-|-|-|
|583|2023-04-24|Mon|04:00|21:00|-|
|584|2023-04-25|Tue|-|-|-|
|585|2023-04-26|Wed|04:00|21:00|-|
|586|2023-04-27|Thu|04:00|21:00|-|
|587|2023-04-28|Fri|04:00|20:45|-|
|588|2023-04-29|Sat|-|-|-|
|589|2023-04-30|Sun|-|-|-|
|590|2023-05-01|Mon|-|-|-|
|591|2023-05-02|Tue|-|-|-|
|592|2023-05-03|Wed|-|-|-|
|593|2023-05-04|Thu|-|-|-|
|594|2023-05-05|Fri|-|-|-|
|595|2023-05-06|Sat|-|-|-|
|596|2023-05-07|Sun|-|-|-|
|597|2023-05-08|Mon|-|-|-|
|598|2023-05-09|Tue|04:00|21:00|-|
|599|2023-05-10|Wed|04:00|21:00|-|
|600|2023-05-11|Thu|04:00|21:00|-|
|601|2023-05-12|Fri|04:00|20:45|-|
|602|2023-05-13|Sat|-|-|-|
|603|2023-05-14|Sun|-|-|-|
|604|2023-05-15|Mon|04:00|21:00|-|
|605|2023-05-16|Tue|04:00|21:00|-|
|606|2023-05-17|Wed|04:00|21:00|-|
|607|2023-05-18|Thu|04:00|21:00|-|
|608|2023-05-19|Fri|04:00|20:45|-|
|609|2023-05-20|Sat|-|-|-|
|610|2023-05-21|Sun|-|-|-|
|611|2023-05-22|Mon|04:00|21:00|-|
|612|2023-05-23|Tue|04:00|21:00|-|
|613|2023-05-24|Wed|04:00|21:00|-|
|614|2023-05-25|Thu|04:00|21:00|-|
|615|2023-05-26|Fri|04:00|20:45|-|
|616|2023-05-27|Sat|-|-|-|
|617|2023-05-28|Sun|-|-|-|
|618|2023-05-29|Mon|-|-|-|
|619|2023-05-30|Tue|04:00|21:00|-|
|620|2023-05-31|Wed|04:00|21:00|-|
|621|2023-06-01|Thu|04:00|21:00|-|
|622|2023-06-02|Fri|04:00|20:45|-|
|623|2023-06-03|Sat|-|-|-|
|624|2023-06-04|Sun|-|-|-|
|625|2023-06-05|Mon|04:00|21:00|-|
|626|2023-06-06|Tue|04:00|21:00|-|
|627|2023-06-07|Wed|04:00|21:00|-|
|628|2023-06-08|Thu|04:00|21:00|-|
|629|2023-06-09|Fri|04:00|20:45|-|
|630|2023-06-10|Sat|-|-|-|
|631|2023-06-11|Sun|-|-|-|
|632|2023-06-12|Mon|04:00|21:00|-|
|633|2023-06-13|Tue|04:00|21:00|-|
|634|2023-06-14|Wed|04:00|21:00|-|
|635|2023-06-15|Thu|04:00|21:00|-|
|636|2023-06-16|Fri|04:00|20:45|-|
|637|2023-06-17|Sat|-|-|-|
|638|2023-06-18|Sun|-|-|-|
|639|2023-06-19|Mon|-|-|-|
|640|2023-06-20|Tue|04:00|21:00|-|
|641|2023-06-21|Wed|04:00|21:00|-|
|642|2023-06-22|Thu|04:00|21:00|-|
|643|2023-06-23|Fri|04:00|20:45|-|
|644|2023-06-24|Sat|-|-|-|
|645|2023-06-25|Sun|-|-|-|
|646|2023-06-26|Mon|04:00|21:00|-|
|647|2023-06-27|Tue|04:00|21:00|-|
|648|2023-06-28|Wed|04:00|21:00|-|
|649|2023-06-29|Thu|04:00|21:00|-|
|650|2023-06-30|Fri|-|-|-|
|651|2023-07-01|Sat|-|-|-|
|652|2023-07-02|Sun|-|-|-|
|653|2023-07-03|Mon|04:00|21:00|-|
|654|2023-07-04|Tue|-|-|-|
|655|2023-07-05|Wed|04:00|21:00|-|
|656|2023-07-06|Thu|04:00|21:00|-|
|657|2023-07-07|Fri|04:00|20:45|-|
|658|2023-07-08|Sat|-|-|-|
|659|2023-07-09|Sun|-|-|-|
|660|2023-07-10|Mon|04:00|21:00|-|
|661|2023-07-11|Tue|04:00|21:00|-|
|662|2023-07-12|Wed|04:00|21:00|-|
|663|2023-07-13|Thu|04:00|21:00|-|
|664|2023-07-14|Fri|04:00|20:45|-|
|665|2023-07-15|Sat|-|-|-|
|666|2023-07-16|Sun|-|-|-|
|667|2023-07-17|Mon|04:00|21:00|-|
|668|2023-07-18|Tue|04:00|21:00|-|
|669|2023-07-19|Wed|04:00|21:00|-|
|670|2023-07-20|Thu|04:00|21:00|-|
|671|2023-07-21|Fri|04:00|20:45|-|
|672|2023-07-22|Sat|-|-|-|
|673|2023-07-23|Sun|-|-|-|
|674|2023-07-24|Mon|04:00|21:00|-|
|675|2023-07-25|Tue|04:00|21:00|-|
|676|2023-07-26|Wed|04:00|21:00|-|
|677|2023-07-27|Thu|04:00|21:00|-|
|678|2023-07-28|Fri|04:00|20:45|-|
|679|2023-07-29|Sat|-|-|-|
|680|2023-07-30|Sun|-|-|-|
|681|2023-07-31|Mon|04:00|21:00|-|
|682|2023-08-01|Tue|-|-|-|
|683|2023-08-02|Wed|04:00|21:00|-|
|684|2023-08-03|Thu|04:00|21:00|-|
|685|2023-08-04|Fri|04:00|20:45|-|
|686|2023-08-05|Sat|-|-|-|
|687|2023-08-06|Sun|-|-|-|
|688|2023-08-07|Mon|04:00|21:00|-|
|689|2023-08-08|Tue|04:00|21:00|-|
|690|2023-08-09|Wed|04:00|21:00|-|
|691|2023-08-10|Thu|04:00|21:00|-|
|692|2023-08-11|Fri|04:00|20:45|-|
|693|2023-08-12|Sat|-|-|-|
|694|2023-08-13|Sun|-|-|-|
|695|2023-08-14|Mon|04:00|21:00|-|
|696|2023-08-15|Tue|04:00|21:00|-|
|697|2023-08-16|Wed|04:00|21:00|-|
|698|2023-08-17|Thu|04:00|21:00|-|
|699|2023-08-18|Fri|04:00|20:45|-|
|700|2023-08-19|Sat|-|-|-|
|701|2023-08-20|Sun|-|-|-|
|702|2023-08-21|Mon|04:00|21:00|-|
|703|2023-08-22|Tue|04:00|21:00|-|
|704|2023-08-23|Wed|04:00|21:00|-|
|705|2023-08-24|Thu|04:00|21:00|-|
|706|2023-08-25|Fri|04:00|20:45|-|
|707|2023-08-26|Sat|-|-|-|
|708|2023-08-27|Sun|-|-|-|
|709|2023-08-28|Mon|-|-|-|
|710|2023-08-29|Tue|04:00|21:00|-|
|711|2023-08-30|Wed|04:00|21:00|-|
|712|2023-08-31|Thu|04:00|21:00|-|
|713|2023-09-01|Fri|04:00|20:45|-|
|714|2023-09-02|Sat|-|-|-|
|715|2023-09-03|Sun|-|-|-|
|716|2023-09-04|Mon|-|-|-|
|717|2023-09-05|Tue|04:00|21:00|-|
|718|2023-09-06|Wed|04:00|21:00|-|
|719|2023-09-07|Thu|04:00|21:00|-|
|720|2023-09-08|Fri|04:00|20:45|-|
|721|2023-09-09|Sat|-|-|-|
|722|2023-09-10|Sun|-|-|-|
|723|2023-09-11|Mon|04:00|21:00|-|
|724|2023-09-12|Tue|04:00|21:00|-|
|725|2023-09-13|Wed|04:00|21:00|-|
|726|2023-09-14|Thu|04:00|21:00|-|
|727|2023-09-15|Fri|04:00|20:45|-|
|728|2023-09-16|Sat|-|-|-|
|729|2023-09-17|Sun|-|-|-|
|730|2023-09-18|Mon|04:00|21:00|-|
|731|2023-09-19|Tue|04:00|21:00|-|
|732|2023-09-20|Wed|04:00|21:00|-|
|733|2023-09-21|Thu|04:00|21:00|-|
|734|2023-09-22|Fri|04:00|20:45|-|
|735|2023-09-23|Sat|-|-|-|
|736|2023-09-24|Sun|-|-|-|
|737|2023-09-25|Mon|04:00|21:00|-|
|738|2023-09-26|Tue|04:00|21:00|-|
|739|2023-09-27|Wed|04:00|21:00|-|
|740|2023-09-28|Thu|04:00|21:00|-|
|741|2023-09-29|Fri|04:00|20:45|-|
|742|2023-09-30|Sat|-|-|-|
|743|2023-10-01|Sun|-|-|-|
|744|2023-10-02|Mon|04:00|21:00|-|
|745|2023-10-03|Tue|04:00|21:00|-|
|746|2023-10-04|Wed|04:00|21:00|-|
|747|2023-10-05|Thu|04:00|21:00|-|
|748|2023-10-06|Fri|04:00|20:45|-|
|749|2023-10-07|Sat|-|-|-|
|750|2023-10-08|Sun|-|-|-|
|751|2023-10-09|Mon|-|-|-|
|752|2023-10-10|Tue|04:00|21:00|-|
|753|2023-10-11|Wed|04:00|21:00|-|
|754|2023-10-12|Thu|04:00|21:00|-|
|755|2023-10-13|Fri|04:00|20:45|-|
|756|2023-10-14|Sat|-|-|-|
|757|2023-10-15|Sun|-|-|-|
|758|2023-10-16|Mon|04:00|21:00|-|
|759|2023-10-17|Tue|04:00|21:00|-|
|760|2023-10-18|Wed|04:00|21:00|-|
|761|2023-10-19|Thu|04:00|21:00|-|
|762|2023-10-20|Fri|04:00|20:45|-|
|763|2023-10-21|Sat|-|-|-|
|764|2023-10-22|Sun|-|-|-|
|765|2023-10-23|Mon|04:00|21:00|-|
|766|2023-10-24|Tue|04:00|21:00|-|
|767|2023-10-25|Wed|04:00|21:00|-|
|768|2023-10-26|Thu|04:00|21:00|-|
|769|2023-10-27|Fri|04:00|20:45|-|
|770|2023-10-28|Sat|-|-|-|
|771|2023-10-29|Sun|-|-|-|
|772|2023-10-30|Mon|04:00|21:00|-|
|773|2023-10-31|Tue|04:00|21:00|-|
|774|2023-11-01|Wed|04:00|21:00|-|
|775|2023-11-02|Thu|04:00|21:00|-|
|776|2023-11-03|Fri|04:00|20:45|-|
|777|2023-11-04|Sat|-|-|-|
|778|2023-11-05|Sun|-|-|-|
|779|2023-11-06|Mon|05:00|22:00|-|
|780|2023-11-07|Tue|05:00|22:00|-|
|781|2023-11-08|Wed|05:00|22:00|-|
|782|2023-11-09|Thu|05:00|22:00|-|
|783|2023-11-10|Fri|-|-|-|
|784|2023-11-11|Sat|-|-|-|
|785|2023-11-12|Sun|-|-|-|
|786|2023-11-13|Mon|05:00|22:00|-|
|787|2023-11-14|Tue|05:00|22:00|-|
|788|2023-11-15|Wed|05:00|22:00|-|
|789|2023-11-16|Thu|05:00|22:00|-|
|790|2023-11-17|Fri|05:00|21:45|-|
|791|2023-11-18|Sat|-|-|-|
|792|2023-11-19|Sun|-|-|-|
|793|2023-11-20|Mon|05:00|22:00|-|
|794|2023-11-21|Tue|05:00|22:00|-|
|795|2023-11-22|Wed|05:00|22:00|-|
|796|2023-11-23|Thu|-|-|-|
|797|2023-11-24|Fri|-|-|-|
|798|2023-11-25|Sat|-|-|-|
|799|2023-11-26|Sun|-|-|-|
|800|2023-11-27|Mon|05:00|22:00|-|
|801|2023-11-28|Tue|05:00|22:00|-|
|802|2023-11-29|Wed|05:00|22:00|-|
|803|2023-11-30|Thu|05:00|22:00|-|
|804|2023-12-01|Fri|05:00|21:45|-|
|805|2023-12-02|Sat|-|-|-|
|806|2023-12-03|Sun|-|-|-|
|807|2023-12-04|Mon|05:00|22:00|-|
|808|2023-12-05|Tue|05:00|22:00|-|
|809|2023-12-06|Wed|05:00|22:00|-|
|810|2023-12-07|Thu|05:00|22:00|-|
|811|2023-12-08|Fri|05:00|21:45|-|
|812|2023-12-09|Sat|-|-|-|
|813|2023-12-10|Sun|-|-|-|
|814|2023-12-11|Mon|05:00|22:00|-|
|815|2023-12-12|Tue|05:00|22:00|-|
|816|2023-12-13|Wed|05:00|22:00|-|
|817|2023-12-14|Thu|05:00|22:00|-|
|818|2023-12-15|Fri|05:00|21:45|-|
|819|2023-12-16|Sat|-|-|-|
|820|2023-12-17|Sun|-|-|-|
|821|2023-12-18|Mon|05:00|22:00|-|
|822|2023-12-19|Tue|05:00|22:00|-|
|823|2023-12-20|Wed|05:00|22:00|-|
|824|2023-12-21|Thu|05:00|22:00|-|
|825|2023-12-22|Fri|05:00|21:45|-|
|826|2023-12-23|Sat|-|-|-|
|827|2023-12-24|Sun|-|-|-|
|828|2023-12-25|Mon|-|-|-|
|829|2023-12-26|Tue|-|-|-|
|830|2023-12-27|Wed|-|-|-|
|831|2023-12-28|Thu|-|-|-|
|832|2023-12-29|Fri|-|-|-|
|833|2023-12-30|Sat|-|-|-|
|834|2023-12-31|Sun|-|-|-|
|835|2024-01-01|Mon|-|-|-|
|836|2024-01-02|Tue|-|-|-|
|837|2024-01-03|Wed|-|-|-|
|838|2024-01-04|Thu|05:00|22:00|-|
|839|2024-01-05|Fri|05:00|21:45|-|
|840|2024-01-06|Sat|-|-|-|
|841|2024-01-07|Sun|-|-|-|
|842|2024-01-08|Mon|05:00|22:00|-|
|843|2024-01-09|Tue|05:00|22:00|-|
|844|2024-01-10|Wed|05:00|22:00|-|
|845|2024-01-11|Thu|05:00|22:00|-|
|846|2024-01-12|Fri|05:00|21:45|-|
|847|2024-01-13|Sat|-|-|-|
|848|2024-01-14|Sun|-|-|-|
|849|2024-01-15|Mon|-|-|-|
|850|2024-01-16|Tue|05:00|22:00|-|
|851|2024-01-17|Wed|05:00|22:00|-|
|852|2024-01-18|Thu|05:00|22:00|-|
|853|2024-01-19|Fri|05:00|21:45|-|
|854|2024-01-20|Sat|-|-|-|
|855|2024-01-21|Sun|-|-|-|
|856|2024-01-22|Mon|05:00|22:00|-|
|857|2024-01-23|Tue|05:00|22:00|-|
|858|2024-01-24|Wed|05:00|22:00|-|
|859|2024-01-25|Thu|05:00|22:00|-|
|860|2024-01-26|Fri|-|-|-|
|861|2024-01-27|Sat|-|-|-|
|862|2024-01-28|Sun|-|-|-|
|863|2024-01-29|Mon|05:00|22:00|-|
|864|2024-01-30|Tue|05:00|22:00|-|
|865|2024-01-31|Wed|05:00|22:00|-|
|866|2024-02-01|Thu|05:00|22:00|-|
|867|2024-02-02|Fri|05:00|21:45|-|
|868|2024-02-03|Sat|-|-|-|
|869|2024-02-04|Sun|-|-|-|
|870|2024-02-05|Mon|05:00|22:00|-|
|871|2024-02-06|Tue|-|-|-|
|872|2024-02-07|Wed|05:00|22:00|-|
|873|2024-02-08|Thu|05:00|22:00|-|
|874|2024-02-09|Fri|05:00|21:45|-|
|875|2024-02-10|Sat|-|-|-|
|876|2024-02-11|Sun|-|-|-|
|877|2024-02-12|Mon|05:00|22:00|-|
|878|2024-02-13|Tue|05:00|22:00|-|
|879|2024-02-14|Wed|05:00|22:00|-|
|880|2024-02-15|Thu|05:00|22:00|-|
|881|2024-02-16|Fri|05:00|21:45|-|
|882|2024-02-17|Sat|-|-|-|
|883|2024-02-18|Sun|-|-|-|
|884|2024-02-19|Mon|-|-|-|
|885|2024-02-20|Tue|05:00|22:00|-|
|886|2024-02-21|Wed|05:00|22:00|-|
|887|2024-02-22|Thu|05:00|22:00|-|
|888|2024-02-23|Fri|05:00|21:45|-|
|889|2024-02-24|Sat|-|-|-|
|890|2024-02-25|Sun|-|-|-|
|891|2024-02-26|Mon|05:00|22:00|-|
|892|2024-02-27|Tue|05:00|22:00|-|
|893|2024-02-28|Wed|05:00|22:00|-|
|894|2024-02-29|Thu|05:00|22:00|-|
|895|2024-03-01|Fri|05:00|21:45|-|
|896|2024-03-02|Sat|-|-|-|
|897|2024-03-03|Sun|-|-|-|
|898|2024-03-04|Mon|05:00|22:00|-|
|899|2024-03-05|Tue|05:00|22:00|-|
|900|2024-03-06|Wed|05:00|22:00|-|
|901|2024-03-07|Thu|05:00|22:00|-|
|902|2024-03-08|Fri|05:00|21:45|-|
|903|2024-03-09|Sat|-|-|-|
|904|2024-03-10|Sun|-|-|-|
|905|2024-03-11|Mon|04:00|21:00|-|
|906|2024-03-12|Tue|04:00|21:00|-|
|907|2024-03-13|Wed|04:00|21:00|-|
|908|2024-03-14|Thu|04:00|21:00|-|
|909|2024-03-15|Fri|04:00|20:45|-|
|910|2024-03-16|Sat|-|-|-|
|911|2024-03-17|Sun|-|-|-|
|912|2024-03-18|Mon|04:00|21:00|-|
|913|2024-03-19|Tue|04:00|21:00|-|
|914|2024-03-20|Wed|04:00|21:00|-|
|915|2024-03-21|Thu|04:00|21:00|-|
|916|2024-03-22|Fri|04:00|20:45|-|
|917|2024-03-23|Sat|-|-|-|
|918|2024-03-24|Sun|-|-|-|
|919|2024-03-25|Mon|04:00|21:00|-|
|920|2024-03-26|Tue|04:00|21:00|-|
|921|2024-03-27|Wed|04:00|21:00|-|
|922|2024-03-28|Thu|04:00|21:00|-|
|923|2024-03-29|Fri|-|-|-|
|924|2024-03-30|Sat|-|-|-|
|925|2024-03-31|Sun|-|-|-|
|926|2024-04-01|Mon|-|-|-|
|927|2024-04-02|Tue|04:00|21:00|-|
|928|2024-04-03|Wed|04:00|21:00|-|
|929|2024-04-04|Thu|04:00|21:00|-|
|930|2024-04-05|Fri|04:00|20:45|-|
|931|2024-04-06|Sat|-|-|-|
|932|2024-04-07|Sun|-|-|-|
|933|2024-04-08|Mon|04:00|21:00|-|
|934|2024-04-09|Tue|04:00|21:00|-|
|935|2024-04-10|Wed|04:00|21:00|-|
|936|2024-04-11|Thu|04:00|21:00|-|
|937|2024-04-12|Fri|04:00|20:45|-|
|938|2024-04-13|Sat|-|-|-|
|939|2024-04-14|Sun|-|-|-|
|940|2024-04-15|Mon|04:00|21:00|-|
|941|2024-04-16|Tue|04:00|21:00|-|
|942|2024-04-17|Wed|04:00|21:00|-|
|943|2024-04-18|Thu|04:00|21:00|-|
|944|2024-04-19|Fri|04:00|20:45|-|
|945|2024-04-20|Sat|-|-|-|
|946|2024-04-21|Sun|-|-|-|
|947|2024-04-22|Mon|04:00|21:00|-|
|948|2024-04-23|Tue|04:00|21:00|-|
|949|2024-04-24|Wed|04:00|21:00|-|
|950|2024-04-25|Thu|-|-|-|
|951|2024-04-26|Fri|04:00|20:45|-|
|952|2024-04-27|Sat|-|-|-|
|953|2024-04-28|Sun|-|-|-|
|954|2024-04-29|Mon|-|-|-|
|955|2024-04-30|Tue|-|-|-|
|956|2024-05-01|Wed|-|-|-|
|957|2024-05-02|Thu|-|-|-|
|958|2024-05-03|Fri|-|-|-|
|959|2024-05-04|Sat|-|-|-|
|960|2024-05-05|Sun|-|-|-|
|961|2024-05-06|Mon|-|-|-|
|962|2024-05-07|Tue|04:00|21:00|-|
|963|2024-05-08|Wed|04:00|21:00|-|
|964|2024-05-09|Thu|04:00|21:00|-|
|965|2024-05-10|Fri|04:00|20:45|-|
|966|2024-05-11|Sat|-|-|-|
|967|2024-05-12|Sun|-|-|-|
|968|2024-05-13|Mon|04:00|21:00|-|
|969|2024-05-14|Tue|04:00|21:00|-|
|970|2024-05-15|Wed|04:00|21:00|-|
|971|2024-05-16|Thu|04:00|21:00|-|
|972|2024-05-17|Fri|04:00|20:45|-|
|973|2024-05-18|Sat|-|-|-|
|974|2024-05-19|Sun|-|-|-|
|975|2024-05-20|Mon|04:00|21:00|-|
|976|2024-05-21|Tue|04:00|21:00|-|
|977|2024-05-22|Wed|04:00|21:00|-|
|978|2024-05-23|Thu|04:00|21:00|-|
|979|2024-05-24|Fri|04:00|20:45|-|
|980|2024-05-25|Sat|-|-|-|
|981|2024-05-26|Sun|-|-|-|
|982|2024-05-27|Mon|-|-|-|
|983|2024-05-28|Tue|04:00|21:00|-|
|984|2024-05-29|Wed|04:00|21:00|-|
|985|2024-05-30|Thu|04:00|21:00|-|
|986|2024-05-31|Fri|04:00|20:45|-|
|987|2024-06-01|Sat|-|-|-|
|988|2024-06-02|Sun|-|-|-|
|989|2024-06-03|Mon|04:00|21:00|-|
|990|2024-06-04|Tue|04:00|21:00|-|
|991|2024-06-05|Wed|04:00|21:00|-|
|992|2024-06-06|Thu|04:00|21:00|-|
|993|2024-06-07|Fri|04:00|20:45|-|
|994|2024-06-08|Sat|-|-|-|
|995|2024-06-09|Sun|-|-|-|
|996|2024-06-10|Mon|04:00|21:00|-|
|997|2024-06-11|Tue|04:00|21:00|-|
|998|2024-06-12|Wed|04:00|21:00|-|
|999|2024-06-13|Thu|04:00|21:00|-|
|1000|2024-06-14|Fri|04:00|20:45|-|
|1001|2024-06-15|Sat|-|-|-|
|1002|2024-06-16|Sun|-|-|-|
|1003|2024-06-17|Mon|04:00|21:00|-|
|1004|2024-06-18|Tue|04:00|21:00|-|
|1005|2024-06-19|Wed|-|-|-|
|1006|2024-06-20|Thu|04:00|21:00|-|
|1007|2024-06-21|Fri|04:00|20:45|-|
|1008|2024-06-22|Sat|-|-|-|
|1009|2024-06-23|Sun|-|-|-|
|1010|2024-06-24|Mon|04:00|21:00|-|
|1011|2024-06-25|Tue|04:00|21:00|-|
|1012|2024-06-26|Wed|04:00|21:00|-|
|1013|2024-06-27|Thu|04:00|21:00|-|
|1014|2024-06-28|Fri|04:00|20:45|-|
|1015|2024-06-29|Sat|-|-|-|
|1016|2024-06-30|Sun|-|-|-|
|1017|2024-07-01|Mon|-|-|-|
|1018|2024-07-02|Tue|04:00|21:00|-|
|1019|2024-07-03|Wed|04:00|21:00|-|
|1020|2024-07-04|Thu|-|-|-|
|1021|2024-07-05|Fri|04:00|20:45|-|
|1022|2024-07-06|Sat|-|-|-|
|1023|2024-07-07|Sun|-|-|-|
|1024|2024-07-08|Mon|04:00|21:00|-|
|1025|2024-07-09|Tue|04:00|21:00|-|
|1026|2024-07-10|Wed|04:00|21:00|-|
|1027|2024-07-11|Thu|04:00|21:00|-|
|1028|2024-07-12|Fri|04:00|20:45|-|
|1029|2024-07-13|Sat|-|-|-|
|1030|2024-07-14|Sun|-|-|-|
|1031|2024-07-15|Mon|04:00|21:00|-|
|1032|2024-07-16|Tue|04:00|21:00|-|
|1033|2024-07-17|Wed|04:00|21:00|-|
|1034|2024-07-18|Thu|04:00|21:00|-|
|1035|2024-07-19|Fri|04:00|20:45|-|
|1036|2024-07-20|Sat|-|-|-|
|1037|2024-07-21|Sun|-|-|-|
|1038|2024-07-22|Mon|04:00|21:00|-|
|1039|2024-07-23|Tue|04:00|21:00|-|
|1040|2024-07-24|Wed|04:00|21:00|-|
|1041|2024-07-25|Thu|04:00|21:00|-|
|1042|2024-07-26|Fri|04:00|20:45|-|
|1043|2024-07-27|Sat|-|-|-|
|1044|2024-07-28|Sun|-|-|-|
|1045|2024-07-29|Mon|04:00|21:00|-|
|1046|2024-07-30|Tue|04:00|21:00|-|
|1047|2024-07-31|Wed|04:00|21:00|-|
|1048|2024-08-01|Thu|-|-|-|
|1049|2024-08-02|Fri|04:00|20:45|-|
|1050|2024-08-03|Sat|-|-|-|
|1051|2024-08-04|Sun|-|-|-|
|1052|2024-08-05|Mon|04:00|21:00|-|
|1053|2024-08-06|Tue|04:00|21:00|-|
|1054|2024-08-07|Wed|04:00|21:00|-|
|1055|2024-08-08|Thu|04:00|21:00|-|
|1056|2024-08-09|Fri|04:00|20:45|-|
|1057|2024-08-10|Sat|-|-|-|
|1058|2024-08-11|Sun|-|-|-|
|1059|2024-08-12|Mon|04:00|21:00|-|
|1060|2024-08-13|Tue|04:00|21:00|-|
|1061|2024-08-14|Wed|04:00|21:00|-|
|1062|2024-08-15|Thu|04:00|21:00|-|
|1063|2024-08-16|Fri|04:00|20:45|-|
|1064|2024-08-17|Sat|-|-|-|
|1065|2024-08-18|Sun|-|-|-|
|1066|2024-08-19|Mon|04:00|21:00|-|
|1067|2024-08-20|Tue|04:00|21:00|-|
|1068|2024-08-21|Wed|04:00|21:00|-|
|1069|2024-08-22|Thu|04:00|21:00|-|
|1070|2024-08-23|Fri|04:00|20:45|-|
|1071|2024-08-24|Sat|-|-|-|
|1072|2024-08-25|Sun|-|-|-|
|1073|2024-08-26|Mon|-|-|-|
|1074|2024-08-27|Tue|04:00|21:00|-|
|1075|2024-08-28|Wed|04:00|21:00|-|
|1076|2024-08-29|Thu|04:00|21:00|-|
|1077|2024-08-30|Fri|04:00|20:45|-|
|1078|2024-08-31|Sat|-|-|-|
|1079|2024-09-01|Sun|-|-|-|
|1080|2024-09-02|Mon|-|-|-|
|1081|2024-09-03|Tue|04:00|21:00|-|
|1082|2024-09-04|Wed|04:00|21:00|-|
|1083|2024-09-05|Thu|04:00|21:00|-|
|1084|2024-09-06|Fri|04:00|20:45|-|
|1085|2024-09-07|Sat|-|-|-|
|1086|2024-09-08|Sun|-|-|-|
|1087|2024-09-09|Mon|04:00|21:00|-|
|1088|2024-09-10|Tue|04:00|21:00|-|
|1089|2024-09-11|Wed|04:00|21:00|-|
|1090|2024-09-12|Thu|04:00|21:00|-|
|1091|2024-09-13|Fri|04:00|20:45|-|
|1092|2024-09-14|Sat|-|-|-|
|1093|2024-09-15|Sun|-|-|-|
|1094|2024-09-16|Mon|04:00|21:00|-|
|1095|2024-09-17|Tue|04:00|21:00|-|
|1096|2024-09-18|Wed|04:00|21:00|-|
|1097|2024-09-19|Thu|04:00|21:00|-|
|1098|2024-09-20|Fri|04:00|20:45|-|
|1099|2024-09-21|Sat|-|-|-|
|1100|2024-09-22|Sun|-|-|-|
|1101|2024-09-23|Mon|04:00|21:00|-|
|1102|2024-09-24|Tue|04:00|21:00|-|
|1103|2024-09-25|Wed|04:00|21:00|-|
|1104|2024-09-26|Thu|04:00|21:00|-|
|1105|2024-09-27|Fri|04:00|20:45|-|
|1106|2024-09-28|Sat|-|-|-|
|1107|2024-09-29|Sun|-|-|-|
|1108|2024-09-30|Mon|04:00|21:00|-|
|1109|2024-10-01|Tue|04:00|21:00|-|
|1110|2024-10-02|Wed|04:00|21:00|-|
|1111|2024-10-03|Thu|04:00|21:00|-|
|1112|2024-10-04|Fri|04:00|20:45|-|
|1113|2024-10-05|Sat|-|-|-|
|1114|2024-10-06|Sun|-|-|-|
|1115|2024-10-07|Mon|04:00|21:00|-|
|1116|2024-10-08|Tue|04:00|21:00|-|
|1117|2024-10-09|Wed|04:00|21:00|-|
|1118|2024-10-10|Thu|04:00|21:00|-|
|1119|2024-10-11|Fri|04:00|20:45|-|
|1120|2024-10-12|Sat|-|-|-|
|1121|2024-10-13|Sun|-|-|-|
|1122|2024-10-14|Mon|-|-|-|
|1123|2024-10-15|Tue|04:00|21:00|-|
|1124|2024-10-16|Wed|04:00|21:00|-|
|1125|2024-10-17|Thu|04:00|21:00|-|
|1126|2024-10-18|Fri|04:00|20:45|-|
|1127|2024-10-19|Sat|-|-|-|
|1128|2024-10-20|Sun|-|-|-|
|1129|2024-10-21|Mon|04:00|21:00|-|
|1130|2024-10-22|Tue|04:00|21:00|-|
|1131|2024-10-23|Wed|04:00|21:00|-|
|1132|2024-10-24|Thu|04:00|21:00|-|
|1133|2024-10-25|Fri|04:00|20:45|-|
|1134|2024-10-26|Sat|-|-|-|
|1135|2024-10-27|Sun|-|-|-|
|1136|2024-10-28|Mon|04:00|21:00|-|
|1137|2024-10-29|Tue|04:00|21:00|-|
|1138|2024-10-30|Wed|04:00|21:00|-|
|1139|2024-10-31|Thu|04:00|21:00|-|
|1140|2024-11-01|Fri|04:00|20:45|-|
|1141|2024-11-02|Sat|-|-|-|
|1142|2024-11-03|Sun|-|-|-|
|1143|2024-11-04|Mon|05:00|22:00|-|
|1144|2024-11-05|Tue|05:00|22:00|-|
|1145|2024-11-06|Wed|05:00|22:00|-|
|1146|2024-11-07|Thu|05:00|22:00|-|
|1147|2024-11-08|Fri|05:00|21:45|-|
|1148|2024-11-09|Sat|-|-|-|
|1149|2024-11-10|Sun|-|-|-|
|1150|2024-11-11|Mon|-|-|-|
|1151|2024-11-12|Tue|05:00|22:00|-|
|1152|2024-11-13|Wed|05:00|22:00|-|
|1153|2024-11-14|Thu|05:00|22:00|-|
|1154|2024-11-15|Fri|05:00|21:45|-|
|1155|2024-11-16|Sat|-|-|-|
|1156|2024-11-17|Sun|-|-|-|
|1157|2024-11-18|Mon|05:00|22:00|-|
|1158|2024-11-19|Tue|05:00|22:00|-|
|1159|2024-11-20|Wed|05:00|22:00|-|
|1160|2024-11-21|Thu|05:00|22:00|-|
|1161|2024-11-22|Fri|05:00|21:45|-|
|1162|2024-11-23|Sat|-|-|-|
|1163|2024-11-24|Sun|-|-|-|
|1164|2024-11-25|Mon|05:00|22:00|-|
|1165|2024-11-26|Tue|05:00|22:00|-|
|1166|2024-11-27|Wed|05:00|22:00|-|
|1167|2024-11-28|Thu|-|-|-|
|1168|2024-11-29|Fri|-|-|-|
|1169|2024-11-30|Sat|-|-|-|
|1170|2024-12-01|Sun|-|-|-|
|1171|2024-12-02|Mon|05:00|22:00|-|
|1172|2024-12-03|Tue|05:00|22:00|-|
|1173|2024-12-04|Wed|05:00|22:00|-|
|1174|2024-12-05|Thu|05:00|22:00|-|
|1175|2024-12-06|Fri|05:00|21:45|-|
|1176|2024-12-07|Sat|-|-|-|
|1177|2024-12-08|Sun|-|-|-|
|1178|2024-12-09|Mon|05:00|22:00|-|
|1179|2024-12-10|Tue|05:00|22:00|-|
|1180|2024-12-11|Wed|05:00|22:00|-|
|1181|2024-12-12|Thu|05:00|22:00|-|
|1182|2024-12-13|Fri|05:00|21:45|-|
|1183|2024-12-14|Sat|-|-|-|
|1184|2024-12-15|Sun|-|-|-|
|1185|2024-12-16|Mon|05:00|22:00|-|
|1186|2024-12-17|Tue|05:00|22:00|-|
|1187|2024-12-18|Wed|05:00|22:00|-|
|1188|2024-12-19|Thu|05:00|22:00|-|
|1189|2024-12-20|Fri|05:00|21:45|-|
|1190|2024-12-21|Sat|-|-|-|
|1191|2024-12-22|Sun|-|-|-|
|1192|2024-12-23|Mon|05:00|22:00|-|
|1193|2024-12-24|Tue|-|-|-|
|1194|2024-12-25|Wed|-|-|-|
|1195|2024-12-26|Thu|-|-|-|
|1196|2024-12-27|Fri|-|-|-|
|1197|2024-12-28|Sat|-|-|-|
|1198|2024-12-29|Sun|-|-|-|
|1199|2024-12-30|Mon|-|-|-|
|1200|2024-12-31|Tue|-|-|-|


GBPUSD matches EURUSD on all 731 rows.

USDJPY matches EURUSD on all 731 rows.

USDCHF matches EURUSD on all 731 rows.

USDCAD matches EURUSD on all 731 rows.

AUDUSD matches EURUSD on all 731 rows.

NZDUSD matches EURUSD on all 731 rows.

## Entry-price differences

Join trades.csv to signals.csv by sid within the same run. Signed difference is direction times (fill minus entry), in native quoted price units. Positive means adverse. The stop-entry reference is a trigger. These differences do not isolate the cause or model latency. Exit slippage against unrecorded executable quotes is UNVERIFIED.

|Run|Pair|Trades|Joined|Minimum|Mean|Maximum|
|---|---|---|---|---|---|---|
|A1-00-DEV-001-1672531200-2023|EURUSD|20|20|0.0|0.0|0.0|
|A1-00-DEV-001-1672531200-2023|GBPUSD|18|18|-0.0|0.0|-0.0|
|A1-00-DEV-001-1672531200-2023|USDJPY|19|19|0.0|0.0|0.0|
|A1-00-DEV-001-1672531200-2023|USDCHF|16|16|-0.0|0.0|-0.0|
|A1-00-DEV-001-1672531200-2023|USDCAD|15|15|0.0|0.0|0.0|
|A1-00-DEV-001-1672531200-2023|AUDUSD|15|15|-0.0|0.0|-0.0|
|A1-00-DEV-001-1672531200-2023|NZDUSD|10|10|0.0|0.0|0.0|
|A1-00-DEV-001-1672531200-38|EURUSD|20|20|0.0|0.0|0.0|
|A1-00-DEV-001-1672531200-38|GBPUSD|18|18|-0.0|0.0|-0.0|
|A1-00-DEV-001-1672531200-38|USDJPY|19|19|0.0|0.0|0.0|
|A1-00-DEV-001-1672531200-38|USDCHF|16|16|-0.0|0.0|-0.0|
|A1-00-DEV-001-1672531200-38|USDCAD|15|15|0.0|0.0|0.0|
|A1-00-DEV-001-1672531200-38|AUDUSD|15|15|-0.0|0.0|-0.0|
|A1-00-DEV-001-1672531200-38|NZDUSD|10|10|0.0|0.0|0.0|
|A1iso241217a-1704067200-296|USDCHF|1|1|0.0|0.0|0.0|
|A1iso241217a-1704067200-296|AUDUSD|1|1|-0.0|0.0|-0.0|
|A1iso241217b-1704067200-133|USDCHF|1|1|0.0|0.0|0.0|
|A1iso241217b-1704067200-133|AUDUSD|1|1|-0.0|0.0|-0.0|
|A1pending222954-1712620800-209|EURUSD|1|1|2e-05|2e-05|2e-05|
|A1pending222954-1712620800-209|AUDUSD|2|2|-0.0|5e-06|1e-05|
|A1smoke222719-1712620800-76|EURUSD|1|1|-0.0|0.0|-0.0|
|A1smoke222719-1712620800-76|USDJPY|1|1|0.0|0.0|0.0|
|A1smoke222719-1712620800-76|AUDUSD|1|1|-0.0|0.0|-0.0|
|A1smoke222900-1712620800-319|EURUSD|1|1|-0.0|0.0|-0.0|
|A1smoke222900-1712620800-319|USDJPY|1|1|0.0|0.0|0.0|
|A1smoke222900-1712620800-319|AUDUSD|1|1|-0.0|0.0|-0.0|

