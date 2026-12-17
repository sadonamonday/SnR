# A1 0.10 audit | Research only

[Performance, excursions and rejections](report.md) · [Inputs](A1audit010.set) · [Tester settings](A1audit010.ini) · [Evidence hashes](evidence.sha256)

One local MT5 build 6410 pass of A1-00-All-Setups, EURUSD M15, all seven pairs, 2023-01-01 inclusive to 2025-01-01 exclusive. No forward split or optimization. The original preset differs only in ID and the new opt-in input. Normal peak protection would have required liquidation at the first breach. This pass retained the latch in the journal and continued. The protected exit price and outcome are unknown.

**Protocol deviations**. The terminal used 1:100 despite Leverage=1000 in the launch settings. HTML reports 99% real ticks. The isolated terminal connected to XM despite a local proxy setting and automatically synchronized history including 2025 and 2026. The agent evaluated only the development interval. No later prices were inspected for research. The temporary terminal, copied profile and cache were removed after export. This run cannot establish strict data isolation or a matched protected baseline. No rerun.

## Evidence

- Snapshot tag A1-0.9 at b5095d9. MetaEditor reported zero errors and warnings. A1SetupRunner passed 90 checks, A1ContextRunner 25, A1ManagementRunner 117 and A1JournalRunner 35. The targeted Python test test_research_breach passed.
- Run A1-00-EXP-002-1672531200-492 started with zero latches, reservations and slots. All 635 trades and 1,270 deals matched MT5 HTML. TOTAL_MATCH, zero errors, zero daily shutdowns. All 505 FIRST_QUOTE_SUPERSEDED rows had complete timing and at least two ticks.
- Of 17,166 candidates, 16,531 were rejected. Every completed trade had an excursion path. Six continuation trades provide little evidence.
- USDCHF position 226 was open at the breach. It accounts for the difference between realized balance and equity at the split. Maximum drawdown is the MT5 equity statistic over the full pass with daily protection still active.
- CSVs remain under MT5 Common Files/SnR_A1 in the run directory. Local copies, HTML, charts and logs are ignored by repository policy. To reproduce the tables from this directory use `python -B ../../../tools/a1_report.py . --mt5 A1audit010.htm`.
