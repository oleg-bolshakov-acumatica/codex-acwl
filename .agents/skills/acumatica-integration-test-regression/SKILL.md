---
name: acumatica-integration-test-regression
description: Analyze a recorded Acumatica integration-test failure from a Test Portal test ID or a Bitbucket pull request. Use only on explicit request or after the user accepts a workflow's offer. Report the Test Portal evidence before seeking separate approval to inspect product or test source.
---

# Acumatica Integration Test Regression

## Invocation

Start only when the user explicitly requests this analysis or accepts a
workflow's offer for a specific test or pull request. The initial request
authorizes Stage 1. Stage 2 requires separate approval after the user sees the
Stage 1 report. Use the user's language and the
[report template](references/report-template.md).

## Stage 1. Report Test Portal evidence

Use [test-portal-access](../test-portal-access/SKILL.md) and the project
`test-portal` MCP server for all test evidence in this stage. For a PR,
Bitbucket service-account comments only locate runs. Leave source, Git history,
PR diffs and commit inspection for Stage 2. Keep the report grounded in the
Test Portal responses, even when a parent workflow supplied other evidence.

### Locate the runs

- **Test ID or link.** Resolve whether the identifier refers to an execution,
  a plan, or a test definition. Use `get_execution_summary` and
  `get_error_context` for a known execution and supply `testPlanId` when known.
  A summary without `testPlanId` may lack the test name and result. For a
  known exact test name, use a bounded `search_test_history` query to identify
  completed runs in the relevant context. A test definition ID requires a
  verified mapping to the exact name or an execution. Ask for the Test Portal
  link or plan and test name if the ID remains ambiguous. When a specific
  execution is supplied, use that execution and its nearest comparable earlier
  run. Mention any newer result if it changes the interpretation.
- **PR.** Resolve repository coordinates through
  [bitbucket-pr-access](../bitbucket-pr-access/SKILL.md). Use
  `get_pull_request_comment` for a supplied comment ID and page
  `list_pull_request_comments` as needed. Walk the returned comment threads,
  including nested replies. Verify the service identity from author metadata.
  The known launch account is `svc-git-sync`. Extract direct Test Portal
  `TestPlanID` links and group them by the service account's launch thread.
  Build-wide `Build=` links are navigational. The optional `Result=` filter in
  a plan URL does not constrain the investigation. Deduplicate repeated plan
  IDs, including completion and AI review replies. Exclude build-only threads
  from test-run chronology.

For a PR, select the latest and immediately preceding distinct test launches
from the service-account threads, or the two launches ending at an explicitly
selected historical run. Pair plans across launches by suite and database
engine, using Test Portal metadata to verify applicability. One launch can
contain a main plan and additional MySQL or PostgreSQL plans. When one
submission has several launches, use distinct plan IDs and verified portal
timestamps and parameters to separate same-scope reruns. Explain any unresolved
pairing and report an unpaired run as such. Keep an in-progress latest launch
visible and label its results provisional.

