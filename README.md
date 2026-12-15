# codex-acwl - Acumatica Application Engineer Workspace (Codex)

A self-contained Codex workspace for Acumatica ERP application engineering on the
Projects/Construction team. External context comes from the corporate
`jira-internal`, `wiki-internal`, `bitbucket-internal`, and `test-portal` MCP
servers, read-only SQL through a local PowerShell facade, and git over a local
product checkout.

The operating contract for the agent lives in `AGENTS.md`. This README is for
humans setting up and maintaining the workspace.

## Layout

```text
codex-acwl/
  AGENTS.md                               Always-on operating contract.
  .codex/config.toml                      Codex project MCP configuration.
  .agents/
    skills/                              Workflow and access skills.
  db-mcp/                                SQL-only MCP facade, its config, and Check-Mcp.ps1.
  db-proxy/                              Local read-only SQL backend.
  scripts/                               Optional Codex daemon launcher (Windows certificate trust).
  docs/                                  Architecture/business/database/reference docs.
  code/                                  Local product checkout (git-ignored, added separately).
  tests/                                 Optional local test checkout (git-ignored, added separately).
```

Add a local Acumatica product checkout under `code/` when a workflow needs
source-code evidence.

## MCP Servers

Codex receives the fixed MCP server set from `.codex/config.toml` when the
workspace is trusted. Start Codex from the workspace root, or pass
`-C <workspace-root>`, so the project config is in scope.

This workspace does not use a project-local Codex plugin or patch
`~/.codex/config.toml`. The repository-local MCP configuration is the only
workspace-owned source for these servers.

| Server | Transport | Purpose |
| --- | --- | --- |
| `powershell-mcp-facade` | stdio | Read-only SQL only. Backend: local `db-proxy` at `127.0.0.1:8765`. |
| `jira-internal` | http | Internal Jira read path. |
| `wiki-internal` | http | Confluence/Wiki reads and explicitly authorized technical-specification publication. |
| `bitbucket-internal` | http | Internal read-only Bitbucket pull-request path. |
| `test-portal` | http | Read-only access to existing test plans, executions, logs, and screenshots. |

The remote HTTP services require the Acumatica corporate network and any
OAuth flow they request on first use. The SQL facade can list its tools even when
`db-proxy` is down, but SQL tool calls require the backend.

## MCP Authorization Troubleshooting

First confirm that the project MCP config is loaded. Start Codex from the
workspace root and check `/mcp`, or run `db-mcp/scripts/Check-Mcp.ps1`. On a clean
machine, Codex must trust the workspace before it loads `.codex/config.toml`.

Use explicit MCP login when Jira or Wiki tool calls fail with an authentication
or authorization error, when the first-use OAuth prompt was missed or expired,
or when `/mcp` shows `jira-internal` or `wiki-internal` but the service cannot
be used. Run these commands from the workspace root so Codex can see the
project-scoped server definitions.

```powershell
codex mcp login jira-internal
codex mcp login wiki-internal
```

Complete the browser OAuth flow with the Acumatica account that has the needed
Jira and Confluence permissions. The commands must be run from a machine on the
Acumatica corporate network with private access enabled.

After logging in, restart Codex from the workspace root and check `/mcp`:

```powershell
codex
```

## MCP Availability Checks

If `/mcp` does not list all expected workspace servers, treat that as
configuration or service availability first, not as a reason to bypass the
approved MCP paths. Codex may also show globally installed servers that are not
owned by this workspace.

```powershell
db-mcp/scripts/Check-Mcp.ps1
db-mcp/scripts/Check-Mcp.ps1 -SkipSmokeTest
db-proxy/scripts/Smoke-Test-DbProxy.ps1
```

Use these checks to separate the failure mode:

- If an expected workspace server is missing, confirm that Codex trusts the
  workspace and that `.codex/config.toml` contains the server.
