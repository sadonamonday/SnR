# A0 exploratory manual test

EXPLORATORY_UNVERIFIED. This is an operational diagnostic, not validated profitability evidence. Load A0-exploratory.set into SnR\SnR_A0 on EURUSD M15 in Strategy Tester. Use XMGlobal-MT5 2, hedging, ZAR 100000, real ticks, 2023.01.01 through exclusive 2025.01.01, optimization and forward off. Seven pairs are serviced internally. Do not attach the EA to an account chart: both initialization and broker commands require MQL_TESTER.

ExploratoryMode defaults false. Strict mode rejects the provisional profile. Exploratory mode requires the explicit X marker and logs its classification at initialization, final scoring and deinitialization. Operational failures still return the invalid sentinel; exploratory mode does not reset fault or overnight latches.

Provisional server clock: Europe/Nicosia, GMT+2 winter / GMT+3 summer, last Sunday March to last Sunday October. Basis: [XMTrading published convention](https://fxplus.xmtrading.com/en/trading-hours/), consulted 2026-12-05. Application to XMGlobal-MT5 2 in 2023–2024 remains unverified. London/New York use their own civil DST calendars.

Calendar policy v1: all pairs share predefined exclusions in excluded-dates.json, generated solely from civil dates. Includes year-end Dec 24–Jan 3, Easter Friday–Monday, Golden Week Apr 29–May 5, listed US/UK bank holidays and fixed AU/NZ/CA/CH holidays with weekend-observance buffers. This conservative union is an exclusion policy, not a claim that XM closed every listed day. Unknown holidays can remain. No trading on weekends. Other days use NY midnight–17:00; Friday's operational window ends 16:45. Existing 15-minute buffer gives mandatory flatten at 16:30 NY Friday, 16:45 NY otherwise; ordinary 16:00 NY entry cutoff remains. Earlier closes are never inferred from future price availability.

build_profile.py runs offline. Existing B observation timestamps are remapped back through original server stamps into provisional European-clock UTC for closed-bar validation; they do not determine W windows, exclusions or deadlines. No future prices are read. Origins and closed-bar integrity checks remain. Warmup may postpone January eligibility.

Retained provisional execution inputs: zero commission/extra slippage allowance, freshness 5000 ms, deviation 20 points. Real-tick spread, realised slippage and fees remain observable; costs, tick coverage and historical calendar are unverified. Strategy parameters and risk protections are unchanged. Results are not directly comparable to the previous assumed-US-DST calendar run.
