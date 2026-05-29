#-------------------------------------------------------------------------------------------------------------#
#    Prelude - Modules - MECM
#-------------------------------------------------------------------------------------------------------------#

#-------------------------------------------------------------------------------------------------------------#
# Helper Functions
#-------------------------------------------------------------------------------------------------------------#
#Region

    function Confirm-MECM_InTaskSequence {
        <#
        .SYNOPSIS
        Determines if the current execution environment is an MECM Task Sequence.

        .DESCRIPTION
        Checks for the TSManager process, which is only present during an active MECM Task Sequence.

        .EXAMPLE
        Confirm-MECM_InTaskSequence

        .INPUTS
        None

        .OUTPUTS
        Boolean

        .NOTES
        None

        .LINK
        None
        #>

        [CmdletBinding()]
        Param()

        begin {
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  Begin: $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
        }

        process {
            try {
                $Return = [bool](Get-Process -Name TSManager -ErrorAction SilentlyContinue)
            }
            catch {
                Write-Error "          Error: Failed to confirm Task Sequence environment"
                Write-Error "          $($PSItem.Exception.Message)"
                Exit 1301
            }
        }

        end {
            Write-Verbose ""
            Write-Verbose "    Return: $($Return)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  End: $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"

            Return $Return
        }
    }

    function New-MECM_TSEnvironmentObject {
        <#
        .SYNOPSIS
        Creates a COM Object of the TSEnvironment type.

        .EXAMPLE
        New-MECM_TSEnvironmentObject

        .INPUTS
        None

        .OUTPUTS
        COM Object

        .NOTES
        None

        .LINK
        None
        #>

        [CmdletBinding()]
        Param()

        begin {
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  Begin: $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
        }

        process {
            try {
                $Return = New-Object -ComObject Microsoft.SMS.TSEnvironment -ErrorAction Stop
            }
            catch {
                Write-Error "          Error: Failed to create TSEnvironment COM Object"
                Write-Error "          $($PSItem.Exception.Message)"
                Exit 1302
            }
        }

        end {
            Write-Verbose ""
            Write-Verbose "    Return: $($Return)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  End: $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"

            Return $Return
        }
    }

    function Stop-MECM_TSProgressUI {
        <#
        .SYNOPSIS
        Closes the TSProgressUI window during a Task Sequence.

        .EXAMPLE
        Stop-MECM_TSProgressUI

        .INPUTS
        None

        .OUTPUTS
        None

        .NOTES
        None

        .LINK
        None
        #>

        [CmdletBinding()]
        Param()

        begin {
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  Begin: $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
        }

        process {
            try {
                $Object_TSProgressUI = New-Object -ComObject Microsoft.SMS.TSProgressUI -ErrorAction Stop
                $Object_TSProgressUI.CloseProgressDialog()
            }
            catch {
                Write-Error "          Error: Failed to stop TSProgressUI window"
                Write-Error "          $($PSItem.Exception.Message)"
                Exit 1303
            }
        }

        end {
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  End: $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
        }
    }

    function Get-MECM_TSEnvironmentVariable {
        <#
        .SYNOPSIS
        Gets the value of the specified Task Sequence variable.

        .PARAMETER Name
        The name of the Task Sequence variable.

        .EXAMPLE
        Get-MECM_TSEnvironmentVariable -Name "OSDComputerName"

        .INPUTS
        None

        .OUTPUTS
        String

        .NOTES
        None

        .LINK
        https://learn.microsoft.com/en-us/mem/configmgr/osd/understand/task-sequence-variables
        #>

        [CmdletBinding()]
        Param(
            [Parameter(Mandatory=$true, Position=0)]
            [string] $Name
        )

        begin {
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  Begin: $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
        }

        process {
            try {
                $Return = $MECM_TSEnvironmentObject.Value($Name)
            }
            catch {
                Write-Error "          Error: Failed to get Task Sequence variable '$Name'"
                Write-Error "          $($PSItem.Exception.Message)"
                Exit 1305
            }
        }

        end {
            Write-Verbose ""
            Write-Verbose "    Return: $($Return)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  End: $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"

            Return $Return
        }
    }

    function Set-MECM_TSEnvironmentVariable {
        <#
        .SYNOPSIS
        Sets the value of the specified Task Sequence variable.

        .PARAMETER Name
        The name of the Task Sequence variable.

        .PARAMETER Value
        The value to assign.

        .EXAMPLE
        Set-MECM_TSEnvironmentVariable -Name "OSDComputerName" -Value "WIN10PC01"

        .INPUTS
        None

        .OUTPUTS
        None

        .NOTES
        None

        .LINK
        https://learn.microsoft.com/en-us/mem/configmgr/osd/understand/task-sequence-variables
        #>

        [CmdletBinding()]
        Param(
            [Parameter(Mandatory=$true, Position=0)]
            [string] $Name,
            [Parameter(Mandatory=$true, Position=1)]
            [string] $Value
        )

        begin {
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  Begin: $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
        }

        process {
            try {
                $MECM_TSEnvironmentObject.Value($Name) = $Value
            }
            catch {
                Write-Error "          Error: Failed to set Task Sequence variable '$Name'"
                Write-Error "          $($PSItem.Exception.Message)"
                Exit 1306
            }
        }

        end {
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  End: $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
        }
    }

    function Connect-MECM_AdminConsole {
        <#
        .SYNOPSIS
        Connects to the MECM site from an admin console workstation.

        .DESCRIPTION
        Imports the ConfigurationManager module, creates the CMSite PSDrive if not
        already present, and sets the current location to the site drive. Required
        before calling any CM cmdlet that operates against the site.

        .PARAMETER SiteCode
        The three-character MECM site code (e.g. "PR1").

        .PARAMETER ProviderMachineName
        The FQDN of the SMS Provider machine.

        .EXAMPLE
        Connect-MECM_AdminConsole -SiteCode "PR1" -ProviderMachineName "mecm.domain.com"

        .INPUTS
        None

        .OUTPUTS
        None

        .NOTES
        Requires the ConfigurationManager PowerShell module installed with the admin console.

        .LINK
        None
        #>

        [CmdletBinding()]
        Param(
            [Parameter(Mandatory=$true, Position=0)]
            [string] $SiteCode,
            [Parameter(Mandatory=$true, Position=1)]
            [string] $ProviderMachineName
        )

        begin {
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  Begin: $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
        }

        process {
            try {
                if ((Get-Module ConfigurationManager) -eq $null) {
                    Import-Module "$($ENV:SMS_ADMIN_UI_PATH)\..\ConfigurationManager.psd1" -ErrorAction Stop
                }
                if ((Get-PSDrive -Name $SiteCode -PSProvider CMSite -ErrorAction SilentlyContinue) -eq $null) {
                    New-PSDrive -Name $SiteCode -PSProvider CMSite -Root $ProviderMachineName -ErrorAction Stop
                }
                Set-Location "$($SiteCode):\" -ErrorAction Stop
            }
            catch {
                Write-Error "          Error: Failed to connect to MECM admin console"
                Write-Error "          $($PSItem.Exception.Message)"
                Exit 1310
            }
        }

        end {
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  End: $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
        }
    }

