### Executive Audit Summary

Our proposed Expert Advisor (EA) rules **(Proposed V1)** present a clean, non-repainting foundation for automated Forex trading. By enforcing **confirmed closed candles**, **asymmetric pivot depths (\\(L > R\\))**, and **volatility-scaled ATR interval buffers**, the system effectively eliminates lookahead bias and accounts for intraday price probing. Furthermore, the decision to **omit mandatory confluence** aligns with empirical evidence showing that overlapping levels do not improve bounce probability.

However, the audit reveals **three major structural flaws** and **two overlooked empirical mechanisms** in Proposed V1:

1. **Rejection of Role Reversal (Major Flaw):** Forbidding role reversal contradicts established market structure theory. Once a support zone is broken, it becomes overhead resistance as trapped buyers seek breakeven exits.
2. **Inflexible Market Structure Trend State (Major Flaw):** A rigid 2-swing Higher High/Higher Low (HH/HL) rule misclassifies normal pullbacks or complex consolidations as trend reversals, causing premature bias flips.
3. **100-Bar H4 Expiration Horizon (Minor Flaw):** Exposing H4 zones to a 100-bar lookback (\\(\approx 16.6\\) calendar days) overextends into macro decay, where bounce probabilities trend toward random chance (\\(p(b) \to 0.50\\)).
4. **Overlooked Empirical Touch & Micro-Decay Dynamics:** Ignoring prior bounce memory (\\(b_{\text{prev}}\\)) and micro-decay (\\(e^{-bX}\\)) discards statistically verified predictive signals.

---

### Detailed Category Audit & Findings

```
=================================================================================================
AUDIT CATEGORY         PROPOSED V1 RULE             EMPIRICAL / THEORETICAL FINDING      STATUS
=================================================================================================
Pivot Detection        H4 (L=5, R=3), H1 (L=3, R=2)  Guarantees non-repainting; R depth   KEEP /
                       Closed Candles Only          controls signal confirmation lag.     TEST
-------------------------------------------------------------------------------------------------
Trend Structure        HH/HL Bullish, LH/LL Bearish  Dow Theory is valid, but rigid 2-     MODIFY
                       Otherwise Neutral            swing rule flips bias on deep pulls.
-------------------------------------------------------------------------------------------------
Lookback & Decay       100-Bar Lookback & Expiry    H1 100 bars (~4 days) fits Osler's    MODIFY
                                                    5-day window; H4 100 bars overdecays.
-------------------------------------------------------------------------------------------------
Zone Construction      ATR(14) Half-Width (0.30/0.35)  Intervals [a, b] absorb wick probing;  KEEP
                       Merge Overlapping Zones      freezing prevents probability shift.
-------------------------------------------------------------------------------------------------
Invalidation           Bar Close Beyond Zone Edge   Closing price rule filters false      KEEP
                                                    intraday wick probing.
-------------------------------------------------------------------------------------------------
Role Reversal          No Role Reversal Permitted   Contradicts order flow & trapped      REMOVE /
                                                    trader mechanics; retests have edge.  MODIFY
-------------------------------------------------------------------------------------------------
Zone Strength          Record Touches Without       Avoids subjective ratings, but        MODIFY
                       Manual Strength Scoring      discards empirical memory $p(b|b_{\text{prev}})$.
-------------------------------------------------------------------------------------------------
Confluence             No Mandatory Confluence      Empirical data proves "agreed         KEEP
                       Required                     levels" show NO higher bounce rate.
=================================================================================================
```

---

#### A. Pivot Detection Parameters & Multi-Timeframe Alignment
* **Strength & Grounding:** Evaluating pivots strictly on confirmed closed candles (`bar_shift >= R`) eliminates lookahead bias. Edwards & Magee emphasize that Dow Theory and structural trend analysis pay no attention to extreme intraday wicks, relying exclusively on closing prices. Asymmetric \\(L > R\\) depth (\\(L=5, R=3\\) on H4; \\(L=3, R=2\\) on H1) balances historical depth with minimal detection lag.
* **Weakness / Trade-off:** An \\(R=3\\) depth on H4 introduces a mandatory 12-hour confirmation delay (\\(3 \times 4\text{ hours}\\)), while \\(R=2\\) on H1 introduces a 2-hour delay. Grimes notes that pivot structures provide post-hoc context rather than predictive entries.

#### B. Market Structure & Trend Bias Logic
* **Strength & Grounding:** Defining uptrends by Higher Highs (HH) and Higher Lows (HL), and downtrends by Lower Lows (LL) and Lower Highs (LH), directly implements classic Dow Theory and market structure principles.
* **Weakness & Contradiction:** A strict 2-swing rule is vulnerable to **whipsaws during complex consolidations**. When a market in a strong uptrend executes a deep pullback that breaks a previous pivot low before resuming its advance, a rigid rule flips the bias to Neutral or Bearish right at the point of maximum buying opportunity.

#### C. Zone Construction, Width Scaling, and Boundary Freezing
* **Strength & Grounding:** Modeling support and resistance as volatility-scaled price intervals \\([a, b]\\) rather than exact scalar lines is mathematically necessary. Chunga & Bellotti define support/resistance intervals using a level width parameter \\(\gamma\\) based on average price increments \\(\Delta(x_t)\\) to account for market resolution. Tengelin & Sopasakis demonstrate that intraday prices probe beyond levels by up to 10 pips before bouncing.
* **Freezing Boundaries:** Freezing zone boundaries during setup evaluation is explicitly supported by Chunga & Bellotti. If boundaries shift dynamically while price is inside the level, newly formed local extrema distort probability calculations and undercount penetrations.

#### D. Lookback Horizon, Invalidation, and Temporal Decay
* **Lookback Scaling:** Chunga & Bellotti document **macro decay**: as lookback window lengths expand, bounce probabilities \\(p(b)\\) decay toward \\(0.50\\) (random walk baseline). Osler proves that published institutional S&R levels retain predictive power for up to 5 business days (\\(\approx 120\\) H1 bars), decaying by \\(1.7\%\\) after day 5. Therefore:
  * **H1 100-bar lookback (\\(\approx 4.16\\) trading days):** Aligns well with Osler's 5-day predictive window.
  * **H4 100-bar lookback (\\(\approx 16.6\\) calendar days):** Overextends into macro decay territory where \\(p(b) \to 0.50\\).
* **Invalidation:** Requiring a candle close beyond the zone boundary to invalidate a level aligns with the closing-price rule.

