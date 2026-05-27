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
├── # Admin/                # Administrative utility scripts — not deployed
├── bin/                    # Bundled binaries for deployment
├── docs/                   # Reference documentation
│   └── schema/             # JSON Schema files for config validation
├── modules/                # Core PowerShell framework modules
├── ui/                     # Web UI assets served by the renderer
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

The entry point. Invoke this from your MECM Task Sequence step. Accepts a `-WorkflowPath` parameter pointing to the workflow directory to load — defaults to its own directory so a self-contained deployment works without parameters.

Responsibilities:
- Resolves paths and loads the workflow's `configs/initialize.json`
- Starts transcript logging
- Imports all `.psm1` modules found under the workflow's `modules/` directory
- Loads all `.json` configs from the workflow's `configs/` directory into `$Config_<name>` variables
- Confirms the MECM Task Sequence environment and initializes COM objects
- Launches the renderer and waits for the operator to submit or cancel
- Writes submitted values to Task Sequence environment variables

---

### `modules/`

Core PowerShell framework modules. Loaded automatically at startup and shared across all workflows.

| Module | Purpose |
|---|---|
| `renderer.psm1` | HTTP listener, Chromium launcher, and API request handler. Serves the UI and handles `/api/form`, `/api/event`, `/api/validate`, `/api/submit`, and `/api/cancel` |

---

### `ui/`

Web assets served by the renderer to the Chromium window. Shared across all workflows — not workflow-specific.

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
| `schema/form.schema.json` | JSON Schema for form definition files (`forms/*.json`) |
| `schema/initialize.schema.json` | JSON Schema for workflow init configs (`configs/initialize.json`) |

---

### `bin/`

Bundled binaries required for deployment. Not workflow-specific — shared across all builds.

| File | Purpose |
|---|---|
| `ServiceUI_x64.exe` | MDT ServiceUI — launches Prelude in the interactive session from the SYSTEM context (required for WinPE and Task Sequence GUI) |
| `ServiceUI_x86.exe` | 32-bit variant of ServiceUI |
| `Get-ChromiumPortable.ps1` | Downloads a portable Chromium build into `bin/chromium/` for use by the renderer |

---

### `.prelude/`

Framework-internal files. Contains branding assets (SVG icons and logos in dark, light, and transparent variants) and AI tooling configuration. Not deployed with workflow packages.

---

### `# Admin/`

One-off administrative utility scripts used for maintenance or investigation. Not part of the deployed framework.

<br>

---

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../.prelude/branding/logos/prelude-mark-dark.svg">
  <img align="left" src="../.prelude/branding/logos/prelude-wordmark-transparent.svg" height="32" alt="prelude">
</picture>
<div align="right">v1.0.0</div>
<br clear="both">