#EndRegion Helper Functions


#-------------------------------------------------------------------------------------------------------------#
# Lifecycle Hook Functions
#-------------------------------------------------------------------------------------------------------------#
#Region

    function Invoke-Prelude_PreShow {
        <#
        .SYNOPSIS
        Lifecycle hook called by prelude.ps1 before the form is shown.

        .DESCRIPTION
        Initializes the MECM Task Sequence environment: confirms the TS is running,
        creates the TSEnvironment COM object, closes the TSProgressUI window, and sets
        any custom Task Sequence variables defined in the mecm.customvariables node
        of workflow.json.

        .EXAMPLE
        Invoke-Prelude_PreShow

        .INPUTS
        None

        .OUTPUTS
        None

        .NOTES
        Sets $Global:MECM_TaskSequenceRunning and $Global:MECM_TSEnvironmentObject so
        that other mecm.psm1 functions can access them.

        .LINK
        prelude.ps1

        .LINK
        workflow.json
        #>

        [CmdletBinding()]
        Param()

        begin {
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  Begin: $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
        }

        process {
            # Confirm Task Sequence
            Write-Verbose "      - Confirm Task Sequence Environment"
            $Global:MECM_TaskSequenceRunning = $false

            try {
                $Global:MECM_TaskSequenceRunning = Confirm-MECM_InTaskSequence -ErrorAction Stop
                Write-Verbose "          Status: $(if ($Global:MECM_TaskSequenceRunning) { 'Running' } else { 'Not Running' })"
            }
            catch {
                Write-Error "          Error: $($PSItem.Exception.Message)"
                Exit 1301
            }

            # Create TSEnvironment COM Object
            Write-Verbose "      - Create TSEnvironment COM Object"

            if ($Global:MECM_TaskSequenceRunning) {
                try {
                    $Global:MECM_TSEnvironmentObject = New-MECM_TSEnvironmentObject -ErrorAction Stop
                    Write-Verbose "          Status: Success"
                }
                catch {
                    Write-Error "          Error: $($PSItem.Exception.Message)"
                    Exit 1302
                }
            }
            else {
                Write-Verbose "          Status: Skipped — Task Sequence not running"
            }

            # Close TSProgressUI
            Write-Verbose "      - Close TSProgressUI Window"

            if ($Global:MECM_TaskSequenceRunning) {
                try {
                    Stop-MECM_TSProgressUI -ErrorAction Stop
                    Write-Verbose "          Status: Success"
                }
                catch {
                    Write-Error "          Error: $($PSItem.Exception.Message)"
                    Exit 1303
                }
            }
            else {
                Write-Verbose "          Status: Skipped — Task Sequence not running"
            }

            # Set Custom Variables
            Write-Verbose "      - Set Custom Variables"

            if ($Global:MECM_TaskSequenceRunning -or $Config.debugging.enabled) {
                try {
                    foreach ($Item in $Config.mecm.customvariables.psobject.Properties) {
                        Write-Verbose "          Variable: $($Item.Name)"
                        Write-Verbose "              Function: $($Item.Value)"
                        $Result = & $Item.Value -VariableName $Item.Name
                        Write-Verbose "              Value:  $($Result[0])"
                        Write-Verbose "              Status: $($Result[1])"
                    }
                }
                catch {
                    Write-Error "          Error: $($PSItem.Exception.Message)"
                    Exit 1309
                }
            }
            else {
                Write-Verbose "          Status: Skipped — Task Sequence not running"
            }
        }

        end {
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  End: $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
        }
    }

    function Get-Prelude_StatusIndicators {
        <#
        .SYNOPSIS
        Returns status indicator objects for the Prelude sidebar.

        .DESCRIPTION
        Called by the render module when building the form payload. Returns an array of
        status indicator objects (label, state) reflecting current network and MECM
        Task Sequence environment state.

        .EXAMPLE
        Get-Prelude_StatusIndicators

        .INPUTS
        None

        .OUTPUTS
        Array of hashtables with 'label' and 'state' keys.
        #>

        [CmdletBinding()]
        Param()

        begin {
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  Begin: $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
        }

        process {
            $NetworkAvailable = [bool](Get-NetAdapter -ErrorAction SilentlyContinue | Where-Object { $_.Status -eq 'Up' })

            $Return = @(
                @{
                    label = if ($NetworkAvailable)                    { "NETWORK OK"       } else { "NETWORK ERROR"       }
                    state = if ($NetworkAvailable)                    { "status-ok"        } else { "status-warn"         }
                },
                @{
                    label = if ($Global:MECM_TaskSequenceRunning)    { "MECM READY"       } else { "MECM NOT RUNNING"    }
                    state = if ($Global:MECM_TaskSequenceRunning)    { "status-ok"        } else { "status-warn"         }
                },
                @{
                    label = "AWAITING INPUT"
                    state = "status-warn"
                }
            )
        }

        end {
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  End: $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"

            Return ,$Return
        }
    }

    function Invoke-Prelude_PostSubmit {
        <#
        .SYNOPSIS
        Lifecycle hook called by prelude.ps1 after the operator submits the form.

        .DESCRIPTION
        Writes submitted form values to their corresponding Task Sequence variables.

        .EXAMPLE
        Invoke-Prelude_PostSubmit

        .INPUTS
        None

        .OUTPUTS
        None

        .LINK
        prelude.ps1
        #>

        [CmdletBinding()]
        Param()

        begin {
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  Begin: $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
        }

        process {
            Write-Verbose "      - Set Task Sequence Variables"
            try {
                Invoke-MECM_SetTaskSequenceVariables -ErrorAction Stop
            }
            catch {
                Write-Error "          Error: $($PSItem.Exception.Message)"
                Exit 1307
            }
        }

        end {
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  End: $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
        }
    }

