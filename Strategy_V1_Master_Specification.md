# Support & Resistance Forex EA — Strategy V1.0 Master Specification

**Status:** Research baseline frozen for implementation and validation, subject to owner approval. Not approved for live trading.  
**Inputs:** `Reserch.md` (Modules 1–7), Phase 2 draft, `audit.md` (Modules 8.1–8.4).  
**Purpose:** Define one deterministic baseline, isolate alternative hypotheses, and establish the requirements for an MT5/MQL5 implementation. No code or backtest results are included.

## 1. Decision register and evidence

Confirmed by the project owner: Forex, MT5/MQL5, multi-pair day trading, H4 context / H1 setup / M15 confirmation, London and New York sessions, risk budget 0.5% of current equity per trade, no overnight positions. No martingale, grid, averaging down, lookahead or unjustified complexity. All other numbers below are design defaults, not empirical optima. Owner approval is required for revised risk policy and the validation gates.

The audit reports price reaction effects, prior bounce memory and time decay. Osler (2000) examined published FX levels, not our pivot engine. Chung and Bellotti (2021) examined a different algorithm and conditional bounce probabilities, not our executable entry/exit strategy. These are motivations for experiments rather than proofs of tradable profitability. Osler's reported persistence for at least five business days is not a universal expiration threshold. The audit's exact estimates, citation-number mappings and other book claims have not been independently verified. The spot FX market is fragmented; candle geometry does not establish institutional intent or actual order-book depth.

| Audit proposal | Disposition | Rationale |
|---|---|---|
| Closed bars, confirmed pivots, ATR zones, frozen setup geometry | Keep | Deterministic causal implementation; predictive value still untested |
| Shorter H4 zone horizon | Test | Separate zone age from H4 trend lookback; H4 zones are context-only in baseline |
| Trend persistence and range trades | Test separately | More opportunities need not mean better expectancy |
| Bounce count/age weighting | Log, then test | Evidence motivates features, not specific weights; no score in baseline |
| Role reversal, boundary piercing | Separate entry models | Do not redefine the control model |
| Pending stop orders | Compare | Stop orders also cross spreads and can slip; confirmation may worsen entry |
| Pin/engulfing geometry | Test separately | No proven incremental benefit |
| Wider SL buffer | Modify provisional default; retain original as comparator | 0.5 ATR vs 0.1 ATR; neither established superior |
| Partial exits, breakeven, trailing | Defer until entry edge established | Changes payoff distribution; not a free risk reduction |
| DST normalization | Keep and specify | Operational necessity already in draft |
| News filter | Test before production candidate is frozen | Avoid live-only strategy changes |
| 10% drawdown breaker | Adopt provisionally | Capital policy, not an evidence-derived optimal threshold |
| Bootstrap, control levels, search accounting | Adopt | Strengthens validation; does not prove profitability |
| 100 OOS trades each pair, 60% WFE hard gate | Reject as universal gates | Sample adequacy depends on dependence/effect size; WFE denominator can be unstable |

## 2. Baseline configuration (A0)

| Setting | Default | Status |
|---|---|---|
| Pair universe | EURUSD, GBPUSD, USDJPY, USDCHF, USDCAD, AUDUSD, NZDUSD | Proposed |
| H4 pivots L/R; structure lookback | 5/3; 100 closed bars | Proposed |
| H1 pivots L/R; structure lookback | 3/2; 100 closed bars | Proposed |
| H4/H1 zone age limit | 100 originating closed bars from latest constituent confirmation | Proposed |
| ATR period | 14, Wilder smoothing | Proposed |
| H4/H1 zone half-width | 0.35 / 0.30 ATR | Proposed |
| Maximum merged zone total width | 1.5 originating ATR at merge decision | Proposed |
| Directional alignment | Strict H4 + H1 | Proposed |
| Entry | Single M15 ordinary rejection; market order | Proposed |
| SL buffer | 0.50 M15 ATR (original 0.10 retained as experiment) | Proposed, revised |
| Target | 2 times initial price stop distance | Proposed |
| Spread limit | 10% of executable entry-to-stop price distance | Proposed |
| Risk per trade | 0.5% current equity maximum planned loss | Confirmed |
| Aggregate open/reserved initial risk | 1.5% current equity | Proposed |
| Daily loss threshold | 1.5% start-of-day equity | Proposed |
| Directional currency risk | 1.0% current equity per currency per direction | Proposed |
| Concurrent positions/reservations | 3 total; 1 per symbol | Proposed |
| Account peak-to-trough breaker | 10%, latched; no automatic restart | Proposed, revised |
| Repeat entries | One filled entry per zone lineage per trading day | Proposed |
| Entry windows | London 08:00–17:00; New York 08:00–16:00, local | Proposed |
| Mandatory flatten | 16:45 America/New_York or earlier broker-safe cutoff | Proposed |
| Trading day boundary | 17:00 America/New_York | Proposed |
| Max signal processing delay | 60 seconds from M15 scheduled close | Proposed operational default |
| News filter | Off in A0; independent experiment | Proposed |
| Partial/trailing/breakeven/role flip/strength scoring | Off | Proposed |

