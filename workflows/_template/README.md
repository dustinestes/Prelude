<br><br>
<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../../.prelude/branding/icons/prelude-icon-dark.svg">
  <img align="right" src="../../.prelude/branding/icons/prelude-icon-light.svg" height="40" alt="Prelude">
</picture>
<h1>Template Workflow</h1>
<br clear="both">

Starter template for new Prelude workflows. Copy and rename this directory to begin building a workflow — it demonstrates every supported field type and provides ready-to-customize lifecycle hook stubs.

<br>

## Contents

- [What It Works On](#what-it-works-on)
- [What It Contains](#what-it-contains)
- [How to Use It](#how-to-use-it)

<br>

---

## What It Works On

| Platform | Status   | Notes |
|---|---|---|
| Windows  | Tested   | |
| Linux    | Tested   | |
| macOS    | Untested | No test device available |

> This table reflects the template workflow itself. Workflow-specific implementations (external system calls, domain integrations, etc.) may introduce additional platform constraints.

<br>

---

## What It Contains

### Form Fields

Defined in [`forms.json`](forms.json). Each field demonstrates a supported type.

| Field | Type | Description |
|---|---|---|
| ExampleText | Text | Text input with `required`, `pattern`, and `maxlength` validation |
| ExampleSelect | Select | Static option list defined inline |
| ExampleSelectFromFile | Select | Option list loaded from a JSON source file |
| ExampleDependentSelect | Select | Dependent select populated by a parent field's `change` event |
| ExampleMultiSelect | Multiselect | Static option list; submitted as a comma-delimited string |
| ExampleCheckbox | Checkbox | Boolean toggle with a `default` value |

### Source Files

Defined in [`source/`](source/). Demonstrate both source types supported by select fields.

| File | Type | Used By |
|---|---|---|
| `example.json` | `file` | ExampleSelectFromFile |
| `example-parent.json` | `property` | ExampleDependentSelect |

### Lifecycle Hooks

Defined in [`modules/template.psm1`](modules/template.psm1). Each hook is stubbed with commented example patterns.

| Function | Phase | Purpose |
|---|---|---|
| `Invoke-Prelude_PreShow` | Pre-show | Environment checks, data pre-loading |
| `Get-Prelude_StatusIndicators` | Form build | Topbar status indicators |
| `Invoke-Prelude_PostSubmit` | Post-submit | Write submitted values to external systems |

<br>

---

## How to Use It

1. **Copy this directory** and rename it to match your workflow (e.g. `workflows/myworkflow/`)
2. **Edit `workflow.json`** — update `metadata.name`, set logging paths, toggle `logging.enabled` and `logging.verbose` as needed, and add any domain-specific extension nodes
3. **Edit `forms.json`** — replace or extend the example fields with the inputs your workflow needs
4. **Update source files** in `source/` — replace example data with real option lists, or remove unused files
5. **Implement hooks** in `modules/` — replace the example stubs in `template.psm1` with domain logic, or rename the file to match your workflow
6. **Run** — call `prelude.ps1 -WorkflowPath <path>` to launch the workflow

<br>

---

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../../.prelude/branding/logos/prelude-mark-dark.svg">
  <img align="left" src="../../.prelude/branding/logos/prelude-mark-light.svg" height="32" alt="prelude">
</picture>
<div align="right">v1.0.0</div>
<br clear="both">