#EndRegion Lifecycle Hook Functions


#-------------------------------------------------------------------------------------------------------------#
# Event Handler Functions
#-------------------------------------------------------------------------------------------------------------#
#Region

    function AutomateSiteData {
        <#
        .SYNOPSIS
        Field event handler — populates dependent fields when the Site selection changes.

        .DESCRIPTION
        Called by the render module when the Site select field fires a change event. Loads the site
        source file, finds the selected site entry, and returns update patches for the
        ActiveDirectoryOU and TimeZone fields: replacing their option lists and enabling them
        when a valid site is selected, or clearing and disabling them when no match is found.

        .PARAMETER FieldName
        The id of the field that triggered the event. Passed by the render module as the first
        positional argument — always "Site" in this handler.

        .PARAMETER Value
        The selected site name. Passed by the render module as the second positional argument.

        .EXAMPLE
        AutomateSiteData "Site" "Cleveland"

        .INPUTS
        None

        .OUTPUTS
        Hashtable keyed by field id, each value a hashtable with 'options' and 'enabled' keys.

        .LINK
        render.psm1
        #>

        [CmdletBinding()]
        Param(
            [Parameter(Position=0)] [string] $FieldName,
            [Parameter(Position=1)] [string] $Value
        )

        begin {
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  Begin: $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
        }

        process {
            $Return = @{}

            try {
                # Find the Site field definition to get its source file path
                $SiteField = $null
                foreach ($Step in $Config_Form.steps) {
                    $SiteField = $Step.fields | Where-Object { $_.id -eq "Site" }
                    if ($SiteField) { break }
                }

                if (-not $SiteField) {
                    Write-Warning "          Warning: Site field definition not found in form"
                    return
                }

                # Resolve source path relative to workflow root
                $WorkflowRoot = Split-Path $PSScriptRoot -Parent
                $SourcePath   = Join-Path $WorkflowRoot ($SiteField.source.path -replace '\\', '/')

                $Content  = Get-Content -Path $SourcePath -Raw -ErrorAction Stop | ConvertFrom-Json -ErrorAction Stop
                $SiteData = $Content.$Value

                if ($SiteData) {
                    $OUOptions = @($SiteData.activedirectoryou.psobject.Properties.Value | Where-Object { $_ -ne "" })
                    $TZOptions = @($SiteData.timezone.psobject.Properties.Value          | Where-Object { $_ -ne "" })
                    $Return = @{
                        "ActiveDirectoryOU" = @{ options = $OUOptions; enabled = $true }
                        "TimeZone"          = @{ options = $TZOptions;  enabled = $true }
                    }
                }
                else {
                    $Return = @{
                        "ActiveDirectoryOU" = @{ options = @(); enabled = $false }
                        "TimeZone"          = @{ options = @(); enabled = $false }
                    }
                }
            }
            catch {
                Write-Warning "          Warning: AutomateSiteData failed — $($PSItem.Exception.Message)"
            }
        }

        end {
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  End: $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"

            Return $Return
        }
    }

