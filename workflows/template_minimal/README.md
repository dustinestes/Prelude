<br><br>
<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../../.prelude/branding/icons/prelude-icon-dark.svg">
  <img align="right" src="../../.prelude/branding/icons/prelude-icon-light.svg" height="40" alt="Prelude">
</picture>
<h1>Template — Minimal Layout</h1>
<br clear="both">

Example workflow demonstrating the `minimal` layout — no sidebar, full-width body, logo anchored to the right of the header title, and status indicators with a step progress counter in the footer.

<br>

## Contents

- [What It Works On](#what-it-works-on)
- [What It Contains](#what-it-contains)
- [How to Run It](#how-to-run-it)

<br>

---

## What It Works On

| Platform | Status   | Notes |
|---|---|---|
| Windows  | Tested   | |
| Linux    | Tested   | |
| macOS    | Untested | No test device available |

<br>

---

## What It Contains

### Layout

`minimal` — no sidebar; body is full window width. Logo appears to the right of the header title. Status indicators and a step progress counter (`1 / 3`) appear in the footer bar. All navigation buttons are retained.

### Form Fields

Defined in [`forms.json`](forms.json). A focused three-step form designed to show the step counter incrementing in the footer as the operator navigates.

| Field | Type | Step | Notes |
|---|---|---|---|
| ComputerName | Text | Identity | Required, pattern and maxlength validation |
| Department | Select | Identity | Loaded from `source/departments.json` |
| BuildType | Select | Options | Static inline list; required |
| ConfirmReady | Checkbox | Options | Acknowledgment toggle |
| Notes | Text | Review | Optional, maxlength only |

### Status Indicators

Wired via `workflow.json → hooks.status`. Displayed in the footer bar in minimal layout.

| Indicator | Function |
|---|---|
| Network | `Get-Prelude_StatusCheck_Network` |
| Power | `Get-Prelude_StatusCheck_Power` |

### Lifecycle Hooks

Defined in [`modules/template_minimal.psm1`](modules/template_minimal.psm1).

| Function | Phase | Purpose |
|---|---|---|
| `Invoke-Prelude_PreShow` | Pre-show | Environment setup before the form |
| `Invoke-Prelude_PostSubmit` | Post-submit | Exports submitted values to JSON |

<br>

---

## How to Run It

```powershell
.\prelude.ps1 -WorkflowPath .\workflows\template_minimal
```

Or use the **Prelude: Template — Minimal Layout** launch configuration in VS Code.

<br>

---

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../../.prelude/branding/logos/prelude-mark-dark.svg">
  <img align="left" src="../../.prelude/branding/logos/prelude-mark-light.svg" height="32" alt="prelude">
</picture>
<div align="right">v1.0.0</div>
<br clear="both">
