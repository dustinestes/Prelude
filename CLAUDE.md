# Prelude — Claude Code Instructions

Project conventions and rules that apply to every session in this repository.

---

## Git Workflow

All work must follow this flow without exception:

1. **Issue first** — every change must have a GitHub issue. If one does not exist, create it before starting.
2. **Branch per issue** — all commits go to a branch named for the issue. Never commit directly to `main`.
3. **PR to close** — open a pull request to merge the branch into `main`. The PR is how issues get closed.
4. **Cleanup** — after the PR merges, switch to `main`, pull, and delete the local branch:
   ```bash
   git checkout main && git pull && git branch -d <branch-name>
   ```

Branch naming uses the commit type as a prefix, followed by the issue number and a short description:

```
feat/11-dependent-select-filtering
fix/10-submit-button
chore/24-psscriptanalyzer
docs/26-powershell-requirements
```

Commit messages follow conventional commits and reference the issue number:

```
feat: add framework event handler system with dependent select filtering (#11)
fix: persist field values across step navigation and unblock submit (#22)
```

---

## Framework Modules (`modules/`)

All code in `modules/` must:

- **Handle all three platforms explicitly.** Use `if ($IsWindows) / elseif ($IsMacOS) / elseif ($IsLinux)` blocks wherever behavior differs. Even where behavior is identical across platforms, verify it consciously. Reference `modules/status.psm1` as the established pattern.
- **Add `[CmdletBinding(SupportsShouldProcess)]`** to any function that makes state changes (file writes, environment variable sets, external system calls). This enables `-WhatIf` for testability.

Domain-specific workflow code under `workflows/` is exempt — variability is too great to enforce centrally.

---

## Naming Conventions

| Thing | Convention | Example |
|---|---|---|
| Framework functions | `Verb-Prelude_Name` | `Get-Prelude_FreePort`, `Invoke-Prelude_FieldEvent_Change_FilterDependent` |
| Lifecycle hook functions | `Verb-Prelude_PhaseName` | `Invoke-Prelude_PreShow`, `Invoke-Prelude_PostSubmit` |
| Field IDs in `forms.json` | PascalCase | `ComputerName`, `ExampleSelect` |
| Step IDs in `forms.json` | kebab-case | `step-one`, `device-config` |

---

## Documentation

- **Workflow docs** live at `workflows/<name>/README.md` — never in a `docs/` subdirectory inside a workflow folder.
- **Markdown formatting** mirrors the waypoint repo style: `<picture>` tags for dark/light logo switching, HR-separated sections, footer with wordmark logo + version number aligned left/right.
- **Framework and project docs** live in `docs/`.