#### E. Role Reversal, Zone Strength, and Confluence
* **Role Reversal (Major Contradiction):** Forbidding role reversal is a severe weakness. Edwards & Magee document that critical price levels "constantly switch their roles from Support to Resistance and from Resistance to Support". Once support is broken, trapped long traders sell on subsequent pullbacks to achieve breakeven exits, transforming former demand into new overhead supply. Grimes identifies retests of broken support as resistance (and vice versa) as high-probability structural setups.
* **Zone Strength Scoring:** V1's decision to avoid arbitrary manual strength ratings is strongly supported by Osler, who proved that subjective assigned strength ratings show zero or negative correlation with actual bounce success. However, Chunga & Bellotti prove that prior bounces (\\(b_{\text{prev}}\\)) are **positively correlated** with future bounce probability \\(p(b|b_{\text{prev}})\\) (behavioral self-reinforcement), while time elapsed (\\(X\\)) induces exponential micro-decay \\(e^{-bX}\\).
* **Confluence:** V1's rejection of mandatory confluence is **empirically validated** by Osler. Statistical testing showed that "agreed levels" (where multiple independent firms published overlapping S&R levels within 2–5 pips) displayed no statistically significant increase in bounce frequency over single-source levels.

---

### Classifications and Recommendations

```
=================================================================================================
RULE / COMPONENT         CLASSIFICATION  RECOMMENDED ACTION & RATIONALE
=================================================================================================
Closed Candle Eval.      KEEP            Ensures zero lookahead/repainting bias.
-------------------------------------------------------------------------------------------------
ATR Half-Width           KEEP            Intervals [a, b] absorb intraday wick probing.
-------------------------------------------------------------------------------------------------
Freezing Boundaries      KEEP            Prevents artificial probability distortion.
-------------------------------------------------------------------------------------------------
No Mandatory Confluence  KEEP            Empirically verified; confluence adds no edge.
-------------------------------------------------------------------------------------------------
Role Reversal            REMOVE / MODIFY Delete "no role reversal" rule; convert broken
                                         support into resistance upon closed penetration.
-------------------------------------------------------------------------------------------------
H4 Lookback Window       MODIFY          Reduce H4 lookback from 100 bars to 30–50 bars
                                         to prevent overextending into macro decay.
-------------------------------------------------------------------------------------------------
Trend State Rules        MODIFY          Incorporate a consolidation/pullback buffer before
                                         flipping trend state to avoid whipsaws.
-------------------------------------------------------------------------------------------------
Empirical Decay Weight   MODIFY          Apply Bayesian prior-bounce weighting $p(b|b_{\text{prev}})$
                                         and micro-decay $e^{-bX}$ instead of static age.
-------------------------------------------------------------------------------------------------
Pivot Depth $R$          TEST            Run walk-forward optimization on $R \in \{1, 2, 3\}$
                                         to quantify detection lag vs. false pivot trade-offs.
=================================================================================================
```

---

### Empirical Evidence vs. Author Opinion & Speculation

#### 1. Empirical Evidence (Statistically Verified)
* **Predictive Edge of S&R:** Published institutional S&R levels predict intraday trend interruptions significantly better than arbitrary random levels (\\(p < 0.05\\)), with an average bounce rate of \\(60.8\%\\) vs. \\(56.2\%\\).
* **5-Day Predictive Horizon:** S&R predictive power lasts up to 5 business days after discovery, decaying by \\(1.7\%\\) after day 5.
* **Confluence Ineffectiveness:** Overlapping S&R levels ("agreed levels") show **no statistically significant improvement** in bounce frequency compared to single levels.
* **Subjective Ratings Unreliability:** Assigned institutional "strength ratings" show zero correlation with bounce rates.
* **Self-Reinforcement Memory:** Prior bounces (\\(b_{\text{prev}}\\)) are positively correlated with future bounce probability \\(p(b|b_{\text{prev}})\\), significantly outperforming shuffled return series (\\(\Lambda > 0.95\\)).
* **Macro and Micro Decay:** Bounce probability decays as lookback window lengths expand (macro decay) and as time elapses since the last bounce (micro decay logistic slope \\(b < 0\\)).

#### 2. Author Opinions & Market Heuristics (Unverified / Qualitative)
* **Nekritin & Peters:** Claim that S&R levels "get stronger with age" indefinitely (contradicted by empirical micro/macro decay findings).
* **Edwards & Magee / Dow Theory:** Assertion that 3% price penetrations or line consolidation breakouts yield extended trend moves (qualitative chart observation without statistical significance metrics).
* **Grimes:** Concept of "prebreakout accumulation" (shorter swings into S&R setting up breakouts) (logical order-flow heuristic requiring quantitative backtesting).

---

### Hypotheses Requiring Quantitative Backtesting

1. **Role Reversal Expectancy:** Does trading retests of broken support zones converted to resistance yield a higher expected return (\\(E_{\%R}\\)) than trading first-touch bounces off newly formed support zones?
2. **H4 Lookback Truncation:** Does truncating the H4 zone lookback window from 100 bars (\\(\approx 16.6\\) days) to 40 bars (\\(\approx 6.6\\) days) improve out-of-sample profit factor by filtering out decayed levels?
3. **Micro-Decay Cutoff Threshold:** What is the exact bar-age threshold (\\(X_{\text{limit}}\\)) on H1 where micro-decay \\(e^{-bX}\\) reduces the bounce probability below the random-walk threshold (\\(p(b) < 0.50\\)) across major Forex pairs?

---
---

### Executive Audit Summary

Our proposed Forex Expert Advisor (EA) entry rules **(Proposed V1)** establish a clean, non-repainting execution protocol. By requiring zones to exist prior to the signal candle open, enforcing a 4x timeframe scaling ratio (\\(\text{H1} \to \text{M15}\\)), omitting mandatory confluence, and capping entries to one trade per zone per day, Proposed V1 avoids lookahead bias, respects market resolution, and prevents over-trading at depleted levels.

However, the audit reveals **four major structural flaws** and **two execution inefficiencies** in Proposed V1:

1. **Over-Restrictive Trend Filter (Major Flaw):** Prohibiting entries during neutral or counter-trend alignment ignores empirical market realities: FX markets spend 70% to 85% of their time in consolidation/drifting modes, and some of the highest-expectancy reversal setups (Wyckoff springs/upthrusts) occur at the boundaries of higher-timeframe trading ranges.
2. **Prohibition of Boundary Piercing (Major Flaw):** Requiring that the signal candle touch the zone *without breaching its outer boundary* contradicts real-world market microstructure. Institutional participants routinely drive prices through visible boundaries to sweep stop-loss clusters ("stop gunning") before reversing. Banning boundary piercing eliminates true Wyckoff Springs and Kangaroo Tails.
3. **Market Order Execution Penalty (Major Inefficiency):** Executing via market order immediately upon candle close forces the system to pay the full bid-ask spread, incur market impact/slippage, and enter without directional momentum confirmation.
4. **Lack of Price Rejection Geometry (Major Inefficiency):** Accepting any candle that closes back inside the zone—regardless of wick length or close location—allows weak, "dull" candles (which signal limit order exhaustion rather than responsive liquidity) to trigger trades.

