<br><br>
<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../.prelude/branding/icons/prelude-icon-dark.svg">
  <img align="right" src="../.prelude/branding/icons/prelude-icon-light.svg" height="30" alt="prelude">
</picture>
<h1>Project Structure</h1>
<br clear="both">

Root directory layout and purpose of every file and folder in the Prelude framework.

<br>

## Directory Tree

```
prelude/
├── .prelude/               # Framework branding and AI tooling — not deployed
├── bin/                    # Bundled binaries for deployment
├── docs/                   # Reference documentation
│   └── schema/             # JSON Schema files for config validation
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

The entry point. Call it from your Task Sequence step or directly from a PowerShell session.

```powershell
prelude.ps1 [-WorkflowPath <string>] [-Log] [-Verbose]
```

<br>

#### Parameters

| Parameter | Type | Default | Description |
|---|---|---|---|
| `-WorkflowPath` | string | `workflows/_template` | Path to the workflow directory to load. Resolved to an absolute path at startup. |
| `-Log` | switch | off | Enables the logging route — creates the log directory and writes the session header and footer directly to the log file. Log path is defined in `workflow.json → logging`. |
| `-Verbose` | switch | off | Enables the verbose route — writes all operational output and the session header/footer to the console. Standard PowerShell common parameter. |

<br>

#### Output Routes

Prelude has two independent output routes. Either, both, or neither can be active for a given run.

| Route | Activated by | What it captures |
|---|---|---|
| Verbose | `-Verbose` | All operational output (module imports, hook calls, submitted values) and the session header/footer — written to the console |
| Logging | `-Log` | Only content explicitly passed to `Write-Prelude_Log` is written to the log file — no automatic capture of other output streams |

**Invocation examples:**

```powershell
# Silent — no console output, no log file
prelude.ps1 -WorkflowPath .\workflows\osd

# Verbose only — all output visible on console, nothing written to disk
prelude.ps1 -WorkflowPath .\workflows\osd -Verbose

# Log only — session header/footer in log file; console is quiet
prelude.ps1 -WorkflowPath .\workflows\osd -Log

# Both — full console output and log file written
prelude.ps1 -WorkflowPath .\workflows\osd -Log -Verbose
```

<br>

#### Responsibilities

- Resolves paths and loads the workflow's `workflow.json` into `$Config`
- Imports all `.psm1` modules from the framework `modules/` directory
- Starts file logging when `-Log` is passed (via `Start-Prelude_Logging` in `log.psm1`)
- Imports all `.psm1` modules from the workflow's `modules/` directory
- Calls each function listed in `workflow.json → hooks.pre` (workflow setup before the form)
- Launches the render module and waits for the operator to submit or cancel; the render module calls each function in `workflow.json → hooks.status` to build the sidebar status indicators
- Calls each function listed in `workflow.json → hooks.post` (workflow processing after submit)
- Stops file logging when `-Log` is passed (via `Stop-Prelude_Logging` in `log.psm1`)

---

### `modules/`

Core PowerShell framework modules. Loaded automatically at startup and shared across all workflows.

| Module | Purpose |
|---|---|
| `export.psm1` | Library of pre-built post-submit export functions. Each function reads `$Prelude_SubmittedValues` and writes to a target format or destination — JSON file, CSV file, or environment variables. Called from workflow post-submit hooks |
| `log.psm1` | Standalone log writer — `Start-Prelude_Logging`, `Stop-Prelude_Logging`, and `Write-Prelude_Log`; writes only explicitly routed content directly to the log file |
| `render.psm1` | HTTP listener, Chromium launcher, and API request handler. Serves the UI and handles `/api/form`, `/api/event`, `/api/validate`, `/api/submit`, and `/api/cancel` |
| `status.psm1` | Library of cross-platform status indicator functions. Each function returns a single status hashtable and is called by name via `workflow.json → hooks.status`. Domain-specific checks can be defined in any workflow module using the same pattern |

---

### `ui/`

Web assets served by the render module to the Chromium window. Shared across all workflows — not workflow-specific.

| File | Purpose |
|---|---|
| `index.html` | App shell — topbar, sidebar, field area, and footer structure |
| `prelude.css` | Styles for both dark and light system themes |
| `prelude.js` | Form rendering, client-side validation, field event handling, and submit logic |
| `favicon.svg` | Browser tab icon |

---

### `workflows/`

One subdirectory per workflow. Each workflow is a self-contained package with its own configs, form definition, and optional modules and source data.

| Workflow | Purpose |
|---|---|
| `_template/` | Starter template — copy to create a new workflow |
| `osd/` | OS Deployment — collect device configuration at the start of imaging |
| `usmt/` | User State Migration — capture context before migration operations |

→ See [`workflow-structure.md`](workflow-structure.md) for the full layout of a workflow directory.

---

### `docs/`

Reference documentation and JSON Schema files.

| Path | Purpose |
|---|---|
| `schema/form.schema.json` | JSON Schema for form definition files (`forms.json`) |
| `schema/workflow.schema.json` | JSON Schema for workflow config files (`workflow.json`) |

---

### `bin/`

Bundled binaries required for deployment. Not workflow-specific — shared across all builds.

| File | Purpose |
|---|---|
| `ServiceUI_x64.exe` | MDT ServiceUI — launches Prelude in the interactive session from the SYSTEM context (required for WinPE and Task Sequence GUI) |
| `ServiceUI_x86.exe` | 32-bit variant of ServiceUI |
| `Get-ChromiumPortable.ps1` | Downloads a portable Chromium build into `bin/chromium/` for use by the render module |

---

### `.prelude/`

Framework-internal files. Contains branding assets (SVG icons and logos in dark, light, and transparent variants) and AI tooling configuration. Not deployed with workflow packages.

<br>

---

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../.prelude/branding/logos/prelude-mark-dark.svg">
  <img align="left" src="../.prelude/branding/logos/prelude-wordmark-transparent.svg" height="32" alt="prelude">
</picture>
<div align="right">v1.0.0</div>
<br clear="both">