Example format verified in the service-account thread for PR 99457. Its first
plan reply links MSSQL plan 395474 and subsequent replies link MySQL and
PostgreSQL plans for the same launch. The `Build=` links in the first reply
point to build views. [PR service comment](https://stash.acumatica.com/projects/AC/repos/code/pull-requests/99457/overview?commentId=1210371)

### Compute the observed change

1. Read `get_test_plan_info` for each selected plan. Record plan ID, status,
   timestamp, build, application and tests refs, database engine, counters,
   and any available test revision, suite, dataset, and environment evidence.
   Treat missing metadata as unknown. Report differences that affect
   comparison, including changes in coverage and incomplete runs.
2. Read paged `get_test_plan_results`. For large plans, page failed executions
   on both sides, then look up each affected test's outcome in the opposite
   plan without a failure filter. Require an exact, unambiguous test match and
   check available revision and scenario parameters. Use independent groups
   where the same test name has multiple variants. Respect paging, truncation,
   and include-in-statistics coverage. Use plan counters for context and
   matched execution rows for transitions.
3. Report `Passed → Failed` as new failures and `Failed → Passed` as cleared
   failures in the observed comparison, qualifying any differences in test
   revision or environment. Report persistent failures and changed failure
   signatures when relevant. Treat tests absent, unexecuted, aborted, unfinished
   or ambiguously matched on either side as lacking a comparable outcome.
   A plan with fewer failures can still contain new failures. Avoid a
   regression verdict based on aggregate counters or failure lists alone.
4. Group repeated failures with `get_unique_errors` when useful. Inspect
   representative new failures with `get_error_context`, citing the execution
   ID, failing step, and decisive error or log line. Use `compare_executions`
   for two executions of the same test with usable logs. Report `NO_LOG` and
   any effect on confidence. Treat the portal's AI review as a hypothesis that
   requires supporting execution evidence.

Present the Stage 1 report to the user before requesting any source access.
When comparable results change across builds, identify the interval and state
what change is observed. If the recorded test and environment are comparable,
the changed build interval can be a likely source of a new regression.
Distinguish that hypothesis from a confirmed code cause. Test, data, environment
and transient failures can also explain a changed outcome. If one run is
available, report it and the baseline needed to show a regression.

## Approval for source analysis

If source inspection can narrow a material cause, follow the delivered report
with a request for explicit approval. Name the failure group, suspected build
or revision interval, and proposed read-only scope in `code/` and optionally
`tests/` and indicate the expected investigation effort when it can be
estimated. Wait for the user's response before opening source, inspecting Git
history, or retrieving PR source and diffs for this investigation. Initial
authorization and decisions made in a parent workflow apply only to their
stated scope. If source analysis is unnecessary or declined, finish with the
Stage 1 findings and the validation still needed.

## Stage 2. Trace the approved source scope

1. Verify the exact Git checkout roots before using repository evidence.
   `code/` is the product checkout, and `tests/` is the optional test
   checkout. Check the reported root with read-only
   `git rev-parse --show-toplevel` and ensure it is the intended checkout.
   A result pointing at the workspace root does not establish a test checkout.
   If the test repository is absent, restricted, or reports dubious ownership,
   state the limitation and continue with other approved sources.
2. Map each run to the tested revisions using verifiable run, build, and PR
   evidence. Use [local-change-access](../local-change-access/SKILL.md) for a
   product change set and
   [acumatica-git-workflow](../acumatica-git-workflow/SKILL.md) when Jira or
   product ref discovery is needed. A build number, branch label, or current
   HEAD alone does not establish the tested commit. Use read-only Git commands
   on the exact refs. If revisions are missing or diverged, state the gap or
   compare the relevant sides from their verified merge base. For a product
   defect anchor, apply
   [root-cause-origin-analysis](../root-cause-origin-analysis/SKILL.md).
3. Trace the failing step through the approved product and test paths. Inspect
   the scenario, fixtures, assertions and shared TestSDK helpers when test
   source is available. Search changes in the verified interval, including
   changes integrated from other PRs, common dependencies, and the target
   branch baseline. Connect each plausible candidate to a changed behavior and
   the observed error. Cite the decisive file and line at the inspected
   revision. Map the introducing commit to a PR and Jira item when supported.
4. Report the cause and confidence, or explicitly state why the introducing
   change remains unestablished. Propose the smallest fix at the responsible
   layer, the owner or owning component if known, and a validation plan. When
   cause remains uncertain, propose the narrowest comparison that holds one
   side constant, such as the same test revision on two product builds or two
   test revisions on one build. Keep source review read-only and leave test
   runs, Git mutations, and implementation to separately authorized workflows.

<!-- BEGIN site-toolkit:pointer -->
**Live site check (optional).** A check on a training Acumatica site is possible. Offer it, do not start it. See the `acumatica-site` skill and its `references/offering.md`.
<!-- END site-toolkit:pointer -->