---

### Detailed Category Audit & Findings

```
==================================================================================================
AUDIT CATEGORY          PROPOSED V1 RULE             EMPIRICAL / THEORETICAL FINDING       STATUS
==================================================================================================
Timeframe Alignment     H4 & H1 Must Agree;          Extremely restrictive; FX trends only MODIFY
                        No Neutral / Range Trades    15–30% of the time. Ignores range-     
                                                     boundary springs/upthrusts.
--------------------------------------------------------------------------------------------------
Timeframe Ratio         H1 Setups / M15 Entries      4x factor (60m -> 15m) fits the       KEEP
                        (Factor of 4)                3–5x ratio rule; provides new LTF     
                                                     resolution without noise.
--------------------------------------------------------------------------------------------------
Boundary Interaction    Touch Zone WITHOUT           Contradicts liquidity sweeps; price   REMOVE /
                        Breaching Outer Edge         routinely probes beyond boundaries to  MODIFY
                        (No Lower Boundary Breach)   run stop clusters.
--------------------------------------------------------------------------------------------------
Execution Mechanics     Market Order at Candle Close  Market orders pay the full spread    MODIFY
                        (Immediate Execution)        and incur slippage. Pending stops     
                                                     confirm directional momentum.
--------------------------------------------------------------------------------------------------
Pre-Existing Zones      Zone Must Exist Before       Eliminates lookahead/repainting bias; KEEP
                        Signal Candle Opens          ensures static reference.
--------------------------------------------------------------------------------------------------
Confluence & Patterns   No Mandatory Confluence or   Empirically supported; "agreed       KEEP
                        Mandatory Patterns           levels" show no higher bounce rate.    
                                                     Isolated patterns lack edge.
--------------------------------------------------------------------------------------------------
Entry Rate Limit        One Entry Per Zone Per Day   Prevents revenge trading and re-entry KEEP
                                                     into depleted limit order books.
==================================================================================================
```

---

#### A. Timeframe Alignment & Trend Constraints
* **Strength & Grounding:** Utilizing H1 for setup identification and M15 for entry timing creates a 4x timeframe factor (\\(60\text{ min} / 15\text{ min} = 4\\)), adhering strictly to Grimes' rule that timeframes should be related by a factor of 3 to 5. This provides genuine structural detail without introducing single-minute noise.
* **Weakness & Contradiction:** Banning entries when H4 or H1 are neutral or conflicting is overly restrictive. Nekritin & Peters observe that Forex markets trend only 15% to 30% of the time, remaining in drifting consolidation for 70% to 85% of price history. Furthermore, Grimes demonstrates that some of the cleanest, highest-expectancy lower-timeframe trends occur within higher-timeframe consolidation ranges. Prohibiting range trades ignores Wyckoff Springs and Upthrusts at range extremes.

#### B. Zone Interaction & Boundary Piercing Logic
* **Microstructure Incompatibility:** Proposed V1 requires price to touch a support zone but explicitly forbids breaching its lower boundary. Market microstructure research establishes that support levels form due to stacked buy limit orders. When aggressive market sell orders absorb those limit orders, price routinely probes past the nominal boundary into stop-loss clusters ("stop gunning") before responsive institutional buyers step in.
* **Rejection Geometry:** Nekritin & Peters (Kangaroo Tails) and Grimes (Failure Tests) emphasize that the most reliable reversal signals actively *penetrate* or *probe* through the zone before closing back on the favorable side. Requiring \\(0\%\\) boundary breach invalidates true price rejection setups.

#### C. Execution Mechanics: Market Orders vs. Pending Stop Orders
* **Spread and Slippage Costs:** Proposed V1 executes a market order immediately at the close of the confirmation candle. Harris notes that market order traders "buy time" (pay for immediacy) by crossing the bid-ask spread, incurring bid/ask bounce penalties. Grimes warns that market order entries on M15 intraday charts suffer from adverse slippage and execution costs that erode net edge.
* **The Pending Stop Advantage:** Nekritin & Peters and Grimes recommend placing a pending **Buy Stop** 1–3 pips above the high of a bullish signal candle (or **Sell Stop** below the low of a bearish candle). This ensures that the trade executes **only if price moves in the intended direction** on the subsequent bar. If price immediately collapses back against the setup, the pending order is never filled, automatically avoiding false signal losses.

---

### Comparative Evaluation Matrix of Entry Models

```
=================================================================================================================================
ENTRY MODEL             CORE MICROSTRUCTURAL MECHANISM        CONFIRMATION & EXECUTION RULE     PRIMARY STRENGTHS / WEAKNESSES   SOURCES
=================================================================================================================================
1. Proposed V1          Limit order absorption at zone       M15 candle touches zone without    (+) Simple non-repainting rule.   [1, 3, 4,
   (Touch & Close)      boundary; static liquidity bounce.   outer breach; Market entry on      (-) High false fills; pays full    192, 264,
                                                             candle close.                      spread; ignores sweeps.          352]
---------------------------------------------------------------------------------------------------------------------------------
2. False Breakout       Liquidity sweep / Wyckoff Spring;    M15 candle probes beyond zone,     (+) Highest R/R ratio; captures   [80, 81,
   & Reclaim            sweeps stop clusters, then closes    reclaims boundary; Pending Stop    institutional liquidity sweeps;  189, 199,
   (Failure Test)       back inside range.                   placed beyond signal high/low.     filters fake-outs.               209, 211]
---------------------------------------------------------------------------------------------------------------------------------
3. Breakout & Retest    Role reversal confirmation;          Decisive M15 close beyond zone;    (+) Filters false breakouts;      [65, 72,
   ("Last Kiss")        trapped traders exit at breakeven   retest candle touches boundary;    confirms structural shift.       73, 133,
                        on first retracement.                Pending Stop on retest candle.     (-) Lower trade frequency.       149, 203]
---------------------------------------------------------------------------------------------------------------------------------
4. Pin Bar Rejection    Single-candle price rejection;       Wick >= 66% of range; Open/Close   (+) Clear geometric definition;   [75, 76,
   (Kangaroo Tail)      extreme probing followed by rapid    in upper/lower 33%; Open/Close     quantifies price rejection;      77, 84,
                        counter-trend departure.             inside prior candle range.         easy MQL5 implementation.        87, 88]
---------------------------------------------------------------------------------------------------------------------------------
5. Engulfing Rejection  Dual-candle momentum turnover;       Candle 2 range/body engulfs        (+) High momentum confirmation;   [92, 183,
   (Big Shadow)         motive force overrides resistive     Candle 1; Candle 2 closes near     shows aggressive conviction.     199, 212]
                        order flow at level.                 its extreme.                       (-) Wider initial stop loss.
=================================================================================================================================
```

