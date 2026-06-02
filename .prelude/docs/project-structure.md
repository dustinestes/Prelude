<br><br>
<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../branding/icons/prelude-icon-dark.svg">
  <img align="right" src="../branding/icons/prelude-icon-light.svg" height="40" alt="Prelude">
</picture>
<h1>Project Structure</h1>
<br clear="both">

Root directory layout and purpose of every file and folder in the Prelude framework.

<br>

## Directory Tree

```
prelude/
├── .prelude/               # Framework tooling, branding, and docs — not deployed
│   ├── audits/             # Security and quality audit records
│   ├── branding/           # SVG icons and logos for dark, light, and transparent themes
│   ├── docs/               # Reference documentation and JSON Schema files
│   ├── tests/              # Pester test suite — mirrors modules/ layout
│   └── tools/              # PSScriptAnalyzer settings, Pester config, and dev tooling
├── bin/                    # Bundled binaries for deployment
├── modules/                # Core PowerShell framework modules
├── ui/                     # Web UI assets served by the render module
├── workflows/              # Workflow packages — one subdirectory per use case
├── CONTRIBUTING.md
├── LICENSE
├── README.md
└── prelude.ps1             # Entry point
```

<br>

## Files and Folders

---

### `prelude.ps1`

The entry point. Call it from any PowerShell execution context.

```powershell
prelude.ps1 [-WorkflowPath <string>]
```

<br>

#### Parameters

| Parameter | Type | Default | Description |
|---|---|---|---|
| `-WorkflowPath` | string | `workflows/_template-full` | Path to the workflow directory to load. Resolved to an absolute path at startup. |

All other runtime behavior — logging, verbose output, and layout — is configured in the workflow's `workflow.json`. See [Workflow Config](workflow-structure.md) for details.

<br>

#### Output Routes

Prelude has two independent output routes. Either, both, or neither can be active for a given run. Both are configured in `workflow.json → logging`.

| Route | Config property | What it captures |
|---|---|---|
| Verbose | `logging.verbose` | All operational output (module imports, hook calls, submitted values) — written to the console |
| Logging | `logging.enabled` | Only content explicitly passed to `Write-Prelude_Log` is written to the log file — no automatic capture of other output streams |

**Invocation examples:**

```powershell
# Default — output routes determined by workflow.json
prelude.ps1 -WorkflowPath .\workflows\_template-full

# Point at a different workflow
prelude.ps1 -WorkflowPath .\workflows\myworkflow
```

To toggle logging or verbose output, set `logging.enabled` or `logging.verbose` in the workflow's `workflow.json`.

<br>

#### Responsibilities

- Resolves paths and loads the workflow's `workflow.json` into `$Config`
- Applies `$VerbosePreference` based on `workflow.json → logging.verbose`
- Imports all `.psm1` modules from the framework `modules/` directory
- Starts file logging when `workflow.json → logging.enabled` is true (via `Start-Prelude_Logging` in `log.psm1`)
- Imports all `.psm1` modules from the workflow's `modules/` directory
- Calls each function listed in `workflow.json → hooks.pre` (workflow setup before the form)
- Launches the render module and waits for the operator to submit or cancel; the render module calls each function in `workflow.json → hooks.status` to build the sidebar status indicators
- Calls each function listed in `workflow.json → hooks.post` (workflow processing after submit)
- Stops file logging when `workflow.json → logging.enabled` is true (via `Stop-Prelude_Logging` in `log.psm1`)

---

### `modules/`

Core PowerShell framework modules. Loaded automatically at startup and shared across all workflows.

| Module | Purpose |
|---|---|
| `event.psm1` | Framework-provided field event handlers. Contains built-in handlers like `Invoke-Prelude_FieldEvent_Change_FilterDependent` for filtering dependent select fields based on a parent selection |
| `export.psm1` | Library of pre-built post-submit export functions. Each function reads `$Prelude_SubmittedValues` and writes to a target format or destination — JSON file, CSV file, or environment variables. Called from workflow post-submit hooks |
| `log.psm1` | Standalone log writer — `Start-Prelude_Logging`, `Stop-Prelude_Logging`, and `Write-Prelude_Log`; writes only explicitly routed content directly to the log file |
| `render.psm1` | HTTP listener, Chromium launcher, and API request handler. Serves the UI and handles `/api/form`, `/api/event`, `/api/validate`, `/api/submit`, `/api/cancel`, `/api/menu`, and `/api/menu/action` |
| `status.psm1` | Library of cross-platform status indicator functions. Each function returns a single status hashtable and is called by name via `workflow.json → hooks.status`. Domain-specific checks can be defined in any workflow module using the same pattern |

---

### `ui/`

Web assets served by the render module to the Chromium window. Shared across all workflows — not workflow-specific.

| File | Purpose |
|---|---|
| `index.html` | App shell — topbar, sidebar, field area, and footer structure |
| `prelude.css` | Styles for both dark and light system themes |
| `prelude.js` | Form rendering, client-side validation, field event handling, submit logic, and menu/panel system |
| `favicon.svg` | Browser tab icon |

---

### `workflows/`

One subdirectory per workflow. Each workflow is a self-contained package with its own configs, form definition, and optional modules and source data.

| Workflow | Purpose |
|---|---|
| `_template-full/` | Example workflow demonstrating the `full` layout — sidebar, all field types, status indicators, and menu |
| `_template-minimal/` | Example workflow demonstrating the `minimal` layout — no sidebar, logo in header, status and step counter in footer |
| `_template-message/` | Example workflow demonstrating the `message` layout — centered prompt with custom action buttons and branching post-submit hook |
| `_test-branding/` | Test workflow for validating logo swap, theme forcing, and color overrides — drop PNG assets into `assets/` to activate |

→ See [`workflow-structure.md`](workflow-structure.md) for the full layout of a workflow directory.

---

### `bin/`

Bundled binaries required for deployment. Not workflow-specific — shared across all builds.

| File | Purpose |
|---|---|
| `Get-ChromiumPortable.ps1` | Downloads a portable Chromium build into `bin/chromium/` for use by the render module |

---

### `.prelude/`

Framework-internal files — not deployed with workflow packages.

| Subdirectory | Contents |
|---|---|
| `audits/` | Security and quality audit records |
| `branding/` | SVG icons and logos in dark, light, and transparent variants — used in docs and README |
| `docs/` | Reference documentation (this file) and JSON Schema files for config validation |
| `tests/` | Pester v5 test suite — one test file per framework module in `tests/modules/` |
| `tools/` | PSScriptAnalyzer settings, Pester config, install script, and dev tooling |

**Test file layout:**

| Test file | Covers |
|---|---|
| `.prelude/tests/modules/event.Tests.ps1` | `modules/event.psm1` |
| `.prelude/tests/modules/export.Tests.ps1` | `modules/export.psm1` |
| `.prelude/tests/modules/log.Tests.ps1` | `modules/log.psm1` |
| `.prelude/tests/modules/render.Tests.ps1` | `modules/render.psm1` |
| `.prelude/tests/modules/status.Tests.ps1` | `modules/status.psm1` |

Run the full suite: `Invoke-Pester -Configuration (& .prelude/tools/pester.config.ps1)`

<br>

---

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../branding/logos/prelude-mark-dark.svg">
  <img align="left" src="../branding/logos/prelude-mark-light.svg" height="32" alt="prelude">
</picture>
<div align="right">v1.0.0</div>
<br clear="both">
