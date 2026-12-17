# Diagnostic run assumptions

Requested scoring dates 2023-01-01 through 2024-12-31 inclusive, seven majors, ZAR 100000, hedging, real ticks, optimization and forward disabled.

Current account/server, hedging, ZAR and leverage 1:1000 were read from MT5. Symbol snapshots are in current-symbol-evidence.json.

Unverified assumptions used solely for this diagnostic:
- Broker timestamps use UTC+2 in New York winter and UTC+3 in New York summer.
- Civil London/New York transitions use Python zoneinfo.
- Weekday broker windows run from NY midnight through 17:00. Early closures and holidays have not been independently verified.
- Zero commission and zero extra slippage allowance. Variable bid/ask spreads come from tester ticks. A mismatch between observed commission and profile invalidates EA results.
- Quote freshness 5000 ms and deviation 20 symbol points are provisional.
- Observed missing-bar intervals are accepted as calendar gaps for this diagnostic. They have not been classified as market closures versus missing data.
- Available M15 history starts in November 2022. Common replay origin is 2022-11-27 22:00 UTC. Full 250 prior H4 bars may delay entry eligibility into January 2023.
- 2025–2026 observations are excluded. 2025-01-01 is only an exclusive end boundary.

Any invalid EA flag, missing real ticks, tester synthesis or commission mismatch prevents a profitability conclusion.
