[CmdletBinding()]
param (
    # Path to the workflow directory to load.
    [string]$WorkflowPath = (Join-Path -Path $PWD -ChildPath "workflows" -AdditionalChildPath "_template"),
    # Enables file logging to the path defined in config.json → logging.
    [switch]$Log
)


# ------------------------------------------------------------------------------------------------------------------------------------------
#  Initialize Script
# ------------------------------------------------------------------------------------------------------------------------------------------
#Region

    # Resolve WorkflowPath to an absolute path
    $WorkflowPath               = (Resolve-Path -LiteralPath $WorkflowPath -ErrorAction Stop).Path

    # Load workflow config
    $Config                     = Get-Content -Raw (Join-Path $WorkflowPath "config.json") -ErrorAction Stop | ConvertFrom-Json

    # Metadata
    $Meta_Start                 = (Get-Date).ToUniversalTime()
    $Meta_Start_Formatted       = ($Meta_Start).ToString($Config.logging.format_timestamp)

    # Logging
    if ($Log) {
        $Log_Folder                 = $ExecutionContext.InvokeCommand.ExpandString($Config.logging.path)
        $Log_Name                   = $ExecutionContext.InvokeCommand.ExpandString($Config.logging.filename)
        $Log_Path                   = Join-Path $Log_Folder $Log_Name
    }

    # Paths
    # $Path_Bin                   = Join-Path $WorkflowPath $Config.script.folders.bin
    # $Path_Modules               = Join-Path $WorkflowPath $Config.script.folders.modules
    # $Path_Source                = Join-Path $WorkflowPath $Config.script.folders.source
    # $Path_UI                    = Join-Path $WorkflowPath $Config.script.folders.ui
    $Path_Form                  = Join-Path $WorkflowPath $Config.script.form

#EndRegion Initialize Script


# ------------------------------------------------------------------------------------------------------------------------------------------
#  Import Framework Modules
# ------------------------------------------------------------------------------------------------------------------------------------------
#Region

    Write-Verbose "  Import Framework Modules"

    foreach ($File in (Get-ChildItem -Path "$PSScriptRoot\modules" -Filter "*.psm1" -Recurse)) {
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

    if ($Log) {
        Start-Prelude_Logging -LogPath $Log_Path -Timestamp $Meta_Start_Formatted -Format $Config.logging.format_timestamp -EntryFormat $Config.logging.format_logentry
    }
    else {
        Write-Verbose "    - Status: Logging disabled (pass -Log to enable)"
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


# # ------------------------------------------------------------------------------------------------------------------------------------------
# #  Pre-Show Hooks
# # ------------------------------------------------------------------------------------------------------------------------------------------
# #Region

#     Write-Verbose "  Pre-Show Hooks"

#     if ($Config.hooks.pre) {
#         foreach ($FunctionName in $Config.hooks.pre) {
#             Write-Verbose "    - $FunctionName"
#             if (Get-Command $FunctionName -ErrorAction SilentlyContinue) {
#                 try {
#                     & $FunctionName -ErrorAction Stop
#                     Write-Verbose "        Status: Complete"
#                 }
#                 catch {
#                     Write-Verbose "        Error: $($PSItem.Exception.Message)"
#                     Exit 1401
#                 }
#             }
#             else {
#                 Write-Verbose "        Status: Function not found — skipped"
#             }
#         }
#     }
#     else {
#         Write-Verbose "    - Status: No hooks defined"
#     }

#     Write-Verbose "    - Section Complete"
#     Write-Verbose ""

# #EndRegion Pre-Show Hooks


# # ------------------------------------------------------------------------------------------------------------------------------------------
# #  Show Configuration UI
# # ------------------------------------------------------------------------------------------------------------------------------------------
# #Region

#     Write-Verbose "  Show Configuration UI"

#     Write-Verbose "    - Launch Renderer"
#     Show-Prelude_Renderer -FormPath $Path_Form | Out-Null
#     Write-Verbose "        Button Choice: $Return_ButtonChoice"
#     Write-Verbose "    - Submitted Values"
#     foreach ($Key in $Prelude_SubmittedValues.Keys) {
#         Write-Verbose "        $Key : $($Prelude_SubmittedValues[$Key])"
#     }

#     Write-Verbose "    - Section Complete"
#     Write-Verbose ""

# #EndRegion Show Configuration UI


# # ------------------------------------------------------------------------------------------------------------------------------------------
# #  Post-Submit Hooks
# # ------------------------------------------------------------------------------------------------------------------------------------------
# #Region

#     Write-Verbose "  Post-Submit Hooks"

#     if ($Config.hooks.post) {
#         foreach ($FunctionName in $Config.hooks.post) {
#             Write-Verbose "    - $FunctionName"
#             if (Get-Command $FunctionName -ErrorAction SilentlyContinue) {
#                 try {
#                     & $FunctionName -ErrorAction Stop
#                     Write-Verbose "        Status: Complete"
#                 }
#                 catch {
#                     Write-Verbose "        Error: $($PSItem.Exception.Message)"
#                     Exit 1402
#                 }
#             }
#             else {
#                 Write-Verbose "        Status: Function not found — skipped"
#             }
#         }
#     }
#     else {
#         Write-Verbose "    - Status: No hooks defined"
#     }

#     Write-Verbose "    - Section Complete"
#     Write-Verbose ""

# #EndRegion Post-Submit Hooks


# ------------------------------------------------------------------------------------------------------------------------------------------
#  Stop Logging
# ------------------------------------------------------------------------------------------------------------------------------------------
#Region

    Write-Verbose "  Stop Logging"

    Write-Verbose ""
    if ($Log) {
        Stop-Prelude_Logging -Start $Meta_Start
    }

    Write-Verbose "  End: Stop Logging"

    Exit 0

#EndRegion Output Log Footer
