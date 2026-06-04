#Requires -Version 7.0
<#
.SYNOPSIS
    Packages Prelude runtime artifacts into a versioned ZIP for distribution.

.PARAMETER WorkflowPath
    Path to a single workflow directory to include in the release package.
    Omit to bundle all non-template workflows.

.PARAMETER OutputPath
    Directory where the release ZIP is written. Defaults to .temp/ in the repo root.

.EXAMPLE
    .prelude/tools/Build-Release.ps1
    Packages all workflows (including templates) into Prelude-v1.0.0.zip.

.EXAMPLE
    .prelude/tools/Build-Release.ps1 -WorkflowPath workflows/Get-ChromiumPortable
    Packages only the Get-ChromiumPortable workflow into Prelude-v1.0.0-Get-ChromiumPortable.zip.
#>
[CmdletBinding(SupportsShouldProcess)]
param (
    [string]$WorkflowPath,
    [string]$OutputPath
)

Set-StrictMode -Version Latest
$ErrorActionPreference = 'Stop'

# ---------------------------------------------------------------------------
#  Resolve paths
# ---------------------------------------------------------------------------

$RepoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent

if (-not $OutputPath) {
    $OutputPath = Join-Path $RepoRoot '.temp'
}

# ---------------------------------------------------------------------------
#  Read version from prelude.ps1
# ---------------------------------------------------------------------------

$EntryPoint  = Join-Path $RepoRoot 'prelude.ps1'
$VersionLine = Select-String -Path $EntryPoint -Pattern '\$PreludeVersion\s*=\s*"([^"]+)"' |
    Select-Object -First 1

if (-not $VersionLine) {
    throw "Could not find `$PreludeVersion in $EntryPoint"
}

$Version = $VersionLine.Matches[0].Groups[1].Value
Write-Verbose "Version: $Version"

# ---------------------------------------------------------------------------
#  Resolve workflow directories to bundle
# ---------------------------------------------------------------------------

$WorkflowsRoot = Join-Path $RepoRoot 'workflows'

if ($WorkflowPath) {
    $WorkflowPath = (Resolve-Path -LiteralPath $WorkflowPath -ErrorAction Stop).Path
    if (-not (Test-Path $WorkflowPath -PathType Container)) {
        throw "WorkflowPath is not a directory: $WorkflowPath"
    }
    $WorkflowDirs = @($WorkflowPath)
} else {
    $WorkflowDirs = Get-ChildItem -Path $WorkflowsRoot -Directory |
        Select-Object -ExpandProperty FullName
}

if ($WorkflowDirs.Count -eq 0) {
    throw "No workflow directories found to bundle."
}

Write-Verbose "Bundling workflows: $($WorkflowDirs | ForEach-Object { Split-Path $_ -Leaf })"

# ---------------------------------------------------------------------------
#  Determine output file name
# ---------------------------------------------------------------------------

if ($WorkflowPath) {
    $WorkflowLabel = Split-Path $WorkflowPath -Leaf
    $ZipName       = "Prelude-v${Version}-${WorkflowLabel}.zip"
} else {
    $ZipName = "Prelude-v${Version}.zip"
}

$ZipPath = Join-Path $OutputPath $ZipName

# ---------------------------------------------------------------------------
#  Stage artifacts
# ---------------------------------------------------------------------------

$StagingDir = Join-Path $OutputPath 'staging'

if (Test-Path $StagingDir) {
    if ($PSCmdlet.ShouldProcess($StagingDir, 'Remove existing staging directory')) {
        Remove-Item -Path $StagingDir -Recurse -Force
    }
}

if ($PSCmdlet.ShouldProcess($StagingDir, 'Create staging directory')) {
    $null = New-Item -ItemType Directory -Path $StagingDir -Force
}

$RuntimeItems = @(
    'prelude.ps1',
    'modules',
    'ui',
    'bin',
    'LICENSE',
    'README.md'
)

foreach ($Item in $RuntimeItems) {
    $Source = Join-Path $RepoRoot $Item
    $Dest   = Join-Path $StagingDir $Item

    if (-not (Test-Path $Source)) {
        Write-Warning "Skipping missing artifact: $Item"
        continue
    }

    if ($PSCmdlet.ShouldProcess($Source, "Copy to staging")) {
        if (Test-Path $Source -PathType Container) {
            Copy-Item -Path $Source -Destination $Dest -Recurse -Force
        } else {
            Copy-Item -Path $Source -Destination $Dest -Force
        }
    }
}

$StagingWorkflowsDir = Join-Path $StagingDir 'workflows'
if ($PSCmdlet.ShouldProcess($StagingWorkflowsDir, 'Create workflows directory')) {
    $null = New-Item -ItemType Directory -Path $StagingWorkflowsDir -Force
}

foreach ($Dir in $WorkflowDirs) {
    $WorkflowName = Split-Path $Dir -Leaf
    $Dest         = Join-Path $StagingWorkflowsDir $WorkflowName

    if ($PSCmdlet.ShouldProcess($Dir, "Copy workflow to staging")) {
        Copy-Item -Path $Dir -Destination $Dest -Recurse -Force
    }
}

# ---------------------------------------------------------------------------
#  Compress
# ---------------------------------------------------------------------------

if (Test-Path $ZipPath) {
    if ($PSCmdlet.ShouldProcess($ZipPath, 'Remove existing ZIP')) {
        Remove-Item -Path $ZipPath -Force
    }
}

if ($PSCmdlet.ShouldProcess($ZipPath, 'Create release ZIP')) {
    Compress-Archive -Path (Join-Path $StagingDir '*') -DestinationPath $ZipPath
    Remove-Item -Path $StagingDir -Recurse -Force
}

if (-not $WhatIfPreference) {
    Write-Output "Release package: $ZipPath"
}
