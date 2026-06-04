<br><br>
<picture>
  <source media="(prefers-color-scheme: dark)" srcset=".prelude/branding/icons/prelude-icon-dark.svg">
  <img align="right" src=".prelude/branding/icons/prelude-icon-light.svg" height="40" alt="Prelude">
</picture>
<h1>Contributing</h1>
<br clear="both">

Thanks for your interest in contributing. Prelude is a focused project and contributions are welcome — whether that's a bug fix, a new feature, documentation improvements, or just opening an issue with a thoughtful idea.

<br>

## Ways to Contribute

- **Bug reports** — something broken or behaving unexpectedly? Open an issue.
- **Feature requests** — have an idea that fits the project's direction? Open an issue and describe the use case.
- **Pull requests** — fixes, improvements, or new functionality. See the process below.
- **Documentation** — clearer explanations, better examples, or corrected typos are always appreciated.

---

## Before You Open a PR

1. **Check existing issues and PRs** to avoid duplicating work in progress.
2. **Open an issue first** for anything significant — a new field type, a change to the config schema, or a restructure of the module system. This keeps effort aligned before code is written.
3. **Keep PRs focused.** One concern per pull request makes review faster and merging cleaner.

---

## Development Setup

No build tooling required. Clone the repo and work directly with the files.

```bash
git clone https://github.com/dustinestes/prelude.git
cd prelude
```

To test locally without a full automation environment, add a domain-specific debug flag to the workflow's `workflow.json` (e.g. `"mecm": { "debugging": true }`) and guard the environment check in your pre-show hook with `if (-not $Config.mecm.debugging)`. This lets the form run in a standard PowerShell session without satisfying environment preconditions.

### Dev Container

The repo ships two dev container configurations. Open the repo in VS Code and choose which one fits your task — VS Code will prompt you when both are present.

**Requirements:**
- [VS Code](https://code.visualstudio.com/) with the [Dev Containers extension](https://marketplace.visualstudio.com/items?itemName=ms-vscode-remote.remote-containers)
- [Docker Desktop](https://www.docker.com/products/docker-desktop/) (or Docker Engine on Linux)

**Usage:** Open the repository in VS Code, then run **Dev Containers: Reopen in Container** from the command palette and select the configuration you need.

#### Linux container

`Prelude – Linux` is the default for day-to-day framework work. All required tools — PowerShell 7+, Pester, PSScriptAnalyzer, and uv — are installed automatically on first launch. It covers:

- Framework module development (`modules/`)
- Pester test suite (`.prelude/tests/`)
- PSScriptAnalyzer
- JSON schema validation

Works with [GitHub Codespaces](https://github.com/features/codespaces) — open the repo on GitHub and choose **Code → Codespaces → Create codespace**.

#### Windows container

`Prelude – Windows` targets Windows-specific workflow development and iterative testing of scripts that depend on Windows tooling (e.g. `msiexec`, Windows-only commands). PowerShell 7+, Pester, and PSScriptAnalyzer are installed automatically.

**Requirements:** Docker Desktop must be switched to **Windows containers mode** (right-click the system tray icon → Switch to Windows containers). GitHub Codespaces does not support Windows containers.

### Dev Tools

Three tools are required to run the full local validation suite before pushing. The Pester suite also enforces a minimum of 60% line coverage across `modules/` — coverage is collected automatically and printed at the end of every run, with a JaCoCo report written to `.temp/coverage.xml`.

**PowerShell modules** — install all at once from the repo root:

```powershell
& .prelude/tools/install.ps1
```

This reads `.prelude/tools/requirements.psd1` and installs PSScriptAnalyzer and Pester into the current user scope. The VS Code PowerShell extension picks up `.prelude/tools/psscriptanalyzer.psd1` automatically via `.vscode/settings.json`.

**uv** — JSON schema validation. Install once via the [uv installer](https://docs.astral.sh/uv/getting-started/installation/). Once installed, `uvx` runs `check-jsonschema` on demand with no further setup.

---

## Code & Style Guidelines

- **PowerShell** — follow the existing module structure. Each module has a single responsibility. Use `#Region` / `#EndRegion` blocks to match existing organization.
- **JSON configs** — keep schemas human-readable. Use consistent indentation and field ordering that matches existing config files.
- **Naming** — use `PascalCase` for PowerShell functions and `camelCase` for JSON keys. Match existing conventions in the repo.
- **Comments** — write comments for anything non-obvious. This project is used by automation engineers who may not be deep PowerShell developers.

---

## Commit Messages

Use a conventional commit prefix followed by a short, present-tense description:

```
feat: add radio button field type support
fix: resolve render module startup failure
docs: update getting-started walkthrough
chore: remove unused validation helpers
```

| Prefix | When to use |
|---|---|
| `feat:` | New feature or user-facing enhancement |
| `fix:` | Bug fix |
| `docs:` | Documentation changes only |
| `chore:` | Maintenance, tooling, or non-functional changes |
| `breaking:` | Change that breaks backwards compatibility |

---

## Release Process

Releases are built with `.prelude/tools/Build-Release.ps1`. The script reads the version from `prelude.ps1`, copies runtime artifacts into a staging area, and produces a versioned ZIP ready for distribution.

**Runtime artifacts included in every release:**
- `prelude.ps1`
- `modules/`
- `ui/`
- `bin/`
- `LICENSE`
- `README.md`
- All workflow directories (or a single caller-specified workflow)

**Development-only artifacts excluded from releases:**
- `.prelude/` (branding, tooling, audits, docs)
- `CONTRIBUTING.md`

### Running the build script

```powershell
# Package all workflows including templates (default — omit -WorkflowPath)
.prelude/tools/Build-Release.ps1

# Package a specific workflow
.prelude/tools/Build-Release.ps1 -WorkflowPath workflows/Get-ChromiumPortable

# Preview what would be staged (no files written)
.prelude/tools/Build-Release.ps1 -WhatIf
```

Output is written to `.temp/` by default (`-OutputPath` overrides this):

```
.temp/Prelude-v1.0.0.zip
.temp/Prelude-v1.0.0-Get-ChromiumPortable.zip
```

### Cutting a release

1. Bump `$PreludeVersion` in `prelude.ps1` and update the version footer in `README.md` and `CONTRIBUTING.md`.
2. Run the full local validation suite (PSScriptAnalyzer, Pester, JSON schema) — all three must pass.
3. Merge the version bump to `main` via a PR.
4. Create a GitHub Release tagged `v<version>` and attach the ZIP produced by `Build-Release.ps1 -All`.

---

## Attribution Requirement

Per the project license, any derivative work or fork that is publicly distributed must retain the footer attribution intact. Contributions to this repo are made under the same license terms. By submitting a pull request, you agree that your contribution may be distributed under the project's MIT + Attribution license.

---

## Questions

Open an issue and tag it `question`. There's no wrong question here.

<br>

---

<picture>
  <source media="(prefers-color-scheme: dark)" srcset=".prelude/branding/logos/prelude-mark-dark.svg">
  <img align="left" src=".prelude/branding/logos/prelude-mark-light.svg" height="32" alt="prelude">
</picture>
<div align="right">v1.0.0</div>
<br clear="both">
