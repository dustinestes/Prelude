<br><br>
<picture>
  <source media="(prefers-color-scheme: dark)" srcset=".prelude/branding/icons/prelude-icon-dark.svg">
  <img align="right" src=".prelude/branding/icons/prelude-icon-light.svg" height="30" alt="prelude">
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

To test locally, set `debugging.enabled` to `true` in the workflow's `workflow.json`. This bypasses environment checks in pre-show hooks and lets the form run in a standard PowerShell session.

### Dev Tools

Three tools are required to run the full local validation suite before pushing.

**PSScriptAnalyzer** — static analysis. Install once; the VS Code PowerShell extension picks up `.prelude/tools/psscriptanalyzer.psd1` automatically via `.vscode/settings.json`:

```powershell
Install-Module PSScriptAnalyzer -Scope CurrentUser
```

**Pester** — test runner. Install once:

```powershell
Install-Module Pester -Scope CurrentUser -MinimumVersion 5.0.0
```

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

## Attribution Requirement

Per the project license, any derivative work or fork that is publicly distributed must retain the footer attribution intact. Contributions to this repo are made under the same license terms. By submitting a pull request, you agree that your contribution may be distributed under the project's MIT + Attribution license.

---

## Questions

Open an issue and tag it `question`. There's no wrong question here.

<br>

---

<picture>
  <source media="(prefers-color-scheme: dark)" srcset=".prelude/branding/logos/prelude-mark-dark.svg">
  <img align="left" src=".prelude/branding/logos/prelude-wordmark-transparent.svg" height="32" alt="prelude">
</picture>
<div align="right">v1.0.0</div>
<br clear="both">
