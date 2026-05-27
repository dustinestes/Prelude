#-------------------------------------------------------------------------------------------------------------#
#    Prelude - Modules - MECM
#-------------------------------------------------------------------------------------------------------------#
#
#    Module Name:  Prelude_MECM
#    Description:  Module for MECM Task Sequence integration.
#    Version:      1.0.0
#    Author:       Dustin Estes
#    Created:      2015-02-12
#    Owner:        Dustin Estes | All rights reserved
#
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
        of config.json.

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
        config.json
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
            Write-Host "    - Confirm Task Sequence Environment"
            $Global:MECM_TaskSequenceRunning = $false

            try {
                $Global:MECM_TaskSequenceRunning = Confirm-MECM_InTaskSequence -ErrorAction Stop
                Write-Host "        Status: $(if ($Global:MECM_TaskSequenceRunning) { 'Running' } else { 'Not Running' })"
            }
            catch {
                Write-Host "        Error: $($PSItem.Exception.Message)"
                Exit 1301
            }

            # Create TSEnvironment COM Object
            Write-Host "    - Create TSEnvironment COM Object"

            if ($Global:MECM_TaskSequenceRunning) {
                try {
                    $Global:MECM_TSEnvironmentObject = New-MECM_TSEnvironmentObject -ErrorAction Stop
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

            if ($Global:MECM_TaskSequenceRunning) {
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

            if ($Global:MECM_TaskSequenceRunning -or $Config.debugging.enabled) {
                try {
                    foreach ($Item in $Config.mecm.customvariables.psobject.Properties) {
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
        Returns status indicator objects for the Prelude topbar.

        .DESCRIPTION
        Called by the renderer when building the form payload. Returns an array of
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

        $NetworkAvailable = [bool](Get-NetAdapter -ErrorAction SilentlyContinue | Where-Object { $_.Status -eq 'Up' })

        return @(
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
            Write-Host "    - Set Task Sequence Variables"
            try {
                Invoke-MECM_SetTaskSequenceVariables -ErrorAction Stop
            }
            catch {
                Write-Host "        Error: $($PSItem.Exception.Message)"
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
                    Write-Host "        Status: Skipped — Task Sequence not running"
                    return
                }

                foreach ($FieldName in $Config_Form.fields.psobject.Properties.Name) {
                    $FieldDef = $Config_Form.fields.$FieldName

                    Write-Host "        $FieldName"

                    # Skip fields with MECM disabled or no variable name
                    if ($FieldDef.mecm.enabled -ne $true) {
                        Write-Host "            Status: Skipped — mecm.enabled is false"
                        continue
                    }
                    if ($FieldDef.mecm.variable -in "",$null) {
                        Write-Host "            Status: Skipped — no mecm.variable defined"
                        continue
                    }

                    $TSVariable = $FieldDef.mecm.variable
                    $RawValue   = $Prelude_SubmittedValues[$FieldName]

                    Write-Host "            TS Variable: $TSVariable"
                    Write-Host "            Raw Value:   $RawValue"

                    # Resolve valueProperty for fields like AssignedUser (need SMSID not display name)
                    $ResolvedValue = $RawValue
                    if ($FieldDef.mecm.valueProperty -and $FieldDef.source.type -ieq "file") {
                        try {
                            $SourceContent = Get-Content -Path $FieldDef.source.path -Raw -ErrorAction Stop | ConvertFrom-Json -ErrorAction Stop
                            if ($SourceContent.$RawValue) {
                                $ResolvedValue = $SourceContent.$RawValue.$($FieldDef.mecm.valueProperty)
                                Write-Host "            Resolved Value: $ResolvedValue"
                            }
                        }
                        catch {
                            Write-Host "            Warning: Could not resolve valueProperty — using raw value"
                        }
                    }

                    # Write to Task Sequence (guarded by tsinteractionwhendebugging in debug mode)
                    $ShouldWrite = $MECM_TaskSequenceRunning -eq $true -or
                                  ($Config.debugging.enabled -eq $true -and $Config.mecm.configuration.tsinteractionwhendebugging -eq $true)

                    if ($ShouldWrite) {
                        Set-MECM_TSEnvironmentVariable -Name $TSVariable -Value "$ResolvedValue" -ErrorAction Stop
                        Write-Host "            Status: Set"
                    }
                    else {
                        Write-Host "            Status: Skipped — TS interaction disabled in debug mode"
                    }
                }
            }
            catch {
                Write-Host "        Error: Failed during Set Task Sequence Variables"
                Write-Host "            $($PSItem.Exception.Message)"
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
