# Repository and terminal layout

The editable repository contains the original source documents, local IDE metadata, the earlier review ZIP and the current review documents. The ZIP predates P51-R1. The following MQL5 paths are proposed. Create them incrementally after approval.

```text
/
  AGENTS.md
  Reserch.md
  audit.md
  Strategy_V1_Master_Specification.md
  .idea/workspace.xml                 local IDE metadata
  docs/
    ARCHITECTURE.md                   event order and ownership
    PROJECT_STRUCTURE.md              paths and deployment boundary
    MODULE_SPECIFICATIONS.md          module contracts
    DATA_STRUCTURES.md                identities, records and persistence
    CONFIGURATION.md                  frozen profile and run inputs
    IMPLEMENTATION_ROADMAP.md         dependent milestones
    TESTING_PLAN.md                   fixtures and validation
    TECHNICAL_RISKS.md                failure modes and mitigation
    DECISION_LOG.md                   authority and pending decisions
    PROGRESS.md                       handoff and approval state
    PROPOSED_MASTER_WORDING.md        owner-review comparison against the Master
    OWNER_SIGN_OFF.md                 exact revision and unsigned disposition
  MQL5/                               proposed terminal-relative tree
    Experts/SnR/SnR_A0.mq5            event handlers only
    Include/SnR/
      PortfolioEA.mqh                 sole coordinator
      Types.mqh                       shared records and enums
      Config.mqh                      validated runtime configuration
      MarketData.mqh                  series, tick cursors, symbol state
      Structure.mqh                   ATR, confirmed pivots and trend
      Zones.mqh                       book, snapshots and visits
      SignalA0.mqh                    ordinary rejection
      Clock.mqh                       time mapping and deadlines
      Sizing.mqh                      legal price and volume plan
      Risk.mqh                        portfolio ledger, day and peak guards
      Execution.mqh                   broker commands and reconciliation
      Journal.mqh                     checkpoints, intents and research rows
    Scripts/SnRTests/                 deterministic fixture runner
    Experts/SnRTests/                 tester integration harness
    Files/SnR/inputs/                 versioned tester broker/calendar fixtures
```

Mirror the MQL5 subtree under the terminal data directory for compilation. Use project-qualified includes. Keep generated EX5 binaries, account-specific files, raw tick archives and generated runs outside research sources. For future experiments use separate expert entry points and profiles under an experiments subtree, with shared A0 components only where behavior is identical. The baseline must compile without experimental includes.

At runtime use terminal Files/SnR within the MQL5 file sandbox. Partition durable state by broker/server, account and strategy instance. Partition research output by run, pass and fold. Package static tester inputs explicitly with the tester build and use agent-local outputs. Never share a writable risk ledger between tester passes or start two terminal instances on the same trading account.

## Current working tree · 2026-12-02

The workspace includes the earlier Phase_5_1_Architecture_Review.zip (12 entries, CRC check passed). The separately named signed R1 ZIP is identified by hash in OWNER_SIGN_OFF.md and was absent from this workspace inventory. The Master file matches its signed SHA-256. Keep the two archives distinct.

The implemented tree contains four generic foundation headers and the FoundationRunner script with configuration/clock and journal fixture includes. Later modules in the layout above describe planned paths. The exact handoff is preserved in docs/OWNER_HANDOFF.md.

## Implemented synthetic verification layout · 2026-12-03

The active MQL5 headers now include Structure, Zones, SignalA0, Analytics, MarketData, Admission, Sessions, Sizing, Risk, Execution, Portfolio and ReplayPortfolio. Each pair owns its analytical frames. The seven-pair replay host feeds sealed observations to one portfolio command recorder. Test fixtures live in MQL5/Scripts/SnRTests. The timer-driven expert under MQL5/Experts/SnRTests exercises the same synthetic portfolio on the native MT5 expert lifecycle. It is a test expert.

Run a named script with `.\tools\Run-SyntheticFixture.ps1 -Runner MultiPairRunner`. Adding `-Expert` selects the timer-driven expert. Each invocation copies the installed programs and default chart resources to a new portable directory, suppresses trading, uses a local offline proxy, and archives the compiler and assertion logs under docs/evidence. New successful runs also record staged source hashes and executable hashes. Broker credentials and real-order permissions are unnecessary.