Same parameters for all symbols initially. Resolve broker suffixes explicitly. No pair removal or per-pair tuning based on final holdout. No live trading mode enabled by this specification.

## 3. Data, pivots and market state

- Use chronological broker bid OHLC bars for signal geometry and executable bid/ask ticks for orders. Use fully closed H4/H1/M15 bars only for structure, zones and signals; live quotes are allowed for spread, risk, execution and exits. A forming bar is not intrinsically lookahead but is excluded for deterministic closed-bar signals.
- A pivot high at bar p is strictly greater than the highs of L older and R newer completed bars; pivot low is strictly lower than the corresponding lows. Equal highs/lows do not qualify. If a candle qualifies both ways, record both independently. A pivot becomes available only at close of the Rth later bar; never backdate availability to the pivot candle. In MT5 series indexing with newest completed bar at shift 1, the newest eligible candidate is shift R+1.
- Use two most recent confirmed highs and two most recent confirmed lows whose pivot bars fall within the latest 100 closed bars. Uptrend if both increase; downtrend if both decrease; otherwise neutral. Insufficient history = unknown. No assumption that highs and lows alternate. A neutral state is not automatically a proven range.
- Bullish H4 and H1 permit longs only; bearish H4 and H1 permit shorts only. Otherwise no entry. Use states known at signal close, including a newly completed higher-timeframe bar at that same timestamp. No historical mapping to future completed HTF candles.
- ATR uses the latest closed bar at the decision timestamp. Require adequate history for pivots and ATR and deterministic indicator warmup (at least 250 prior bars per timeframe, or more if convergence testing requires). Replay zone events chronologically from earlier warmup history, no trades during warmup; initialize identical state for each split without using future information. Zone creation/expiry must not use a retrospectively reconstructed history.

## 4. Zone engine

1. Create support from confirmed low, resistance from confirmed high. Center = pivot price; bounds = center ± multiplier × ATR(14) at confirmation. Store symbol, timeframe, type, stable ID, constituent pivot IDs, creation/confirmation timestamp, version and lifecycle state. No cross-timeframe or cross-symbol merging.
2. Do not create a zone if any already known originating-timeframe close from the pivot bar through confirmation crossed its far boundary. A pivot processed once must not re-create a retired zone. Record its rejection reason.
3. On a new pivot, find active same-type overlapping zones. Merge with nearest center (midpoint of bounds); tie-break oldest creation timestamp then lowest stable ID. Consider only candidates whose union is within 1.5 ATR at merge decision. Union bounds = minimum lower and maximum upper; center = midpoint. Merge with one candidate only per pivot. Do not shrink or expand later due to ATR alone. Retain constituent history and update version; inherit daily entry lock. If no candidate qualifies, create a new zone. Process highs before lows and pivots oldest to newest when simultaneous; deterministic tie-breaks throughout.
4. At each originating timeframe close, invalidate active support if close strictly below lower bound; invalidate resistance if close strictly above upper bound. Invalidate existing zones before creating/merging newly confirmed pivots. Expire at 100 completed originating bars after latest constituent confirmation (count bars, not elapsed calendar hours). Broken or expired zones are retired, not automatically flipped. If a newly merged boundary would be already invalid at the current close, retire it immediately.
5. H4 zones are recorded as context, including nearest opposing zone and H1 overlap, but are not entry filters in A0. H1 zones are tradable. Record geometry before the M15 signal bar opens; use this immutable snapshot for signal evaluation. If zone retires or its version changes by execution time, discard the signal. A zone created at the signal bar opening boundary is eligible only if its confirmation is already processed at that boundary; none created during the signal candle is eligible.
6. Log post-creation visits separately from constituent pivot count. A support visit starts from a prior M15 close above upper boundary when the next candle range intersects the zone; resistance mirrors this. Consecutive inside candles form one visit until close exits. Record whether a far-boundary excursion occurred, close-side exit, age, dwell, and excursion. Ordinary bounce = favorable close exit without far-boundary excursion; reclaim = favorable exit after excursion; penetration = adverse close exit; unresolved visits at retirement/merge are censored. Count only completed events available before a new signal for predictive features. Never credit the current signal's bounce to its prior-bounce feature. On merge retain versioned constituent event history; restart merged-version visit counters rather than blindly summing duplicates; preserve entry locks.

