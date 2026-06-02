# Security Audit — Prelude

**Date:** 2026-06-02
**Auditor:** Claude Sonnet 4.6 (automated static analysis)
**Scope:** `modules/`, `prelude.ps1`, `ui/`, `workflows/` (template and test workflows)
**Tracking Issue:** [#35 — security: audit codebase for security vulnerabilities and insecure practices](https://github.com/dustinestes/Prelude/issues/35)

---

## Trust Model

Before reviewing findings, the Prelude trust model is important context:

- The HTTP listener binds exclusively to `localhost` — no external network exposure.
- `workflow.json` and `forms.json` are treated as **trusted local configuration files** authored by the workflow developer, not as user-supplied input.
- Form field values submitted via the browser are the primary **untrusted input boundary**.
- Workflow modules (`.psm1` files in `workflows/*/modules/`) are locally loaded and implicitly trusted by the running process.

Several findings below are only exploitable if trusted config files are modified. These are flagged but assessed at lower severity within this model.

---

## Findings

### F-01 — XSS: `item.state` not escaped in status dot rendering

| | |
|---|---|
| **Severity** | Medium |
| **File** | `ui/prelude.js` line 413 |
| **Status** | Open — [Issue #105](https://github.com/dustinestes/Prelude/issues/105) |

`item.state` from the `/api/form` response is injected into an HTML class attribute without sanitization:

```javascript
el.innerHTML =
    '<div class="status-dot ' + item.state + '"></div>' +
    '<div class="status-label">' + esc(item.label) + '</div>';
```

`item.label` is correctly wrapped with `esc()` but `item.state` is not. While status hook functions are trusted PowerShell, they may call external systems (APIs, CMDBs, directories) and surface their response as the state string. A crafted external response could break out of the attribute and inject arbitrary HTML into the page.

**Recommended fix:** Wrap `item.state` with `esc()`.

---

### F-02 — URL scheme not validated before `window.open` for link menu entries

| | |
|---|---|
| **Severity** | Medium |
| **File** | `ui/prelude.js` line 310 |
| **Status** | Open — [Issue #106](https://github.com/dustinestes/Prelude/issues/106) |

`window.open(result.url, '_blank')` is called without validating the URL scheme. The URL originates from `workflow.json → menu[].url`. A `javascript:` URL in that field would execute in the browser context when the menu entry is clicked:

```json
{ "label": "Help", "type": "link", "url": "javascript:alert(document.cookie)" }
```

**Recommended fix:** Validate the URL starts with `http://` or `https://` before calling `window.open`. Optionally add a matching server-side check in `Invoke-Prelude_MenuAction`.

---

### F-03 — File paths not bounded to workflow directory

| | |
|---|---|
| **Severity** | Medium |
| **Files** | `modules/render.psm1` — `Invoke-Prelude_MenuAction` and `Get-Prelude_FieldOptions` |
| **Status** | Open — [Issue #107](https://github.com/dustinestes/Prelude/issues/107) |

Two path-resolution sites join a config-supplied path with `$WorkflowPath` but do not verify the resolved path stays inside the workflow directory. Path traversal via `../` segments is possible if `workflow.json` or `forms.json` is modified:

**Menu entry paths** (`Invoke-Prelude_MenuAction`):
```powershell
$EntryPath = Join-Path $WorkflowPath $Entry.path
# $Entry.path = "../../sensitive.ps1" → resolves outside workflow dir
```

**Field source paths** (`Get-Prelude_FieldOptions`):
```powershell
$SourcePath = Join-Path $WorkflowPath $Relative
# $Relative = "../../credentials.json" → resolves outside workflow dir
```

**Recommended fix:** After resolving the path, verify it starts with the canonical `$WorkflowPath` using `Resolve-Path` + `StartsWith`.

---

### F-04 — `$Content.$Value` accesses JSON by user-supplied key

| | |
|---|---|
| **Severity** | Low |
| **File** | `modules/event.psm1` line 79 |
| **Status** | Informational — no issue created |

In `Invoke-Prelude_FieldEvent_Change_FilterDependent`, the user-supplied form value is used directly as a property key on the deserialized JSON source file:

```powershell
$ParentData = $Content.$Value
```

A user can supply a value not present in the parent field's option list, causing `$ParentData` to resolve to a different (or unexpected) property in the JSON file. The practical impact is limited: the result is further filtered by `$Field.source.property` before being returned to the browser as an options array, and the source file is a local trusted config file. No credential or sensitive data paths are exposed by the current template. This was assessed as informational within the current trust model.

---

### F-05 — `ExpandString` evaluates PowerShell expressions from `workflow.json`

| | |
|---|---|
| **Severity** | Low (by design) |
| **File** | `prelude.ps1` lines 30–31 |
| **Status** | Informational — intentional design |

`ExecutionContext.InvokeCommand.ExpandString` is used to evaluate the `logging.path` and `logging.filename` values from `workflow.json` at startup:

```powershell
$Config.logging.path     = $ExecutionContext.InvokeCommand.ExpandString($Config.logging.path)
$Config.logging.filename = $ExecutionContext.InvokeCommand.ExpandString($Config.logging.filename)
```

This is intentional — it allows authors to embed PowerShell subexpressions in log paths (e.g. `$([IO.Path]::GetTempPath())prelude`). If `workflow.json` were attacker-modifiable, this would be a code-execution vector. Within the trust model, it is a documented design choice.

---

### F-06 — Global variables store form data across the session

| | |
|---|---|
| **Severity** | Low (by design) |
| **Files** | `prelude.ps1` line 19; `modules/render.psm1` lines 959, 1236, 1239 |
| **Status** | Informational — intentional design |

Several global variables are written during the lifecycle:

| Variable | Contents |
|---|---|
| `$WorkflowPath` | Path to the loaded workflow directory |
| `$Config_Form` | Parsed form definition (field metadata, validation rules) |
| `$Prelude_SubmittedValues` | Submitted field values keyed by field id |
| `$Return_ButtonChoice` | Button the operator clicked (`"OK"` / `"Cancel"`) |

This is the intended cross-module state-sharing mechanism documented in the framework. The exposure risk is limited to the local session.

---

### F-07 — Menu script entries execute arbitrary .ps1 files from `workflow.json`

| | |
|---|---|
| **Severity** | Low (by design) |
| **File** | `modules/render.psm1` — `Invoke-Prelude_MenuAction` line 507 |
| **Status** | Informational — intentional design |

`script`-type menu entries invoke `.ps1` files whose paths are defined in `workflow.json`. This is by design — menu scripts are part of the workflow package, authored alongside `workflow.json`. No user-supplied input determines which script runs.

---

## Template Workflow Findings

All three bundled template workflow modules were reviewed:

- `workflows/_template-full/modules/hooks.psm1`
- `workflows/_template-minimal/modules/hooks.psm1`
- `workflows/_template-message/modules/hooks.psm1`

**Result: no findings.** All three contain only lifecycle hook stubs that interact with `$Prelude_SubmittedValues` via the intended interface.

---

## Summary

| ID | Severity | File | Status |
|---|---|---|---|
| F-01 | Medium | `ui/prelude.js:413` | Open — [#105](https://github.com/dustinestes/Prelude/issues/105) |
| F-02 | Medium | `ui/prelude.js:310` | Open — [#106](https://github.com/dustinestes/Prelude/issues/106) |
| F-03 | Medium | `modules/render.psm1` | Open — [#107](https://github.com/dustinestes/Prelude/issues/107) |
| F-04 | Low | `modules/event.psm1:79` | Informational |
| F-05 | Low | `prelude.ps1:30–31` | Informational — by design |
| F-06 | Low | `prelude.ps1`, `render.psm1` | Informational — by design |
| F-07 | Low | `modules/render.psm1:507` | Informational — by design |

---

## Appendix — How This Audit Was Run

### Method

Static analysis only — no dynamic testing, no fuzzing, no instrumentation. The audit was performed by reading source files and reasoning about data flow from untrusted input boundaries to sensitive operations.

### Files Reviewed

| File | Why |
|---|---|
| `modules/render.psm1` | HTTP listener, request handling, file I/O, path resolution |
| `modules/event.psm1` | User-supplied value handling in field event handlers |
| `modules/export.psm1` | Post-submit output functions |
| `modules/log.psm1` | Log file creation and writing |
| `modules/status.psm1` | Status check functions |
| `prelude.ps1` | Entry point, config loading, `ExpandString` usage, global variable writes |
| `ui/prelude.js` | All DOM manipulation, `innerHTML` assignments, `esc()` usage, `window.open` |
| `ui/index.html` | Static HTML structure |
| `workflows/_template-full/modules/hooks.psm1` | Workflow module review |
| `workflows/_template-minimal/modules/hooks.psm1` | Workflow module review |
| `workflows/_template-message/modules/hooks.psm1` | Workflow module review |
| `docs/schema/workflow.schema.json` | Schema trust boundary reference |

### Checklist Used

1. **XSS** — searched `ui/` for all `innerHTML` assignments; verified each uses `esc()` on every interpolated value
2. **Dynamic execution** — grepped all `.ps1` and `.psm1` files for `Invoke-Expression`, `[ScriptBlock]::Create`, `ExpandString`, and `& $variable` / `. $variable` patterns; assessed whether the invoked value can be influenced by untrusted input
3. **Path traversal** — traced all `Join-Path` calls that include a config- or user-supplied component; verified the resolved path is validated against `$WorkflowPath`
4. **Injection via dynamic property access** — searched for `$object.$variable` patterns where `$variable` originates from user input
5. **URL scheme injection** — identified all `window.open` calls; verified the URL is scheme-validated before use
6. **Scope exposure** — searched for `New-Variable -Scope Global`; assessed what data is stored and whether it originates from untrusted input
7. **JSON deserialization safety** — checked whether `ConvertFrom-Json` output is ever used as a command name, path, or in `ExpandString` without sanitization

### To Re-Run This Audit

1. Read every file listed in the table above in full.
2. Work through the checklist above for each file.
3. For each finding: record the file, line, pattern, and a description of the attack path.
4. Assess each finding against the trust model (is the input trusted config or untrusted user input?).
5. Open follow-up issues for findings rated Medium or higher that require code changes.
6. Record informational findings here for future reference even if no immediate action is taken.
