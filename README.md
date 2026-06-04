<br/><br/>

<div align="center">

<br/>

<picture>
  <source media="(prefers-color-scheme: dark)" srcset=".prelude/branding/logos/prelude-mark-dark.svg">
  <img alt="prelude" src=".prelude/branding/logos/prelude-mark-light.svg" height="60">
</picture>

<br/><br/>

![License](https://img.shields.io/badge/license-MIT%20%2B%20Attribution-111111?style=flat-square&labelColor=555555)
![Version](https://img.shields.io/badge/version-v1.0.0-111111?style=flat-square&labelColor=555555)
![Platform](https://img.shields.io/badge/platform-Windows%20%7C%20PowerShell-111111?style=flat-square&labelColor=555555)
![GitHub Actions Workflow Status](https://img.shields.io/github/actions/workflow/status/dustinestes/Prelude/psscriptanalyzer.yml?style=flat-square&label=PSScriptAnalyzer&labelColor=555555)
![GitHub Actions Workflow Status](https://img.shields.io/github/actions/workflow/status/dustinestes/Prelude/pester.yml?style=flat-square&label=Pester&labelColor=555555)
![Coverage](https://img.shields.io/badge/coverage-%E2%89%A560%25-111111?style=flat-square&labelColor=555555)

[![Live Demo](https://img.shields.io/badge/live_demo-%E2%96%B6_try_it-111111?style=flat-square&labelColor=555555)](https://dustinestes.github.io/Prelude/)


<br/>

</div>

<br/><br/>

---

Prelude is a modular PowerShell automation configuration framework. It presents a configurable browser-based form interface, captures operator input, and passes the results to workflow hooks — giving downstream automation exactly the values it needs.

---

<br/>

## What It Does

- **Present** a configurable browser-based form during any automation workflow — no hardcoded values or manual variable setting
- **Capture** operator input across field types: text, dropdowns, checkboxes, and sourced lists
- **Pass** submitted values to workflow hooks for processing and export to any target system
- **Validate** inputs before submission to enforce consistency and catch errors early
- **Log** all activity to a structured transcript for auditing and troubleshooting

---

<br/>

## What It Looks Like

<picture>
  <img src=".prelude/docs/assets/layout-showcase.gif" alt="Prelude layout showcase — full, minimal, and message modes">
</picture>

---

<br/>

## What It Features

| Feature | Description |
|---|---|
| **Multi-step forms** | Forms are organized into sequential steps with back/next navigation and sidebar progress tracking |
| **Field types** | Text inputs, single-select dropdowns, multi-select lists, and checkboxes — each with label, placeholder, hint, and validation support |
| **Dynamic data sources** | Dropdown options loaded from JSON files at render time — no hardcoding, no redeployment to update lists |
| **Dependent field filtering** | Selecting a value in one field filters the options of dependent fields in real time via server-side event handlers |
| **Server-side validation** | Fields can declare custom PowerShell validation functions that run on blur and on submit — access any external system directly from the validator |
| **Lifecycle hooks** | Pre-show and post-submit hook arrays call named functions in order — run environment checks before the form, write results anywhere after submit |
| **Sidebar status indicators** | Script-driven status dots displayed in the sidebar at form load — powered by custom PowerShell functions so any check can be added: network, services, domain membership, or anything else |
| **Export helpers** | Pre-built functions for writing submitted values to JSON, CSV, or environment variables — call them from any post-submit hook |
| **Menu system** | Author-defined menu entries expose custom text files and script-driven output in overlay panels — useful for field reference docs, live diagnostics, and operator guidance |
| **Layout system** | Three UI modes configured in `workflow.json → renderer.layout`: `full` (sidebar with step list and status indicators), `minimal` (no sidebar — logo in header, status and step counter in footer), and `message` (centered prompt with customizable action buttons — ideal for approval gates and notification prompts) |
| **Branding & customization** | Replace the Prelude mark with an organization logo, apply brand colors, and force or follow the OS dark/light theme — configured per workflow in `workflow.json → branding` |
| **Structured logging** | Session header, lifecycle events, and custom log entries written to a structured transcript file — enabled via `workflow.json → logging.enabled` |

---

<br/>

## Who It's For

Prelude is for automation engineers and system administrators who need to collect structured operator input as part of a PowerShell workflow — without building a custom interface from scratch.

- Engineers building workflows that vary based on operator-supplied configuration
- Administrators who need auditable, consistent input collection as part of automated processes
- Teams standardizing operator interaction across multiple automation scenarios

> See [Examples](https://github.com/dustinestes/Prelude/blob/main/.prelude/docs/examples.md) for real-world scenarios showing how the hook model maps to different use cases.

---

<br/>

## How It Works

1. **Configure your fields** — define form controls in the workflow's `forms.json`
2. **Set your sources** — point dropdown fields at JSON source files in `source/` for dynamic list population
3. **Define events** — implement field event handlers in workflow modules
4. **Package and deploy** — call `prelude.ps1 -WorkflowPath <path>` in the appropriate execution context
5. **Run** — Prelude presents the form, the operator fills it in, and workflow hooks process the results

> Full documentation → [github.com/dustinestes/Prelude](https://github.com/dustinestes/Prelude/tree/main/.prelude/docs)

---

<br/>

## What It Requires

| Requirement | Notes |
|---|---|
| PowerShell | 7+ |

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
├── .prelude/               # Framework tooling, branding, and docs — not deployed
│   └── tests/              # Pester test suite
├── bin/                    # Bundled third-party binaries
├── modules/                # Core PowerShell framework modules — auto-imported at startup
│   ├── event.psm1           # Framework-provided field event handlers
│   ├── export.psm1          # Library of pre-built post-submit export functions
│   ├── log.psm1             # Log writer — Start/Stop/Write-Prelude_Log
│   ├── render.psm1          # HTTP listener, Chromium launcher, and API request handler
│   └── status.psm1          # Library of cross-platform status indicator functions
├── ui/                     # Web UI assets served by the render module
├── workflows/              # Workflow packages — one subdirectory per use case
│   ├── _template-full/     # Example — full layout
│   ├── _template-minimal/  # Example — minimal layout
│   ├── _template-message/  # Example — message layout
│   └── _test-branding/     # Test fixture — branding and customization
└── prelude.ps1             # Entry point
```

> Full structure guide → [Project Structure](https://github.com/dustinestes/Prelude/blob/main/.prelude/docs/project-structure.md)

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

> Full schema reference → [Form Schema](https://github.com/dustinestes/Prelude/blob/main/.prelude/docs/schema/form.schema.json)

<br/>

### Workflows

Each workflow in `workflows/` is a self-contained package for a specific automation scenario.

| Workflow | Purpose |
|---|---|
| `_template-full/` | Example — full layout with sidebar, step list, status indicators, and all field types |
| `_template-minimal/` | Example — minimal layout with full-width body, logo in header, and status in footer |
| `_template-message/` | Example — message layout with centered prompt and configurable action buttons |
| `_test-branding/` | Test fixture — validates logo swap, theme forcing, and color overrides; drop PNG assets into `assets/` to activate |

---

<br/>

## Where To Start

1. **Download the latest release** from [GitHub Releases](https://github.com/dustinestes/Prelude/releases) and extract it to your working directory
2. **Download Chromium** — run `bin/Get-ChromiumPortable.ps1` to download a portable Chromium build into `bin/chromium/`
3. **Copy one of the template workflows** (`_template-full`, `_template-minimal`, or `_template-message`) and rename it to match your workflow
4. **Edit `workflow.json`** to set metadata, branding, logging, renderer settings, and any domain-specific nodes
5. **Edit `forms.json`** to define form fields, add validation rules, and add any workflow-specific extension properties
6. **Create or update source files** in `source/` for any dropdown fields
7. **Deploy** — package the workflow directory and call `prelude.ps1 -WorkflowPath <path>` in your execution context

> Full documentation → [GitHub](https://github.com/dustinestes/Prelude/tree/main/.prelude/docs)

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

MIT License with an Attribution Condition — free to use, fork, and modify. The About panel attribution must remain intact in any redistribution or derivative work. See [LICENSE](LICENSE) for full terms.

---

<br/>

## With Thanks To

- **Dustin Estes** — creator, product design, and development
- **[Claude](https://claude.ai) (Anthropic)** — AI development assistant

<br>

---

<picture>
  <source media="(prefers-color-scheme: dark)" srcset=".prelude/branding/logos/prelude-mark-dark.svg">
  <img align="left" src=".prelude/branding/logos/prelude-mark-light.svg" height="32" alt="prelude">
</picture>
<div align="right">v1.0.0</div>
<br clear="both">
