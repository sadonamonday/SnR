# A1 input reference

An empty TesterRunId keeps orders disabled. Only an isolated, non-optimising Strategy Tester run can submit simulated orders.

| MT5 input | Default | Accepted values and units |
|---|---|---|
| ReversalSetup | false | false / true |
| BreakoutRetestSetup | false | false / true |
| TrendContinuationSetup | false | false / true |
| LevelSource | A1_LEVEL_SWING | Select one source from the table below. |
| RegimeFilterMode | A1_REGIME_SETUP_SPECIFIC | A1_REGIME_OFF, A1_REGIME_SETUP_SPECIFIC |
| PatternFilterMode | A1_PATTERN_OFF | A1_PATTERN_OFF, A1_PATTERN_ALIGNED, A1_PATTERN_GEOMETRIC_ONLY, A1_PATTERN_CANDLE_ONLY |
| EntryMode | A1_MARKET_CONFIRMATION | A1_MARKET_CONFIRMATION, A1_STOP_CONFIRMATION |
| StopLossATRBuffer | 0.50 | Finite nonnegative multiple of closed M15 ATR |
| MaxSpreadToStopRatio | 0.10 | Finite fraction from 0 through 1 of executable entry-to-stop distance |
| TargetMode | A1_TARGET_FIXED_R | A1_TARGET_FIXED_R, A1_TARGET_STRUCTURAL, A1_TARGET_MEASURED_MOVE (B and C only) |
| PositionManagementMode | M0_FIXED | M0_FIXED, M1_PARTIAL_FIXED, M2_PARTIAL_BE_TRAIL, M3_STRUCTURE_TRAIL |
| ResearchJournalLevel | A1_JOURNAL_RESEARCH | A1_JOURNAL_SUMMARY, A1_JOURNAL_RESEARCH, A1_JOURNAL_DEBUG |

Any enabled setup or non-fixed target requires a level source. All setups may be disabled for configuration checks. Unknown enum values and invalid numerics produce an initialization rejection reason. Zero spread tolerance means zero spread allowed. Measured moves reject reversal candidates. A reversal-only configuration with measured targets fails initialization.

## Part 2 analytical inputs

| Input | Default | Meaning |
|---|---|---|
| SwingReversalATR | 1.0 | Positive multiple of the originating Wilder ATR14, frozen at the candidate extreme |
| CompressionATRRatio | 0.80 | Positive inclusive upper limit for compression |
| TrendADX | 25 | Inclusive trend floor, at most 100 |
| RangeADX | 20 | Exclusive range ceiling, nonnegative and below TrendADX |
| EMASlopeThreshold | 0.05 | Positive magnitude used for both trend signs and the strict range interior |
| ContextProfileFile | empty | Name of a dated tester profile in MT5 Common Files. Empty preserves configuration-only initialization. |
| ExploratoryContextProfile | false | Set true only for an explicitly marked provisional profile. Requires a filename. |

For the repository exploratory calendar, select the matching Common Files copy of SnR_XM_ZAR_EXPLORATORY_2023_2024.tsv and enable ExploratoryContextProfile. The three strategy setup switches are independent of analytical replay. Research rows include context at the signal close. Missing measurements are blank.

## Part 3 level sources

| LevelSource | Active levels |
|---|---|
| A1_LEVEL_SWING | L1 confirmed H1 and H4 directional-change swings, default |
| A1_LEVEL_PIVOT_ZONE | L0 native A0 H1 and H4 pivot zones |
| A1_LEVEL_ROLLING_24 | L2 preceding 24 completed H1 bars |
| A1_LEVEL_PREVIOUS_DAY | L3 completed FX day, London and New York sessions. Keeps the original Part 1 enum value. |
| A1_LEVEL_NONE | Disable level processing for context-only checks |

L3 also runs as context with L0, L1 or L2 selected. The dated profile must supply London and New York offsets and ordered per-symbol W rows with broker cutoffs. Level widths, the 0.25 ATR break threshold and the 16-bar expiry are fixed for Part 3.

## Part 4 pattern recognition

