<br><br>
<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../branding/icons/prelude-icon-dark.svg">
  <img align="right" src="../branding/icons/prelude-icon-light.svg" height="40" alt="Prelude">
</picture>
<h1>Workflow Structure</h1>
<br clear="both">

Layout and purpose of every file and folder within a workflow directory.

<br>

## Directory Tree

```
workflows/<name>/
├── workflow.json             # Workflow metadata, renderer settings, logging paths, domain extensions
├── forms.json              # Form definition — fields, layout, validation, extension properties
├── bin/                    # Optional — domain-specific binaries required by this workflow
├── modules/                # Optional, name must match if used — workflow-specific PowerShell modules
│   └── <name>.psm1         # Lifecycle hooks, status indicators, domain helpers
├── source/                 # Optional, name must match if used — JSON data files for dropdown field population
└── README.md               # Workflow overview, configuration reference, and usage guide
```

<br>

## Files and Folders

---

### `workflow.json`

Loaded by `prelude.ps1` at startup. Defines workflow metadata, renderer settings, logging behavior, and optional domain extensions. Domain-specific extension nodes can be added as top-level objects and are accessible at runtime as `$Config.<nodename>` — see [Domain Extensions](#domain-extensions) below.

→ Full property reference: [`schema/workflow.schema.json`](schema/workflow.schema.json)

---

### Lifecycle Hooks (`workflow.json → hooks`)

The `hooks` node in `workflow.json` lists function names to call at each phase of the Prelude lifecycle. Functions are called in array order; any name that doesn't resolve to a loaded function is silently skipped.

| Phase | Config Key | Called When |
|---|---|---|
| Pre-show | `hooks.pre` | Before the form is displayed to the operator |
| Status | `hooks.status` | When the render module builds the form payload — each function returns one sidebar status indicator |
| Post-submit | `hooks.post` | After the operator submits the form |

```json
"hooks": {
    "pre":    ["Invoke-Prelude_PreShow"],
    "status": ["Get-Prelude_StatusCheck_Network", "Get-Prelude_StatusCheck_Power"],
    "post":   ["Invoke-Prelude_PostSubmit"]
}
```

Implement `pre` and `post` hook functions in any `.psm1` file in the workflow's `modules/` directory:

```powershell
function Invoke-Prelude_PreShow {
    param()
    # Workflow setup before the form — environment checks, data pre-loading, etc.
}

function Invoke-Prelude_PostSubmit {
    param()
    # Post-submit processing — write to external systems, set downstream variables, etc.
}
```

**Status hooks** are drawn from the library in `modules/status.psm1`, which is auto-imported alongside all framework modules. Use the library functions directly in `hooks.status` — no workflow-module code required.

Domain-specific checks not covered by the library can be defined in any workflow module using the same pattern — a function that returns a single `@{ label = "..."; state = "status-ok"|"status-warn" }` hashtable — and referenced by name in `hooks.status` alongside library checks.

```powershell
function Get-Prelude_StatusCheck_<YourCheck> {
    $Status_<YourCheck> = @{ label = "<CHECK>: UNKNOWN"; state = "status-warn" }
    # ... check logic ...
    return $Status_<YourCheck>
}
```

**Post-submit hooks** receive submitted field values via the global `$Prelude_SubmittedValues` hashtable, keyed by field name as defined in `forms.json`. The hook function itself takes no parameters — access the hashtable directly.

```powershell
function Invoke-Prelude_PostSubmit {
    param()
    foreach ($Key in $Prelude_SubmittedValues.Keys) {
        # $Key is the field name; $Prelude_SubmittedValues[$Key] is its submitted value
    }
}
```

`modules/export.psm1` is a pre-built library of output functions for common post-submit targets. Each function reads `$Prelude_SubmittedValues` automatically — call them directly from your post-submit hook without passing the hashtable.

| Function | Output |
|---|---|
| `Export-Prelude_Json` | Writes submitted values to a JSON file. Use `-Force` to overwrite an existing file. |
| `Export-Prelude_Csv` | Writes submitted values as a CSV row. Use `-Append` to add a row to an existing file rather than overwrite. |
| `Export-Prelude_EnvVar` | Sets submitted values as environment variables. Use `-Scope` (Process / User / Machine) and `-Prefix` to namespace the variable names. |

```powershell
function Invoke-Prelude_PostSubmit {
    param()
    Export-Prelude_Json -Path (Join-Path $Config.logging.path "submitted-values.json") -Force
    Export-Prelude_Csv  -Path (Join-Path $Config.logging.path "submitted-values.csv") -Append
}
```

→ See the workflow's `README.md` for the hooks it implements.

---

#### `menu` (optional)

Author-defined entries that appear in the app menu below the built-in **About** entry. Omit the node or leave it as an empty array if no entries are needed.

| Property | Type | Required | Description |
|---|---|---|---|
| `label` | string | Yes | Text shown in the menu dropdown |
| `type` | `"script"` \| `"text"` \| `"link"` \| `"function"` | Yes | `script` executes a `.ps1`; `text` reads a plain-text file; `link` opens a URL in a new window; `function` calls a named PowerShell function |
| `title` | string | No | Panel header when the entry is open (`script`, `text`, and `function` only). Defaults to `label` if omitted |
| `path` | string | Yes (script/text) | Workflow-relative path to the `.ps1` or `.txt` file |
| `url` | string | Yes (link) | URL to open in a new browser window |
| `function` | string | Yes (function) | Name of a PowerShell function already loaded in the session |

```json
"menu": [
    {
        "label": "Help",
        "type": "text",
        "title": "Field Reference",
        "path": "docs/help.txt"
    },
    {
        "label": "Diagnostics",
        "type": "script",
        "title": "Device Diagnostics",
        "path": "scripts/diagnostics.ps1"
    },
    {
        "label": "Live Status",
        "type": "function",
        "title": "Live Status",
        "function": "Invoke-Prelude_MyDiagnostics"
    },
    {
        "label": "Wiki",
        "type": "link",
        "url": "https://wiki.corp.example/runbook"
    }
]
```

`script` entries run in the active PowerShell session and have access to all loaded modules and global variables (`$Config`, `$WorkflowPath`, `$Config_Form`). All output streams are captured and displayed in a scrollable panel. `text` entries render the file contents as-is — no Markdown processing. `function` entries call a named function already loaded in the session — define it in any workflow module alongside your hooks; output is captured and displayed identically to `script`. `link` entries close the menu and open the URL in a new browser window.

> **Third-party module integration** — the `function` type is particularly useful when your pre-show hook imports a third-party module (e.g. a vendor SDK, a library, or an internal tooling module). Any function exported by that module becomes directly callable as a menu entry — no wrapper script required.

---

#### `branding` (optional)

Controls the visual appearance of the UI for this workflow deployment. All properties are optional — omit the node entirely to use the default Prelude appearance.

```json
"branding": {
    "logo": {
        "dark":  "assets/logo-dark.png",
        "light": "assets/logo-light.png"
    },
    "theme":  "system",
    "colors": {
        "dark":  { "primary": "#0052cc", "accent": "#0073e6", "background": "#0a0a1a", "text": "#e8eaf6" },
        "light": { "primary": "#003d99", "accent": "#0052cc", "background": "#f0f4ff", "text": "#1a1a2e" }
    }
}
```

| Property | Type | Description |
|---|---|---|
| `logo.dark` | string | Workflow-relative path to a PNG shown when the dark theme is active |
| `logo.light` | string | Workflow-relative path to a PNG shown when the light theme is active |
| `theme` | `"system"` \| `"dark"` \| `"light"` | Forces the active theme, or follows the OS setting when `"system"` (default) |
| `colors.dark.primary` | hex string | Submit button, active step border, brand accent line — dark theme |
| `colors.dark.accent` | hex string | Input focus ring, hover highlights — dark theme |
| `colors.dark.background` | hex string | App and sidebar background — dark theme |
| `colors.dark.text` | hex string | Field labels, step titles, form text — dark theme |
| `colors.light.*` | hex string | Same four slots applied when the light theme is active |

Logo PNGs are recommended at 120 × 32 px (1x) or 240 × 64 px (2x for high-DPI). Each `logo` key is independent — provide only `dark`, only `light`, or both; any omitted key falls back to the Prelude CSS text mark for that theme.

> The About panel always displays the Prelude mark regardless of logo configuration. This is required by the license attribution condition.

→ Full customization guide: [`docs/customization.md`](customization.md)

---

#### `renderer.layout`

Controls the overall UI structure. Set in `workflow.json → renderer.layout`. Defaults to `full` when omitted.

| Value | Description |
|---|---|
| `full` | Default. Sidebar with step workflow list and status indicators, body, footer, and all navigation buttons. |
| `minimal` | No sidebar. Body expands to full window width. The Prelude logo moves to the right of the header title. Status indicators and a step progress counter (`2 / 3`) appear in the footer bar. All navigation buttons (Back, Next, Submit, Cancel) are retained. |
| `message` | Like `minimal` but single-screen — no step navigation, no form fields. The form title and description serve as the message. Two action buttons are shown (Submit and Cancel); their labels are configurable via `forms.json → buttons`. The button choice is reported to post-submit hooks via `$Return_ButtonChoice` (`"Submit"` or `"Cancel"`). |

```json
"renderer": {
    "layout": "message",
    "window": { "width": 560, "height": 340 }
}
```

**When to use each layout:**

- **`full`** — multi-step workflows where sidebar navigation and status visibility add value
- **`minimal`** — focused workflows with a small number of steps where sidebar chrome is unnecessary overhead
- **`message`** — approval gates, maintenance notices, reboot prompts, or any scenario where the goal is a single operator decision rather than data collection

---

#### Domain Extensions

Any top-level object in `workflow.json` that is not one of the standard nodes (`metadata`, `renderer`, `logging`, `hooks`) is treated as a **domain extension**. It is loaded into `$Config` at startup and accessible as `$Config.<nodename>` in all lifecycle hooks, modules, and scripts. Domain extensions are not validated by the schema — structure them however the integration requires.

The recommended pattern is one top-level key per integration or domain, with all integration-specific properties nested inside:

```json
"mecm": {
    "sitecode": "ABC",
    "siteserver": "servername.domain.com",
    "debugging": false,
},
"intune": {
    "tenantID": "d13b15bb-a5a3-47a0-9312-72220b8e31dd",
    "debugging": false
}
```

This keeps the config self-documenting even when two integrations share a similarly-named property — `$Config.mecm.debugging` and `$Config.intune.debugging` are unambiguous regardless of what either value does.

Clean design is encouraged but not enforced: the `$Config` object is globally accessible throughout the workflow session regardless of how extensions are structured.

> Document domain extension node structure in the workflow's `README.md` — the schema cannot validate them, so the README is the only specification for consumers.

---

### `forms.json`

The form definition. Controls everything the operator sees: steps, field layout, types, labels, validation rules, data sources, and field events. Submitted field values are passed to post-submit hooks for export using the built-in export functions or custom logic.

→ Full property reference: [`schema/form.schema.json`](schema/form.schema.json)

<br>

#### Steps and Navigation

The form is a `steps` array. Each step is shown one at a time; the operator navigates with **Back** and **Next** buttons. On the final step, **Next** is replaced with **Submit**. The sidebar lists all visible steps — enabled past steps are clickable for direct navigation.

Each step requires an `id` (kebab-case, unique within the form), a `title` (shown in the sidebar and as the step label), and a `fields` array. An optional `condition` function can control whether the step is accessible.

**Step condition function** — return a hashtable with `enabled` and `visible` boolean keys. When `enabled` is false the step is inaccessible regardless of navigation. When `visible` is false the step is hidden from the sidebar entirely; when true it appears greyed out.

```powershell
function Test-StepCondition {
    param()
    return @{ enabled = $true; visible = $true }
}
```

<br>

#### Field Layout (`width`)

Fields within a step render in a four-column grid and flow left-to-right, wrapping automatically. The `width` property on each field controls how many columns it spans.

| Value | Span | Typical Use |
|---|---|---|
| `full` | 4 of 4 columns | Default. Wide inputs, section-spanning fields |
| `3/4` | 3 of 4 columns | Medium-wide inputs paired with a narrow field |
| `1/2` | 2 of 4 columns | Paired inputs side by side |
| `1/4` | 1 of 4 columns | Short inputs, checkboxes |

<br>

#### Field Types

Each field requires an `id` (PascalCase, unique within the form — becomes the submitted values key), a `type`, and a `label`.

| Type | Renders As | Notes |
|---|---|---|
| `text` | `<input type="text">` | Supports `placeholder`, `hint`, `validation` |
| `select` | `<select>` | Supports static `options`, data-driven `source`, and `events.change` |
| `multiselect` | `<select multiple>` | Supports static `options` and data-driven `source`. Submitted value is a comma-delimited string of all selected options (e.g. `"Option A,Option C"`). Hold Ctrl / Cmd to select multiple. |
| `checkbox` | `<input type="checkbox">` | Supports `default` boolean |

<br>

#### Action Button Labels (`buttons`, message layout only)

In the `message` layout, the two action buttons default to `OK` and `CANCEL`. Override either or both labels with the optional `buttons` object at the top level of `forms.json`.

```json
{
    "title": "Maintenance Window",
    "description": "Scheduled maintenance is about to begin...",
    "buttons": {
        "submit": "PROCEED",
        "cancel": "POSTPONE"
    },
    "steps": [
        { "id": "message", "title": "Message", "fields": [] }
    ]
}
```

The visual label shown on each button is determined by `buttons.submit` and `buttons.cancel`. The internal value reported to post-submit hooks via `$Return_ButtonChoice` is always `"Submit"` (primary button) or `"Cancel"` (secondary button), regardless of label. Use `$Return_ButtonChoice` in the post-submit hook to branch logic based on the operator's choice:

```powershell
function Invoke-Prelude_PostSubmit {
    param()
    if ($Return_ButtonChoice -eq 'Submit') {
        # Operator clicked PROCEED — start the maintenance process
    } else {
        # Operator clicked POSTPONE — schedule a reminder, log the deferral, etc.
    }
}
```

`buttons` is ignored in the `full` and `minimal` layouts.

<br>

#### Field Validation (`validation`)

The `validation` node is optional on any field. Include only the rules that apply — all properties within it are optional.

| Property | Type | Enforced By | Description |
|---|---|---|---|
| `required` | boolean | Browser (on blur + Next/Submit) | Field must have a non-empty value before the step can be advanced or the form submitted |
| `pattern` | string | Browser (on blur + Next/Submit) | ECMAScript regex the entire value must match. Example: `^[a-zA-Z][a-zA-Z0-9-]{0,14}$` |
| `maxlength` | integer | Browser (attribute + Next/Submit) | Maximum character length. Also sets the HTML `maxlength` attribute on text inputs to prevent over-entry |
| `functions` | array of strings | Server (on blur + Submit) | PowerShell function names for domain-specific checks. Each receives the field value as its first positional argument and must return a boolean |

**Validation behavior:**
- Standard rules (`required`, `pattern`, `maxlength`) run synchronously in the browser — on field blur and when the operator clicks Next or Submit
- Function rules call server-side PowerShell via `POST /api/validate` — on field blur and on Submit
- Next is blocked until all fields on the current step pass sync validation
- Submission is blocked until all rules across all fields pass
- Invalid fields show a red border and an inline error message below the input

**Example — text field with all validation types:**
```json
{
    "id": "ComputerName",
    "type": "text",
    "label": "Computer Name",
    "width": "1/2",
    "placeholder": "WKS-CORP-0042",
    "hint": "Must follow naming convention: prefix-site-number",
    "validation": {
        "required": true,
        "pattern": "^[a-zA-Z][a-zA-Z0-9-]{0,14}$",
        "maxlength": 15,
        "functions": ["Test-ComputerName_Available"]
    }
}
```

**Implementing a validation function:**

Validation functions live in any `.psm1` file in the workflow's `modules/` directory. The function name must match the string in `validation.functions`. It receives the submitted value as its first positional argument and returns `$true` (pass) or `$false` (fail).

```powershell
function Test-ComputerName_Available {
    param([string]$Value)
    # Query external systems — directories, databases, deployment tools, etc.
    return $true  # or $false
}
```

<br>

#### Field Data Sources (`source`)

Select fields can load their option list from a JSON file at render time instead of listing options statically.

| Source Type | Description |
|---|---|
| `file` | Loads a JSON array directly as the option list |
| `property` | Loads a JSON object and aggregates a named property across all top-level entries as the initial option list. Used with `parent` and `Invoke-Prelude_FieldEvent_Change_FilterDependent` to filter the list at runtime based on a parent field selection. |

<br>

#### Field Events (`events`)

Fields can trigger server-side PowerShell handlers when their value changes. The handler name is set in `events.change` and sent to the server via `POST /api/event`. The server calls the named function and returns a set of field update patches — options to replace, enabled state to set, values to assign — which are applied to the form immediately.

```json
"events": {
    "change": "<HandlerFunctionName>"
}
```

Updates apply to fields on any step, not just the current one. Fields on other steps reflect the correct state when the operator navigates to them.

<br>

**Framework-provided handlers**

For common patterns, Prelude ships built-in handlers in `modules/event.psm1`. Reference these directly in `events.change` — no workflow-module code required.

| Handler | Behavior |
|---|---|
| `Invoke-Prelude_FieldEvent_Change_FilterDependent` | Filters one or more dependent select fields based on the selected value. Dependent fields declare a `parent` property pointing to the triggering field. |

**`Invoke-Prelude_FieldEvent_Change_FilterDependent`**

Wire the parent field to the handler and declare the relationship on the dependent field with the `parent` property:

```json
{
    "id": "ExampleSelect",
    "type": "select",
    "options": ["Option A", "Option B"],
    "events": {
        "change": "Invoke-Prelude_FieldEvent_Change_FilterDependent"
    }
},
{
    "id": "ExampleDependentSelect",
    "type": "select",
    "enabled": false,
    "parent": "ExampleSelect",
    "source": {
        "type": "property",
        "path": "source/example-parent.json",
        "property": "subproperty"
    }
}
```

When the parent changes, the handler loads `source.path`, looks up the selected value's entry, and returns the `source.property` object as the new option list — enabling the dependent field and resetting it to its placeholder. If no match is found the dependent field is cleared and disabled. Multiple dependent fields can declare the same `parent` and are all updated in a single pass.

<br>

**Custom handlers**

For domain-specific behavior not covered by the built-in handlers, implement a function in the workflow's `modules/` directory and reference it by name in `events.change`. The framework calls it with the triggering field id and selected value as positional arguments and expects a hashtable of field update patches keyed by field id.

Because the handler is plain PowerShell, it can call any external system directly — an API, a database, Active Directory, a configuration management tool — and return the result as options. No pre-loading data to files or coordinating timing with other processes.

```powershell
function Get-SoftwarePackagesByDepartment {
    param(
        [Parameter(Position=0)] [string] $FieldName,
        [Parameter(Position=1)] [string] $Value
    )
    try {
        # Fetch live data from any external system — API, database, directory, CMDB, etc.
        $Packages = Invoke-RestMethod -Uri "https://cmdb.internal/api/software?department=$Value"
        $Options  = @($Packages | Select-Object -ExpandProperty Name)
        return @{
            "SoftwarePackage" = @{ options = $Options; enabled = ($Options.Count -gt 0) }
        }
    }
    catch {
        return @{
            "SoftwarePackage" = @{ options = @(); enabled = $false }
        }
    }
}
```

<br>

#### Domain Extensions

Any additional properties on a field definition beyond those listed above are allowed and preserved in `$Config_Form` (the globally-accessible loaded form). Workflow modules can read them to implement domain-specific post-submit behavior — binding fields to external systems, driving variable writes, or anything else the workflow requires.

→ See the workflow's `README.md` for the extension properties it supports.

---

### `bin/`

Optional folder for domain-specific binaries required by the workflow — executables, tools, or other files that are not part of the Prelude framework and are specific to the workflow's execution context. Place any required third-party binaries here rather than in the root `bin/` folder.

> The root `bin/` is reserved for framework-level binaries shared across all workflows. Workflow-specific binaries belong here.

---

### `modules/`

Optional workflow-specific PowerShell modules. If the folder is present, it must use this exact name. All `.psm1` files in this directory (excluding those prefixed with `#`) are imported automatically by `prelude.ps1` before lifecycle hooks run.

Keep module files flat — one or two focused files per workflow is easier to understand than many small single-purpose ones. Common uses:

- Lifecycle hook functions (`hooks.pre` / `hooks.post`) and domain-specific status check functions for the sidebar (`hooks.status`)
- Domain-specific validation functions referenced by `validation.functions` in form fields
- Helpers for reading or writing external systems (directories, databases, deployment tools)

---

### `source/`

Optional JSON data files that provide option lists for select fields with a `source` definition. If the folder is present, it must use this exact name, and field `source.path` values in `forms.json` must reference it accordingly (e.g. `"source/filename.json"`).

- **`type: file`** — file must contain a JSON array of strings, or a JSON object whose keys become the option list
- **`type: property`** — file must contain a JSON object where each top-level value has a named property holding a nested array or object of options

---

### `README.md`

The entrypoint for all documentation about the workflow — what it does, how it is configured, what hooks it implements, field definitions, and any domain-specific extension properties. Each workflow ships its own README alongside its config and form definition.

<br>

---

## Logging

Prelude uses a single routing function, `Write-Prelude_Log`, for all output. Callers specify the message and its severity level; the function decides where it goes.

### Severity levels

| Level | Purpose | Goes to file? |
|---|---|---|
| `Debug` | Trace detail — begin/end banners, parameter values, per-request verbose | Only when `file_level: "Debug"` |
| `Info` | Operational events — modules loaded, hooks run, form submitted | Yes (default) |
| `Warning` | Recoverable failures — source file not found, branding logo missing | Yes |
| `Error` | Fatal failures before throw | Yes |

### Routing

| Property | Controls | Default |
|---|---|---|
| `logging.console_enabled` | Whether any output appears on the console | `false` |
| `logging.enabled` | Whether a log file is written | `false` |
| `logging.file_level` | Minimum severity written to the log file | `"Info"` |

### `logging.console_enabled`

When `true`, all `Write-Prelude_Log` messages are routed to the verbose console stream. Set to `true` during development and troubleshooting; `false` for production deployments where console output is not needed.

### `logging.file_level`

Controls the minimum severity written to the log file. Set in `workflow.json`:

```json
"logging": {
    "enabled": true,
    "console_enabled": true,
    "file_level": "Info",
    ...
}
```

| Value | What goes to file |
|---|---|
| `"Debug"` | Everything — full trace including begin/end banners and parameter values |
| `"Info"` | Operational events and above (default) |
| `"Warning"` | Warnings and errors only |
| `"Error"` | Errors only |

→ See [`errors.md`](errors.md) for the full error handling model.

<br>

---

## Exit Codes

| Code | Meaning |
|---|---|
| `0` | Success |
| `1` | Framework error |
| `2` | User cancelled |
| `3` | Workflow error |

Hooks always wrap their process block in a try/catch and re-throw domain failures with `-ErrorId "Prelude.WorkflowError"` to produce exit code `3`. Undecorated exceptions exit with code `1`, which is reserved for framework-layer failures.

→ See [`errors.md`](errors.md) for the full error handling model, exit code contract, and workflow author guidance.

<br>

---

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../branding/logos/prelude-mark-dark.svg">
  <img align="left" src="../branding/logos/prelude-mark-light.svg" height="32" alt="prelude">
</picture>
<div align="right">v1.0.0</div>
<br clear="both">
