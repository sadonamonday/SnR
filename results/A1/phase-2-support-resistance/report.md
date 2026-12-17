# A1 Phase 2 · Support and resistance

**Keep L0 as the benchmark. Retain L2 as a simple rolling-range comparator and L1 for the specific question of earlier swing availability.** Across 152,656 eligible M15 decisions on seven currency pairs, the four books generated 109,095 contacts on 51,531 distinct pair/timestamps. Each method had negative pooled executable returns at every horizon. No method established a two-hour advantage over matched non-level opportunities.

### What happened at a level?

| Level source | Contacts | Clean bounce / penetration¹ | First-touch favourable hit² | Mean MFE / MAE³ | Median time to barrier⁴ |
|---|---:|---:|---:|---:|---:|
| L0 · A0 pivot zones | 35,212 | 78.0% / 17.3% | 50.7% | 1.98 / 2.02 | 18.1 min |
| L1 · directional-change swing zones | 37,372 | 78.0% / 17.2% | 50.8% | 1.92 / 1.96 | 18.2 min |
| L2 · preceding 24 H1 bars | 17,214 | 76.1% / 19.0% | 51.0% | 1.85 / 1.86 | 18.6 min |
| L3 · completed day and sessions | 19,297 | 70.9% / 22.3% | 50.5% | 1.97 / 1.98 | 17.7 min |

¹ Among visits resolved by the deadline. The remainder reclaimed the zone after piercing its far side. Censored counts were 2,202, 2,091, 2,813 and 448 respectively. Resolution took an average of 15.3, 15.5, 7.4 and 14.4 minutes after the contact bar closed, including same-bar resolutions at zero.

² First-ever touch of a frozen version, including earlier out-of-session touch history. The denominator is first contacts that reached either symmetric one-ATR barrier. Across **all** visits the favourable shares were 50.4%, 50.5%, 50.5% and 50.9%. On matched first contacts where both sides reached a barrier, the synthetic non-level band had a higher favourable fraction for each method. A clean bounce can be a small retreat over the near edge. The barrier test requires a full ATR move from the observed contact bid.

³ Maximum favourable/adverse bid excursion from first tick contact through two hours or flatten, in pre-contact M15 ATR, on complete paths. ⁴ All observed barrier hits. Across methods 6,275 paths timed out, 3,561 were incomplete, 168 OHLC contacts had no observed tick in the band, and 104 had a gap before first touch. [Outcome tables](outcomes.csv)

L0, L1 and L2 each had an active level at every eligible observation open. Rolling L2 and period-based L3 levels use H1 ATR widths. Their source periods and retirement rules differ from pivot books. L3 had an active level at 151,348 of 152,656 opens (99.1%). L1 supplied 2,118 more H4 contacts than L0, with nearly identical favourable barrier shares. L3’s 19,297 contacts occurred on only 12,678 distinct bars because day and session levels can coincide. Among all replayed broken versions with a full 24-hour follow-up before the last eligible timestamp, 8,133/9,782 L0, 7,533/9,165 L1, 4,069/4,762 L2 and 8,928/9,754 L3 received an opposite-side retest. Those are descriptive encounters with retired geometry. [Availability](availability.csv) · [Retests](retest-summary.csv)

### Did the observed movement cover the spread?

| Source | 2h gross | 1h executable | 2h executable | 4h executable | EOD executable | Matched 2h pairs | Level minus control, 2h [weekly 95% interval] |
|---|---:|---:|---:|---:|---:|---:|---:|
| L0 | −.001 | −.363 | −.363 | −.409 | −.359 | 3,182 | −.092 [−.314, +.143] |
| L1 | +.003 | −.360 | −.346 | −.357 | −.367 | 2,997 | −.087 [−.283, +.107] |
| L2 | +.022 | −.337 | −.322 | −.325 | −.368 | 3,416 | −.006 [−.222, +.228] |
| L3 | +.008 | −.358 | −.357 | −.354 | −.359 | 4,418 | −.079 [−.299, +.154] |