- If `jira-internal`, `wiki-internal`, or `bitbucket-internal` is present but returns an OAuth,
  unauthorized, or forbidden error, run the matching `codex mcp login` command.
- To smoke-test `test-portal`, open a fresh Codex session on the corporate
  network, check `/mcp`, and read a known plan with `get_test_plan_info`.
  [Test Portal MCP service reference](https://wiki.acumatica.com/pages/viewpage.action?pageId=269918572)
- On Windows, if Test Portal fails during MCP initialization with a custom CA
  bundle and works with Windows certificate trust, start the shared Codex
  daemon with `scripts/Start-CodexDaemon.ps1` from a regular PowerShell terminal.
  Use `-Restart` to replace an already-running daemon after its active work
  finishes. Open Codex after the daemon starts. The script selects Windows trust
  for the launched daemon and restores the shell's certificate settings.
- If only `powershell-mcp-facade` or a SQL tool fails, check script execution
  policy and the local `db-proxy` backend. The SQL facade does not use
  `codex mcp login`.
- If `http://127.0.0.1:8765/status` responds with a backend other than
  `db-proxy-0.2.0`, stop the process using that endpoint or change
  `db-proxy/config/db-proxy.config.json` before starting Codex.

Do not use Jira personal access tokens, direct Jira or Confluence REST calls, or
browser scraping as a workaround for MCP authorization problems in this
workspace.

## Clean Machine Prerequisites and Risks

- Codex must trust the workspace. Project-scoped `.codex/config.toml` is ignored
  in untrusted projects.
- Run setup from Windows PowerShell where local `.ps1` scripts are allowed by
  corporate policy. The MCP facade startup uses PowerShell with
  `-ExecutionPolicy RemoteSigned`.
- If PowerShell blocks script execution on a clean computer, use the approved
  IT process for trusted local scripts instead of bypassing policy in the
  command line.
- Codex starts the local SQL MCP facade through a PowerShell `.ps1` file. If
  script execution is blocked, `/mcp` will not show a healthy
  `powershell-mcp-facade` until the workspace scripts are allowed by policy.
- `codex` must be installed and available in `PATH`.
- Jira and Wiki MCP access requires the Acumatica corporate network and the
  OAuth flow requested by Codex on first use.
- SQL diagnostics require access to the target SQL Server under the current
  Windows identity. MCP configuration and Jira/Wiki usage do not require SQL
  client credentials or tokens.
- The product source checkout is not included. Place a clone, worktree,
  junction, or symlink under `code/`, or provide another path when source-code
  workflows need it.

## Getting Started

SQL tools need the local `db-proxy` backend. Start it once from the workspace
root and leave its window open. It serves every session until you close the
window or sign out of Windows. Skip this step when the task does not use SQL.

```powershell
.\db-proxy\Start.ps1
```

You can also right-click `db-proxy/Start.ps1` in File Explorer and select
**Run with PowerShell**. If you start the backend after Codex, retry the SQL
request; Codex does not need a restart.

Then start Codex from the workspace root as usual:

```powershell
codex
```

Validate the MCP configuration without launching Codex:

```powershell
db-mcp/scripts/Check-Mcp.ps1
db-mcp/scripts/Check-Mcp.ps1 -SkipSmokeTest
```

Check the backend directly after `db-proxy` is running:

```powershell
db-proxy/scripts/Smoke-Test-DbProxy.ps1
db-proxy/scripts/Smoke-Test-DbProxy.ps1 -Database MyDb -Query "SELECT TOP 1 * FROM COMPANY"
db-proxy/scripts/Test-SqlProvider.ps1
```

## Product Source Checkout

The Acumatica ERP product sources are not part of this workspace.

Place a local clone, worktree, junction, or symlink under `code/` so that
`code/.git` resolves when source workflows need it. If the source lives
somewhere else, tell the agent the path. Pull requests can be inspected
directly through `bitbucket-internal`; local source analysis still requires a
branch or commit range in `code/`.

Integration-test regression analysis can also use an optional checkout of the
test repository under `tests/`. Keep it git-ignored like `code/`. If Git
reports dubious ownership for the checkout, add a `safe.directory` exception
for that path or continue without test source.

## Workflow Skills

High-level workflow skills:

- `acumatica-projects-product-research`
- `acumatica-support-request-analysis`
- `acumatica-code-review`
- `acumatica-spec-verification`
- `acumatica-qa-test-design`
- `acumatica-integration-test-regression` (explicit invocation)
- `acumatica-feature-final-review`
- `acumatica-small-bugfix`
- `acumatica-bug-backport`
- `acumatica-feature-development`
- `acumatica-technical-specification`
- `functional-spec-risk-analysis`

For QA test design, ask “What should I verify when accepting AC-123456?” or
“How do I reproduce AC-123456 and confirm the fix?” The plan uses available
Jira and implementation evidence and can draw on a test dataset, Selenium test
sources, recorded Test Portal results, or detection SQL when those sources help.

Use `$acumatica-integration-test-regression` with a Test Portal test ID or a
PR. The first report compares recorded Test Portal runs where possible. After
separate approval, the analysis can use the product checkout in `code/` and
an optional test checkout under `tests/` to trace the cause.

Lower-level access and analysis skills include `jira-access`, `wiki-access`,
`bitbucket-pr-access`, `test-portal-access`, `local-change-access`, `database-access`, `jira-similar-search`,
`related-items-analysis`, `source-code-analysis`,
`migration-script-consistency-review`, `system-diagnostics-analysis`,
`database-root-cause-analysis`, `root-cause-origin-analysis`,
`jira-comment-drafting`, and `acumatica-session-notes`.

## Safety Model

The workspace is read-only by default. Jira, Wiki, Bitbucket, Test Portal, and SQL access
must go through the declared MCP servers and repository skills. SQL is limited
to read-only `SELECT` through `powershell-mcp-facade`; `db-proxy` enforces this
at the backend.

Local source/Git changes are allowed only in the bugfix, feature-development,
and backport workflows, under the approval rules in `AGENTS.md` and the
corresponding skills.

`acumatica-technical-specification` also supports bounded Wiki publication
through `wiki-internal` when the user requests or approves publication/update
of the identified specification. A plan, assessment, or draft request alone
does not authorize a Wiki write. `wiki-access` remains read-only; publication
does not authorize product changes or other external writes.

<!-- BEGIN site-toolkit:readme-site-toolkit -->
## Acumatica site toolkit (web-mcp, web-proxy)

The `acumatica-site-mcp` facade in `web-mcp/` connects to the Acumatica backend from `web-proxy/`. The base skill is `acumatica-site`. See `web-mcp/VERSION` for the installed version.

- For a standalone workspace, run `web-proxy/Start.ps1` when you need live site work. When sharing a backend, run the launcher once from the owning installation.
- Run `web-mcp/scripts/Check-WebMcp.ps1` to check tool discovery and add `-Invoke` to verify an authenticated call to the running backend.
- The project pre-approves calls to the Web MCP tools after workspace trust. Open the `acumatica-site` skill for test-site sign-in and the shared feedback log at `.session-notes/web-mcp/feedback.md`.
- The repository includes `web-proxy/.local/config.json` with the standalone port and relative file paths. `web-proxy/Start.ps1` creates the local token on first start. Git ignores the token, Chrome data, and password files. A shared installation uses a relative reference in ignored `web-proxy/.local/facade.json`.
- Update from the toolkit with `deploy/Install-Workspace.ps1 -Workspace <path> -Client codex -Update -ApplyDocs`. To connect this workspace to an existing backend, also pass `-SharedBackendConfig <path-to-backend-config.json>`. After updating, start the matching backend version and reconnect the MCP server to load its tool catalog.
<!-- END site-toolkit:readme-site-toolkit -->
