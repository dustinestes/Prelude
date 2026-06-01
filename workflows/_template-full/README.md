<br><br>
<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../../.prelude/branding/icons/prelude-icon-dark.svg">
  <img align="right" src="../../.prelude/branding/icons/prelude-icon-light.svg" height="40" alt="Prelude">
</picture>
<h1>Template — Full Layout</h1>
<br clear="both">

Example workflow demonstrating the `full` layout — sidebar with step workflow and status indicators, all supported field types, and a menu with help text and live diagnostics.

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

`full` — sidebar with step workflow list and status indicators, body, footer with all navigation buttons.

### Form Fields

Defined in [`forms.json`](forms.json).

| Field | Type | Notes |
|---|---|---|
| ExampleText | Text | Required, pattern and maxlength validation |
| ExampleSelect | Select | Static inline option list; triggers dependent select via `change` event |
| ExampleSelectFromFile | Select | Option list loaded from `source/example.json` |
| ExampleDependentSelect | Select | Populated by ExampleSelect via `Invoke-Prelude_FieldEvent_Change_FilterDependent` |
| ExampleMultiSelect | Multiselect | Static option list; submitted as comma-delimited string |
| ExampleCheckbox | Checkbox | Boolean toggle |

### Status Indicators

Wired via `workflow.json → hooks.status`. Uses the framework library in `modules/status.psm1`.

| Indicator | Function |
|---|---|
| Network | `Get-Prelude_StatusCheck_Network` |
| Power | `Get-Prelude_StatusCheck_Power` |
| Awaiting Input | `Get-Prelude_StatusCheck_AwaitingInput` |

### Lifecycle Hooks

Defined in [`modules/template-full.psm1`](modules/template-full.psm1).

| Function | Phase | Purpose |
|---|---|---|
| `Invoke-Prelude_PreShow` | Pre-show | Environment setup before the form |
| `Invoke-Prelude_PostSubmit` | Post-submit | Exports submitted values to JSON |

### Menu

| Entry | Type | Content |
|---|---|---|
| Help | Text | [`docs/help.txt`](docs/help.txt) — field reference guide |
| Diagnostics | Script | [`scripts/diagnostics.ps1`](scripts/diagnostics.ps1) — system and network info |

<br>

---

## How to Run It

```powershell
.\prelude.ps1 -WorkflowPath .\workflows\template-full
```

Or use the **Prelude: Template — Full Layout** launch configuration in VS Code.

<br>

---

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../../.prelude/branding/logos/prelude-mark-dark.svg">
  <img align="left" src="../../.prelude/branding/logos/prelude-mark-light.svg" height="32" alt="prelude">
</picture>
<div align="right">v1.0.0</div>
<br clear="both">
