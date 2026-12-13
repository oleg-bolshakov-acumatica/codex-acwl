---
name: acumatica-qa-test-design
description: Prepare manual QA or acceptance checks for an Acumatica ERP Projects/Construction Jira bugfix, Change Request, or technical item. Use when asked what QA should verify, how to reproduce an issue and confirm the fix, or how to design positive, negative, edge, and regression cases for a Jira item. Include targeted integration-test or detection SQL checks when useful.
---

# Acumatica QA Test Design

## Choose the workflow

Use this skill for requests such as “How do I reproduce AC-123456 and verify the fix?”, “What should I check when accepting AC-234567?”, or “What regression tests should QA run for the technical change in AC-345678?”. Route requests for implementation coverage against a specification to `acumatica-spec-verification`, and route defect diagnosis and workarounds to `acumatica-support-request-analysis`.

Explain the business purpose, who or what the change affects, and the observable behavior before and after the change when known. Prepare a QA plan in the user's language. Keep product, Git, Jira, Wiki, and database access read-only under the workspace rules. Use [the plan template](references/manual-test-plan-template.md) for the handoff and [the Projects/Construction checks](references/projects-construction-checks.md) when the change crosses document states, financial effects, or modules.

## Establish the evidence

1. Use `jira-access` for the supplied key. Read the relevant description, reproduction steps, Public Description, Changes Summary, acceptance criteria, and comments where available. Follow linked specifications through `wiki-access`, and review linked Support Requests, QA Acceptance, fixing or backport items, and attachments when they explain setup, expected behavior, or build applicability. Use the [workspace source-version rules](../../../docs/FEATURE_DEVELOPMENT_WORKFLOW.md#functional-requirements-and-source-versions) to identify the effective requirements and accepted clarifications.
2. Use `bitbucket-pr-access` for relevant PRs. When more source is needed, use `acumatica-git-workflow` and `local-change-access` to resolve and inspect a specific revision. Use [the code navigation map](../../../docs/CODE_NAVIGATION.md) to find the affected screen, action, workflow, test, or downstream path. Use `acumatica-development-guidance` when it can clarify a product setup or testing mechanism. Record the applicable affected build, target QA build, and inspected revision when known. A merged target branch establishes the fix train. Use explicit build or QA verification evidence to confirm the exact QA build.
3. Tie expected results to effective requirements or established product behavior. Cite implementation evidence for discovered triggers and actual behavior. Treat proposed edge cases and regression checks as risk-based coverage. When requirements, implementation, or environment evidence disagree, identify the affected case and decision. Continue with cases that can be specified independently.

4. If the item or change links a Test Portal plan or execution, use [`test-portal-access`](../test-portal-access/SKILL.md) when its results can clarify build applicability, existing coverage, or failures. Continue with the available evidence if the run cannot be read.

## Design the checks

- **Bug.** Reconstruct the original symptom and the minimum setup that triggers it. Use the same steps on affected and fixed builds where both are available. Describe the symptom to look for and the expected outcome on the fix. Add the closest boundary or neighboring path that could regress. Run root-cause analysis through the workspace's diagnosis workflow if the user requests diagnosis.
- **Change Request.** Map each applicable acceptance criterion to a case or an open question. Cover each materially different supported success path. Derive negative cases from agreed validation rules and edge cases from affected states, settings, data boundaries, and downstream effects. For a rejection, specify the trigger, observable reaction, and expected document or downstream state. Quote exact message wording only when supported.
- **Technical item.** Explain the affected entry points, invariant, failure signal, and targeted regression checks. Use a focused QA checklist when no standalone reproduction is needed. Add steps when an observable outcome requires a particular workflow, configuration, upgrade state, or data volume. Mark performance targets as open when the sources provide none.

Prioritize the smoke check, required acceptance cases, and targeted regression. For executable steps, specify confirmed screen IDs and action labels, relevant initial states and settings, observations at the point they become visible, and numeric data when it demonstrates the rule. Use illustrative values when appropriate and identify them as such. Do not invent environment IDs, exact labels, build availability, or test outcomes.

## Tailor to the available environment

When designing reproduction steps and access is unknown, ask how to access the dataset named in the item. Use Sales Demo as the default dataset when the item specifies none. Reuse access already established. Consult the target dataset when available to confirm prerequisites, defaults, and usable records. If a particular backup captures essential document history or upgrade state, identify the condition it supplies. If equivalent setup can be created, explain how and on what evidence.

**Sales Demo, other datasets, and Selenium test sources are optional evidence.** Continue the analysis and deliver the best supported plan while access is pending, unavailable, or declined. Provide setup instructions from the evidence available and flag only the affected steps, assertions, or recommendations that still need confirmation. Ask for dataset access only when reproducing a scenario calls for it.

When existing integration tests can materially narrow regression, start with Jira and PR references and source trees already accessible. If more evidence would help and sources are unavailable, ask for the repository URL or checkout path and the applicable branch or revision. Combine access questions when both sources are needed. Trace candidate tests to their setup, exercised behavior, and assertions. Recommend verified classes and methods with their priority, relevance, and dataset where applicable. If sources remain unavailable, give the test areas or behaviors to select and leave exact test names open. Report test runs separately from source inspection.

## Offer detection SQL where useful

Offer a detection query when a case benefits from checking persisted or downstream results, such as budget deltas, generated transactions, duplicate processing, or the absence of partial writes. Use [the database model](../../../docs/DATABASE_MODEL.md) and [SQL examples](../../../docs/DATABASE_MODEL_SQL.md) to find the relevant relationship. Confirm physical tables, keys, and columns for the target version before presenting executable SQL. Use `database-access` for schema checks and execution when test database access is available.

Use a bounded, parameterized, read-only `SELECT` per checkpoint. Apply `CompanyID` to tenant-partitioned records and joins, and use branch scope where the case requires it. State the run point, parameters and where to obtain them, expected rows or deltas, and the meaning of deviations. For exception-only queries, establish that the target record exists before interpreting zero rows as a pass. If the schema or target is uncertain, describe the proposed detection and expected result with the missing input. Distinguish a query drafted from schema evidence from a query executed on the target build and dataset.

## Finish the handoff

When a recorded integration-test failure could change acceptance or narrow the required regression coverage, raise it in the handoff. Offer [`$acumatica-integration-test-regression`](../acumatica-integration-test-regression/SKILL.md) with the specific PR or Test Portal ID and explain what the analysis could resolve. Invoke it only after the user explicitly accepts or requests it.

Provide the must-run cases, targeted regression, and any test or data verification that remains open. Distinguish readiness from execution results, including when an existing QA result was recorded on a different build or configuration. Use `acumatica-session-notes` to save or update `.session-notes/<JiraKey>/qa-test-plan.md` when the plan is expected to be reused, handed off, or revised. Include the sources and versions that materially affect a rerun.

<!-- BEGIN site-toolkit:pointer -->
**Live site check (optional).** A check on a training Acumatica site is possible. Offer it, do not start it. See the `acumatica-site` skill and its `references/offering.md`.
<!-- END site-toolkit:pointer -->
