param (
    # Path to the workflow directory to load.
    [string]$WorkflowPath = $PSScriptRoot
)

Clear-Host


<# ------------------------------------------------------------------------------------------------------------------------------------------
    Initialize Script
---------------------------------------------------------------------------------------------------------------------------------------------
    Load the initial config, modules, and logging infrastructure.
------------------------------------------------------------------------------------------------------------------------------------------ #>
#Region

    # Resolve WorkflowPath to an absolute path
        $WorkflowPath               = (Resolve-Path -LiteralPath $WorkflowPath -ErrorAction Stop).Path

    # Load workflow config
        $Config                     = Get-Content -Raw (Join-Path $WorkflowPath "config.json") -ErrorAction Stop | ConvertFrom-Json

    # Script metadata
        $Script_Timestamp_Start     = (Get-Date).ToUniversalTime().ToString("yyyy-MM-dd_HHmmssZ")
        $Script_Start_DateTimeObject= (Get-Date).ToUniversalTime()
        $Script_Start_DateUTC       = $Script_Start_DateTimeObject.ToString("yyyy-MM-dd")
        $Script_Start_TimeUTC       = $Script_Start_DateTimeObject.ToString("HH:mm:ssZ")
        $Script_Start_UnixEquinox   = (New-TimeSpan -Start (Get-Date "01/01/1970") -End $Script_Start_DateTimeObject).TotalSeconds

    # Paths — all resolved relative to $WorkflowPath
        $Path_Assets                = Join-Path $WorkflowPath $Config.script.folders.assets
        $Path_Bin                   = Join-Path $WorkflowPath $Config.script.folders.bin
        $Path_Modules               = Join-Path $WorkflowPath $Config.script.folders.modules
        $Path_Source                = Join-Path $WorkflowPath $Config.script.folders.source
        $Path_UI                    = Join-Path $WorkflowPath $Config.script.folders.ui
        $Path_Form                  = Join-Path $WorkflowPath $Config.script.form

    # Logging
        $Log_Folder                 = $ExecutionContext.InvokeCommand.ExpandString($Config.logging.path)
        $Log_Name                   = $ExecutionContext.InvokeCommand.ExpandString($Config.logging.filename)
        $Log_Path                   = Join-Path $Log_Folder $Log_Name

#EndRegion Initialize Script
<# --------------------------------------------------------------------------------------------------------------------------------------- #>


<# ------------------------------------------------------------------------------------------------------------------------------------------
    Initialize Logging
---------------------------------------------------------------------------------------------------------------------------------------------
    Start transcript logging to disk.
------------------------------------------------------------------------------------------------------------------------------------------ #>
#Region

    Write-Host "  Initialize Logging"

    Write-Host "    - Set Variables"
    Write-Host "        Folder: $Log_Folder"
    Write-Host "        Name:   $Log_Name"
    Write-Host "        Path:   $Log_Path"

    Write-Host "    - Create Log Directory: " -NoNewline
    try {
        New-Item -ItemType Directory -Path $Log_Folder -Force -ErrorAction Stop | Out-Null
        Write-Host "Success" -ForegroundColor Green
    }
    catch {
        Write-Host "Failure" -ForegroundColor Red
        Write-Host "        $($PSItem.Exception.Message)"
        Exit 1101
    }

    Write-Host "    - Start Transcript: " -NoNewline
    try {
        Start-Transcript -Path $Log_Path -Append -Force -ErrorAction Stop | Out-Null
        Write-Host "Success" -ForegroundColor Green
    }
    catch {
        Write-Host "Failure" -ForegroundColor Red
        Write-Host "        $($PSItem.Exception.Message)"
        Exit 1101
    }

    Write-Host "  End: Initialize Logging"
    Write-Host ""

    Write-Host "------------------------------------------------------------------------------"
    Write-Host "  Prelude"
    Write-Host "------------------------------------------------------------------------------"
    Write-Host "    Author:    Dustin Estes"
    Write-Host "    Date:      2015-02-12"
    Write-Host "    Copyright: Dustin Estes | All rights reserved"
    Write-Host "    Purpose:   Presents the Prelude interface to the operator."
    Write-Host "------------------------------------------------------------------------------"
    Write-Host ""
    Write-Host "    Note: All times are in UTC"
    Write-Host ""
    Write-Host "    Start Date:        $Script_Start_DateUTC"
    Write-Host "    Start Time:        $Script_Start_TimeUTC"
    Write-Host "    Start Time (Unix): $Script_Start_UnixEquinox"
    Write-Host ""
    Write-Host "------------------------------------------------------------------------------"
    Write-Host ""

#EndRegion Initialize Logging
<# --------------------------------------------------------------------------------------------------------------------------------------- #>


<# ------------------------------------------------------------------------------------------------------------------------------------------
    Import Content
---------------------------------------------------------------------------------------------------------------------------------------------
    Import all PowerShell modules and JSON config files.
------------------------------------------------------------------------------------------------------------------------------------------ #>
#Region

    Write-Host "  Import Content"

    # Framework Modules
        Write-Host "    - Framework Modules"

        foreach ($File in (Get-ChildItem -Path "$PSScriptRoot\modules" -Filter "*.psm1" -Recurse | Where-Object { $_.Name -notlike "#*" })) {
            try {
                Import-Module -Name $File.FullName -Force -ErrorAction Stop
                Write-Host "        $($File.Name): Success"
            }
            catch {
                Write-Host "        $($File.Name): Failed"
                Write-Host "            $($PSItem.Exception.Message)"
                Exit 1201
            }
        }

    # Workflow Modules
        Write-Host "    - Workflow Modules"

        foreach ($File in (Get-ChildItem -Path $Path_Modules -Filter "*.psm1" -Recurse | Where-Object { $_.Name -notlike "#*" })) {
            try {
                Import-Module -Name $File.FullName -Force -ErrorAction Stop
                Write-Host "        $($File.Name): Success"
            }
            catch {
                Write-Host "        $($File.Name): Failed"
                Write-Host "            $($PSItem.Exception.Message)"
                Exit 1202
            }
        }

    Write-Host "    - Section Complete"
    Write-Host ""

