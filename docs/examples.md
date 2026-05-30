<br><br>
<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../.prelude/branding/icons/prelude-icon-dark.svg">
  <img align="right" src="../.prelude/branding/icons/prelude-icon-light.svg" height="30" alt="prelude">
</picture>
<h1>Examples</h1>
<br clear="both">

Real-world scenarios showing how Prelude's pre/present/post hook model maps to different automation use cases.

<br>

## Contents

- [Contents](#contents)
- [Server Administration Toolkit](#server-administration-toolkit)
- [Device Deployment Configuration](#device-deployment-configuration)
- [Maintenance Window Manager](#maintenance-window-manager)
- [Application Deployment Configuration](#application-deployment-configuration)
- [Survey / Data Collection](#survey--data-collection)

<br>

---

## Server Administration Toolkit

Present a system administrator with a menu of scripts or configuration profiles to apply — turning one-off admin tasks into a repeatable, audited interface. The pre hook enumerates what is available and gathers current system state; the operator selects their target scripts or configs; the post hook executes the selections and logs the session.

| Hook | What It Does |
|---|---|
| **Pre** | Enumerates available scripts and gathers current system state |
| **Present** | Admin selects target scripts or configurations from a list |
| **Post** | Executes selected scripts and logs the session |

---

## Device Deployment Configuration

Collect device configuration data at the start of an automated deployment workflow — computer name, site, role, assigned user — before any installation steps run. Dependent field events keep the form coherent as the operator makes selections.

| Hook | What It Does |
|---|---|
| **Pre** | Pre-populates dropdown sources from directory or inventory data |
| **Present** | Operator fills in device configuration; dependent fields auto-populate from parent selections |
| **Post** | Passes collected values to the deployment pipeline |

---

## Maintenance Window Manager

Allow an administrator or technician to view and update a device's maintenance window in a configuration management system — without touching the management console directly.

| Hook | What It Does |
|---|---|
| **Pre** | Reads the current maintenance window and fetches available window options |
| **Present** | Displays the current window and lets the user select a replacement |
| **Post** | Updates the maintenance window record in the configuration management tool |

---

## Application Deployment Configuration

Drive a parameterized application installer through a form — letting the operator select options that are assembled into a custom install command at submit time.

| Hook | What It Does |
|---|---|
| **Pre** | Pre-populates defaults from a config file or previous install record |
| **Present** | Operator configures install options (features, paths, license keys, etc.) |
| **Post** | Assembles the command from field values and launches or stages the installer |

---

## Survey / Data Collection

Present users with a form, collect answers alongside device and user metadata, and submit the results to an API or data store — with a guard against duplicate submissions.

| Hook | What It Does |
|---|---|
| **Pre** | Checks the data source to determine if this user or device has already submitted |
| **Present** | Displays the survey or data collection form |
| **Post** | Submits collected data and metadata to the configured endpoint or database |

<br>

---

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../.prelude/branding/logos/prelude-mark-dark.svg">
  <img align="left" src="../.prelude/branding/logos/prelude-wordmark-transparent.svg" height="32" alt="prelude">
</picture>
<div align="right">v1.0.0</div>
<br clear="both">