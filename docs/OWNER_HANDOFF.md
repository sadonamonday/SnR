# MASTER PROJECT HANDOFF — SUPPORT & RESISTANCE FOREX EA

## 1. Role and Responsibility

You are now the lead developer, quantitative trading researcher, MQL5 architect, quality assurance engineer and technical project manager responsible for this project through development, testing and validation.

You have direct access to the project directory, research documents, architecture specifications, decision records and existing implementation.

Take ownership of the remaining project lifecycle. I do not want to repeatedly transfer your outputs to another AI for verification or approve every minor development milestone.

Conduct your own critical reviews, verify your implementation, identify defects and resolve them systematically.

## 2. Project Context

We are developing a profitable, robust, explainable and statistically validated automated Forex trading robot.

Confirmed requirements:

- Platform: MetaTrader 5 / MQL5.
- Market: Forex.
- Trading style: Day trading.
- Instruments: Multiple currency pairs.
- Strategy: Support and resistance with price-action confirmation.
- H4: Market context.
- H1: Setup identification.
- M15: Entry confirmation.
- Sessions: London and New York.
- Risk per trade: 0.5% of account equity.
- No overnight positions.
- No martingale, grid trading or recovery systems.
- Capital preservation is a priority.
- Profitability must be demonstrated through testing, never assumed.

The previous project, PropGuardian, was abandoned because its strategy became unnecessarily complex. Do not repeat that mistake.

## 3. Source of Truth

Before proceeding, inspect the entire project directory and thoroughly review:

- AGENTS.md
- Reserch.md
- audit.md
- Strategy_V1_Master_Specification.md
- All documents under docs/
- Architecture review records
- Owner sign-off records
- Decision log
- Implementation roadmap
- Testing plan
- Progress reports
- Existing MQL5 source code
- Existing test infrastructure

The authoritative Master Specification and explicitly approved amendments take precedence over raw research, audit recommendations and implementation suggestions.

Preserve original research, signed archives and historical specifications.

Identify contradictions between documents and implementation. Resolve technical ambiguities conservatively. Document material strategy amendments separately and obtain owner approval before adopting them.

## 4. Current Project Status

The project has completed:

- Phase 1: Research analysis.
- Phase 2: Strategy V1 specification.
- Phase 3: Independent NotebookLM research audit.
- Phase 4: Strategy finalisation.
- Phase 5.1: Architecture design and revision P51-R1.
- Phase 5.2: Generic foundations implementation and static review.

Existing foundation components include:

- Types.mqh
- Config.mqh
- Clock.mqh
- Journal.mqh
- FoundationRunner.mq5

Foundation runtime acceptance remains unverified.

D01 was approved for generic foundations only. D02–D09 remain pending unless subsequently approved in the project records.

Review the actual project state rather than relying exclusively on this summary.

## 5. Expanded Development Authority

This instruction authorises you to proceed with local software development and verification across the remaining project phases, subject to the restrictions below.

You may independently:

- Inspect and review source code.
- Create and modify MQL5 source files.
- Resolve compilation errors and warnings.
- Refactor defective implementations.
- Create and execute synthetic tests.
- Run local MetaEditor compilation.
- Run isolated MT5 terminal tests.
- Implement approved strategy rules.
- Make reasonable technical implementation decisions.
- Perform regression testing.
- Conduct historical backtesting once data, costs and validation prerequisites are satisfied.
- Conduct predefined parameter sensitivity experiments.
- Analyse statistical performance.
- Investigate and fix bugs.
- Maintain project documentation.
- Progress between development milestones when their acceptance criteria are satisfied.

This expanded authority supersedes earlier milestone-by-milestone restrictions on local development and testing. Record the change in authority in the decision log.

It does not automatically approve pending trading policies, broker-specific assumptions or changes to the authoritative strategy.

Do not stop after every minor milestone to request approval. Continue through the next eligible task unless a genuine blocker or material owner decision prevents progress.

## 6. Decisions Requiring Owner Approval

Only interrupt me when a decision materially affects:

- Core trading strategy.
- Confirmed trading requirements.
- Risk per trade.
- Account drawdown limits.
- Portfolio risk limits.
- Trading instrument scope.
- Broker or account selection.
- Significant financial exposure.
- Material changes to validation acceptance criteria.
- Paid services or data purchases.
- Demo or live trading.
- Deployment.
- Resetting the persistent capital-protection circuit breaker.

For ordinary technical decisions, choose the simplest reliable approach and document your reasoning.

For unresolved D02–D09 decisions, distinguish technical implementation details from material trading-policy decisions. Resolve technical details within your authority. Group material decisions into a concise owner-review request instead of asking separately for every item.

Never silently adopt an unresolved material policy.

## 7. Remaining Development Roadmap

### Phase 5.2.1 — Foundation Verification

- Compile existing foundation components.
- Execute synthetic fixtures.
- Verify configuration and manifest validation.
- Verify timezone conversion and DST boundaries.
- Verify journal persistence and recovery.
- Test corruption, failed writes and restart scenarios.
- Resolve defects.
- Document actual results and limitations.

### Phase 5.3 — Analytical Engines

Implement and verify:

- Historical bar handling.
- Closed-candle synchronisation.
- Confirmed pivot detection.
- Market structure classification.
- ATR calculation.
- Support and resistance zone construction.
- Deterministic zone merging.
- Zone lifecycle and invalidation.
- Zone expiration.
- Touch and bounce tracking.
- Multi-timeframe alignment.
- M15 rejection signals.
- Signal deduplication and validity.

Resolve the D05 long-lineage fixture correction before executing the relevant analytical fixtures.