#EndRegion Import Content
<# --------------------------------------------------------------------------------------------------------------------------------------- #>


<# ------------------------------------------------------------------------------------------------------------------------------------------
    Pre-Show Hooks
---------------------------------------------------------------------------------------------------------------------------------------------
    Run workflow-defined setup before the form is shown.
------------------------------------------------------------------------------------------------------------------------------------------ #>
#Region

    Write-Host "  Pre-Show Hooks"

    if ($Config.hooks.pre) {
        foreach ($FunctionName in $Config.hooks.pre) {
            Write-Host "    - $FunctionName"
            if (Get-Command $FunctionName -ErrorAction SilentlyContinue) {
                try {
                    & $FunctionName -ErrorAction Stop
                    Write-Host "        Status: Complete"
                }
                catch {
                    Write-Host "        Error: $($PSItem.Exception.Message)"
                    Exit 1401
                }
            }
            else {
                Write-Host "        Status: Function not found — skipped"
            }
        }
    }
    else {
        Write-Host "    - Status: No hooks defined"
    }

    Write-Host "    - Section Complete"
    Write-Host ""

#EndRegion Pre-Show Hooks
<# --------------------------------------------------------------------------------------------------------------------------------------- #>


<# ------------------------------------------------------------------------------------------------------------------------------------------
    Show Configuration UI
---------------------------------------------------------------------------------------------------------------------------------------------
    Launch the renderer, serve the form, and wait for the user to submit or cancel.
------------------------------------------------------------------------------------------------------------------------------------------ #>
#Region

    Write-Host "  Show Configuration UI"

    Write-Host "    - Launch Renderer"

    Show-Prelude_Renderer -FormPath $Path_Form | Out-Null

    Write-Host "        Button Choice: $Return_ButtonChoice"

    Write-Host "    - Submitted Values"
    foreach ($Key in $Prelude_SubmittedValues.Keys) {
        Write-Host "        $Key : $($Prelude_SubmittedValues[$Key])"
    }

    Write-Host "    - Section Complete"
    Write-Host ""

#EndRegion Show Configuration UI
<# --------------------------------------------------------------------------------------------------------------------------------------- #>


<# ------------------------------------------------------------------------------------------------------------------------------------------
    Post-Submit Hooks
---------------------------------------------------------------------------------------------------------------------------------------------
    Run workflow-defined actions after the operator submits the form.
------------------------------------------------------------------------------------------------------------------------------------------ #>
#Region

    Write-Host "  Post-Submit Hooks"

    if ($Config.hooks.post) {
        foreach ($FunctionName in $Config.hooks.post) {
            Write-Host "    - $FunctionName"
            if (Get-Command $FunctionName -ErrorAction SilentlyContinue) {
                try {
                    & $FunctionName -ErrorAction Stop
                    Write-Host "        Status: Complete"
                }
                catch {
                    Write-Host "        Error: $($PSItem.Exception.Message)"
                    Exit 1402
                }
            }
            else {
                Write-Host "        Status: Function not found — skipped"
            }
        }
    }
    else {
        Write-Host "    - Status: No hooks defined"
    }

    Write-Host "    - Section Complete"
    Write-Host ""

#EndRegion Post-Submit Hooks
<# --------------------------------------------------------------------------------------------------------------------------------------- #>


<# ------------------------------------------------------------------------------------------------------------------------------------------
    Output Log Footer
------------------------------------------------------------------------------------------------------------------------------------------ #>
#Region

    $Script_Stop_DateTimeObject = (Get-Date).ToUniversalTime()
    $Script_Stop_DateUTC        = $Script_Stop_DateTimeObject.ToString("yyyy-MM-dd")
    $Script_Stop_TimeUTC        = $Script_Stop_DateTimeObject.ToString("HH:mm:ssZ")
    $Script_Stop_UnixEquinox    = (New-TimeSpan -Start (Get-Date "01/01/1970") -End $Script_Stop_DateTimeObject).TotalSeconds
    $Script_Execution_Duration  = New-TimeSpan -Start $Script_Start_DateTimeObject -End $Script_Stop_DateTimeObject

    Write-Host "------------------------------------------------------------------------------"
    Write-Host "    Stop Date:        $Script_Stop_DateUTC"
    Write-Host "    Stop Time:        $Script_Stop_TimeUTC"
    Write-Host "    Stop Time (Unix): $Script_Stop_UnixEquinox"
    Write-Host "    Duration:         $($Script_Execution_Duration.Days)d $($Script_Execution_Duration.Hours)h $($Script_Execution_Duration.Minutes)m $($Script_Execution_Duration.Seconds)s $($Script_Execution_Duration.Milliseconds)ms"
    Write-Host "------------------------------------------------------------------------------"
    Write-Host "  End Script"
    Write-Host "------------------------------------------------------------------------------"
    Write-Host ""

    Stop-Transcript

    Exit 0

#EndRegion Output Log Footer
<# --------------------------------------------------------------------------------------------------------------------------------------- #>
