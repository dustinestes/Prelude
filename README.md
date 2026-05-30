<br/><br/>

<div align="center">

<br/>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset=".prelude/branding/logos/prelude-mark-dark.svg">
  <img alt="prelude" src=".prelude/branding/logos/prelude-mark-transparent.svg" height="120">
</picture>

<br/><br/>

![License](https://img.shields.io/badge/license-MIT%20%2B%20Attribution-111111?style=flat-square&labelColor=555555)
![Version](https://img.shields.io/badge/version-v1.0.0-111111?style=flat-square&labelColor=555555)
![Platform](https://img.shields.io/badge/platform-Windows%20%7C%20PowerShell-111111?style=flat-square&labelColor=555555)
![GitHub Actions Workflow Status](https://img.shields.io/github/actions/workflow/status/dustinestes/Prelude/psscriptanalyzer.yml?style=flat-square&label=PSScriptAnalyzer&labelColor=555555)
![GitHub Actions Workflow Status](https://img.shields.io/github/actions/workflow/status/dustinestes/Prelude/pester.yml?style=flat-square&label=Pester&labelColor=555555)


<br/>

</div>

<br/><br/>

---

Prelude is a modular PowerShell automation configuration framework for MECM task sequences. It presents a configurable Windows Forms interface during OS deployment or migration, captures operator input, and writes the results directly into Task Sequence environment variables — giving downstream steps exactly the values they need.

---

<br/>

## What It Does

- **Present** a configurable GUI during any MECM Task Sequence — no imaging downtime or manual variable setting
- **Capture** operator input across field types: text, dropdowns, checkboxes, and sourced lists
- **Write** selected values directly to Task Sequence environment variables for use by downstream steps
- **Validate** inputs before submission to enforce consistency and catch errors early
- **Log** all activity to a structured transcript for auditing and troubleshooting

---

<br/>

## Who It's For

Prelude is for MECM administrators and system engineers who need to collect structured configuration input during task sequences without hardcoding values or relying on pre-staged variables.

- Engineers running OS deployment task sequences that vary by site, role, or user
- Administrators managing USMT migrations that need operator-supplied context
- Teams standardizing the imaging process across multiple sites or build types

### Use Cases

- Collecting computer name, site, OS version, and assigned user at the start of an OSD task sequence
- Capturing migration context for USMT before user state operations begin
- Building reusable form layouts that can be swapped across task sequence packages
- Logging operator choices for audit trails tied to device deployments

---

<br/>

## How It Works

1. **Configure your fields** — define form controls in the workflow's `forms.json`
2. **Set your sources** — point dropdown fields at JSON source files in `source/` for dynamic list population
3. **Define events** — implement field event handlers in workflow modules
4. **Package and deploy** — call `prelude.ps1 -WorkflowPath <path> [-Log] [-Verbose]` in the appropriate execution context
5. **Run** — Prelude presents the form, the operator fills it in, and workflow hooks process the results

---

<br/>

## What It Requires

| Requirement | Notes |
|---|---|
| Windows | Task Sequence context (WinPE or full OS) |
| PowerShell | 5.1+ |
| MECM | Task Sequence environment with TSEnvironment COM object |
| ServiceUI | Included in `bin/` — required for GUI in WinPE/SYSTEM context |

No internet connection required. No build step. Runs entirely from the package source directory.

---

<br/>

## What It Works On

| Platform | Status   | Notes |
|---|---|---|
| Windows  | Tested   | |
| Linux    | Tested   | |
| macOS    | Untested | No test device available — community reports welcome |

> Platform compatibility reflects the Prelude render module and framework. Individual workflows may have their own platform requirements — see each workflow's README for details.

---

<br/>

## What It's Made Of

### Project Structure

```
prelude/
├── .prelude/               # Framework branding and AI tooling — not deployed
├── bin/                    # Bundled binaries (Chromium, ServiceUI)
├── docs/                   # Reference documentation
│   └── schema/             # JSON Schema files for validation
├── modules/                # Core PowerShell framework modules — auto-imported at startup
│   ├── export.psm1          # Library of pre-built post-submit export functions
│   ├── log.psm1             # Log writer — Start/Stop/Write-Prelude_Log
│   ├── render.psm1          # HTTP listener, Chromium launcher, and API request handler
│   └── status.psm1          # Library of cross-platform status indicator functions
├── ui/                     # Web UI assets served by the render module
├── workflows/              # Workflow packages — one subdirectory per use case
│   ├── _template/          # Starter template for new workflows
│   ├── osd/                # OS Deployment workflow
│   └── usmt/               # User State Migration workflow
└── prelude.ps1             # Entry point
```

> Full structure guide → [`docs/project-structure.md`](docs/project-structure.md)

<br/>

### Field Configuration

Form fields are defined in the workflow's `forms.json`. Each entry specifies the field type, label, validation rules, and any workflow-specific extension properties.

```json
"ComputerName": {
    "type": "text",
    "label": "Computer Name",
    "placeholder": "WKS-CORP-0042",
    "validation": {
        "required": true,
        "pattern": "^[a-zA-Z][a-zA-Z0-9-]{0,14}$",
        "maxlength": 15
    }
}
```

> Full schema reference → [`docs/schema/form.schema.json`](docs/schema/form.schema.json)

<br/>

### Workflows

Each workflow in `workflows/` is a self-contained package for a specific automation scenario.

| Workflow | Purpose |
|---|---|
| `_template/` | Starter template — copy and rename to create a new workflow |
| `osd/` | OS Deployment — collect device configuration at the start of imaging |
| `usmt/` | User State Migration — capture context before migration operations |

---

<br/>

## Where To Start

1. **Copy `workflows/_template/`** and rename it to match your workflow
2. **Edit `workflow.json`** to set metadata, logging, renderer settings, and any domain-specific nodes
3. **Edit `forms.json`** to define form fields, add validation rules, and add any workflow-specific extension properties
4. **Create or update source files** in `source/` for any dropdown fields
5. **Deploy** — package the workflow directory and call `prelude.ps1 -WorkflowPath <path> [-Log] [-Verbose]` in your execution context (use `ServiceUI_x64.exe` from `bin/` when a SYSTEM-context GUI is required)

> Full walkthrough → [`docs/getting-started.md`](docs/getting-started.md)

---

<br/>

## What's Planned Next

- **Planned and in-progress** → [GitHub Issues](https://github.com/dustinestes/prelude/issues)
- **Shipped by version** → [GitHub Releases](https://github.com/dustinestes/prelude/releases)

---

<br/>

## How to Contribute

Contributions, ideas, and feedback are welcome. See [CONTRIBUTING.md](CONTRIBUTING.md) for guidelines.

---

<br/>

## How It's Licensed

MIT License with an Attribution Condition — free to use, fork, and modify. The footer attribution must remain intact in any redistribution or derivative work. See [LICENSE](LICENSE) for full terms.

---

<br/>

## With Thanks To

- **Dustin Estes** — creator, product design, and development
- **[Claude](https://claude.ai) (Anthropic)** — AI development assistant

<br>

---

<picture>
  <source media="(prefers-color-scheme: dark)" srcset=".prelude/branding/logos/prelude-mark-dark.svg">
  <img align="left" src=".prelude/branding/logos/prelude-wordmark-transparent.svg" height="32" alt="prelude">
</picture>
<div align="right">v1.0.0</div>
<br clear="both">
