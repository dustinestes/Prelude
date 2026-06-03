param (
    [string]$WorkflowPath = (Join-Path -Path $PWD -ChildPath "workflows" -AdditionalChildPath "_template-full")
)

# Exit code defaults to success; updated by the catch block on failure.
# Exit codes: 0 = success, 1 = framework error, 2 = user cancelled, 3 = workflow error
$ExitCode      = 0
# Tracks whether Start-Prelude_Logging completed so the finally block knows to call Stop-Prelude_Logging.
$LoggingActive = $false

try {

# ------------------------------------------------------------------------------------------------------------------------------------------
#  Initialize Script
# ------------------------------------------------------------------------------------------------------------------------------------------
#Region

    # Framework version - updated automatically on release via CI
    $PreludeVersion             = "0.0.0"

    # Metadata — captured before any I/O so the timestamp reflects true script start
    $Meta_Start                 = (Get-Date).ToUniversalTime()

    # Resolve WorkflowPath to an absolute path and expose globally so framework and workflow modules can reference it
    $WorkflowPath               = (Resolve-Path -LiteralPath $WorkflowPath -ErrorAction Stop).Path
    New-Variable -Name "WorkflowPath" -Value $WorkflowPath -Scope Global -Force

    # Load workflow config
    $Config                     = Get-Content -Raw (Join-Path $WorkflowPath "workflow.json") -ErrorAction Stop | ConvertFrom-Json

    # Format start timestamp now that the format string is available from config
    $Meta_Start_Formatted       = ($Meta_Start).ToString($Config.logging.format_timestamp)

    # Expand PowerShell expressions in config string properties so callers can use them as plain values.
    # format_logentry is intentionally excluded — its tokens ($Timestamp, $Severity, etc.) are deferred
    # and expanded per entry inside Write-Prelude_Log.
    $Config.logging.path        = $ExecutionContext.InvokeCommand.ExpandString($Config.logging.path)
    $Config.logging.filename    = $ExecutionContext.InvokeCommand.ExpandString($Config.logging.filename)

    # Paths
    $Path_Form                  = Join-Path $WorkflowPath "forms.json"
    if ($Config.logging.enabled) {
        $Log_Path               = Join-Path $Config.logging.path $Config.logging.filename
    }

#EndRegion Initialize Script


# ------------------------------------------------------------------------------------------------------------------------------------------
#  Import Framework Modules
# ------------------------------------------------------------------------------------------------------------------------------------------
#Region

    # log.psm1 is imported first — Write-Prelude_Log must exist before any instrumentation runs
    try {
        Import-Module -Name (Join-Path $PSScriptRoot "modules" "log.psm1") -Force -ErrorAction Stop
    }
    catch {
        Write-Error "        log.psm1: Failed"
        Write-Error "            $($PSItem.Exception.Message)"
        throw
    }

    # Enable console output route before any Write-Prelude_Log calls run
    if ($Config.logging.console_enabled) { Enable-Prelude_Console }

    Write-Prelude_Log "  Import Framework Modules" -Severity Debug

    foreach ($File in (Get-ChildItem -Path (Join-Path $PSScriptRoot "modules") -Filter "*.psm1" -Recurse | Where-Object { $_.Name -ne "log.psm1" })) {
        try {
            Import-Module -Name $File.FullName -Force -ErrorAction Stop
            Write-Prelude_Log "        $($File.Name): Success" -Severity Debug
        }
        catch {
            Write-Error "        $($File.Name): Failed"
            Write-Error "            $($PSItem.Exception.Message)"
            throw
        }
    }

    Write-Prelude_Log "Framework modules loaded"
    Write-Prelude_Log "  End: Import Framework Modules" -Severity Debug

#EndRegion Import Framework Modules


# ------------------------------------------------------------------------------------------------------------------------------------------
#  Start Logging
# ------------------------------------------------------------------------------------------------------------------------------------------
#Region

    Write-Prelude_Log "  Start Logging" -Severity Debug

    if ($Config.logging.enabled) {
        $FileLevel = if ($Config.logging.file_level) { $Config.logging.file_level } else { 'Info' }
        Start-Prelude_Logging -LogPath $Log_Path -Timestamp $Meta_Start_Formatted -Format $Config.logging.format_timestamp -EntryFormat $Config.logging.format_logentry -FileLevel $FileLevel
        $LoggingActive = $true
    }
    else {
        Write-Prelude_Log "    - Status: Logging disabled (set logging.enabled = true in workflow.json to enable)" -Severity Debug
    }

    Write-Prelude_Log "  End: Start Logging" -Severity Debug

#EndRegion Start Logging


# ------------------------------------------------------------------------------------------------------------------------------------------
#  Import Workflow Modules
# ------------------------------------------------------------------------------------------------------------------------------------------
#Region

    Write-Prelude_Log "  Import Workflow Modules" -Severity Debug

    foreach ($File in (Get-ChildItem -Path $WorkflowPath -Filter "*.psm1" -Recurse | Where-Object { $_.Name -notlike "#*" })) {
        try {
            Import-Module -Name $File.FullName -Force -ErrorAction Stop
            Write-Prelude_Log "    $($File.Name): Success" -Severity Debug
        }
        catch {
            Write-Error "    $($File.Name): Failed"
            Write-Error "      $($PSItem.Exception.Message)"
            throw
        }
    }

    Write-Prelude_Log "Workflow modules loaded: $WorkflowPath"
    Write-Prelude_Log "  End: Import Workflow Modules" -Severity Debug

#EndRegion Import Workflow Modules


# ------------------------------------------------------------------------------------------------------------------------------------------
#  Pre-Show Hooks
# ------------------------------------------------------------------------------------------------------------------------------------------
#Region

    Write-Prelude_Log "  Pre-Show Hooks" -Severity Debug

    if ($Config.hooks.pre) {
        foreach ($FunctionName in $Config.hooks.pre) {
            Write-Prelude_Log "    - $FunctionName" -Severity Debug
            if (Get-Command $FunctionName -ErrorAction SilentlyContinue) {
                try {
                    & $FunctionName -ErrorAction Stop
                    Write-Prelude_Log "Pre-show hook: $FunctionName — Complete"
                    Write-Prelude_Log "        Status: Complete" -Severity Debug
                }
                catch {
                    Write-Error "        Error: $($PSItem.Exception.Message)"
                    throw
                }
            }
            else {
                Write-Prelude_Log "        Status: Function not found — skipped" -Severity Debug
            }
        }
    }
    else {
        Write-Prelude_Log "    - Status: No hooks defined" -Severity Debug
    }

    Write-Prelude_Log "  End: Pre-Show Hooks" -Severity Debug

#EndRegion Pre-Show Hooks


# ------------------------------------------------------------------------------------------------------------------------------------------
#  Show Configuration UI
# ------------------------------------------------------------------------------------------------------------------------------------------
#Region

    Write-Prelude_Log "  Show Configuration UI" -Severity Debug

    Write-Prelude_Log "    - Launch Renderer" -Severity Debug
    Write-Prelude_Log "Renderer: starting"
    Show-Prelude_Renderer -FormPath $Path_Form -Config $Config -PreludeVersion $PreludeVersion | Out-Null
    Write-Prelude_Log "        Button Choice: $Return_ButtonChoice" -Severity Debug
    Write-Prelude_Log "    - Submitted Values" -Severity Debug
    foreach ($Key in $Prelude_SubmittedValues.Keys) {
        Write-Prelude_Log "        $Key : $($Prelude_SubmittedValues[$Key])" -Severity Debug
    }

    Write-Prelude_Log "  End: Show Configuration UI" -Severity Debug

#EndRegion Show Configuration UI


# ------------------------------------------------------------------------------------------------------------------------------------------
#  Post-Submit Hooks
# ------------------------------------------------------------------------------------------------------------------------------------------
#Region

    if ($Return_ButtonChoice -eq "Cancel") {
        $ExitCode = 2
        Write-Prelude_Log "  Post-Submit Hooks: Skipped (user cancelled)" -Severity Debug
    }
    else {
        Write-Prelude_Log "  Post-Submit Hooks" -Severity Debug

        if ($Config.hooks.post) {
            foreach ($FunctionName in $Config.hooks.post) {
                Write-Prelude_Log "    - $FunctionName" -Severity Debug
                if (Get-Command $FunctionName -ErrorAction SilentlyContinue) {
                    try {
                        & $FunctionName -ErrorAction Stop
                        Write-Prelude_Log "Post-submit hook: $FunctionName — Complete"
                        Write-Prelude_Log "        Status: Complete" -Severity Debug
                    }
                    catch {
                        Write-Error "        Error: $($PSItem.Exception.Message)"
                        throw
                    }
                }
                else {
                    Write-Prelude_Log "        Status: Function not found — skipped" -Severity Debug
                }
            }
        }
        else {
            Write-Prelude_Log "    - Status: No hooks defined" -Severity Debug
        }

        Write-Prelude_Log "  End: Post-Submit Hooks" -Severity Debug
    }

#EndRegion Post-Submit Hooks

}
catch {
    # Workflow authors signal exit code 3 by using -ErrorId "Prelude.WorkflowError" when throwing.
    # All other exceptions are framework errors (exit code 1).
    if ($PSItem.FullyQualifiedErrorId -like "Prelude.WorkflowError*") {
        $ExitCode = 3
    }
    else {
        $ExitCode = 1
    }
}
finally {

# ------------------------------------------------------------------------------------------------------------------------------------------
#  Stop Logging
# ------------------------------------------------------------------------------------------------------------------------------------------
#Region

    Write-Prelude_Log "  Stop Logging" -Severity Debug

    if ($LoggingActive) {
        Stop-Prelude_Logging -Start $Meta_Start
    }

    Write-Prelude_Log "  End: Stop Logging" -Severity Debug

#EndRegion Stop Logging

    Exit $ExitCode

}
