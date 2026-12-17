# A1 controlled development test

Use the local MT5 Strategy Tester only. The compiled [SnR_A1.ex5](../../MQL5/Experts/SnR/SnR_A1.ex5) and the five experiment [presets](../../results/A1/presets/) were copied and hash-checked in the existing terminal. In MT5 use File > Open Data Folder to find MQL5/Experts/SnR and MQL5/Profiles/Tester. Refresh Navigator if necessary.

## First manual run

1. In Strategy Tester choose a single test of `SnR\SnR_A1.ex5` on EURUSD M15. One EA services EURUSD, GBPUSD, USDJPY, USDCHF, USDCAD, AUDUSD and NZDUSD with H4 context, H1 setups and M15 execution. Leave the chart at EURUSD. Do not attach to an account chart.
2. Use XMGlobal-MT5 2, hedging, ZAR 100,000 and 1:1000. Select 2023.01.01 to 2025.01.01 (exclusive end), Every tick based on real ticks, no artificial delay, local agent only, optimisation off and forward testing off.
3. In Inputs use Load and choose **A1-00-All-Setups.set**. Check all three setups, L1, setup-specific regime, six pattern detectors with admission off, market confirmation, fixed 2R, M0, RESEARCH and spread/stop 0.10. Keep the same settings across pairs.
4. Check the existing [calendar](../../results/exploratory/SnR_XM_ZAR_EXPLORATORY_2023_2024.tsv) in `%APPDATA%\MetaQuotes\Terminal\Common\Files`. Keep ExploratoryContextProfile enabled. Its earlier scheduled bars seed indicators only. Keep the predeclared exclusions, DST offsets, 16:00 NY entry cutoff and 16:45 NY flatten (16:30 Friday or earlier broker-safe deadline). Commission and extra slippage allowances are provisionally zero. [Calendar and cost limitations](../../results/exploratory/README.md) apply.
5. Start once. Each preset supplies a separate initial TesterRunId. For an independent repeat use a fresh run ID. Keep CreateTesterRun=true. A collision rejects startup. Only explicit recovery with false and an existing ID allows liquidation-only service. Never delete a journal to bypass a latch. Do not interpret a failed run as a zero-trade result.

| Preset | Difference from A1-00 apart from run ID |
|---|---|
| A1-01-Reversal.set | A only |
| A1-02-Breakout-Retest.set | B only |
| A1-03-Trend-Continuation.set | C only |
| A1-04-No-Regime-Filter.set | REGIME_OFF, known data still required |


A1-05 is an earlier comparator outside these experiments. The five IDs run from A1-00-EXP-001 to A1-04-EXP-001. Increment the final number on independent repeats. Confirm the agent log shows one pass ending 2025.01.01. A pass ending 2024.01.01 indicates a split.

For 2023 the profile supplies 144 pre-start H4 bars. The 251-bar gate keeps entries disabled until at least 26 January 02:00 UTC. Independent 2024 tests replay scheduled late-2023 bars first. Check the seven origin_utc values and 21 warmup counts in run.csv. Missing required bars block startup. A persistent peak stop ends admissions even if MT5 continues producing ticks. Never splice a fresh run into a stopped experiment.

## Save and reconcile

The tester Journal prints `A1 CSV SnR_A1\<run>\`. Open `%APPDATA%\MetaQuotes\Terminal\Common\Files\SnR_A1\<run>\`. It contains signals.csv, trades.csv, management.csv, deals.csv, counts.csv, capital.csv, errors.csv and run.csv. Verify valid=true, reconciliation=TOTAL_MATCH, no errors and no unfinished exposure.

In the Strategy Tester Backtest results, right-click and export the HTML report into that same directory as **mt5.htm**. Keep any companion files. For a manual run this export is a separate step. The analyser accepts the English MT5 Deals table. Run the following from the repository root in PowerShell, replacing <run> with the exact directory name.

```powershell
$run = Join-Path $env:APPDATA 'MetaQuotes\Terminal\Common\Files\SnR_A1\<run>'
$report = python -B tools/a1_report.py "$run" --mt5 "$run\mt5.htm"
if ($LASTEXITCODE -ne 0) { throw 'Reconciliation failed' }
$report | Set-Content -Encoding utf8 -LiteralPath "$run\report.md"
```

Read **report.md** beside the CSVs. Confirm all seven mappings and inspect the admission funnel before comparisons. If the report fails, preserve the directory and investigate before drawing conclusions. See the [data dictionary](data-dictionary.md). Results remain EXPLORATORY_UNVERIFIED.

A1 0.10 adds ResearchContinueAfterPeak, off by default. A fresh single tester pass may explicitly record the breach and continue for research. Check leverage in the agent and HTML report. The [audit pass](../../results/A1/audit-010/README.md) showed a mismatch and automatic data synchronization outside the test window. A date filter and proxy settings alone do not isolate terminal downloads.