#EndRegion Event Handler Functions


#-------------------------------------------------------------------------------------------------------------#
# Main Functions
#-------------------------------------------------------------------------------------------------------------#
#Region

    function Invoke-MECM_SetTaskSequenceVariables {
        <#
        .SYNOPSIS
        Writes submitted form values to their corresponding Task Sequence variables.

        .DESCRIPTION
        Iterates through the form definition, reads each submitted field value from
        $Prelude_SubmittedValues, and sets the corresponding Task Sequence variable.
        Skips fields with mecm.enabled = false or no mecm.variable defined.

        .EXAMPLE
        Invoke-MECM_SetTaskSequenceVariables

        .INPUTS
        None

        .OUTPUTS
        None

        .NOTES
        Reads from $Prelude_SubmittedValues (hashtable set by Show-Prelude_Renderer)
        and $Config_Form (the loaded form definition).

        .LINK
        prelude.ps1

        .LINK
        forms.json
        #>

        [CmdletBinding()]
        Param()

        begin {
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  Begin: $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"

            $Return = $true
        }

        process {
            try {
                if (-not ($MECM_TaskSequenceRunning -eq $true) -and -not ($Config.debugging.enabled -eq $true)) {
                    Write-Verbose "          Status: Skipped — Task Sequence not running"
                    return
                }

                $WorkflowRoot = Split-Path $PSScriptRoot -Parent

                foreach ($Step in $Config_Form.steps) {
                    foreach ($FieldDef in $Step.fields) {
                        $FieldName = $FieldDef.id

                        Write-Verbose "          $FieldName"

                        # Skip fields with MECM disabled or no variable name
                        if ($FieldDef.mecm.enabled -ne $true) {
                            Write-Verbose "              Status: Skipped — mecm.enabled is false"
                            continue
                        }
                        if ($FieldDef.mecm.variable -in "",$null) {
                            Write-Verbose "              Status: Skipped — no mecm.variable defined"
                            continue
                        }

                        $TSVariable = $FieldDef.mecm.variable
                        $RawValue   = $Prelude_SubmittedValues[$FieldName]

                        Write-Verbose "              TS Variable: $TSVariable"
                        Write-Verbose "              Raw Value:   $RawValue"

                        # Resolve valueProperty for fields like AssignedUser (need SMSID not display name)
                        $ResolvedValue = $RawValue
                        if ($FieldDef.mecm.valueProperty -and $FieldDef.source.type -ieq "file") {
                            try {
                                $SourcePath    = Join-Path $WorkflowRoot ($FieldDef.source.path -replace '\\', '/')
                                $SourceContent = Get-Content -Path $SourcePath -Raw -ErrorAction Stop | ConvertFrom-Json -ErrorAction Stop
                                if ($SourceContent.$RawValue) {
                                    $ResolvedValue = $SourceContent.$RawValue.$($FieldDef.mecm.valueProperty)
                                    Write-Verbose "              Resolved Value: $ResolvedValue"
                                }
                            }
                            catch {
                                Write-Warning "              Warning: Could not resolve valueProperty — using raw value"
                            }
                        }

                        # Write to Task Sequence (guarded by tsinteractionwhendebugging in debug mode)
                        $ShouldWrite = $MECM_TaskSequenceRunning -eq $true -or
                                      ($Config.debugging.enabled -eq $true -and $Config.mecm.configuration.tsinteractionwhendebugging -eq $true)

                        if ($ShouldWrite) {
                            Set-MECM_TSEnvironmentVariable -Name $TSVariable -Value "$ResolvedValue" -ErrorAction Stop
                            Write-Verbose "              Status: Set"
                        }
                        else {
                            Write-Verbose "              Status: Skipped — TS interaction disabled in debug mode"
                        }
                    }
                }
            }
            catch {
                Write-Error "          Error: Failed during Set Task Sequence Variables"
                Write-Error "          $($PSItem.Exception.Message)"
                Exit 1307
            }
        }

        end {
            Write-Verbose ""
            Write-Verbose "    Return: $($Return)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  End: $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"

            Return $Return
        }
    }

