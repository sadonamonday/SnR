# Known issues

| Item | Consequence | Closure evidence |
|---|---|---|
| Foundation native acceptance · closed | The synthetic runner compiled with zero warnings/errors and all 60 native assertions passed. | [Compiler log](evidence/FoundationRunner-build.log) and [runtime assertions](evidence/FoundationRunner-runtime.log). |
| Complete journal suffix removal | A shorter, well-formed journal can hide acknowledged state. For safety-critical recovery an external trusted sequence or independent evidence is needed. | Exercise rollback detection and verify fail-closed reconstruction before using journal recovery to restore account risk capacity. |
| Historical archive availability | The workspace contains the earlier 12-member archive. The prior signed record identifies the R1 archive, which was unavailable for repeat verification here. | Use the R1 digest in [owner sign-off](OWNER_SIGN_OFF.md) if the archive is supplied. Local verification of the working Master succeeded. |
| Broker and research evidence | Actual historical sessions, tick coverage, fill constraints, fees and data splits are unresolved. | Obtain the dated evidence in [configuration](CONFIGURATION.md) and complete the pre-results freeze. |
| Material policies | Unresolved capital, admission, execution and acceptance choices affect which trades or models can pass. | Record the individually approved choices in [the decision log](DECISION_LOG.md). D05 was approved during this handoff. |
