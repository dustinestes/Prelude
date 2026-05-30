<br><br>
<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../../.prelude/branding/icons/prelude-icon-dark.svg">
  <img align="right" src="../../.prelude/branding/icons/prelude-icon-light.svg" height="30" alt="prelude">
</picture>
<h1>OSD Workflow</h1>
<br clear="both">

OS Deployment workflow for Prelude. Presents a configuration form to the operator at the start of imaging, collects device and site information, and writes the results to Task Sequence variables for use by downstream steps.

<br>

## Contents

- [Requirements](#requirements)
- [What It Collects](#what-it-collects)
- [Form Fields](#form-fields)
- [MECM Task Sequence Variables](#mecm-task-sequence-variables)
- [Custom Variables](#custom-variables)
- [Configuration](#configuration)
- [PowerShell 7 in MECM / WinPE](#powershell-7-in-mecm--winpe)
- [Using Variables Downstream](#using-variables-downstream)

<br>

---

## Requirements

| Requirement | Notes |
|---|---|
| Windows | WinPE or full OS — required for Windows Forms GUI and Task Sequence context |
| PowerShell 7+ | Cross-platform runtime required by the Prelude framework |
| MECM | Task Sequence environment with TSEnvironment COM object |
| ServiceUI | Required for GUI presentation in WinPE / SYSTEM context — must be extracted from MDT and placed in `bin/`. Not included. |

<br>

---

## What It Collects

The OSD form captures the following operator input before imaging begins:

| Field | Type | Description |
|---|---|---|
| Computer Name | Text | Device hostname — validated against naming convention |
| Build Type | Select | Target build classification (Standard, Secure, Kiosk, etc.) |
| Operating System | Select | Target OS image |
| Assigned User | Select | Primary user for the device — display name resolves to SMSID |
| Site | Select | Physical or logical site — drives dependent field population |
| Active Directory OU | Select | Target OU for the computer object — populated from Site selection |
| Time Zone | Select | Device time zone — populated from Site selection |

<br>

---

## Form Fields

Defined in [`forms.json`](forms.json). Each field maps to a Task Sequence variable via its `mecm` node.

### ComputerName

```json
"ComputerName": {
    "type": "text",
    "label": "Computer Name",
    "placeholder": "WKS-CORP-0042",
    "hint": "Must follow naming convention: prefix-site-number",
    "validation": {
        "required": true,
        "pattern": "^[a-zA-Z][a-zA-Z0-9-]{0,14}$",
        "maxlength": 15
    },
    "mecm": {
        "enabled": true,
        "variable": "Prelude_ComputerName"
    }
}
```

Validation enforces the 15-character Windows hostname limit and the `prefix-site-number` naming convention. Add a `functions` entry to the `validation` node to enable a live MECM/AD availability check — see [Validation Functions](#validation-functions).

### AssignedUser

The `AssignedUser` field uses `mecm.valueProperty` to write the user's SMSID to the TS environment rather than their display name:

```json
"mecm": {
    "enabled": true,
    "variable": "Prelude_AssignedUser",
    "valueProperty": "SMSID"
}
```

Prelude looks up the submitted display value in `source/assigneduser.json` and writes the `SMSID` property of the matched entry.

### Site, ActiveDirectoryOU, TimeZone

Site drives the dependent `ActiveDirectoryOU` and `TimeZone` fields via a `change` event handler (`AutomateSiteData`). Selecting a site populates and enables both dependent selects from `source/site.json`.

<br>

---

## MECM Task Sequence Variables

These variables are set in the TS environment after the operator submits the form.

| TS Variable | Source Field | Notes |
|---|---|---|
| `Prelude_ComputerName` | ComputerName | Target device hostname |
| `Prelude_BuildType` | BuildType | Build classification |
| `Prelude_OperatingSystem` | OperatingSystem | Target OS image |
| `Prelude_AssignedUser` | AssignedUser | User's SMSID resolved from display name |
| `Prelude_Site` | Site | Selected site name |
| `Prelude_ActiveDirectoryOU` | ActiveDirectoryOU | Target OU path |
| `Prelude_TimeZone` | TimeZone | Device time zone |

<br>

---

## Custom Variables

Custom variables are set automatically before the form is shown — no operator input required. They are defined in the `mecm.customvariables` node of [`workflow.json`](workflow.json) and implemented in [`modules/mecm.psm1`](modules/mecm.psm1).

| TS Variable | Function | Description |
|---|---|---|
| `Prelude_DeviceType` | `Get-MECM_DeviceType` | Device form factor from WMI chassis type — `Desktop`, `Laptop`, `Virtual`, etc. |
| `Prelude_Device_Virtual` | `Get-MECM_DeviceIsVirtual` | `True` or `False` — whether the device is a virtual machine |

### Adding a Custom Variable

1. Add an entry to `customvariables` in the `mecm` node of `workflow.json`:
   ```json
   "Prelude_MyVariable": "Get-MECM_MyVariable"
   ```
2. Implement `Get-MECM_MyVariable` in `modules/mecm.psm1` following the existing function patterns. The function receives the variable name as `-VariableName` and is responsible for calling `Set-MECM_TSEnvironmentVariable`.

<br>

---

## Configuration

### `workflow.json`

Workflow metadata, folder paths, renderer window size, log output location, and debug flag. See [`docs/schema/workflow.schema.json`](../../docs/schema/workflow.schema.json) for the base schema reference.

#### `hooks` node

```json
"hooks": {
    "pre":  ["Invoke-Prelude_PreShow"],
    "post": ["Invoke-Prelude_PostSubmit"]
}
```

`Invoke-Prelude_PreShow` and `Invoke-Prelude_PostSubmit` are implemented in [`modules/mecm.psm1`](modules/mecm.psm1).

#### `mecm` node (domain extension)

```json
"mecm": {
    "configuration": {
        "tsinteractionwhendebugging": true
    },
    "customvariables": {
        "Prelude_DeviceType":     "Get-MECM_DeviceType",
        "Prelude_Device_Virtual": "Get-MECM_DeviceIsVirtual"
    }
}
```

| Property | Description |
|---|---|
| `mecm.configuration.tsinteractionwhendebugging` | When `true`, Prelude writes TS variables even when running outside a real Task Sequence (debug mode). Set to `false` to test the form UI without touching the TS environment |
| `mecm.customvariables` | Map of `"TS Variable Name": "Function Name"` entries — called during `Invoke-Prelude_PreShow` before the form is shown |

### `forms.json` — `mecm` field extension

The OSD workflow uses a `mecm` property on each form field to control how submitted values are written to the Task Sequence environment. This is a domain-specific extension processed by `Invoke-Prelude_PostSubmit` in `mecm.psm1` — it is not part of the framework schema.

| Property | Type | Description |
|---|---|---|
| `mecm.enabled` | boolean | When `false`, the field value is collected but not written to the TS environment |
| `mecm.variable` | string | The Task Sequence variable name to set. Example: `Prelude_ComputerName` |
| `mecm.valueProperty` | string | Optional. When set, the submitted display value is used as a key into the source JSON object and this named property of the matched entry is written instead — used when the display value and TS value differ (e.g. writing an SMSID instead of a display name) |

**Example field with `mecm` binding:**
```json
"ComputerName": {
    "type": "text",
    "label": "Computer Name",
    "placeholder": "WKS-CORP-0042",
    "validation": {
        "required": true,
        "pattern": "^[a-zA-Z][a-zA-Z0-9-]{0,14}$",
        "maxlength": 15
    },
    "mecm": {
        "enabled": true,
        "variable": "Prelude_ComputerName"
    }
}
```

### Validation Functions

To add domain-specific validation to a field (for example, checking that a computer name is not already in use in MECM):

1. Add the function name to the field's `validation.functions` array in `forms.json`:
   ```json
   "validation": {
       "required": true,
       "pattern": "^[a-zA-Z][a-zA-Z0-9-]{0,14}$",
       "maxlength": 15,
       "functions": ["Test-ComputerName_Available"]
   }
   ```
2. Create `modules/validations.psm1` and implement the function. It receives the submitted value as its first positional argument and must return a boolean:
   ```powershell
   function Test-ComputerName_Available {
       param([string]$Value)
       # Query MECM, AD, DNS, etc.
       return $true  # or $false
   }
   ```

The render module calls the function server-side when the field loses focus and again on submit. Submission is blocked if the function returns `$false`.

<br>

---

## PowerShell 7 in MECM / WinPE

WinPE does not include PowerShell 7 by default. Two common approaches to satisfy the requirement in a task sequence context:

### Option 1 — Download Package Content Step

Add a **Download Package Content** step before the Prelude step in the task sequence to stage PowerShell 7 to a local path, then invoke Prelude using that path.

1. Download the PowerShell 7 ZIP package (e.g., `PowerShell-7.x.x-win-x64.zip`) from the [official PowerShell GitHub Releases page](https://github.com/powershell/powershell/releases) and add it to an MECM package
2. Add a **Download Package Content** step before the Prelude step and note the download path variable it sets
3. Use `pwsh.exe` from the downloaded path when invoking `prelude.ps1`

> Reference: [Microsoft Docs — Download Package Content step](https://learn.microsoft.com/en-us/mem/configmgr/osd/understand/task-sequence-steps#BKMK_DownloadPackageContent)

### Option 2 — Inject PowerShell 7 into the WinPE Image

Add PowerShell 7 directly to the WinPE boot image so it is available without a staging step at runtime.

1. Download the PowerShell 7 ZIP package from the [official PowerShell GitHub Releases page](https://github.com/powershell/powershell/releases)
2. Mount the WinPE `.wim` file and extract the ZIP contents into the mounted image
3. Update the image in MECM and redistribute to distribution points

> Reference: [Microsoft Docs — Customize boot images](https://learn.microsoft.com/en-us/mem/configmgr/osd/get-started/customize-boot-images)

<br>

---

## Using Variables Downstream

All `Prelude_*` variables are available to every step that follows Prelude in the Task Sequence.

**Conditional step execution** — add a TS variable condition to any step or group:

| Goal | Condition |
|---|---|
| Run only for laptops | `Prelude_DeviceType` equals `Laptop` |
| Skip for virtual machines | `Prelude_Device_Virtual` equals `False` |
| Apply site-specific config | `Prelude_Site` equals `Cleveland` |
| Secure build steps only | `Prelude_BuildType` equals `Secure` |

**Inline variable references** — use `%VariableName%` in any step field that accepts TS variable syntax:

```
Apply Computer Name step  →  %Prelude_ComputerName%
Join Domain OU field      →  %Prelude_ActiveDirectoryOU%
Set Time Zone step        →  %Prelude_TimeZone%
```

**Set Dynamic Variables step** — use `Prelude_*` values as conditions to derive additional downstream variables without custom scripting.

<br>

---

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../../.prelude/branding/logos/prelude-mark-dark.svg">
  <img align="left" src="../../.prelude/branding/logos/prelude-wordmark-transparent.svg" height="32" alt="prelude">
</picture>
<div align="right">v1.0.0</div>
<br clear="both">
