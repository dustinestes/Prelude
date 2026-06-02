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

    # Apply verbose preference before any further output
    if ($Config.logging.verbose) { $VerbosePreference = 'Continue' }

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

    Write-Verbose "  Import Framework Modules"

    foreach ($File in (Get-ChildItem -Path (Join-Path $PSScriptRoot "modules") -Filter "*.psm1" -Recurse)) {
        try {
            Import-Module -Name $File.FullName -Force -ErrorAction Stop
            Write-Verbose "        $($File.Name): Success"
        }
        catch {
            Write-Error "        $($File.Name): Failed"
            Write-Error "            $($PSItem.Exception.Message)"
            throw
        }
    }

    Write-Prelude_Log "Framework modules loaded"
    Write-Verbose "  End: Import Framework Modules"
    Write-Verbose ""

#EndRegion Import Framework Modules


# ------------------------------------------------------------------------------------------------------------------------------------------
#  Start Logging
# ------------------------------------------------------------------------------------------------------------------------------------------
#Region

    Write-Verbose "  Start Logging"

    if ($Config.logging.enabled) {
        Start-Prelude_Logging -LogPath $Log_Path -Timestamp $Meta_Start_Formatted -Format $Config.logging.format_timestamp -EntryFormat $Config.logging.format_logentry
        $LoggingActive = $true
    }
    else {
        Write-Verbose "    - Status: Logging disabled (set logging.enabled = true in workflow.json to enable)"
    }

    Write-Verbose "  End: Start Logging"
    Write-Verbose ""

#EndRegion Start Logging


# ------------------------------------------------------------------------------------------------------------------------------------------
#  Import Workflow Modules
# ------------------------------------------------------------------------------------------------------------------------------------------
#Region

    Write-Verbose "  Import Workflow Modules"

    foreach ($File in (Get-ChildItem -Path $WorkflowPath -Filter "*.psm1" -Recurse | Where-Object { $_.Name -notlike "#*" })) {
        try {
            Import-Module -Name $File.FullName -Force -ErrorAction Stop
            Write-Verbose "    $($File.Name): Success"
        }
        catch {
            Write-Error "    $($File.Name): Failed"
            Write-Error "      $($PSItem.Exception.Message)"
            throw
        }
    }

    Write-Prelude_Log "Workflow modules loaded: $WorkflowPath"
    Write-Verbose "  End: Import Workflow Modules"
    Write-Verbose ""

#EndRegion Import Workflow Modules


# ------------------------------------------------------------------------------------------------------------------------------------------
#  Pre-Show Hooks
# ------------------------------------------------------------------------------------------------------------------------------------------
#Region

    Write-Verbose "  Pre-Show Hooks"

    if ($Config.hooks.pre) {
        foreach ($FunctionName in $Config.hooks.pre) {
            Write-Verbose "    - $FunctionName"
            if (Get-Command $FunctionName -ErrorAction SilentlyContinue) {
                try {
                    & $FunctionName -ErrorAction Stop
                    Write-Prelude_Log "Pre-show hook: $FunctionName — Complete"
                    Write-Verbose "        Status: Complete"
                }
                catch {
                    Write-Error "        Error: $($PSItem.Exception.Message)"
                    throw
                }
            }
            else {
                Write-Verbose "        Status: Function not found — skipped"
            }
        }
    }
    else {
        Write-Verbose "    - Status: No hooks defined"
    }

    Write-Verbose "  End: Pre-Show Hooks"
    Write-Verbose ""

#EndRegion Pre-Show Hooks


# ------------------------------------------------------------------------------------------------------------------------------------------
#  Show Configuration UI
# ------------------------------------------------------------------------------------------------------------------------------------------
#Region

    Write-Verbose "  Show Configuration UI"

    Write-Verbose "    - Launch Renderer"
    Write-Prelude_Log "Renderer: starting"
    Show-Prelude_Renderer -FormPath $Path_Form -Config $Config -PreludeVersion $PreludeVersion | Out-Null
    Write-Verbose "        Button Choice: $Return_ButtonChoice"
    Write-Verbose "    - Submitted Values"
    foreach ($Key in $Prelude_SubmittedValues.Keys) {
        Write-Verbose "        $Key : $($Prelude_SubmittedValues[$Key])"
    }

    Write-Verbose "  End: Show Configuration UI"
    Write-Verbose ""

#EndRegion Show Configuration UI


# ------------------------------------------------------------------------------------------------------------------------------------------
#  Post-Submit Hooks
# ------------------------------------------------------------------------------------------------------------------------------------------
#Region

    if ($Return_ButtonChoice -eq "Cancel") {
        $ExitCode = 2
        Write-Verbose "  Post-Submit Hooks: Skipped (user cancelled)"
        Write-Verbose ""
    }
    else {
        Write-Verbose "  Post-Submit Hooks"

        if ($Config.hooks.post) {
            foreach ($FunctionName in $Config.hooks.post) {
                Write-Verbose "    - $FunctionName"
                if (Get-Command $FunctionName -ErrorAction SilentlyContinue) {
                    try {
                        & $FunctionName -ErrorAction Stop
                        Write-Prelude_Log "Post-submit hook: $FunctionName — Complete"
                        Write-Verbose "        Status: Complete"
                    }
                    catch {
                        Write-Error "        Error: $($PSItem.Exception.Message)"
                        throw
                    }
                }
                else {
                    Write-Verbose "        Status: Function not found — skipped"
                }
            }
        }
        else {
            Write-Verbose "    - Status: No hooks defined"
        }

        Write-Verbose "  End: Post-Submit Hooks"
        Write-Verbose ""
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

    Write-Verbose "  Stop Logging"

    Write-Verbose ""
    if ($LoggingActive) {
        Stop-Prelude_Logging -Start $Meta_Start
    }

    Write-Verbose "  End: Stop Logging"

#EndRegion Stop Logging

    Exit $ExitCode

}
