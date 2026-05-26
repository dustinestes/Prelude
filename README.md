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
![MECM Required](https://img.shields.io/badge/MECM-required-111111?style=flat-square&labelColor=555555)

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

1. **Configure your fields** — define form controls (labels, inputs, dropdowns) in `configs/fields.json`
2. **Set your sources** — point dropdown fields at JSON source files in `source/` for dynamic list population
3. **Define events** — wire up field interactions and validation logic in `modules/events.psm1`
4. **Package and deploy** — add Prelude to an MECM package and call `prelude.ps1` as a Task Sequence step
5. **Run** — Prelude presents the form, the operator fills it in, and values are written to the TS environment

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

## What It's Made Of

### Project Structure

```
prelude/
├── .prelude/               # Framework files — branding, AI tooling, deep docs
├── # Admin/                # Administrative utility scripts
├── # Builds/               # Deployment-ready build packages by use case
│   ├── OSD/                # OS Deployment build
│   └── USMT/               # User State Migration Tool build
├── assets/                 # Icons and visual assets
├── bin/                    # ServiceUI binaries for SYSTEM-context GUI launch
├── configs/                # JSON configuration files
│   ├── columns.json        # Form layout column definitions
│   ├── exitcodes.json      # Exit code registry with severity and messages
│   ├── fields.json         # Form field definitions and properties
│   ├── form.json           # Form-level properties (size, title, behavior)
│   ├── initialize.json     # Script metadata and path configuration
│   └── mecm.json           # MECM-specific settings and TS variable mappings
├── docs/                   # Reference documentation
├── modules/                # PowerShell modules
│   ├── events.psm1         # Field event handlers and interaction logic
│   ├── form.psm1           # Form construction and rendering
│   ├── initialize.psm1     # Initialization helpers (timestamps, logging)
│   ├── mecm.psm1           # MECM Task Sequence environment integration
│   └── validations.psm1    # Input validation functions
├── source/                 # Source data files for dynamic field population
└── prelude.ps1             # Entry point — run this in your Task Sequence step
```

> Full structure guide → [`docs/project-structure.md`](docs/project-structure.md)

<br/>

### Field Configuration

All form fields are defined in `configs/fields.json`. Each entry maps a control type to its properties and optional MECM TS variable binding.

```json
{
  "ComputerName": {
    "type": "System.Windows.Forms.TextBox",
    "properties": {
      "name": "ComputerName",
      "location": "10,90",
      "size": "input"
    },
    "mecm": {
      "enabled": true,
      "tsvariablename": "OSDComputerName"
    }
  }
}
```

> Full schema reference → [`docs/fields-schema.md`](docs/fields-schema.md)

<br/>

### Builds

The `# Builds/` directory contains deployment-ready copies of Prelude for specific use cases. Each build has its own `configs/`, `modules/`, `source/`, `assets/`, and `bin/` — self-contained for MECM package deployment.

| Build | Purpose |
|---|---|
| `OSD` | OS Deployment — collect configuration at the start of imaging |
| `USMT` | User State Migration — capture context before user state operations |

---

<br/>

## Where To Start

1. **Clone or copy** the relevant build from `# Builds/` into your MECM package source
2. **Edit `configs/fields.json`** to define the fields your task sequence needs
3. **Edit `configs/mecm.json`** to map each field to its Task Sequence variable name
4. **Create or update source files** in `source/` for any dropdown fields
5. **Add to a Task Sequence step** using `ServiceUI_x64.exe` to launch `prelude.ps1` in the GUI context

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
