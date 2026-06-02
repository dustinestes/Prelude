<br><br>
<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../branding/icons/prelude-icon-dark.svg">
  <img align="right" src="../branding/icons/prelude-icon-light.svg" height="40" alt="Prelude">
</picture>
<h1>Error Handling</h1>
<br clear="both">

How Prelude handles errors — the two-tier model, exit codes, and guidance for workflow authors.

<br>

---

## The Two-Tier Model

Prelude uses two distinct error tiers depending on whether a failure is recoverable within the current session.

| Tier | Pattern | Used when |
|---|---|---|
| **Fatal** | `throw` → caught by `prelude.ps1` → `Exit $ExitCode` | The operation cannot continue — missing config, failed module import, broken hook, renderer failure |
| **Recoverable** | `Write-Warning` + safe fallback value | One operation degrades but the session can continue — a single field's options failed to load, one HTTP request errored, a menu panel script threw |

The split exists because Prelude runs an interactive session. A field that can't load its source data should warn the operator and present an empty list — not kill the form mid-use. A failed module import, on the other hand, means nothing downstream can work, so there is no safe fallback.

<br>

---

## Fatal Errors

Fatal errors propagate via `throw` up to the top-level `try/catch/finally` in `prelude.ps1`. The `finally` block always runs regardless of how execution ended — it calls `Stop-Prelude_Logging` and then `Exit $ExitCode`. This guarantees the log file is properly closed before the process exits.

**Operations that throw:**

| Operation | Module |
|---|---|
| Log directory or header write failure | `log.psm1` |
| Free TCP port unavailable | `render.psm1` |
| HTTP listener failed to start | `render.psm1` |
| Chromium failed to launch | `render.psm1` |
| Unexpected renderer failure | `render.psm1` |
| Framework module import failure | `prelude.ps1` |
| Workflow module import failure | `prelude.ps1` |
| Pre-show hook threw | `prelude.ps1` |
| Post-submit hook threw | `prelude.ps1` |

<br>

---

## Recoverable Errors

Recoverable errors are caught at the point of failure, emit a `Write-Warning`, and return a safe fallback so the session continues.

**Operations that warn and recover:**

| Operation | Fallback | Why recoverable |
|---|---|---|
| Field options source failed to load | Empty options list `@()` | Other fields still work; operator can still submit |
| Field event handler threw | Empty update patch `@{}` | Dependent filtering fails gracefully; field stays enabled |
| Field validation function threw | `valid = $false` | Blocks submit safely rather than crashing |
| Menu action script or function threw | Error message shown in panel | One panel failing doesn't affect the form |
| Menu text file failed to read | Error message shown in panel | Same as above |
| HTTP request handler threw | HTTP 500 sent to client | One request failing doesn't stop the listener loop |

<br>

---

## Exit Codes

`prelude.ps1` is the single exit point. Modules and workflow hooks never call `Exit` directly.

| Code | Meaning |
|---|---|
| `0` | Success — form submitted and all post-submit hooks completed |
| `1` | Framework error — a Prelude module threw unexpectedly |
| `2` | User cancelled — operator dismissed the form without submitting |
| `3` | Workflow error — a hook signaled a domain-specific failure |

Exit codes `1` and `3` represent a deliberate boundary. Code `1` means something inside Prelude broke — a port couldn't be found, a module couldn't be imported. Code `3` means the workflow's own domain logic failed — a required resource was missing, a precondition was not met. This distinction lets the calling context (a task sequence, a script wrapper, a CI job) respond differently to framework failures vs. workflow-layer outcomes.

<br>

---

## Guidance for Workflow Authors

Any exception that escapes a hook without the `Prelude.WorkflowError` ErrorId is treated as a framework crash and exits with code `1`. Since hook failures are always domain-specific — they have nothing to do with Prelude's internal operation — hooks must always catch and re-throw with the correct ErrorId.

**Always wrap the hook process block in a try/catch and re-throw as a workflow error:**

```powershell
function Invoke-Prelude_PostSubmit {
    [CmdletBinding()]
    Param()

    process {
        try {
            # ... workflow logic ...
        }
        catch {
            Write-Error -Message $PSItem.Exception.Message -ErrorId "Prelude.WorkflowError" -ErrorAction Stop
        }
    }
}
```

This ensures every hook failure exits with code `3`, cleanly separated from framework errors (code `1`).

### Catching inside a hook

Only add inner try/catch blocks when there is a meaningful fallback — skipping an optional step, attempting an alternative, or logging partial results before continuing. If there is no safe fallback, let the exception propagate to the outer catch.

```powershell
try {
    # Optional enrichment step — safe to skip if it fails
    try {
        $Extra = Get-SomeOptionalData -ErrorAction Stop
    }
    catch {
        Write-Warning "Could not load optional data — $($PSItem.Exception.Message)"
    }

    # Required step — if this throws, the outer catch re-throws as a workflow error
    Export-Prelude_Json -Path $OutputPath -Force
}
catch {
    Write-Error -Message $PSItem.Exception.Message -ErrorId "Prelude.WorkflowError" -ErrorAction Stop
}
```

<br>

---

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../branding/logos/prelude-mark-dark.svg">
  <img align="left" src="../branding/logos/prelude-mark-light.svg" height="32" alt="prelude">
</picture>
<div align="right">v1.0.0</div>
<br clear="both">