---

### Classifications and Recommendations

```
=================================================================================================================================
PROPOSED RULE / COMPONENT    CLASSIFICATION   RECOMMENDED ACTION & RATIONALE                                             SOURCES
=================================================================================================================================
Pre-Existing Zone Rule       KEEP             Retain requirement that zones exist before signal candle opens to avoid    
                                              repainting and lookahead bias.
---------------------------------------------------------------------------------------------------------------------------------
No Mandatory Confluence      KEEP             Retain. Empirical testing (Osler 2000) proves "agreed levels" show no     
                                              statistically significant increase in bounce frequency.
---------------------------------------------------------------------------------------------------------------------------------
One Trade Per Zone / Day     KEEP             Retain. Prevents repeated re-entries into depleted limit order books.      
---------------------------------------------------------------------------------------------------------------------------------
Timeframe Trend Filter       MODIFY           Relax strict H4/H1 trend alignment. Permit range-fading setups (Wyckoff    [66, 71, 189,
                                              springs/upthrusts) when H4/H1 are in a confirmed trading range.            209, 246]
---------------------------------------------------------------------------------------------------------------------------------
Boundary Breach Rule         REMOVE / MODIFY  Eliminate "no breach of outer boundary" restriction. Allow price to probe   [80, 81, 189,
                                              beyond the zone boundary by up to $1.0 \times \text{ATR}_{14}$.             197, 209]
---------------------------------------------------------------------------------------------------------------------------------
Market Order Execution       REMOVE / MODIFY  Replace immediate market execution at candle close with a Pending Buy/Sell  [87, 88, 193,
                                              Stop placed 1–3 pips beyond the signal candle extreme.                      210, 264]
---------------------------------------------------------------------------------------------------------------------------------
Signal Candle Geometry       MODIFY / TEST    Incorporate minimum wick ratio (lower wick $\ge 50\%$ of range) or engulfing [75, 76, 77,
                                              close requirements to confirm price rejection.                             92, 212]
=================================================================================================================================
```

---

### Empirical Evidence vs. Author Opinions & Speculation

#### 1. Empirical Evidence (Statistically Verified)
* **Frequency of Trending vs. Drifting States:** Forex exchange rates spend the vast majority of time (70%–85%) in drifting consolidations rather than strong trends.
* **Confluence Ineffectiveness:** Overlapping S&R levels ("agreed levels") show **no statistically significant improvement** in bounce frequency compared to single-source levels (\\(58.0\%\\) vs. \\(59.0\%\\)).
* **Execution Friction Costs:** Market orders cross the bid-ask spread and pay for immediacy, whereas bid/ask bounce introduces transitory price volatility.
* **Uncontextualized Candlesticks:** Isolated candlestick patterns without structural S&R location exhibit no statistically significant forecasting edge.

#### 2. Author Opinions & Market Heuristics (Unverified / Qualitative)
* **Nekritin & Peters:** Claim that the "Last Kiss" (breakout and retest) is the safest and highest-probability method for trading breakouts.
* **Adam Grimes:** Asserts that the Wyckoff Spring / Upthrust (Failure Test) offers the optimal reward-to-risk ratio among technical entry templates.
* **Larry Harris:** Concept that marketable limit orders offer the ideal compromise between execution urgency and protection against catastrophic price slippage.

---

### Hypotheses Requiring Quantitative Testing

1. **Pending Stop vs. Market Entry Expectancy:** Does executing entries via pending Buy/Sell Stop orders (placed 2 pips beyond the M15 signal candle extreme with a 2-bar expiration) yield a higher net expected value (\\(E_{\%R}\\)) after spread costs than immediate market order execution at candle close?
2. **Boundary Probe Depth Threshold:** What maximum boundary penetration depth (e.g., \\(0.25 \times \text{ATR}_{14}\\) vs. \\(0.75 \times \text{ATR}_{14}\\) vs. \\(1.25 \times \text{ATR}_{14}\\)) maximizes the win rate of Wyckoff Spring reclaim entries on M15 Forex charts?
3. **Range-Fading vs. Trend-Following Expectancy:** Does executing False Breakout & Reclaim entries during H4/H1 range states generate higher profit factors (\\(PF\\)) than trading trend-continuation pullbacks during H4/H1 trending states?

---
---

### Executive Audit Summary

Our proposed Forex Expert Advisor (EA) risk and trade management rules **(Proposed V1)** establish a conservative, capital-preservative framework. By enforcing **0.5% fixed fractional risk per trade**, a **1.5% daily loss circuit breaker**, **strict correlation caps (1% max directional risk per currency)**, **no overnight positions**, and **zero martingale/grid practices**, Proposed V1 guards against account ruin and tail-risk drawdowns.

However, the audit identifies **three major flaws** and **two critical operational vulnerabilities**:

1. **Flawed Stop-Loss Buffer (0.1 M15 ATR) [Major Flaw]:** Padding the stop loss beyond the zone boundary by only \\(0.1 \times \text{ATR}_{14}\\) places the stop directly inside market noise and bid-ask spread fluctuations. Price routinely probes beyond nominal S&R boundaries by up to 10 pips before reversing; an buffer of 0.1 ATR will cause premature noise stop-outs.
2. **Inflexible Exit Logic (No Partial Profits/Breakeven) [Trade-off/Flaw]:** Enforcing a rigid 2R-or-nothing exit without partial profit-taking or breakeven adjustments exposes open profits to full-reversal losses. Empirical trade data shows that taking partial profits at 1R locks in capital while preserving upside.
3. **London/New York Local Time Misalignment [Operational Flaw]:** Setting session windows in local time without normalizing to broker GMT server time introduces session overlaps and timing errors.
4. **Disabled News Filter in Baseline Backtesting [Execution Risk]:** While disabling news filters simplifies raw baseline testing, high-impact news releases generate massive spread expansion and execution slippage that invalidate theoretical backtest fills.
5. **Overlooked Account Drawdown Circuit Breaker [Risk Gap]:** A daily 1.5% loss limit protects against single-day shocks, but lacks an aggregate peak-to-trough account drawdown cap (e.g., 10% total equity drawdown) to halt the EA during extended multi-week regime shifts.

