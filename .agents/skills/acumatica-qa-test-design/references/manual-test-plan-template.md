# Manual QA and acceptance plan

Use the sections that help the engineer run the checks. For a technical item with no meaningful standalone scenario, use a focused checklist with the invariant, observation point, failure signal, and supporting tests.

## What the item changes

Identify the Jira item, affected user or process, and observable behavior. For a defect, describe the original symptom and the expected fixed result. Cite the effective requirement or fix description and flag any open decision that changes an expected result.

## Test setup

Record the target build, dataset and tenant, relevant feature flags, role, setup, and source documents. For a before-and-after comparison, name both builds when known. Give setup steps for records the engineer must create. Mark which prerequisites come from confirmed data and which require a check on the target environment.

## Cases and run order

Run the main path or bug retest first, then required acceptance cases and relevant regression. Use case IDs to link requirements, steps, and optional checks. Keep speculative cases labeled as exploratory.

Adapt this block for each detailed case.

```markdown
### [Case ID and outcome to verify]

- Run priority and readiness — [Smoke, acceptance, or regression. Ready, needs confirmation, or blocked.]
- Evidence — [Requirement section, Jira reproduction, or risk and supporting source.]
- Inputs and starting state — [Documents, line values, flags, role, and status relevant to this case.]

1. [Action with the screen name and ID where verified.]
   - Expected — [Observable result at this checkpoint.]
2. [Next action, including when to wait for processing or refresh the result.]
   - Expected — [Status, message behavior, values, and related records to verify.]
```

For a bug retest, state what QA should see on each build at the step where the symptom appears. For a negative case, state whether the user can recover and which data should remain unchanged after rejection. For complex changes, add a compact criterion-to-case table if it makes missing coverage easier to see.

## Optional verification

- **Integration tests.** List verified class and method, revision, reason to run, relevant dataset, and assertion. If sources are unavailable, list the behaviors QA should select tests for and identify manual coverage still needed.
- **Detection SQL.** Place each query or proposed detection next to its case and checkpoint. Include the run timing, source identifiers and parameter bindings, expected rows or deltas, and interpretation of an empty result or mismatch. Record the schema or build checked and whether the query was executed.

## Open items and evidence

Record only gaps that affect an action or expected result. Point to the source or missing data needed to close each one. Record actual results with the build and dataset when a run has occurred.