## 5. Baseline entry model A0

At a newly closed M15 bar with prior close Cprev, signal high H, low L and close C, and pre-existing active H1 zone [a,b]:

Long: H4 bullish AND H1 bullish; support zone; Cprev > b; a <= L <= b; C > b.

Short: H4 bearish AND H1 bearish; resistance zone; Cprev < a; a <= H <= b; C < a.

No compulsory candle color, wick ratio, body shape, penetration or higher-timeframe zone overlap. All conditions apply at signal evaluation; zone version and state must remain valid at submission. For multiple qualifying zones, choose smallest absolute distance from signal close to center, then oldest zone, then ID. No fallback to another zone when the selected signal is rejected. One decision per symbol and bar; simultaneous signals across symbols processed in fixed configured universe order, with sensitivity to ordering reported.

Enter at the first available fresh executable quote after signal close (buy Ask, sell Bid), no later than 60 seconds. Do not use the signal close as a guaranteed fill. Reject if current executable quote is no longer on favorable side of the zone, stale/missing, market closed, trade disabled, or any risk/price condition fails. No delayed chasing or resubmitting a rejected entry. Reserve risk before submission; handle uncertain order status by reconciliation, never blindly duplicate. A partial fill counts as an entry. Any filled entry locks the zone lineage until next trading day, including successor merged zones. Only one EA position/reservation per symbol.

## 6. Stops, target, sizing and execution

At signal close calculate B = 0.50 × ATR(14,M15). Buy SL = a − B, sell SL = b + B, in quote price units. Use the bid-chart boundary as reference; for sell stop (triggered on ask), add entry quote spread to the raw sell SL so the intended bid-chart clearance is approximated at entry. Variable spread can still trigger earlier/later. Round SL outward to a valid tick, then calculate planned stop distance D from executable entry quote. Reject invalid/nonpositive D, broker minimum distance or volume/margin violations; do not silently widen a stop to get a trade accepted. Check spread <= 0.10 × D using current quote. Stop-loss and TP are server-side protective orders where supported.

Gross target from actual fill: buy TP = fill + 2 × abs(fill−SL); sell TP = fill − 2 × abs(fill−SL), rounded outward to tick. Attach protective stop with entry; use provisional target based on requested price and reconcile to actual fill where permitted. If protection cannot be confirmed, close the exposure promptly and latch an execution fault until reconciled. Never widen SL. No partial exits, breakeven or trailing in A0. Exit at SL, TP, mandatory flatten or risk emergency only.

Risk budget = 0.005 × current equity. Estimate one-lot adverse stop loss in account currency using instrument contract and currency conversion (e.g., OrderCalcProfit), using executable prices; add round-turn commission and explicit adverse-slippage allowance, without counting spread twice. Floor volume to valid broker step. Below minimum volume = no trade. Respect max volume, free margin and broker order checks. Do not round up. Preflight recompute before order and reconcile fill; if realized planned exposure exceeds cap after adverse fill, reduce to compliant volume if possible, else close and record breach. Gaps and failed orders can exceed planned risk.

Broker commission, slippage allowance, quote freshness, permitted deviation and trading constraints must be supplied in the run configuration; no fabricated defaults for an unidentified broker. Persist broker responses, requested/filled prices and costs. Gross price R and net realized R are distinct: net R = realized account-currency P&L including fees / initial planned monetary risk of executed volume.

