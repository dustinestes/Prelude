<br><br>
<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../../.prelude/branding/icons/prelude-icon-dark.svg">
  <img align="right" src="../../.prelude/branding/icons/prelude-icon-light.svg" height="40" alt="Prelude">
</picture>
<h1>Template — Message Layout</h1>
<br clear="both">

Example workflow demonstrating the `message` layout — a centered prompt with a title, description, and two customizable action buttons. No form fields. The post-submit hook branches on the operator's button choice.

Models a maintenance window prompt where the operator chooses to **Proceed** immediately or **Postpone** for a reminder.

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

`message` — no sidebar, no form fields. The form `title` and `description` serve as the message content, centered vertically in the window. Two action buttons are shown; their labels are defined in `forms.json → buttons`.

### Action Buttons

Defined in [`forms.json`](forms.json) under `buttons`.

| Button | Label | Internal value reported to hook |
|---|---|---|
| Primary (Submit) | `PROCEED` | `"Submit"` |
| Secondary (Cancel) | `POSTPONE` | `"Cancel"` |

The internal `$Return_ButtonChoice` value (`"Submit"` or `"Cancel"`) is what hooks receive — the visual label does not affect it.

### Lifecycle Hooks

Defined in [`modules/template-message.psm1`](modules/template-message.psm1).

| Function | Phase | Purpose |
|---|---|---|
| `Invoke-Prelude_PreShow` | Pre-show | Environment setup before the prompt |
| `Invoke-Prelude_PostSubmit` | Post-submit | Branches on `$Return_ButtonChoice` to handle proceed vs. postpone |

<br>

---

## How to Run It

```powershell
.\prelude.ps1 -WorkflowPath .\workflows\template-message
```

Or use the **Prelude: Template — Message Layout** launch configuration in VS Code.

<br>

---

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../../.prelude/branding/logos/prelude-mark-dark.svg">
  <img align="left" src="../../.prelude/branding/logos/prelude-mark-light.svg" height="32" alt="prelude">
</picture>
<div align="right">v1.0.0</div>
<br clear="both">
