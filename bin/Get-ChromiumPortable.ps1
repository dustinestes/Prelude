#-------------------------------------------------------------------------------------------------------------#
#    Prelude - Bin - Get-ChromiumPortable
#-------------------------------------------------------------------------------------------------------------#
#
#    Description:  Downloads Chrome for Testing (stable) into bin/chromium/ for use by the Prelude render module.
#    Version:      1.0.0
#    Author:       Dustin Estes
#    Created:      2026-05-26
#    Owner:        Dustin Estes | All rights reserved
#
#    Usage:
#      pwsh ./bin/Get-ChromiumPortable.ps1
#      pwsh ./bin/Get-ChromiumPortable.ps1 -Channel Beta
#      pwsh ./bin/Get-ChromiumPortable.ps1 -Force
#
#-------------------------------------------------------------------------------------------------------------#

[CmdletBinding()]
Param(
    [ValidateSet("Stable","Beta","Dev","Canary")]
    [string] $Channel = "Stable",
    [switch] $Force
)

$ErrorActionPreference = "Stop"

$OutputDir = Join-Path $PSScriptRoot "chromium"

# Detect platform
if ($IsWindows -or $PSVersionTable.PSVersion.Major -le 5) {
    $Platform   = "win64"
    $BinaryName = "chrome.exe"
    $ZipFolder  = "chrome-win64"
}
elseif ($IsLinux) {
    $Platform   = "linux64"
    $BinaryName = "chrome"
    $ZipFolder  = "chrome-linux64"
}
elseif ($IsMacOS) {
    $Platform   = "mac-x64"
    $BinaryName = "Google Chrome for Testing.app/Contents/MacOS/Google Chrome for Testing"
    $ZipFolder  = "chrome-mac-x64"
}
else {
    Write-Error "Unsupported platform"
    Exit 1
}

$BinaryPath = Join-Path $OutputDir $BinaryName

# Skip if already present and not forcing
if ((Test-Path $BinaryPath) -and -not $Force) {
    Write-Verbose "Chromium already present at: $BinaryPath"
    Write-Verbose "Use -Force to re-download."
    Exit 0
}

Write-Verbose "Fetching Chrome for Testing versions..."

$VersionsUrl = "https://googlechromelabs.github.io/chrome-for-testing/last-known-good-versions-with-downloads.json"
$VersionData = Invoke-RestMethod -Uri $VersionsUrl -ErrorAction Stop

$ChannelData = $VersionData.channels.$Channel
if (-not $ChannelData) {
    Write-Error "Channel '$Channel' not found in version data."
    Exit 1
}

$Version  = $ChannelData.version
$Download = $ChannelData.downloads.chrome | Where-Object { $_.platform -eq $Platform } | Select-Object -First 1

if (-not $Download) {
    Write-Error "No download found for platform '$Platform' in channel '$Channel'."
    Exit 1
}

Write-Verbose "Channel:  $Channel"
Write-Verbose "Version:  $Version"
Write-Verbose "Platform: $Platform"
Write-Verbose "URL:      $($Download.url)"

# Download zip
$TempDir = [IO.Path]::GetTempPath()
$ZipPath     = Join-Path $TempDir "prelude-chromium-$Version.zip"
$ExtractTemp = Join-Path $TempDir "prelude-chromium-extract"

Write-Verbose "Downloading..."
Invoke-WebRequest -Uri $Download.url -OutFile $ZipPath -ErrorAction Stop
Write-Verbose "Download complete"

# Extract
Write-Verbose "Extracting..."
if (Test-Path $ExtractTemp) { Remove-Item $ExtractTemp -Recurse -Force }
Expand-Archive -Path $ZipPath -DestinationPath $ExtractTemp -Force
Write-Verbose "Extraction complete"

# Move contents of chrome-{platform}/ into bin/chromium/
$SourceDir = Join-Path $ExtractTemp $ZipFolder
if (-not (Test-Path $SourceDir)) {
    Write-Error "Expected folder '$ZipFolder' not found in extracted archive."
    Exit 1
}

if (Test-Path $OutputDir) { Remove-Item $OutputDir -Recurse -Force }
New-Item -ItemType Directory -Path $OutputDir | Out-Null
Get-ChildItem -Path $SourceDir | ForEach-Object { Move-Item $_.FullName $OutputDir }

# Cleanup
Remove-Item $ZipPath    -Force -ErrorAction SilentlyContinue
Remove-Item $ExtractTemp -Recurse -Force -ErrorAction SilentlyContinue

# Verify
if (Test-Path $BinaryPath) {
    Write-Verbose "Chromium installed: $BinaryPath"
    if ($IsLinux -or $IsMacOS) {
        chmod +x $BinaryPath
        Write-Verbose "Permissions set: +x"
    }
}
else {
    Write-Error "Binary not found after extraction: $BinaryPath"
    Exit 1
}