## 7. Portfolio and emergency controls

Use a single central risk manager across all seven symbols. Reserve slots and risk for any submitted/unresolved orders. Aggregate initial risk = sum of initial planned money loss of open positions plus reservations (no reduction for floating profit). Cap at 1.5% current equity. Assign each trade's full planned risk to its long currency bucket and short currency bucket; each bucket <=1% current equity. Do not net opposing buckets. This is a risk-allocation proxy, not a measured correlation or notional exposure model. Three simultaneous slots max, one per symbol. No new orders if caps would be exceeded; equity changes can cause cap drift and must be logged.

Use dedicated account for EA research/deployment; account equity drives daily and peak limits, but only close EA-owned positions/orders. Do not trade a symbol with unrelated positions/orders (especially on netting accounts). Track owner magic and tickets, reconcile transactions and persist state across restart. If ownership or risk state cannot be reconstructed, fail closed for entries. Risk exits continue.

Daily reference E_day = equity at 17:00 NY day boundary (capture first available reliable snapshot if no tick, log discrepancy). Daily floor = 0.985 × E_day. On equity <= floor, cancel EA pending orders, close EA positions, latch until next trading-day boundary and confirmed flat. Before any entry, require equity minus conservative remaining downside to existing stops and proposed trade risk >= floor. Remaining downside measured from current liquidation value to stop plus remaining costs/slippage allowance; do not count already realized or already floating losses twice. Daily threshold is not a guarantee. On startup without a recoverable baseline, do not enter until next reliable day boundary. Adjust external cash flows or require manual reset; no deposits/withdrawals in tests.

Peak equity E_peak = maximum observed account equity since explicitly authorized run start; update on equity observations and persist. At equity <= 0.90 × E_peak, cancel orders, close EA positions, latch indefinitely pending manual investigation and explicit reset. A triggered breaker fails the production validation gate even if realized drawdown is below a separate stress budget. Initial peak is starting equity, not a rolling daily peak. Risk checks run independently of signal bars on ticks/timer and after transactions. Emergency retry until flat where market access permits; log and alert failures. No automatic restart after peak breaker.

## 8. Sessions and mandatory closure

Use date-aware Europe/London and America/New_York timezone rules, translated from historical broker server time via a verified offset schedule. No fixed UTC offsets across DST; no assumption that workstation time equals broker time. Windows start inclusive, end exclusive; eligible weekdays Monday–Friday in New York and corresponding session local dates. London 08:00–17:00 OR NY 08:00–16:00 local, additionally no new entries at/after 16:00 NY. Use earlier cutoff if broker session close requires it. Signal and order submission must both be eligible; no double count in overlap. Friday closure mandatory.

Flatten at 16:45 NY (or at least 15 minutes before earlier broker closing time); cancel pending orders and close owned positions. Retry overdue orders even after cutoff or reconnect; entry remains blocked until overdue exposure resolved. Verify actual flat status. No overnight holdings under normal operation; market closure, disconnect and gaps can prevent liquidation, so log and treat any overnight incident as validation failure pending investigation. Holiday/early-close schedules and broker historical timezone mappings are release blockers. At 17:00 NY reset daily reference/locks only if account state is known and overdue positions reconciled.

## 9. Controlled experiments (not enabled in A0)

Use development data only for discovery. Change one feature at a time with paired comparisons, same cost model and common opportunity log; retain all variants/results including failed ones. Compare candidate combinations only after individual contribution is established. No obligation to implement every experiment before testing baseline.