---

### Detailed Category Audit & Findings

```
=================================================================================================================================
AUDIT CATEGORY          PROPOSED V1 RULE             EMPIRICAL / THEORETICAL FINDING                      STATUS   SOURCES
=================================================================================================================================
Per-Trade Sizing        0.5% Fixed Fractional        Conservative & robust; prevents account ruin         KEEP     [52, 107, 120,
                        Account Equity Risk          during consecutive loss series.                               201, 203]
---------------------------------------------------------------------------------------------------------------------------------
Daily Loss Limit        1.5% Daily Loss Cap          Equivalent to 3 consecutive losses; acts as a        KEEP    
                        (Circuit Breaker)            daily circuit breaker against hostile regimes.
---------------------------------------------------------------------------------------------------------------------------------
Stop-Loss Buffer        Zone Edge + 0.1 M15 ATR      CRITICAL FLAW: 0.1 ATR sits inside market            MODIFY / [30, 137, 167,
                        Buffer                       noise and spread; causes false stop-outs.            TEST     180, 227]
---------------------------------------------------------------------------------------------------------------------------------
Take-Profit Target      Fixed 2R Profit Target       Simple & testable; however, rigid 2R without         MODIFY / [43, 145, 169,
                                                     partial exits exposes gains to full reversals.       TEST     182, 230]
---------------------------------------------------------------------------------------------------------------------------------
Dynamic Exits           No Breakeven, Trailing       Ignores market structure; taking partial profits     MODIFY / [47, 145, 182,
                        Stops, or Partial Exits      at 1R reduces equity curve volatility.               TEST     230, 240]
---------------------------------------------------------------------------------------------------------------------------------
Stop Loss Direction     Never Widen Stop Loss        EXCELLENT: Strictly forbids moving stops in direction KEEP    
                        (No Negative Trailing)       of risk. Prevents catastrophic losses.
---------------------------------------------------------------------------------------------------------------------------------
Currency Exposure       1% Max Directional Risk /    Prevents over-exposure to correlated currency        KEEP     [53, 55, 186,
                        Currency; 3 Max Positions    pairs (e.g., short USD across EUR/USD, GBP/USD).            188]
---------------------------------------------------------------------------------------------------------------------------------
Spread Filter           Max Spread <= 10% SL         Dynamic & effective; prevents entering when spread   KEEP     [19, 263, 325,
                        Distance                     consumes trade expectancy.                                    335]
---------------------------------------------------------------------------------------------------------------------------------
Session Timings         London & NY Windows;         Core liquidity hours; EOD flat rule at 16:45 NY      KEEP /   [38, 39, 94,
                        Flat Closure at 16:45 EST    eliminates weekend gaps & rollover swaps.             MODIFY   254, 307]
---------------------------------------------------------------------------------------------------------------------------------
News & Execution        News Filter Disabled in      Risky for live execution; news releases cause        TEST /   [19, 25, 67,
                        Baseline                     spread expansion and severe slippage.                MODIFY   191, 316]
=================================================================================================================================
```

---

#### 1. Capital Preservation & Portfolio Risk Management
* **Fixed Fractional 0.5% Sizing:** Proposed V1 risks 0.5% of equity per trade. Adam Grimes classifies risk \\(<1\%\\) as conservative and \\(\ge 3\%\\) as aggressive. Sizing positions based on equity and exact stop distance (\\(Trade\_Size = \frac{Equity \times 0.005}{SL\_Distance \times Pip\_Value}\\)) ensures that trade losses remain constant in \\(\%R\\) terms regardless of volatility.
* **Daily Circuit Breaker (1.5% Cap):** Limiting daily cumulative loss to 1.5% (equivalent to 3 consecutive 0.5% losses) aligns with Alex Nekritin & Walter Peters' recommendation for a maximum drawdown limit to halt trading during adverse market regimes.
* **Rejection of Martingale/Grid Trading:** Banning martingale, grid, or averaging-down strategies is **strongly supported by quantitative theory**. Grimes proves that martingale betting schemes and reverse pyramids invariably lead to account bankruptcy when exposed to fat-tailed financial return distributions.

#### 2. Stop-Loss and Take-Profit Geometry
* **The 0.1 ATR Buffer Flaw (Major Weakness):** Adding only \\(0.1 \times \text{ATR}_{14}\\) beyond the zone boundary is a severe vulnerability. Tengelin & Sopasakis document that intraday currency exchange rates probe beyond support and resistance levels by up to 10 pips ("beer-belly" probing) before reversing. Grimes emphasizes that setting initial stops closer than 2 ATRs from entry places the stop inside normal, random market noise, creating a high probability of being stopped out.
* **Never Widening Stops:** V1's rule against moving a stop in the direction of risk is **fully validated**. Grimes states as a cardinal rule: *"Always know where you are getting out before you get in, and never move a stop down in a long position or higher in a short position"*.
* **Fixed 2R Target vs. Structure Targets:** A fixed 2R target provides a simple, objective benchmark. However, if 2R lies beyond an opposing H1/H4 S&R zone, the opposing level will act as a supply/demand barrier, reducing the probability of reaching 2R.

#### 3. Currency Correlation & Aggregate Exposure
* **Directional Risk Capping:** Capping total directional risk per currency at 1.0% (e.g., holding long EUR/USD and long GBP/USD simultaneously risks 1.0% total on USD weakness) directly addresses correlation risk.
* **Shifting Correlations:** Nekritin & Peters and Grimes highlight that currency pairs frequently exhibit high positive correlations (\\(|r| > 0.65\\)). Holding multiple correlated positions without exposure limits transforms several small positions into one massive, unmanaged bet.

#### 4. Fixed vs. Dynamic Trade Management
* **The Trade-off of No Partial Profits:** Proposed V1 prohibits breakeven stops, trailing stops, or partial exits. While this simplifies backtesting, Nekritin & Peters (Gunner strategy) and Grimes recommend taking partial profits (e.g., closing 33% to 50% of the position) at 1R.
* **Psychological & Expectancy Benefits:** Taking partial profits at 1R pays for the trade, anchors the trade P&L in positive territory, and reduces open equity volatility. Once partial profits are secured, moving the remaining stop to breakeven eliminates open downside risk.