#EndRegion Main Functions


#-------------------------------------------------------------------------------------------------------------#
# Custom Variable Functions
#-------------------------------------------------------------------------------------------------------------#
#Region

    function Get-MECM_DeviceType {
        <#
        .SYNOPSIS
        Determines the device type from WMI chassis type and sets the specified Task Sequence variable.

        .PARAMETER VariableName
        The Task Sequence variable to set.

        .EXAMPLE
        Get-MECM_DeviceType -VariableName "Prelude_DeviceType"

        .INPUTS
        None

        .OUTPUTS
        Array: [string]DeviceType, [string]Status

        .NOTES
        None

        .LINK
        prelude.ps1
        #>

        [CmdletBinding()]
        Param(
            [Parameter(Mandatory=$true, Position=0)]
            [string] $VariableName
        )

        begin {
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  Begin: $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"

            $Return = @()
        }

        process {
            if (-not ($IsWindows -or $PSVersionTable.PSVersion.Major -le 5)) {
                $Device_Type = "Unknown"
                $Status      = "Skipped — platform is not Windows"
                $Return      = $Device_Type, $Status
                return
            }

            $ChassisType_Laptop  = @(8, 9, 10, 11, 12, 14, 18, 21, 30, 31, 32)
            $ChassisType_Desktop = @(3, 4, 5, 6, 7, 13, 15, 16, 35, 36)
            $ChassisType_Server  = @(23, 28)

            $Temp_ChassisType = $((Get-CimInstance Win32_SystemEnclosure -Verbose:$false).ChassisTypes).ToString()

            switch ($Temp_ChassisType) {
                {$ChassisType_Laptop  -eq $_} { $Device_Type = "Laptop"  }
                {$ChassisType_Desktop -eq $_} { $Device_Type = "Desktop" }
                {$ChassisType_Server  -eq $_} { $Device_Type = "Server"  }
                Default                       { $Device_Type = "Unknown" }
            }

            $ShouldWrite = $MECM_TaskSequenceRunning -eq $true -or
                           ($Config.debugging.enabled -eq $true -and $Config.mecm.configuration.tsinteractionwhendebugging -eq $true)

            if ($ShouldWrite) {
                Set-MECM_TSEnvironmentVariable -Name $VariableName -Value $Device_Type -ErrorAction Stop
                $Status = "Success"
            }
            else {
                $Status = "Skipped"
            }

            $Return = $Device_Type, $Status
        }

        end {
            Write-Verbose ""
            Write-Verbose "    Return: $($Return -join ',')"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  End: $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"

            Return $Return
        }
    }

    function Get-MECM_DeviceIsVirtual {
        <#
        .SYNOPSIS
        Determines if the device is a virtual machine and sets the specified Task Sequence variable.

        .PARAMETER VariableName
        The Task Sequence variable to set.

        .EXAMPLE
        Get-MECM_DeviceIsVirtual -VariableName "Prelude_Device_Virtual"

        .INPUTS
        None

        .OUTPUTS
        Array: [bool]IsVirtual, [string]Status

        .NOTES
        None

        .LINK
        prelude.ps1
        #>

        [CmdletBinding()]
        Param(
            [Parameter(Mandatory=$true, Position=0)]
            [string] $VariableName
        )

        begin {
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  Begin: $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"

            $Return = @()
        }

        process {
            if (-not ($IsWindows -or $PSVersionTable.PSVersion.Major -le 5)) {
                $Device_IsVirtual = $false
                $Status           = "Skipped — platform is not Windows"
                $Return           = $Device_IsVirtual, $Status
                return
            }

            $Temp_Model      = (Get-CimInstance Win32_ComputerSystem -Verbose:$false).Model
            $Device_IsVirtual = $false

            switch -Wildcard ($Temp_Model) {
                "*Virtual Machine*" { $Device_IsVirtual = $true }   # Microsoft Hyper-V
                "*VirtualBox*"      { $Device_IsVirtual = $true }   # Oracle VirtualBox
                "*VMware Virtual*"  { $Device_IsVirtual = $true }   # VMware
            }

            $ShouldWrite = $MECM_TaskSequenceRunning -eq $true -or
                           ($Config.debugging.enabled -eq $true -and $Config.mecm.configuration.tsinteractionwhendebugging -eq $true)

            if ($ShouldWrite) {
                Set-MECM_TSEnvironmentVariable -Name $VariableName -Value "$Device_IsVirtual" -ErrorAction Stop
                $Status = "Success"
            }
            else {
                $Status = "Skipped"
            }

            $Return = $Device_IsVirtual, $Status
        }

        end {
            Write-Verbose ""
            Write-Verbose "    Return: $($Return -join ',')"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  End: $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"

            Return $Return
        }
    }

