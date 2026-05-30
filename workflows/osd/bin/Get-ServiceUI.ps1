#-------------------------------------------------------------------------------------------------------------#
#    Prelude - OSD - Bin - Get-ServiceUI
#-------------------------------------------------------------------------------------------------------------#
#
#    Description:  Downloads the Microsoft Deployment Toolkit (MDT) installer and silently extracts
#                  ServiceUI.exe into workflows/osd/bin/ without performing a full MDT installation.
#                  ServiceUI is required to present Prelude's GUI from a WinPE or SYSTEM-context
#                  task sequence. It cannot be redistributed — this script sources it at runtime
#                  from the official Microsoft download.
#    Version:      1.0.0
#    Author:       Dustin Estes
#    Created:      2026-05-30
#    Owner:        Dustin Estes | All rights reserved
#
#    Usage:
#      pwsh ./workflows/osd/bin/Get-ServiceUI.ps1
#      pwsh ./workflows/osd/bin/Get-ServiceUI.ps1 -Architecture x86
#      pwsh ./workflows/osd/bin/Get-ServiceUI.ps1 -MdtUrl "https://download.microsoft.com/..."
#      pwsh ./workflows/osd/bin/Get-ServiceUI.ps1 -Force
#
#    Notes:
#      Default URLs point to MDT build 8456 — the final supported release — hosted on Microsoft's
#      download servers. If the URLs become unavailable, override with -MdtUrl and provide a direct
#      link to the MicrosoftDeploymentToolkit_x64.msi or MicrosoftDeploymentToolkit_x86.msi file.
#
#-------------------------------------------------------------------------------------------------------------#

[CmdletBinding()]
Param(
    [ValidateSet("x64", "x86")]
    [string] $Architecture = "x64",

    [string] $MdtUrl,

    [switch] $Force
)

$ErrorActionPreference = "Stop"

if (-not $IsWindows) {
    Write-Error "ServiceUI is a Windows-only binary. This script must be run on Windows."
    Exit 1
}

# Resolve default URL based on architecture
if (-not $MdtUrl) {
    $MdtUrl = switch ($Architecture) {
        "x64" { "https://download.microsoft.com/download/0/7/b/07b3b260-f008-4b1c-8eaa-74bcc5c7d646/MicrosoftDeploymentToolkit_x64.msi" }
        "x86" { "https://download.microsoft.com/download/0/7/b/07b3b260-f008-4b1c-8eaa-74bcc5c7d646/MicrosoftDeploymentToolkit_x86.msi" }
    }
}

$OutputDir  = $PSScriptRoot
$OutputFile = Join-Path $OutputDir "ServiceUI_$Architecture.exe"

# Skip if already present and not forcing
if ((Test-Path $OutputFile) -and -not $Force) {
    Write-Verbose "ServiceUI_$Architecture.exe already present at: $OutputFile"
    Write-Verbose "Use -Force to re-extract."
    Exit 0
}

# Verify the URL resolves before committing to the download
Write-Verbose "Verifying download URL..."
try {
    $Response = Invoke-WebRequest -Uri $MdtUrl -Method Head -UseBasicParsing -ErrorAction Stop
    if ($Response.StatusCode -ne 200) {
        Write-Error "MDT download URL returned status $($Response.StatusCode): $MdtUrl"
        Exit 1
    }
}
catch {
    Write-Error "MDT download URL is not reachable: $MdtUrl`nVerify the URL or provide an alternate with -MdtUrl."
    Exit 1
}

Write-Verbose "Architecture: $Architecture"
Write-Verbose "URL:          $MdtUrl"
Write-Verbose "Output:       $OutputFile"

# Download MSI
$TempDir     = [IO.Path]::GetTempPath()
$MsiPath     = Join-Path $TempDir "prelude-mdt-$Architecture.msi"
$ExtractDir  = Join-Path $TempDir "prelude-mdt-extract-$Architecture"

Write-Verbose "Downloading MDT installer..."
Invoke-WebRequest -Uri $MdtUrl -OutFile $MsiPath -UseBasicParsing -ErrorAction Stop
Write-Verbose "Download complete"

# Extract MSI contents without installing
Write-Verbose "Extracting installer contents..."
if (Test-Path $ExtractDir) { Remove-Item $ExtractDir -Recurse -Force }
$MsiArgs = "/a `"$MsiPath`" /qb TARGETDIR=`"$ExtractDir`""
$Result  = Start-Process -FilePath "msiexec.exe" -ArgumentList $MsiArgs -Wait -PassThru -NoNewWindow
if ($Result.ExitCode -ne 0) {
    Write-Error "msiexec extraction failed with exit code $($Result.ExitCode)."
    Exit 1
}
Write-Verbose "Extraction complete"

# Locate ServiceUI within extracted contents
$SourceFile = Join-Path $ExtractDir "Microsoft Deployment Toolkit\Templates\Distribution\Tools\$Architecture\ServiceUI.exe"
if (-not (Test-Path $SourceFile)) {
    Write-Error "ServiceUI.exe not found at expected path after extraction: $SourceFile"
    Exit 1
}

# Copy to output directory
Write-Verbose "Copying ServiceUI_$Architecture.exe..."
Copy-Item -Path $SourceFile -Destination $OutputFile -Force

# Cleanup
Remove-Item $MsiPath    -Force -ErrorAction SilentlyContinue
Remove-Item $ExtractDir -Recurse -Force -ErrorAction SilentlyContinue

# Verify
if (Test-Path $OutputFile) {
    Write-Verbose "ServiceUI_$Architecture.exe installed: $OutputFile"
}
else {
    Write-Error "Binary not found after extraction: $OutputFile"
    Exit 1
}