#### 5. Session Windows, Closure Timing, and Timezone Adjustments
* **London & New York Concentration:** Restricting trading to London (08:00–17:00) and New York (08:00–16:00) captures the overwhelming majority of global foreign exchange volume.
* **Mandatory EOD Flat Closure (16:45 NY / 21:45 GMT):** Closing all trades before 17:00 EST (New York close) is **strongly supported**:
  * Eliminates overnight financing/swap costs.
  * Prevents exposure to extreme spread widening during the 17:00 EST rollover window.
  * Eliminates weekend gap risk.
* **Server Time Synchronization:** EA time filters must reference GMT/EST broker server time rather than local client time, automatically accounting for Daylight Saving Time (DST) shifts.

#### 6. News & Execution Friction Controls
* **Spread Filter (<= 10% SL Distance):** Larry Harris establishes that the bid-ask spread is the price impatient traders pay for immediacy. Filtering trades when the spread exceeds 10% of the stop-loss distance ensures that transaction costs do not consume the strategy's expected value.
* **High-Impact News Risk:** Disabling news filters during baseline backtesting is acceptable for raw signal discovery, but live execution near major macroeconomic releases (NFP, CPI, rate decisions) introduces extreme spread expansion, order book thinning, and severe slippage.

---

### Classifications and Recommendations Summary

```
=================================================================================================================================
PROPOSED RULE / COMPONENT    CLASSIFICATION   RECOMMENDED ACTION & RATIONALE                                             SOURCES
=================================================================================================================================
0.5% Risk Per Trade          KEEP             Retain. Optimal conservative fixed fractional sizing; prevents ruin.      
---------------------------------------------------------------------------------------------------------------------------------
1.5% Max Daily Loss Cap      KEEP             Retain. Hard daily circuit breaker halts trading after 3 losses.          
---------------------------------------------------------------------------------------------------------------------------------
Never Widen Stop Losses      KEEP             Retain. Absolute risk management discipline; forbids moving stops down/up. 
---------------------------------------------------------------------------------------------------------------------------------
1% Max Currency Risk         KEEP             Retain. Prevents aggregate over-exposure across correlated pairs.         
---------------------------------------------------------------------------------------------------------------------------------
Spread <= 10% SL Distance    KEEP             Retain. Protects trade expectancy from spread consumption.                
---------------------------------------------------------------------------------------------------------------------------------
Mandatory EOD Closure        KEEP             Retain. Eliminates swap fees, rollover spread spikes, and weekend gaps.   
---------------------------------------------------------------------------------------------------------------------------------
Stop-Loss ATR Buffer         MODIFY           Increase buffer from 0.1 M15 ATR to 0.5–1.0 M15 ATR to clear market noise.
---------------------------------------------------------------------------------------------------------------------------------
Exit Management Logic        MODIFY / TEST    Test a Split Exit (50% position closed at 1R; 50% held for 2R or structure [47, 169, 182,
                                              target with breakeven stop) against pure 2R fixed exit.                    230]
---------------------------------------------------------------------------------------------------------------------------------
News Filter in Forward Live  MODIFY           Re-enable high-impact news filter (30 min before/after) prior to live      [19, 25, 67,
                                              deployment to prevent slippage.                                            316]
---------------------------------------------------------------------------------------------------------------------------------
Aggregate Account DD Cap     MODIFY           Add a hard 10% total peak-to-trough account drawdown circuit breaker.     
=================================================================================================================================
```

---

### Empirical Evidence vs. Author Opinions & Speculation

#### 1. Empirical Evidence (Statistically Verified)
* **Intraday Price Probing:** Exchange rates routinely probe beyond nominal S&R boundaries by up to 10 pips before reversing.
* **FX Volume Distribution:** European and North American trading sessions capture the vast majority of global FX volume; volume drops sharply after the New York close.
* **Spread Volatility:** Bid-ask spreads widen proportionally with volatility and illiquidity (e.g., weekend/session roll-overs and news releases).
* **Fixed Fractional Protection:** Fixed fractional position sizing mathematically prevents total account extinction during drawdown series while scaling with equity growth.

#### 2. Author Opinions & Market Heuristics (Unverified / Qualitative)
* **Nekritin & Peters:** Propose the "Sleeping Point" rule—sizing trades small enough that the trader can sleep without anxiety.
* **Adam Grimes:** Recommends exiting 25%–50% of position size at 1R to pay for the trade and reduce equity curve volatility.
* **Larry Harris:** Concept that marketable limit orders balance execution urgency with protection against catastrophic slippage.

---

### Hypotheses Requiring Quantitative Testing

1. **SL ATR Buffer Multiplier Optimization:** Does increasing the stop-loss buffer from \\(0.1 \times \text{ATR}_{14}\\) to \\(0.5 \times \text{ATR}_{14}\\) or \\(1.0 \times \text{ATR}_{14}\\) significantly increase the strategy's win rate and net expected value (\\(\%R\\)) on M15 charts?
2. **Fixed 2R Exit vs. 1R Split Exit Expectancy:** Does a Split Exit (50% closed at 1R + breakeven stop; 50% closed at 2R) produce a higher Sharpe/Sortino ratio and lower maximum drawdown than a rigid, unadjusted 2R target?
3. **News Release Slippage Quantification:** What is the average realized slippage and spread cost for M15 pending stop orders during high-impact USD/EUR macroeconomic news releases compared to non-news trading hours?

---

---

### Executive Assessment & Overview

Our proposed validation framework represents a sophisticated, professional testing protocol that far exceeds standard retail backtesting. By incorporating **real-tick data**, **realistic transaction costs (spreads, commissions, and slippage)**, **chronological Walk-Forward Analysis (WFA)**, **Monte Carlo block resampling**, an **untouched final holdout dataset**, and multi-pair testing across **seven major currency pairs**, the framework establishes a strong defense against curve fitting and data snooping.

However, a rigorous quantitative audit against the uploaded literature reveals **critical statistical flaws, sample size misalignments, and major structural contradictions** across the proposed trading rules (Modules 1–6). If these flaws are not corrected *prior* to executing the validation pipeline, the EA will either fail the validation gates or, worse, pass due to statistical artifacts and fail in live deployment.

---

### 1. Critical Investigation of Validation Methodology