| Priority / ID | Experiment | Initial comparison |
|---|---|---|
| P0 | Zone event predictive study | Actual frozen zones vs matched causal control levels |
| P1 | SL buffer | 0.10, 0.30, 0.50, 0.80, 1.00 M15 ATR; compare net R and opportunity count |
| P1 | B: full-zone reclaim | Long L<a, C>b, prior close>b; mirror short; max penetration 1 M15 ATR; SL beyond more extreme of wick/zone plus buffer; other gates unchanged |
| P1 | Entry order type | Market vs stop 2 pips beyond signal extreme, valid for two M15 bars; use ask/bid trigger convention, reserve risk, cancel on invalidation/session/risk cutoff; no fill if expired |
| P1 | Directional filter | H4-only vs strict alignment; no trend vs aligned diagnostic only |
| P2 | C: breakout + retest | H1 close beyond far edge; create separate candidate flipped zone with original frozen bounds; subsequent M15 ordinary rejection from new side, within 24 H1 bars, invalidated by H1 close back through far edge; trade aligned with trend |
| P2 | Zone memory | Prior completed bounce count 0/1/2+ and recency buckets; estimate conditional effects before choosing any filter |
| P2 | Zone horizon | H1 expiry sensitivity; H4 zone age 30/50/75/100 for event study or models using H4 zones; H4 structure lookback tested separately |
| P2 | Trend state persistence | Retain previous direction during mixed pivots until confirmed opposing break of relevant last swing; define exact reset before running |
| P2 | News filter | Relevant currency scheduled high-impact releases ±30 min; no new entries; compare on reliable point-in-time calendar and cost stress; open-position policy unchanged for first experiment |
| P3 | D/E patterns | Pin-bar wick >= 50% of full range (directional close in favorable half); engulfing body of opposite-color prior candle; apply independently to A or B |
| P3 | Range fade | Independent explicit range detection; not simply neutral state; specification required before test |
| P3 | Additional levels | Previous day high/low first, then weekly, session ranges and round numbers independently |
| P3 | Exit comparisons | Fixed targets 1.5/2/2.5/3R; opposing zone targets; 50% at 1R then remaining to 2R with BE stop (subject to lot constraints); no assumed advantage |

B and C rules are initial hypotheses, not production features. Pending orders have spread/slippage exposure at fill and require distinct risk reservation/reconciliation tests. Define all secondary experimental thresholds and execution rules before their runs, with immutable experiment IDs.

## 10. Validation protocol and gates

Before any strategy performance is viewed: inventory real-tick coverage and gaps, broker specifications/commissions, DST history, and economic calendar if used. Freeze chronological development, rolling validation and final holdout dates based on coverage, not returns. Suggested design if sufficient history: initial 36-month development window, consecutive 6-month rolling validation periods, at least 12 months untouched final holdout. Dates remain unresolved pending data inventory. Use same dates across symbols, no random splitting. Reserve separate optional held-out pair universe only if declared before testing. Warmup may use prior chronological data; do not carry trades across test boundaries or leak labels.

1. Verify implementation against deterministic synthetic examples: pivot shift, equal highs, zone merge/expiry, no retrospective creation, signal timing, bid/ask, rounding, gap fills, DST, Friday/holiday closure, multi-symbol ordering, daily and peak breaker, restart/partial fills and ownership. Audit time-stamped event replay.
2. Event study: compare pre-existing zones to matched causal control levels (distance, volatility, direction, session, geometry); measure bounce vs penetration with finite follow-up (initial 24 M15 bars; unresolved = censored), log excursions. Use clustered/block bootstrap by time and portfolio, plus shuffled-return diagnostic as a separate null; shuffling changes dependence and does not replace a realistic control. Bounce prediction is not the same as net trade expectancy.
3. Run A0 on chronological development data and compare isolated variants only within declared search budget. Keep all configurations, selection rule and rejected results. Select candidate based on net expectancy, drawdown and stability, not max profit. Control search bias (e.g., block-based White Reality Check/SPA for comparable candidate return series, or predeclared conservative adjustment). Use walk-forward with selection only on prior fold data; report pooled non-overlapping OOS, individual periods and pairs. Never tune on final holdout.
4. Use MT5 every tick based on real ticks with multi-pair synchronized portfolio equity; verify broker tester commission and spread behavior, no double counting, account currency, and realistic latency/slippage. Report missing/synthetic tick periods. Stress costs with observed spread/commission profile plus 25% and 50% increases and adverse slippage based on available data; do not assume tester real ticks reconstruct depth or actual fills. Compare with signal-only counterfactual logs.
5. Evaluate sensitivity via nearby settings and different regimes defined with past-only data. Use day/week block bootstrap of portfolio returns, preserving cross-symbol simultaneity and clustered losses; test multiple block lengths (e.g., 1, 5, 20 trading days), >= 5,000 resamples per choice; include trade-sequence shuffle only as secondary diagnostic. Model capital path and breaker behavior; report uncapped stress drawdown as well so kill-switch cannot mechanically make risk look safe.
6. Freeze one candidate, then evaluate untouched final holdout once. If changed afterward, former holdout becomes development data; require new unseen evidence. Demo test frozen candidate using same trading rules and broker-like conditions. Review realized fills and execution errors. No production deployment without approval.

