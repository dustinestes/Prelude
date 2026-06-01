<br><br>
<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../.prelude/branding/icons/prelude-icon-dark.svg">
  <img align="right" src="../.prelude/branding/icons/prelude-icon-light.svg" height="40" alt="Prelude">
</picture>
<h1>Customization</h1>
<br clear="both">

How to brand a Prelude workflow for your organization — logo replacement, theme control, and color overrides.

<br>

---

## Overview

Branding is configured through the `branding` node in `workflow.json`. The node is optional — omit it entirely to keep the default Prelude appearance. All properties within `branding` are independently optional; set only what you need.

```json
"branding": {
    "logo":   "branding/logo.png",
    "theme":  "system",
    "colors": {
        "dark":  { "primary": "#0052cc", "accent": "#0073e6", "background": "#0a0a1a", "text": "#e8eaf6" },
        "light": { "primary": "#0052cc", "accent": "#0073e6", "background": "#f0f4ff", "text": "#1a1a2e" }
    }
}
```

<br>

---

## Logo

Replace the default Prelude text mark with your organization's logo.

### Requirements

| Property | Value |
|---|---|
| Format | PNG only |
| Recommended size | 120 × 32 px (1x) — or 240 × 64 px for high-DPI displays |
| Placement | Workflow-relative paths from the workflow root |

### Configuration

```json
"branding": {
    "logo": {
        "dark":  "assets/logo-dark.png",
        "light": "assets/logo-light.png"
    }
}
```

Provide separate files for each theme so the logo looks correct on dark and light backgrounds. Both keys are optional — any unset key falls back to the Prelude CSS text mark for that theme.

Place the PNG files at the paths you specify, relative to the workflow root directory. If a configured file is not found at runtime, Prelude logs a warning and falls back to the default text mark for that theme.

### Behavior

When a logo is configured, the `<img>` element replaces the CSS text mark in:
- The loading overlay (shown while the form initializes)
- The sidebar brand area (full layout)
- The compact header brand (minimal layout)

The framework selects the image that matches the active theme. When `theme` is `"system"`, the OS preference is read at page load to pick the correct logo.

> **Note:** The About panel always displays the Prelude mark. This is required by the license attribution condition and cannot be customized. See [LICENSE](../LICENSE).

<br>

---

## Theme

Control whether the UI follows the OS dark/light preference or is forced to one mode.

| Value | Behavior |
|---|---|
| `"system"` | Follows the OS `prefers-color-scheme` setting. This is the default. |
| `"dark"` | Forces dark mode regardless of OS preference. |
| `"light"` | Forces light mode regardless of OS preference. |

```json
"branding": {
    "theme": "dark"
}
```

Theme forcing works on Windows, macOS, and Linux. The framework detects the preference at page load — there is no runtime re-detection if the OS preference changes while the form is open.

<br>

---

## Colors

Override the four brand color slots per theme. All slots are optional — any unset slot falls back to the framework default for that theme.

### Color slots

| Slot | CSS variables driven | Purpose |
|---|---|---|
| `primary` | `--btn-bg`, `--btn-hover`, `--step-active-border` | Submit button, active step highlight |
| `accent` | `--accent-line`, `--border-input-focus` | Brand accent bar, input focus ring |
| `background` | `--bg-app`, `--bg-sidebar` | App and sidebar background |
| `text` | `--text-primary` | Field labels, step titles, form text |

### Format

All color values must be 3- or 6-digit hex strings.

```json
"branding": {
    "colors": {
        "dark":  { "primary": "#0052cc" },
        "light": { "primary": "#003d99" }
    }
}
```

Colors are applied per theme — set `dark` for when dark mode is active, `light` for when light mode is active. When `theme` is forced to `"dark"` or `"light"`, only the matching color block is applied.

### Interaction with theme forcing

When `theme` is `"dark"` or `"light"`, color overrides are injected with `!important` to ensure they take precedence over the OS-level media query. When `theme` is `"system"`, dark colors apply to `:root` and light colors are scoped to the `prefers-color-scheme: light` media query.

<br>

---

## License requirement

The Prelude license requires that the application menu, the About entry, and the About panel content remain present and unmodified in any deployment or redistribution. All other visual elements — including logo, colors, typography, and layout — may be freely customized.

See [LICENSE](../LICENSE) for the full attribution condition.

<br>

---

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="../.prelude/branding/logos/prelude-mark-dark.svg">
  <img align="left" src="../.prelude/branding/logos/prelude-mark-light.svg" height="32" alt="prelude">
</picture>
<div align="right">v1.0.0</div>
<br clear="both">
