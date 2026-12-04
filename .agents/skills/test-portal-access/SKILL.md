---
name: test-portal-access
description: Read Acumatica Test Portal plans, test executions, failure logs, and screenshots through the project-local test-portal MCP server. Use for a Test Portal plan or execution link, a known ID, or a request to investigate a recorded test run.
---

# Test Portal Access

Use the read-only `test-portal` MCP tools for an identified plan or execution.
Resolve its ID from the supplied link, Jira evidence, or the user's context.
Use the live tool schema for argument names such as `testPlanId`,
`testExecutionId`, and `logLineId`.

- For a plan, start with `get_test_plan_info` to confirm its build, branches,
  status, and counters. Page through `get_test_plan_results` and filter by test
  name or outcome as needed. Its results cover executions included in the
  portal's statistics. Use `get_unique_errors` to group repeated failures.
- For a failed execution, use `get_error_context` for the failing step and
  adjacent log entries. Use `get_test_log` or `search_test_log` for focused
  follow-up and `list_screenshots` / `get_screenshot` when the UI state matters.
  If `hasLog` is false or the tool returns `NO_LOG`, report the gap. Diagnostic
  file results contain locations on internal shares and require separate access.
- Cite the plan or execution link when available and record the build, test name,
  result, and decisive log line. Relate the evidence to the build and scenario
  under review. Treat portal AI review fields as hints and verify them against
  the log when they matter.

The server uses the corporate network. If the tools are missing, confirm the
workspace config is loaded and check `/mcp` in a fresh session. If the server
is unavailable, report the missing run evidence and continue with other
available QA evidence.

[Test Portal MCP service reference](https://wiki.acumatica.com/pages/viewpage.action?pageId=269918572)
