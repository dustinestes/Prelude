<br><br>
<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../../branding/icons/prelude-icon-dark.svg">
  <img align="right" src="../../branding/icons/prelude-icon-light.svg" height="40" alt="Prelude">
</picture>
<h1>Tests</h1>
<br clear="both">

Pester v5 test suite for Prelude framework modules.

<br>

---

## Structure

```
.prelude/tests/
└── modules/
    ├── event.Tests.ps1     — Invoke-Prelude_FieldEvent_Change_FilterDependent
    ├── export.Tests.ps1    — Export-Prelude_Json, Export-Prelude_Csv, Export-Prelude_EnvVar
    ├── log.Tests.ps1       — Start-Prelude_Logging, Stop-Prelude_Logging, Write-Prelude_Log, Format-Prelude_LogEntry
    ├── render.Tests.ps1    — Get-Prelude_BrandingConfig, Get-Prelude_FreePort, Build-Prelude_FormPayload, and more
    └── status.Tests.ps1    — Get-Prelude_StatusCheck_Network, Get-Prelude_StatusCheck_Power, Get-Prelude_StatusCheck_AwaitingInput
```

Tests mirror the module layout in `modules/`. Every function in `modules/` must have a corresponding test here — see the testing contract in `CLAUDE.md`.

<br>

---

## Running Tests

Install Pester once:

```powershell
Install-Module Pester -Scope CurrentUser -MinimumVersion 5.0.0
```

Run the full suite from the repo root:

```powershell
Invoke-Pester -Configuration (& .prelude/tools/pester.config.ps1)
```

Run a single test file:

```powershell
Invoke-Pester .prelude/tests/modules/export.Tests.ps1
```

<br>

---

## CI

The Pester workflow runs on every PR and push to `main` across all three platforms:

| Runner | Purpose |
|---|---|
| `ubuntu-latest` | Linux code paths |
| `windows-latest` | Windows code paths, User/Machine env var scope |
| `macos-latest` | macOS code paths |

Platform-specific tests use `-Skip` conditions to run only on the relevant OS. Hardware-gated paths (e.g. battery detection) use `Mock` to cover all branches regardless of the runner.

<br>

---

## Adding Tests

1. Create or open the test file that mirrors the module: `modules/foo.psm1` → `.prelude/tests/modules/foo.Tests.ps1`
2. Add a `Describe` block per function
3. Group cases with `Context` blocks
4. Use `TestDrive:\` for any file I/O — it is automatically cleaned up after each run
5. Use `InModuleScope <module-name> { ... }` to access private script-scope variables
6. Use `-Skip:(!$IsWindows)` / `-Skip:($IsWindows)` for platform-specific assertions

<br>

---

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../../branding/logos/prelude-mark-dark.svg">
  <img align="left" src="../../branding/logos/prelude-mark-light.svg" height="32" alt="prelude">
</picture>
<div align="right">v1.0.0</div>
<br clear="both">