| Input | Default | Observations |
|---|---|---|
| DetectDoubleTurns | true | P1 double tops, bottoms and developing tests |
| DetectTriangles | true | P2 ascending and descending triangles |
| DetectFlags | true | P3 bull and bear flags |
| DetectWedges | true | P4 rising and falling wedges |
| DetectCandles | true | P5 pins, engulfing bodies and independent BIG_SHADOW flag |
| DetectInsideBars | true | P6 mother ranges and later close breaks |
| PatternProximityM15ATR | 0.50 | Finite nonnegative decision-time M15 ATR multiple. Zero requires intersection. |

Each switch applies independently on H1 and M15. PatternFilterMode governs admission independently of the detection switches. RESEARCH includes pattern masks. An empty ContextProfileFile keeps configuration-only startup. The thresholds are experimental defaults.

## Part 5 setup and entry inputs

Enable ReversalSetup, BreakoutRetestSetup and TrendContinuationSetup independently. The Part 1 switches remain off by default. The active defaults for a selected setup are setup-specific H1 regimes, optional patterns and market confirmation. PatternProximityM15ATR also sets the continuation contact tolerance. The previous regime, pattern and entry ordinals are preserved.

FreshnessMs defaults to -1. Supply a verified positive maximum quote age in milliseconds to price entry intents. Missing freshness blocks pricing while analytical observations remain available. The dated profile must cover all symbols and supply broker windows, cutoffs and clock offsets. Prices and risk reservations are separate stages.

## Part 6 execution inputs

| Input | Default | Units and constraints |
|---|---|---|
| FixedTargetR | 2.0 | Positive price R multiple |
| StructuralFallbackR | 2.0 | Positive multiple when no opposing zone exists |
| PartialTriggerR | 1.0 | Positive multiple for M1 and M2 |
| PartialFinalR | 3.0 | M1 final multiple above PartialTriggerR |
| TesterRunId | empty | 1–64 letters, digits, hyphens or underscores for an isolated tester journal |
| CreateTesterRun | false | True requires a fresh ID. False with an existing ID selects liquidation-only recovery. Empty ID with false disables orders. |
| A1Magic | 511506 | Positive ownership identifier |
| DeviationPoints | -1 | Supply a nonnegative broker-point allowance for tester orders |

Execution requires the dedicated XMGlobal-MT5 2 ZAR hedging tester profile, a selected setup, positive FreshnessMs and dated profile coverage. P rows supply nonnegative account-currency commission and adverse slippage per lot. DeviationPoints controls the trading request separately. The original risk limits remain fixed. A missing journal without explicit creation or an invalid checkpoint blocks startup. New checkpoints use Common/Files/SnR_A1/state. An available legacy agent checkpoint can only be recovered explicitly. Conflicting copies block startup.

## Part 7 journal modes

SUMMARY stores run metadata, counts, critical errors, completed trades and the account deal extract. RESEARCH adds signals and management events and is the tester default. DEBUG also records targeted candidate and execution diagnostics. These modes do not change the independent risk checkpoint. No mode emits per-bar indicators.

The EA prints the unique output directory under MT5 Common/Files/SnR_A1. See the [data dictionary and offline commands](data-dictionary.md) and [synthetic example](example/report.md).

## Part 8 presets

[Five active experiment presets A1-00 through A1-04](../../results/A1/presets/) use the same 35 input names and fixed risk settings. Only the listed setup or filter selection and the independent TesterRunId differ. See [manual testing](tester-guide.md).

## A1 0.11 controls

| Input | Default | Alternative |
|---|---|---|
| InpA1SwingSeed | EXTREME | CLOSE_LEGACY |
| InpA1PatternGateV2 | ON | OFF_LEGACY |
| InpA1LockMode | LINEAGE_AND_AREA | LINEAGE_LEGACY |
| InpA1ResearchPastPeakBreach | false | true only for a fresh tester research pass |

See [audit rules](strategy-spec.md) for interaction with PatternFilterMode and capital protection. ResearchContinueAfterPeak is retired.
