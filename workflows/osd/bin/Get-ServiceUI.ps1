#-------------------------------------------------------------------------------------------------------------#
#    Prelude - OSD - Bin - Get-ServiceUI
#-------------------------------------------------------------------------------------------------------------#
#
#    Description:  Extracts ServiceUI_x64.exe and ServiceUI_x86.exe from a local MDT installation
#                  into workflows/osd/bin/ for use by the OSD workflow in WinPE / SYSTEM context.
#    Version:      1.0.0
#    Author:       Dustin Estes
#    Created:      2026-05-30
#    Owner:        Dustin Estes | All rights reserved
#
#    Usage:
#      pwsh ./workflows/osd/bin/Get-ServiceUI.ps1
#      pwsh ./workflows/osd/bin/Get-ServiceUI.ps1 -MdtPath "D:\MDT"
#      pwsh ./workflows/osd/bin/Get-ServiceUI.ps1 -Force
#
#-------------------------------------------------------------------------------------------------------------#

[CmdletBinding()]
Param(
    [string] $MdtPath = "C:\Program Files\Microsoft Deployment Toolkit",
    [switch] $Force
)

$ErrorActionPreference = "Stop"

if (-not $IsWindows) {
    Write-Error "ServiceUI is a Windows-only binary. This script must be run on Windows."
    Exit 1
}

$OutputDir = $PSScriptRoot

$Sources = @(
    @{ Src = Join-Path $MdtPath "Templates\Distribution\Tools\x64\ServiceUI.exe"; Dest = Join-Path $OutputDir "ServiceUI_x64.exe" },
    @{ Src = Join-Path $MdtPath "Templates\Distribution\Tools\x86\ServiceUI.exe"; Dest = Join-Path $OutputDir "ServiceUI_x86.exe" }
)

# Skip if already present and not forcing
if (-not $Force) {
    $AllPresent = $Sources | ForEach-Object { Test-Path $_.Dest }
    if ($AllPresent -notcontains $false) {
        Write-Verbose "ServiceUI binaries already present in: $OutputDir"
        Write-Verbose "Use -Force to re-extract."
        Exit 0
    }
}

# Verify MDT path
if (-not (Test-Path $MdtPath)) {
    Write-Error "MDT installation not found at: $MdtPath`nInstall MDT or pass -MdtPath to specify the correct location."
    Exit 1
}

Write-Verbose "MDT path: $MdtPath"
Write-Verbose "Output:   $OutputDir"

foreach ($Entry in $Sources) {
    if (-not (Test-Path $Entry.Src)) {
        Write-Error "Expected ServiceUI binary not found: $($Entry.Src)`nVerify the MDT installation is complete."
        Exit 1
    }

    Write-Verbose "Copying: $($Entry.Src) -> $($Entry.Dest)"
    Copy-Item -Path $Entry.Src -Destination $Entry.Dest -Force
}

# Verify
foreach ($Entry in $Sources) {
    if (Test-Path $Entry.Dest) {
        Write-Verbose "Extracted: $($Entry.Dest)"
    }
    else {
        Write-Error "Binary not found after extraction: $($Entry.Dest)"
        Exit 1
    }
}