### Provisional acceptance policy (freeze before results)

- Positive net expectancy after all costs; one-sided 95% dependence-aware confidence lower bound above zero on pooled walk-forward OOS; report final holdout interval separately and require positive net result. Adjust for search as relevant. If uncertainty remains, classify inconclusive, not pass. No inference from 30/100/250 trades alone.
- Net profit factor >=1.30 in pooled OOS and final holdout; target 1.50. Report per-pair contribution, trade count, annualized Sharpe from daily portfolio returns, drawdowns, net R distribution and WFE if denominator meaningful. No WFE hard cutoff; no requirement that every pair pass a universal trade count. Target >=250 pooled OOS trades and justify effective sample size and statistical power.
- Observed peak-to-trough equity drawdown <10% and no breaker activation in validation/holdout. The prior 15% historical drawdown ceiling is superseded by this proposed 10% breaker policy. Retain <=15% 95th-percentile uncapped Monte Carlo drawdown as a separate stress budget, not permission to trade through 10%. Report estimated chance of 10% breaker hit (proposed review gate <=5% under baseline resampling; pre-approve before results). A breaker can be exceeded by slippage.
- Positive net expectancy under +25% cost stress; +50% severe scenario reported and reviewed. Nearby parameter settings should not reveal isolated performance peak; report signs, range and sensitivity, not a claim of proof. Predeclare leave-one-pair-out diagnostic; candidate should remain positive when best-contributing pair is removed, and no post-hoc pair dropping.
- No known future data leakage, duplicate orders, unauthorized closure, unhandled invalid risk, or uninvestigated overnight exposure. No production candidate selected by holdout tuning.
- Demo minimum 3 months AND 50 trades is an operational minimum only; extend until execution quality and uncertainty are acceptable. Demo performance is not guaranteed transferable to live. Unresolved sample size, weak edge or execution failure = inconclusive or reject, not deploy.

## 11. Logging and acceptance of implementation

Record every evaluated signal and rejection with symbol, timeframe timestamps, pivot IDs and availability, bias, zone version/bounds/age, constituent/visit/bounce features, OHLC, ATR, H4 overlap, session and news tags, entry request and fill, quote spread, commissions/slippage, stop/target/volume, account and currency risk, trade IDs, realized net P&L/R, MFE/MAE from executable quotes, exit reason, equity/day reference/peak, circuit state, retries and errors. Record configuration hash, source/data versions, time conversion, test period and experiment ID. Keep reproducible event log and portfolio equity series. Make counters and event classifications auditable. No silent fallback when data is unavailable.

## 12. Remaining prerequisites and next phase

The owner should approve the provisional 0.50 ATR baseline and 10% persistent drawdown policy, and the proposed acceptance thresholds. Broker, account type/currency, symbol mappings, execution cost settings, historical ticks, calendar data and exact testing dates are unresolved. They are not blockers for designing the architecture but are blockers for credible execution validation and any live rollout. Exact definitions for deferred experiments must be completed before testing those models, not before the baseline implementation. No profitability estimate can be made without tests. Phase 5 should design modules and unit/integration tests for A0 only, then implement; alternative models follow baseline evidence.

## Source notes (limited independent checks)

- Carol Osler (2000), *Support for Resistance: Technical Analysis and Intraday Exchange Rates*, Federal Reserve Bank of New York: https://www.newyorkfed.org/research/epr/00v06n2/0007osle.html ; summary: https://www.newyorkfed.org/newsevents/news/research/2000/rp000622a
- Ken Chung and Anthony Bellotti (2021), *Evidence and Behaviour of Support and Resistance Levels in Financial Time Series*: https://arxiv.org/abs/2101.07410
- MetaQuotes, MQL5 order types and spread/trigger conventions: https://www.mql5.com/en/book/automation/experts/experts_order_type ; https://www.mql5.com/en/book/automation/symbols/symbols_spreads_levels

These public summaries/documentation were checked for broad claims only; original uploaded books and exact numeric study claims were not independently audited. The specification is an engineering proposal, not a finding of those publications.
