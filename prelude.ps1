param (
    [string]$WorkflowPath = (Join-Path -Path $PWD -ChildPath "workflows" -AdditionalChildPath "_template-full")
)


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
            Write-Verbose "        $($File.Name): Failed"
            Write-Verbose "            $($PSItem.Exception.Message)"
            Exit 1201
        }
    }

    Write-Verbose "    - Section Complete"
    Write-Verbose ""

#EndRegion Import Framework Modules


# ------------------------------------------------------------------------------------------------------------------------------------------
#  Start Logging
# ------------------------------------------------------------------------------------------------------------------------------------------
#Region

    Write-Verbose "  Start Logging"

    if ($Config.logging.enabled) {
        Start-Prelude_Logging -LogPath $Log_Path -Timestamp $Meta_Start_Formatted -Format $Config.logging.format_timestamp -EntryFormat $Config.logging.format_logentry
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
            Write-Verbose "    $($File.Name): Failed"
            Write-Verbose "      $($PSItem.Exception.Message)"
            Exit 1202
        }
    }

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
                    Write-Verbose "        Status: Complete"
                }
                catch {
                    Write-Verbose "        Error: $($PSItem.Exception.Message)"
                    Exit 1401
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

    Write-Verbose "    - Section Complete"
    Write-Verbose ""

#EndRegion Pre-Show Hooks


# ------------------------------------------------------------------------------------------------------------------------------------------
#  Show Configuration UI
# ------------------------------------------------------------------------------------------------------------------------------------------
#Region

    Write-Verbose "  Show Configuration UI"

    Write-Verbose "    - Launch Renderer"
    Show-Prelude_Renderer -FormPath $Path_Form -Config $Config -PreludeVersion $PreludeVersion | Out-Null
    Write-Verbose "        Button Choice: $Return_ButtonChoice"
    Write-Verbose "    - Submitted Values"
    foreach ($Key in $Prelude_SubmittedValues.Keys) {
        Write-Verbose "        $Key : $($Prelude_SubmittedValues[$Key])"
    }

    Write-Verbose "    - Section Complete"
    Write-Verbose ""

#EndRegion Show Configuration UI


# ------------------------------------------------------------------------------------------------------------------------------------------
#  Post-Submit Hooks
# ------------------------------------------------------------------------------------------------------------------------------------------
#Region

    Write-Verbose "  Post-Submit Hooks"

    if ($Config.hooks.post) {
        foreach ($FunctionName in $Config.hooks.post) {
            Write-Verbose "    - $FunctionName"
            if (Get-Command $FunctionName -ErrorAction SilentlyContinue) {
                try {
                    & $FunctionName -ErrorAction Stop
                    Write-Verbose "        Status: Complete"
                }
                catch {
                    Write-Verbose "        Error: $($PSItem.Exception.Message)"
                    Exit 1402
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

    Write-Verbose "    - Section Complete"
    Write-Verbose ""

#EndRegion Post-Submit Hooks


# ------------------------------------------------------------------------------------------------------------------------------------------
#  Stop Logging
# ------------------------------------------------------------------------------------------------------------------------------------------
#Region

    Write-Verbose "  Stop Logging"

    Write-Verbose ""
    if ($Config.logging.enabled) {
        Stop-Prelude_Logging -Start $Meta_Start
    }

    Write-Verbose "  End: Stop Logging"

    Exit 0

#EndRegion Output Log Footer
