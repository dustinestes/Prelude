# Prelude — Claude Code Instructions

Project conventions and rules that apply to every session in this repository.

---

## Git Workflow

All work must follow this flow without exception:

1. **Issue first** — every change must have a GitHub issue. If one does not exist, create it before starting.
2. **Branch per issue** — all commits go to a branch named for the issue. Never commit directly to `main`.
3. **PR to close** — open a pull request to merge the branch into `main`. Claude opens the PR; the human reviews and merges it. CI passing is a necessary condition, not a sufficient one — it cannot catch behavioral regressions in untested paths, UI changes, documentation accuracy, or architectural decisions.
4. **Cleanup** — after the PR merges, switch to `main`, pull, and delete the local branch:
   ```bash
   git checkout main && git pull && git branch -d <branch-name>
   ```

Before committing, always pause and ask: "Anything to add before I commit?" Wait for a response before proceeding to the commit, push, and PR steps.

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

Every issue must have exactly one label matching its commit type prefix:

| Label | Commit prefix | When to use |
|---|---|---|
| `feat` | `feat:` | New feature or user-facing enhancement |
| `fix` | `fix:` | Bug fix |
| `chore` | `chore:` | Maintenance, tooling, non-functional changes |
| `refactor` | `refactor:` | Code restructure with no behavior change |
| `docs` | `docs:` | Documentation only |
| `security` | `security:` | Security audit, vulnerability fix |

Additional triage labels (`wontfix`, `question`, `help wanted`, `good first issue`, `dependencies`) may be applied alongside the type label when relevant.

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

## Testing

Every function added or modified in `modules/` must have a corresponding test in `.prelude/tests/modules/`. Tests are written alongside implementation — never as a follow-up. A PR that adds or modifies a framework function without an accompanying test will not be merged.

`prelude.ps1` is pure orchestration and is exempt — it has no testable functions of its own. Every meaningful unit of behavior it calls lives in `modules/` and is covered there.

**Platform coverage is required.** The CI workflow runs the test suite on `windows-latest`, `ubuntu-latest`, and `macos-latest` so platform-specific code paths are exercised for real. For paths gated by hardware (e.g. battery presence) or elevated privileges, use `Mock` to exercise all branches regardless of the runner environment.

Test files mirror the module layout:

| Module | Test file |
|---|---|
| `modules/export.psm1` | `.prelude/tests/modules/export.Tests.ps1` |
| `modules/log.psm1` | `.prelude/tests/modules/log.Tests.ps1` |
| `modules/status.psm1` | `.prelude/tests/modules/status.Tests.ps1` |
| `modules/event.psm1` | `.prelude/tests/modules/event.Tests.ps1` |
| `modules/render.psm1` | `.prelude/tests/modules/render.Tests.ps1` |

Use Pester v5. Run the full suite locally:

```powershell
Invoke-Pester -Configuration (& .prelude/tools/pester.config.ps1)
```

**Before every push and every PR, all three gates must pass locally. Nothing reaches the repo that isn't clean, tested, and documented.**

1. **PSScriptAnalyzer** — zero `Error` or `Warning` violations across `modules/`, `.prelude/tests/`, and `prelude.ps1`:
   ```powershell
   Invoke-ScriptAnalyzer -Path modules, .prelude/tests, prelude.ps1 -Recurse -Settings .prelude/tools/psscriptanalyzer.psd1
   ```
2. **Pester** — all tests passing, zero failures, and line coverage ≥ 60% across `modules/`:
   ```powershell
   Invoke-Pester -Configuration (& .prelude/tools/pester.config.ps1)
   ```
   Coverage is collected automatically and printed at the end of the run. A JaCoCo report is written to `.temp/coverage.xml`.
3. **JSON schema validation** — all workflow JSON files conform to their schemas (requires [`uv`](https://docs.astral.sh/uv/getting-started/installation/)):
   ```bash
   find workflows -name forms.json | xargs uvx check-jsonschema --schemafile .prelude/docs/schema/form.schema.json
   find workflows -name workflow.json | xargs uvx check-jsonschema --schemafile .prelude/docs/schema/workflow.schema.json
   ```
4. **Documentation** — if behavior changed, update the relevant `.prelude/docs/`, `README.md`, or `CONTRIBUTING.md` before opening the PR.

---

## Exit Codes

`prelude.ps1` is the single exit point. The entire script body (including init) is wrapped in a `try/catch/finally` so every failure path — from an invalid workflow path to a post-submit hook error — is guaranteed to go through the same catch and finally. Modules and workflow hooks never call `Exit` — they `throw` and let the orchestrator handle cleanup and exit.

| Code | Meaning |
|---|---|
| `0` | Success — form submitted and all post-submit hooks completed |
| `1` | Framework error — a module or internal operation threw unexpectedly |
| `2` | User cancelled — operator dismissed the form without submitting |
| `3` | Workflow error — a workflow hook signaled a domain-specific failure |

**Workflow hooks** signal exit code 3 by re-throwing with `-ErrorId "Prelude.WorkflowError"`:

```powershell
catch {
    Write-Error -Message $PSItem.Exception.Message -ErrorId "Prelude.WorkflowError" -ErrorAction Stop
}
```

All other thrown exceptions are treated as framework errors (exit code 1). The `finally` block in `prelude.ps1` always runs `Stop-Prelude_Logging` before exiting, ensuring the log file is properly closed regardless of how execution ends.

---

## Documentation

- **Workflow docs** live at `workflows/<name>/README.md` — never in a `docs/` subdirectory inside a workflow folder.
- **Markdown formatting** mirrors the waypoint repo style: `<picture>` tags for dark/light logo switching, HR-separated sections, footer with wordmark logo + version number aligned left/right.
- **Framework and project docs** live in `.prelude/docs/`.