#### 1.1 Weaknesses in Testing Methodology
* **Single-Use Holdout Contamination Risk:** Reserving an untouched holdout dataset is best practice. However, if the development team inspects holdout results and subsequently revises EA parameters or rules, the holdout dataset becomes **statistically contaminated** and converts into In-Sample (IS) data. To preserve validity, the holdout dataset must be locked until the *final* production candidate is selected.
* **Forward Demo Sample Size Deficit (\\(N = 50\\) Trades):** Requiring 3 months and 50 trades in a forward demo account is insufficient to establish statistical significance. As Larry Harris demonstrates through power calculations, evaluating 50 trades over a short window carries a high probability (\\(\approx 85\%\\)) of misidentifying random luck as skill. A 50-trade sample represents a single market volatility regime and cannot confirm strategy robustness.
* **Parametric \\(t\\)-Test Limitations on Fat-Tailed FX Returns:** Applying a standard Student's \\(t\\)-test to trade-by-trade returns assumes a normal distribution. Intraday Forex returns exhibit heavy tails (leptokurtosis) and skewness. Using parametric \\(t\\)-tests on fat-tailed distributions underestimates downside tail risk and produces overconfident \\(p\\)-values.

#### 1.2 Overfitting and Selection Bias Risks
* **Data Snooping Across 7 Pairs:** Testing identical initial parameters across seven major currency pairs is a strong test of generalizability. However, if rules are refined after observing aggregate 7-pair performance, the total search space expands exponentially, introducing **data-snooping bias**. The framework lacks a formal adjustment mechanism (such as **White's Reality Check** or the **Superior Predictive Ability (SPA) test**) to account for the total number of tested parameter combinations.
* **Survivor/Selection Bias in Pair Choice:** Selecting the seven "major" pairs ignores minor and exotic pairs. While majors offer lower spreads, evaluating only surviving high-liquidity pairs introduces **sample selection bias**, as documented by Larry Harris.

#### 1.3 Appropriate Statistical Tests and Sample Sizes
* **Non-Parametric Bootstrap & Permutation Testing:** Rather than relying solely on parametric \\(t\\)-tests, the framework should adopt **Osler’s Bootstrap Baseline** (comparing strategy bounce rates against 10,000 sets of arbitrary levels) and **Chunga & Bellotti’s Permutation Test** (shuffling return series across 1,000 Monte Carlo runs). A strategy possesses a genuine edge only if its actual bounce/win frequency significantly exceeds the shuffled baseline (\\(\Lambda > 0.95\\)).
* **Sample Size Thresholds:** An Out-of-Sample (OOS) target of 250+ trades is statistically sound for aggregate evaluation (\\(N \ge 250\\)). However, each individual currency pair must achieve a minimum of **\\(N \ge 100\\) closed OOS trades** to satisfy the Central Limit Theorem and ensure statistical power.

#### 1.4 Acceptance and Rejection Criteria
* **Profit Factor (\\(PF \ge 1.30\\)):** A minimum OOS Profit Factor of 1.30 is an acceptable baseline, but it must be evaluated alongside transaction costs. If execution slippage increases by 0.5 pips during live market opens, a \\(PF\\) of 1.30 can quickly degrade below breakeven (\\(PF < 1.0\\)).
* **Walk-Forward Efficiency Threshold:** The framework lacks an explicit **Walk-Forward Efficiency (WFE)** metric. We recommend requiring \\(\text{WFE} \ge 60\%\\):
  \\[\text{WFE} = \frac{\text{Annualized Expectancy}_{\text{OOS}}}{\text{Annualized Expectancy}_{\text{IS}}} \ge 0.60\\]
  A system with \\(\text{WFE} < 0.40\\) must be rejected as overfitted, regardless of its absolute OOS returns.

---

### 2. Overlooked Trading Concepts with Empirical Support

1. **Prior Bounce Memory (\\(b_{\text{prev}}\\)):** Proposed V1 records touches but ignores prior bounce count in setup qualification. Chunga & Bellotti prove that conditional bounce probability \\(p(b|b_{\text{prev}})\\) is **positively correlated** with the number of prior bounces (\\(b_{\text{prev}} \ge 2-4\\)) due to behavioral self-reinforcement.
2. **Temporal Micro and Macro Decay:** S&R levels experience significant time decay. Chunga & Bellotti document that 1-bounce support levels decay to random walk predictability (\\(p(b) \approx 0.50\\)) after \\(\approx 350\\) minutes, whereas 4-bounce levels retain edge up to \\(\approx 900\\) minutes. Osler confirms that published institutional levels decay after 5 business days. The EA's static 100-bar lookback on H4 (\\(\approx 16.6\\) days) overextends into decayed noise.
3. **Order Flow Role Reversal:** Edwards & Magee, Adam Grimes, and Curcio & Goodhart establish that broken support levels flip to become resistance (and vice versa). Forbidding role reversal discards high-expectancy retest setups.
4. **Wyckoff Liquidity Sweeps:** Institutional market participants routinely drive prices past visible S&R boundaries to sweep stop-loss clusters ("stop gunning") before reversing. Banning boundary piercing eliminates true Wyckoff Springs and Kangaroo Tails.

---

### 3. Critical Strategy Weaknesses Threatening Profitability

```
=================================================================================================================================
CRITICAL WEAKNESS       SYSTEM IMPACT                        CORRECTIVE ACTION                            SOURCES
=================================================================================================================================
1. 0.1 M15 ATR Stop    Places stop loss inside normal       Increase SL buffer to 0.5–1.0 M15 ATR       [30, 137, 167,
   Buffer               market noise and spread expansion;   to clear intraday probing and stop sweeps.  180, 227, 245]
                        causes premature noise stop-outs.
---------------------------------------------------------------------------------------------------------------------------------
2. Market Order Entry  Crosses bid-ask spread without        Replace with Pending Buy/Sell Stop orders   [87, 88, 193,
   at Candle Close      momentum confirmation; incurs        placed 1–3 pips beyond the signal candle    210, 256, 264]
                        adverse slippage on M15 closes.      extreme to confirm direction.
---------------------------------------------------------------------------------------------------------------------------------
3. Prohibiting Boundary Discards Wyckoff Springs/Upthrusts   Allow price to probe beyond the zone        [80, 81, 140,
   Piercing             by requiring 0% outer breach;        boundary by up to $1.0 \times \text{ATR}_{14}$  189, 197, 209,
                        misinterprets sweeps as breaks.      before reclaiming the level.                229]
---------------------------------------------------------------------------------------------------------------------------------
4. Banning Role        Ignores trapped-trader order flow;   Enable role reversal setups upon closed     [65, 72, 133,
   Reversal             fails to trade broken S&R retests    penetration (broken support becomes new     149, 201, 208,
                        ("The Last Kiss").                   resistance).                                225, 255]
---------------------------------------------------------------------------------------------------------------------------------
5. Local Time Session  Causes GMT/DST synchronization       Normalize all session filters to broker     [38, 39, 94,
   Filters              errors across broker servers.        GMT server time.                            254, 307]
=================================================================================================================================
```

---

### 4. Empirical Evidence vs. Author Opinions & Speculation

#### 4.1 Empirical Evidence (Statistically Verified in Literature)
* **S&R Predictive Power:** Published institutional S&R levels predict intraday trend reversals significantly better than random levels (\\(p < 0.05\\)), with an average bounce rate of \\(60.8\%\\) vs. \\(56.2\%\\). Predictive edge lasts up to 5 business days.
* **Self-Reinforcement Memory (\\(b_{\text{prev}}\\)):** Bounce probability \\(p(b|b_{\text{prev}})\\) increases with prior bounces (\\(b_{\text{prev}}\\)) and significantly outperforms return-shuffled series (\\(\Lambda > 0.95\\)).
* **Confluence Ineffectiveness:** Overlapping S&R levels ("agreed levels") show **no statistically significant increase** in bounce frequency over single levels (\\(58.0\%\\) vs. \\(59.0\%\\)).
* **Subjective Ratings Unreliability:** Assigned institutional "strength ratings" show zero or negative correlation with actual bounce rates.
* **Macro/Micro Temporal Decay:** Bounce probability decays exponentially over time as lookback windows expand and as time elapses since the last bounce.

#### 4.2 Author Opinions & Market Heuristics (Qualitative / Unverified)
* **Nekritin & Peters:** Claim that S&R levels "get stronger with age" indefinitely (contradicted by empirical decay studies). Assert that the "Last Kiss" is the single highest-probability trade setup.
* **Adam Grimes:** Asserts that Wyckoff Springs/Upthrusts offer the highest reward-to-risk ratio among technical entry templates. Recommends taking partial profits at 1R to reduce equity volatility.
* **Edwards & Magee:** Claim that 3% price penetrations or volume expansion on breakouts reliably confirm trend continuations.

---

### 5. Classified Recommendations & Priority Ranking Matrix

```
=================================================================================================================================
PRIORITY  RECOMMENDATION                       CLASSIFICATION  KEY RATIONALE & SOURCE GROUNDING
=================================================================================================================================
P1        Fix Stop-Loss ATR Buffer             MODIFY          Expand buffer from 0.1 to 0.5–1.0 M15 ATR to clear market noise 
          (Increase from 0.1 to 0.5–1.0 ATR)                    and prevent false stop-outs.
---------------------------------------------------------------------------------------------------------------------------------
P1        Replace Market Orders with Pending   MODIFY          Place Buy/Sell Stops beyond signal candle extremes to confirm    
          Stop Entries                                         directional momentum and avoid crossing bid-ask spread.
---------------------------------------------------------------------------------------------------------------------------------
P1        Allow Boundary Piercing              MODIFY          Permit price to probe past zone boundary by up to 1.0 ATR to    
          (Wyckoff Sweeps)                                     capture true Wyckoff Springs and Kangaroo Tails.
---------------------------------------------------------------------------------------------------------------------------------
P1        Enable Role Reversal Setups          MODIFY / REMOVE Allow broken support to flip into resistance (and vice versa)   
                                                               to capture high-probability retest setups.
---------------------------------------------------------------------------------------------------------------------------------
P2        Incorporate Prior Bounce Memory      MODIFY          Filter setups using prior bounce count ($b_{\text{prev}} \ge 2$) and     
          & Micro-Decay Weighting                              micro-decay ($e^{-bX}$) based on empirical findings.
---------------------------------------------------------------------------------------------------------------------------------
P2        Truncate H4 Lookback Horizon         MODIFY          Reduce H4 zone lookback from 100 bars ($\approx 16.6$ days) to  
                                                               30–50 bars to prevent trading decayed levels.
---------------------------------------------------------------------------------------------------------------------------------
P2        Add Non-Parametric Bootstrap &      MODIFY          Incorporate Osler's 10,000-shuffle bootstrap baseline and        
          Permutation Tests to Validation                      Chunga & Bellotti's permutation test ($\Lambda > 0.95$).
---------------------------------------------------------------------------------------------------------------------------------
P3        Simplify Trend State Rules           MODIFY          Relax strict H4/H1 trend alignment; permit range-fading          
                                                               setups at H4/H1 boundaries during neutral states.
---------------------------------------------------------------------------------------------------------------------------------
P3        Add Aggregate Peak-to-Trough DD Cap  MODIFY          Implement a hard 10% total equity drawdown circuit breaker to    
                                                               halt trading during multi-week regime shifts.
---------------------------------------------------------------------------------------------------------------------------------
P3        Retain Core Risk & Validation Rules  KEEP            Retain 0.5% risk/trade, 1.5% daily loss cap, 1% currency cap,   
                                                               EOD flat close, real-tick backtesting, and WFA framework.
=================================================================================================================================
```

---

### 6. Required Research Experiments Prior to Live Deployment

1. **SL ATR Buffer Multiplier Optimization:** Test \\(SL\\) buffers at \\(0.1\\), \\(0.3\\), \\(0.5\\), \\(0.8\\), and \\(1.0 \times \text{ATR}_{14}(\text{M15})\\) across all 7 major pairs to identify the optimal balance between win rate and reward-to-risk ratio.
2. **Entry Trigger Mechanism Comparison:** Compare net expected value (\\(E_{\%R}\\)) after spread costs across three execution models: (a) Immediate Market Order, (b) Pending Stop Order, and (c) Kangaroo Tail / Wyckoff Reclaim Order.
3. **Exit Strategy Comparison:** Evaluate fixed 2R exits against a Split Exit (50% closed at 1R + breakeven stop; 50% held for 2R or opposing structure target).
4. **H4 Lookback Truncation Experiment:** Compare out-of-sample profit factors across H4 lookback windows of 30, 50, 75, and 100 bars to quantify the impact of macro temporal decay.

---

### Suggested Next Steps

With **Module 8.4 (Final Independent Strategy Audit)** completed, the audit team has identified all structural weaknesses, statistical gaps, and necessary rule corrections across the entire strategy lifecycle. 

We can proceed with either of the following next steps:

1. **Revised Strategy Specification Document (V2 Master Specification):** Synthesize all audit recommendations into a clean, fully corrected, MQL5-ready V2 specification document incorporating the modified zone, entry, risk, and validation rules.
2. **MQL5 Architecture Design & Class Hierarchy (`CSR_Strategy_Framework.mqh`):** Design the object-oriented MQL5 code structure and header files required to build the corrected EA for backtesting in the MT5 Strategy Tester.