Means use decision-close M15 ATR. The first five columns cover all priced contacts at each horizon. The last column uses complete matched pairs only. Across all contacts, the two-hour signed midpoint move averaged −0.06, −0.07, −0.03 and −0.07 entry spreads respectively. ATR-scaled and spread-scaled averages weight observations differently.

The matched differences were negative for all methods in 2023 and positive in 2024. Signs also varied across pairs. Fifty-five of the 56 method/pair/year full-contact means were negative at 2h; the exception was L3 on USDJPY in 2024 (+.190 ATR). Every method had a negative pooled executable mean in each of the five opening H1 regimes. Removing overlapping two-hour windows on both legs yielded differences of −.081, −.087, −.037 and −.130 ATR. [Paired comparisons and sensitivities](comparisons.csv)

Controls matched 10.7%, 9.5%, 23.5% and 27.0% of contacts respectively before price availability checks. They use the same pair, week, session and opening H1 regime, with the real band’s approach distance and width transferred in ATR units. Controls could be reused and had to come from an earlier day in the week. This limits representativeness, especially for dense L0/L1 books. A control is clear of real zones of the method being tested. Other methods can identify levels there. Weekly intervals describe sampling variability within this development period.

### Characteristics worth retaining

* **Prior completed bounces and approach compression** deserve further study as descriptors of a zone exit. For every method, clean-bounce frequency was higher after a prior completed bounce. For L1 it increased from 72.4% to 80.5%, while favourable barrier hits moved from 50.9% to 50.3%. Compressed approaches raised clean-bounce frequency by 8.5–12.5 percentage points across methods. The symmetric-barrier and executable results did not show a consistent benefit. Version survival, zone width and approach volatility can affect these comparisons.
* **L2** provides a reproducible two-level reference with little simultaneous-contact duplication. Its primary matched difference was closest to zero and changed sign between years. **L1** supplies extra H4 coverage without improving the matched primary outcome. Neither warrants replacing L0 on this evidence.
* **L3** is most useful with FX-day, London and NY sources kept identifiable. London had a higher resolved clean-bounce rate than the FX day (74.4% versus 67.5%), while both had negative executable two-hour means. Round-number proximity, opposing-level distance and the regime splits provide no basis here for mandatory quality filters. Some proximity strata were sparse or empty.

### Coverage and reproduction

The scoring grid begins in March 2023 after in-window warmup and ends in December 2024. There were 97,752 priced 2h contacts. Seven lacked an entry, 6,579 exceeded flatten and 4,757 had stale exit quotes. EOD had 76,469 priced contacts and 32,619 stale exits. Recorded prices include bid/ask spread only. The provisional calendar, overlapping levels and conditional matching limit inference. Bar-based rejection is known at a close; tick-based first passage begins inside the contact bar and can resolve before the first executable post-close quote. [Coverage](coverage.csv) · [Frozen methodology](methodology.md)

Run `contacts.py`, `match.py`, `paths.py`, `evaluate.py`, then `verify.py`. Python, pandas and NumPy handle replay and analysis. Tick extraction uses the MetaTrader5 history API and the hash-verified local Phase 1 archive months. Existing path datasets permit offline evaluation. The offline fixture uses synthetic tick arrays.

**Datasets.** For each pair, `*-levels.csv.gz` stores frozen version lifetimes, `*-grid.csv.gz` records availability on all eligible opportunities, and `*-observations.csv.gz` joins opening features, visit outcomes, tick paths, matched controls and four forward horizons. `*-retests.csv.gz` records broken-level diagnostics. Intermediate contact, visit, match and path files preserve the evaluation stages. UTC times are seconds except fields marked ms; side +1 is support and −1 resistance. H1/H4 context suffixes are timeframe seconds. FX-day and session sources use completed M15 constituent bars.

The truncated EURUSD 2023 replay exactly reproduced 9,976 grid rows, 7,318 contact feature rows and 2,107 broken-level retests. L0 reproduced the lineage, version, creation, bounds and prior bounce counts of all 1,067 native A0 candidates. Offline validation checked each scored contact against its active immutable version and each match against the frozen control rules. [Replay verification](replay-check.json) · [Match freeze](match-freeze.json) · [Dataset checks](verification.json) · [Input provenance](provenance.json)


