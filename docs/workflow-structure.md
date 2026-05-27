<br><br>
<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../.prelude/branding/icons/prelude-icon-dark.svg">
  <img align="right" src="../.prelude/branding/icons/prelude-icon-light.svg" height="30" alt="prelude">
</picture>
<h1>Workflow Structure</h1>
<br clear="both">

Layout and purpose of every file and folder within a workflow directory.

<br>

## Directory Tree

```
workflows/<name>/
├── configs/
│   ├── initialize.json     # Workflow metadata, renderer settings, logging paths
│   └── mecm.json           # Optional — MECM TS behavior and custom variables
├── forms/
│   └── <name>.json         # Form definition — fields, layout, validation, MECM bindings
├── modules/                # Optional — workflow-specific PowerShell modules
│   ├── mecm.psm1           # MECM Task Sequence integration
│   └── validations.psm1    # Domain-specific validation functions
├── source/                 # Optional — JSON data files for dropdown field population
└── README.md               # Workflow overview, configuration reference, and usage guide
```

<br>

## Files and Folders

---

### `configs/initialize.json`

Loaded by `prelude.ps1` at startup. Defines workflow metadata, path layout, renderer settings, and logging behavior.

→ Full property reference: [`schema/initialize.schema.json`](schema/initialize.schema.json)

---

### `configs/mecm.json`

Optional. Controls MECM-specific behavior and defines custom Task Sequence variables that are set automatically before the form is shown.

→ Full explanation: [`docs/mecm.md`](../workflows/osd/docs/mecm.md) (OSD workflow example)

---

### `forms/<name>.json`

The form definition. Controls everything the operator sees: field layout, types, labels, validation rules, data sources, field events, and how each value maps to a Task Sequence variable.

→ Full property reference: [`schema/form.schema.json`](schema/form.schema.json)

<br>

#### Field Types

| Type | Renders As | Notes |
|---|---|---|
| `text` | `<input type="text">` | Supports `placeholder`, `validation` |
| `select` | `<select>` | Supports static `options`, data-driven `source`, and `events.change` |
| `checkbox` | `<input type="checkbox">` | Supports `default` boolean |

<br>

#### Field Validation (`validation`)

The `validation` node is optional on any field. Include only the rules that apply — all properties within it are optional.

| Property | Type | Enforced By | Description |
|---|---|---|---|
| `required` | boolean | Browser (on blur + submit) | Field must have a non-empty value before the form can be submitted |
| `pattern` | string | Browser (on blur + submit) | ECMAScript regex the entire value must match. Example: `^[a-zA-Z][a-zA-Z0-9-]{0,14}$` |
| `maxlength` | integer | Browser (attribute + submit) | Maximum character length. Also sets the HTML `maxlength` attribute on text inputs to prevent over-entry |
| `functions` | array of strings | Server (on blur + submit) | PowerShell function names for domain-specific checks. Each receives the field value as its first positional argument and must return a boolean |

**Validation behavior:**
- Standard rules (`required`, `pattern`, `maxlength`) run synchronously in the browser — on field blur and again on submit
- Function rules call server-side PowerShell via `POST /api/validate` — on field blur and on submit
- Submission is blocked until all rules across all fields pass
- Invalid fields show a red border and an inline error message below the input

**Example — text field with all validation types:**
```json
"ComputerName": {
    "type": "text",
    "label": "Computer Name",
    "placeholder": "WKS-CORP-0042",
    "hint": "Must follow naming convention: prefix-site-number",
    "validation": {
        "required": true,
        "pattern": "^[a-zA-Z][a-zA-Z0-9-]{0,14}$",
        "maxlength": 15,
        "functions": ["Test-ComputerName_Available"]
    },
    "mecm": {
        "enabled": true,
        "variable": "Prelude_ComputerName"
    }
}
```

**Implementing a validation function:**

Validation functions live in `modules/validations.psm1` within the workflow directory. The function name must match the string in `validation.functions`. It receives the submitted value as its first positional argument and returns `$true` (pass) or `$false` (fail).

```powershell
function Test-ComputerName_Available {
    param([string]$Value)
    # Query MECM, AD, DNS, etc.
    return $true  # or $false
}
```

<br>

#### Field Data Sources (`source`)

Select fields can load their option list from a JSON file at render time instead of listing options statically.

| Source Type | Description |
|---|---|
| `file` | Loads a JSON array directly as the option list |
| `property` | Loads a JSON object and uses a named property of the selected parent entry as the option list — used for dependent/cascading selects |

<br>

#### Field Events (`events`)

Fields can trigger server-side PowerShell handlers when their value changes. The handler name is sent to the server via `POST /api/event`. The server returns a set of field update patches (options to replace, enabled state to toggle, values to set) that are applied to the form in place.

```json
"events": {
    "change": "AutomateSiteData"
}
```

The corresponding handler is implemented as a `switch` case in `Invoke-Prelude_FieldEvent` inside `renderer.psm1`.

<br>

#### MECM Binding (`mecm`)

Controls how a field's submitted value is written to the MECM Task Sequence environment after the operator clicks Submit.

| Property | Type | Description |
|---|---|---|
| `enabled` | boolean | When `false`, the field value is collected but not written to the TS environment |
| `variable` | string | The Task Sequence variable name to set. Example: `Prelude_ComputerName` |
| `valueProperty` | string | Optional. When set, the submitted display value is used as a key into the source JSON object and this named property of the matched entry is written instead — used when the display value and TS variable value differ |

---

### `modules/`

Optional workflow-specific PowerShell modules. All `.psm1` files in this directory (excluding those prefixed with `#`) are imported automatically by `prelude.ps1` before the form is shown.

| Conventional Name | Purpose |
|---|---|
| `mecm.psm1` | MECM Task Sequence integration — COM object management, TS variable read/write, TSProgressUI |
| `validations.psm1` | Domain-specific validation functions referenced by `validation.functions` in form fields |

---

### `source/`

Optional JSON data files that provide option lists for select fields with a `source` definition.

- **`type: file`** — file must contain a JSON array of strings, or a JSON object whose keys become the option list
- **`type: property`** — file must contain a JSON object where each top-level value has a named property holding a nested array or object of options

---

### `README.md`

The entrypoint for all documentation about the workflow — what it does, how it is configured, field-to-TS variable mappings, custom variables, and guidance for using the results in downstream Task Sequence steps. Each workflow ships its own README alongside its configs and form definition.

<br>

---

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../.prelude/branding/logos/prelude-mark-dark.svg">
  <img align="left" src="../.prelude/branding/logos/prelude-wordmark-transparent.svg" height="32" alt="prelude">
</picture>
<div align="right">v1.0.0</div>
<br clear="both">