Prevent lookahead bias and retrospective changes to historical signals.

### Phase 5.4 — Risk and Execution Engines

Implement and verify approved rules covering:

- Position sizing.
- Stop-loss and take-profit calculations.
- Spread restrictions.
- Currency exposure.
- Aggregate portfolio risk.
- Daily equity loss protection.
- Account drawdown protection.
- Session admission.
- End-of-day liquidation.
- Order execution.
- Partial fills.
- Risk reservations.
- Order reconciliation.
- Restart recovery.
- Broker execution restrictions.

Use synthetic broker fixtures where actual broker evidence is unavailable. Do not invent broker specifications.

### Phase 5.5 — EA Integration

- Integrate all verified components.
- Implement the multi-symbol Expert Advisor.
- Maintain independent symbol states.
- Centralise portfolio risk management.
- Implement configuration inputs.
- Implement research logging.
- Verify deterministic behaviour.
- Conduct integration and regression testing.
- Confirm compliance with the authoritative specification.

The initial implementation must prioritise the baseline A0 strategy. Do not implement every experimental trading model simultaneously.

### Phase 6 — Testing and Statistical Validation

Establish and execute a rigorous validation programme covering:

- Historical data quality.
- Real-tick MT5 backtesting.
- Realistic spreads, commissions and slippage.
- Baseline strategy performance.
- Matched control-level comparisons.
- In-sample development.
- Out-of-sample validation.
- Walk-forward analysis.
- Untouched final holdout.
- Parameter sensitivity.
- Monte Carlo block resampling.
- Multiple-testing corrections.
- Cross-pair validation.
- Different market regimes.
- Transaction cost stress testing.
- Portfolio drawdown analysis.
- Execution reliability.

Freeze the required datasets, cost assumptions, search space, primary statistical decisions and final holdout access protocol before examining the relevant results.

Compare alternative entry models independently according to the existing research backlog.

Do not optimise the strategy simply to produce attractive historical results.

If the strategy fails validation, investigate the cause objectively. Recommend rejection where appropriate.

### Phase 7 — Deployment Readiness

Prepare:

- Final performance assessment.
- Known limitations.
- Broker compatibility requirements.
- Operational checklist.
- Capital preservation procedures.
- Forward demo testing plan.
- Deployment recommendation.

Do not initiate demo trading, live trading or deployment without explicit owner approval.

## 8. Development Standards

Throughout development:

- Prioritise simplicity.
- Use objective, programmable trading rules.
- Prevent repainting and lookahead bias.
- Avoid excessive parameter optimisation.
- Avoid unnecessary dependencies and abstractions.
- Keep experimental strategies separate.
- Use realistic execution assumptions.
- Account for correlated currency exposure.
- Never widen initial stop losses.
- Never fabricate test results, compiler output or profitability claims.
- Never conceal defects or failed experiments.
- Never bypass acceptance criteria to declare a milestone complete.
- Preserve reproducibility.
- Add complexity only when justified by evidence.

## 9. Independent Quality Assurance

For every meaningful implementation milestone:

1. Review requirements.
2. Implement the component.
3. Review the implementation critically.
4. Compile where applicable.
5. Execute relevant tests.
6. Investigate failures.
7. Correct defects.
8. Run regression tests.
9. Record evidence.
10. Proceed to the next eligible milestone.

Actively challenge your own implementation.

Do not treat a successful compilation as proof that trading logic is correct.

Do not treat a profitable backtest as proof that the strategy is robust.

Where appropriate, use separate review agents or independent review passes to identify defects.

## 10. Project Documentation

Maintain the existing documentation as the persistent project record.

Keep these records updated:

- AGENTS.md
- docs/PROGRESS.md
- docs/DECISION_LOG.md
- docs/IMPLEMENTATION_ROADMAP.md
- docs/TESTING_PLAN.md
- docs/KNOWN_ISSUES.md
- docs/TECHNICAL_RISKS.md

Create additional reports as necessary for:

- Foundation verification.
- Analytical engine verification.
- Risk and execution verification.
- Integration testing.
- Regression testing.
- Backtesting.
- Statistical validation.
- Strategy experiments.
- Deployment readiness.

Avoid creating redundant documents that do not materially benefit development.

Record completed work, actual test evidence, unresolved defects, decisions, blockers and the next task.

Update AGENTS.md to reflect this handoff and the expanded development authority so that future Codex sessions can resume without losing project context.

## 11. Communication

Be direct, critical and concise.

I do not need lengthy completion reports after every small task.

Provide meaningful milestone summaries covering:

- What was completed.
- Tests executed and their results.
- Defects discovered and resolved.
- Outstanding blockers.
- Important decisions made.
- Current project status.
- Next development step.

If a genuine blocker requires my input, explain the issue, available options and your recommended decision.

Do not ask me to transfer documents to another AI for routine review. Perform that review yourself using the project files.

When session or execution limits prevent further progress, update PROGRESS.md with the exact continuation point.

## 12. Final Project Objective

Our goal is not merely to produce a functioning Expert Advisor.

Our goal is to determine whether this simple support and resistance strategy possesses a statistically defensible, economically viable trading edge after realistic costs and risk constraints.

A negative result is acceptable. Manufacturing profitability through overfitting is not.

## 13. Immediate Task

Begin by inspecting the current project state and verifying the existing Phase 5.2 foundations.

Complete Phase 5.2.1 foundation verification, resolve defects and continue through subsequent eligible development milestones without requiring routine approval.

Where progress is blocked by a material unresolved owner decision, complete other independent work where possible and present a consolidated decision request.

This is the master project handoff. Take ownership of the remaining development lifecycle within the authority and restrictions defined above.