# Integration Test Regression Report

## Stage 1. Test Portal report

- **Observed outcome** — Summarize new, cleared, and persistent failures.
  State whether the latest run is complete and whether the comparison is
  conclusive, provisional, or unavailable.
- **Run evidence** — Link available plans and execution IDs. Record build,
  run time, suite, database, product and test refs or revisions, test coverage,
  and material run parameter differences. Use Test Portal results as evidence.

| Test and variant | Previous execution and result | Latest execution and result | Observed transition | Decisive Test Portal evidence |
| --- | --- | --- | --- | --- |

- **Suspected interval and confidence** — Describe the build or recorded
  revision interval, the observed differences that could explain the change,
  and the limits of attribution.
- **Missing evidence** — Call out unmatched or unfinished tests, inaccessible
  logs, uncertain run pairing, source versions, and missing baselines when
  material.
- **Approval for source analysis** — If warranted, specify the failures and
  revision window to investigate, the proposed read-only scope in `code/` and
  optional `tests/`, and ask for approval after presenting this report.

## Stage 2. Source findings and proposed fix

- **Verified source scope** — List the approved scope, checkout roots and
  tested revisions examined, and any material gaps.
- **Cause and origin** — Use **Confirmed**, **Likely**, or **Unclear**. Tie
  the failing step to the decisive implementation change and cite
  `path/to/File.ext:line` with the inspected revision. Link the introducing
  commit, PR and Jira item when supported. State explicitly if the introducing
  change remains unestablished and explain why.
- **Fix and validation** — Identify the owning component, bounded correction,
  expected result, targeted regression checks, and any comparison needed to
  settle the remaining uncertainty.