#EndRegion Custom Variable Functions


#-------------------------------------------------------------------------------------------------------------#
# Admin Functions
#-------------------------------------------------------------------------------------------------------------#
#Region

    function Get-MECM_AssignedUsers {
        <#
        .SYNOPSIS
        Exports all MECM users to a JSON file keyed by display name.

        .DESCRIPTION
        Connects to the MECM site from an admin console workstation, retrieves all
        CM user objects, parses the display name out of the MECM Name field (format:
        "DOMAIN\account (Display Name)"), and writes a JSON object mapping each
        display name to its SMSID. Intended for populating the assigneduser source
        file used by the AssignedUser form field.

        .PARAMETER SiteCode
        The three-character MECM site code (e.g. "PR1").

        .PARAMETER ProviderMachineName
        The FQDN of the SMS Provider machine.

        .PARAMETER OutputPath
        The full file path to write the output JSON to.

        .EXAMPLE
        Get-MECM_AssignedUsers -SiteCode "PR1" -ProviderMachineName "mecm.domain.com" -OutputPath ".\workflows\osd\source\assigneduser.json"

        .INPUTS
        None

        .OUTPUTS
        JSON file at OutputPath.

        .NOTES
        Requires the ConfigurationManager PowerShell module installed with the admin console.
        Must be run from an admin console workstation, not from a Task Sequence.

        .LINK
        None
        #>

        [CmdletBinding()]
        Param(
            [Parameter(Mandatory=$true, Position=0)]
            [string] $SiteCode,
            [Parameter(Mandatory=$true, Position=1)]
            [string] $ProviderMachineName,
            [Parameter(Mandatory=$true, Position=2)]
            [string] $OutputPath
        )

        begin {
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  Begin: $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"

            $Return = @{}
        }

        process {
            try {
                # Suppresses performance warnings from the CM PSDrive
                $CMPSSuppressFastNotUsedCheck = $true

                Connect-MECM_AdminConsole -SiteCode $SiteCode -ProviderMachineName $ProviderMachineName -ErrorAction Stop

                $AllUsers = Get-CMUser -Name * -ErrorAction Stop | Select-Object -Property Name, SMSID

                foreach ($Item in $AllUsers) {
                    # MECM Name format: "DOMAIN\account (Display Name)" — extract the display name between parens
                    $DisplayName = ($Item.Name -split '\(', 2)[1]
                    if (-not $DisplayName) { continue }
                    $DisplayName = $DisplayName.Substring(0, $DisplayName.Length - 1)

                    $Return[$DisplayName] = [PSCustomObject]@{ SMSID = $Item.SMSID }
                }

                $Return | ConvertTo-Json -Depth 2 | Out-File -FilePath $OutputPath -ErrorAction Stop
            }
            catch {
                Write-Error "          Error: Failed to export assigned users"
                Write-Error "          $($PSItem.Exception.Message)"
                Exit 1312
            }
        }

        end {
            Write-Verbose ""
            Write-Verbose "    Return: $($Return.Count) users"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  End: $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
        }
    }

#EndRegion Admin Functions
