param (
    # Path to the workflow directory to load. All initialize.json folder paths are
    # resolved relative to this value. Defaults to the script's own directory so a
    # standalone workflow package works without passing the parameter.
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

    # Load bootstrap config and initialize module
        $Config_Initialize          = Get-Content -Raw (Join-Path $WorkflowPath "configs\initialize.json") -ErrorAction Stop | ConvertFrom-Json
        Import-Module -Name (Join-Path $WorkflowPath $Config_Initialize.script.folders.modules "initialize.psm1") -Force

    # Script metadata
        $Script_Timestamp_Start     = Get-Prelude_TimeStamp
        $Script_Start_DateTimeObject= (Get-Date).ToUniversalTime()
        $Script_Start_DateUTC       = $Script_Start_DateTimeObject.ToString("yyyy-MM-dd")
        $Script_Start_TimeUTC       = $Script_Start_DateTimeObject.ToString("HH:mm:ssZ")
        $Script_Start_UnixEquinox   = (New-TimeSpan -Start (Get-Date "01/01/1970") -End $Script_Start_DateTimeObject).TotalSeconds

    # Paths — all resolved relative to $WorkflowPath
        $Path_Assets                = Join-Path $WorkflowPath $Config_Initialize.script.folders.assets
        $Path_Bin                   = Join-Path $WorkflowPath $Config_Initialize.script.folders.bin
        $Path_Configs               = Join-Path $WorkflowPath $Config_Initialize.script.folders.configs
        $Path_Forms                 = Join-Path $WorkflowPath $Config_Initialize.script.folders.forms
        $Path_Modules               = Join-Path $WorkflowPath $Config_Initialize.script.folders.modules
        $Path_Source                = Join-Path $WorkflowPath $Config_Initialize.script.folders.source
        $Path_UI                    = Join-Path $WorkflowPath $Config_Initialize.script.folders.ui
        $Path_Form                  = Join-Path $WorkflowPath $Config_Initialize.script.form

    # Logging
        $Log_Folder                 = $ExecutionContext.InvokeCommand.ExpandString($Config_Initialize.logging.path)
        $Log_Name                   = $ExecutionContext.InvokeCommand.ExpandString($Config_Initialize.logging.filename)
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
    Write-Host "    Purpose:   Presents the Prelude configuration interface to the operator"
    Write-Host "               during the Task Sequence."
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

    # PowerShell Modules
        Write-Host "    - PowerShell Modules"

        foreach ($File in (Get-ChildItem -Path $Path_Modules -Recurse | Where-Object { $_.Extension -eq ".psm1" -and $_.Name -notlike "#*" })) {
            try {
                Import-Module -Name (Join-Path $Path_Modules $File.Name) -Force -ErrorAction Stop
                Write-Host "        $($File.Name): Success"
            }
            catch {
                Write-Host "        $($File.Name): Failed to import module"
                Write-Host "            $($PSItem.Exception.Message)"
                Exit 1201
            }
        }

    # JSON Config Files
        Write-Host "    - JSON Config Files"

        foreach ($File in (Get-ChildItem -Path $Path_Configs -Recurse | Where-Object { $_.Extension -eq ".json" })) {
            try {
                $Variable_Name  = "Config_" + $File.BaseName
                $Variable_Value = Get-Content -Path (Join-Path $Path_Configs $File.Name) -Raw -ErrorAction Stop | ConvertFrom-Json -ErrorAction Stop
                New-Variable -Name $Variable_Name -Value $Variable_Value -Force -ErrorAction Stop
                Write-Host "        $($File.Name): Success"
                Write-Host "            Variable: $($Variable_Name)"
            }
            catch {
                Write-Host "        $($File.Name): Failed to import config"
                Write-Host "            $($PSItem.Exception.Message)"
                Exit 1202
            }
        }

    Write-Host "    - Section Complete"
    Write-Host ""

#EndRegion Import Content
<# --------------------------------------------------------------------------------------------------------------------------------------- #>


<# ------------------------------------------------------------------------------------------------------------------------------------------
    Initialize MECM Environment
---------------------------------------------------------------------------------------------------------------------------------------------
    Confirm the Task Sequence environment and prepare MECM COM objects.
------------------------------------------------------------------------------------------------------------------------------------------ #>
#Region

    Write-Host "  Initialize MECM Environment"

    # Confirm Task Sequence
        Write-Host "    - Confirm Task Sequence Environment"
        $MECM_TaskSequenceRunning = $false

        try {
            $MECM_TaskSequenceRunning = Confirm-MECM_InTaskSequence -ErrorAction Stop
            Write-Host "        Status: $(if ($MECM_TaskSequenceRunning) { 'Running' } else { 'Not Running' })"
        }
        catch {
            Write-Host "        Error: $($PSItem.Exception.Message)"
            Exit 1301
        }

    # Create TSEnvironment COM Object
        Write-Host "    - Create TSEnvironment COM Object"

        if ($MECM_TaskSequenceRunning) {
            try {
                $MECM_TSEnvironmentObject = New-MECM_TSEnvironmentObject -ErrorAction Stop
                Write-Host "        Status: Success"
            }
            catch {
                Write-Host "        Error: $($PSItem.Exception.Message)"
                Exit 1302
            }
        }
        else {
            Write-Host "        Status: Skipped — Task Sequence not running"
        }

    # Close TSProgressUI
        Write-Host "    - Close TSProgressUI Window"

        if ($MECM_TaskSequenceRunning) {
            try {
                Stop-MECM_TSProgressUI -ErrorAction Stop
                Write-Host "        Status: Success"
            }
            catch {
                Write-Host "        Error: $($PSItem.Exception.Message)"
                Exit 1303
            }
        }
        else {
            Write-Host "        Status: Skipped — Task Sequence not running"
        }

    # Set Custom Variables
        Write-Host "    - Set Custom Variables"

        if ($MECM_TaskSequenceRunning -or $Config_Initialize.debugging.enabled) {
            try {
                foreach ($Item in $Config_mecm.customvariables.psobject.Properties) {
                    Write-Host "        Variable: $($Item.Name)"
                    Write-Host "            Function: $($Item.Value)"
                    $Result = & $Item.Value -VariableName $Item.Name
                    Write-Host "            Value:  $($Result[0])"
                    Write-Host "            Status: $($Result[1])"
                }
            }
            catch {
                Write-Host "        Error: $($PSItem.Exception.Message)"
                Exit 1309
            }
        }
        else {
            Write-Host "        Status: Skipped — Task Sequence not running"
        }

    Write-Host "    - Section Complete"
    Write-Host ""

#EndRegion Initialize MECM Environment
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
    Configure MECM Environment
---------------------------------------------------------------------------------------------------------------------------------------------
    Write submitted form values to Task Sequence variables.
------------------------------------------------------------------------------------------------------------------------------------------ #>
#Region

    Write-Host "  Configure MECM Environment"

    Write-Host "    - Set Task Sequence Variables"
    try {
        Invoke-MECM_SetTaskSequenceVariables -ErrorAction Stop
    }
    catch {
        Write-Host "        Error: $($PSItem.Exception.Message)"
        Exit 1307
    }

    Write-Host "    - Section Complete"
    Write-Host ""

#EndRegion Configure MECM Environment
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
