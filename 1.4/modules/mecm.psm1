#-------------------------------------------------------------------------------------------------------------#
#    American Greetings - Modules - MECM
#-------------------------------------------------------------------------------------------------------------#
#
#    Module Name:  ag_MECM
#    Description:  Module for including MECM functions.
#    Version:      1.0
#    Author:       Dustin Estes | Insight
#    Created:      2023-06-29
#    Owner:        Insight Direct USA | All rights reserved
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
        Determines if the current execution environment is an MECM Task Sequence by checking for the "TSManager" process name.

        .EXAMPLE
        Confirm-MECM_InTaskSequence

        .INPUTS
        None

        .OUTPUTS
        Boolean
        True = Task Sequence is running
        False = Task Sequence is not running

        .NOTES
        None

        .LINK
        None

        #>

        [CmdletBinding()]
        Param(
            # [Parameter(Mandatory=$true,ValueFromPipeline=$false,
            # HelpMessage="",
            # Position=0)]
            # [string]
            #     $Name
        )

        begin {
            # Verbose Output
                Write-Verbose "--------------------------------------------------------------------------------------------------"
                Write-Verbose "  Begin: $($MyInvocation.MyCommand)"
                Write-Verbose "--------------------------------------------------------------------------------------------------"
        }

        process {
            # Verbose Output
                Write-Verbose "    Confirm MECM Task Sequence"
                Write-Verbose "      - Check Process: TSManager"

            # Try/Catch
                try {
                    if (Get-Process -Name TSManager -ErrorAction SilentlyContinue) {
                        Write-Verbose "          Status: Running"
                        $Return = $true
                    }
                    else {
                        Write-Verbose "          Status: Not Running"
                        $Return = $false
                    }
                }
                catch {
                    Write-Error "          Error: Failed to confirm Task Sequence Environment"
                    Write-Error "          $($PSItem.Exception.Message)"
                    Exit 1301
                }
        }

        end {
            # Verbose Output
                Write-Verbose ""
                Write-Verbose "    Return: $($Return)"
                Write-Verbose "--------------------------------------------------------------------------------------------------"
                Write-Verbose "  End: $($MyInvocation.MyCommand)"
                Write-Verbose "--------------------------------------------------------------------------------------------------"

            # Return
                Return $Return
        }
    }

    function New-MECM_TSEnvironmentObject {
        <#
        .SYNOPSIS
        Creates a COM Object of the TSEnvironment type.

        .DESCRIPTION
        Creates a COM Object of the TSEnvironment type for interacting with MECM Task Sequence environments.

        .EXAMPLE
        New-MECM_TSEnvironmentObject
        Creates the COM Object.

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
        Param(
            # [Parameter(Mandatory=$true,ValueFromPipeline=$false,
            # HelpMessage="",
            # Position=0)]
            # [string]
            #     $Name
        )

        begin {
        # Verbose Output
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  Begin: $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
        }

        process {
            # Verbose Output
                Write-Verbose "    MECM Task Sequence Environment"
                Write-Verbose "      - Create TSEnvironment COM Object"

            # Try/Catch Structure
                try {
                    $Return = New-Object -ComObject Microsoft.SMS.TSEnvironment -ErrorAction Stop
                    Write-Verbose "          Status: Success"
                    Write-Verbose "          Value: $($Return)"
                }
                catch {
                    Write-Error "          Error: Failed to create TSEnvironment COM Object"
                    Write-Error "          $($PSItem.Exception.Message)"
                    Exit 1302
                }
        }

        end {
            # Verbose Output
                Write-Verbose ""
                Write-Verbose "    Return: $($Return)"
                Write-Verbose "--------------------------------------------------------------------------------------------------"
                Write-Verbose "  End: $($MyInvocation.MyCommand)"
                Write-Verbose "--------------------------------------------------------------------------------------------------"

            # Return
                Return $Return
        }
    }

    function Stop-MECM_TSProgressUI {
        <#
        .SYNOPSIS
        Closes the TSProgressUI window during a Task Sequence.

        .DESCRIPTION
        Closes the TSProgressUI window during a Task Sequence which allows for custom UI interfaces to be seen without the progress bar overlaying and remaining the topmost window.

        .EXAMPLE
        Stop-MECM_TSProgressUI
        Closes the TSProgressUI window during a Task Sequence.

        .INPUTS
        None

        .OUTPUTS
        Result
        Success = Window closed successfully
        Failure = Window failed to close

        .NOTES
        None

        .LINK
        None

        #>

        [CmdletBinding()]
        Param(
            # [Parameter(Mandatory=$true,ValueFromPipeline=$false,
            # HelpMessage="",
            # Position=0)]
            # [string]
            #     $Name
        )

        begin {
            # Verbose Output
                Write-Verbose "--------------------------------------------------------------------------------------------------"
                Write-Verbose "  Begin: $($MyInvocation.MyCommand)"
                Write-Verbose "--------------------------------------------------------------------------------------------------"
        }

        process {
            # Verbose Output
                Write-Verbose "    MECM Task Sequence Environment"
                Write-Verbose "      - Stop TSProgressUI Window"

            # Try/Catch Structure
                try {
                    $Object_TSProgressUI = New-Object -ComObject Microsoft.SMS.TSProgressUI -ErrorAction Stop
                    $Object_TSProgressUI.CloseProgressDialog()
                    Write-Verbose "          Status: Success"
                    $Return = "Success"
                }
                catch {
                    Write-Error "          Error: Failed to stop TSProgressUI window"
                    Write-Error "          $($PSItem.Exception.Message)"
                    $Return = "Failure"
                    Exit 1303
                }
        }

        end {
            # Verbose Output
                Write-Verbose ""
                Write-Verbose "    Return: $($Return)"
                Write-Verbose "--------------------------------------------------------------------------------------------------"
                Write-Verbose "  End: $($MyInvocation.MyCommand)"
                Write-Verbose "--------------------------------------------------------------------------------------------------"

            # Return
                Return $Return
        }
    }

    function Get-MECM_TSEnvironmentVariable {
        <#
        .SYNOPSIS
        Gets the value of the specified Task Sequence Environment Variable.

        .DESCRIPTION
        Gets the value of the specified Task Sequence Environment Variable.

        .PARAMETER Name
        The name of the variable.

        .EXAMPLE
        Get-MECM_TSEnvironmentVariable -Name "OSDComputerName"
        Gets the value stored in the Task Sequence Environment Variable named "OSDComputerName".

        .INPUTS
        None

        .OUTPUTS
        String: Value stored within the variable.

        .NOTES
        None

        .LINK
        https://learn.microsoft.com/en-us/mem/configmgr/osd/understand/task-sequence-variables

        #>

        [CmdletBinding()]
        Param(
            [Parameter(Mandatory=$true,ValueFromPipeline=$false,
            HelpMessage="Provide the name of the Task Sequence Variable.",
            Position=0)]
            [string]
                $Name
        )

        begin {
            # Verbose Output
                Write-Verbose "--------------------------------------------------------------------------------------------------"
                Write-Verbose "  Begin: $($MyInvocation.MyCommand)"
                Write-Verbose "--------------------------------------------------------------------------------------------------"

            # Verbose Output
                Write-Verbose "    Confirm TSEnvironment COM Object Exists"
                Write-Verbose "      - Variable Name: MECM_TSEnvironmentObject"

                # Check for Variable
                    try {
                        if (Get-Variable -Name MECM_TSEnvironmentObject -ErrorAction SilentlyContinue) {
                            Write-Verbose "          Status: Exists"
                        }
                        else {
                            Write-Verbose "          Status: Not Exists"
                            Write-Warning "          Warning: TSEnvironment COM Object does not exist. Creating now."

                            # Remediate Missing COM Object
                                Write-Verbose "      - Create Variable: MECM_TSEnvironmentObject"
                                $MECM_TSEnvironmentObject = New-MECM_TSEnvironmentObject -ErrorAction Stop
                                Write-Verbose "          Status: Success"
                        }
                    }
                    catch {
                        Write-Error "          Error: Failed to Confirm TSEnvironment COM Object Exists"
                        Write-Error "          $($PSItem.Exception.Message)"
                        Exit 1304
                    }
        }

        process {
            # Verbose Output
                Write-Verbose "    Get Task Sequence Variable Value"
                Write-Verbose "      - TS Variable Name: $($Name)"

            # Try/Catch Structure
                try {
                    $Return = $MECM_TSEnvironmentObject.Value("$($Name)")
                    Write-Verbose "          Value: $($Return)"
                }
                catch {
                    Write-Error "          Error: Failed to get the value from the Specified Task Sequence Environment Variable"
                    Write-Error "          $($PSItem.Exception.Message)"
                    Exit 1305
                }
        }

        end {
            # Verbose Output
                Write-Verbose ""
                Write-Verbose "    Return: $($Return)"
                Write-Verbose "--------------------------------------------------------------------------------------------------"
                Write-Verbose "  End: $($MyInvocation.MyCommand)"
                Write-Verbose "--------------------------------------------------------------------------------------------------"

            # Return
                Return $Return
        }
    }

    function Set-MECM_TSEnvironmentVariable {
        <#
        .SYNOPSIS
        Sets the value of the specified Task Sequence Environment Variable to the provided valued.

        .DESCRIPTION
        Sets the value of the specified Task Sequence Environment Variable to the provided valued.

        .PARAMETER Name
        The name of the variable.

        .PARAMETER Value
        The value to set on the variable.

        .EXAMPLE
        Set-MECM_TSEnvironmentVariable -Name "OSDComputerName" -Value "WIN10PC01"
        Sets the value of the Task Sequence Environment Variable named "OSDComputerName" to the provided value.

        .INPUTS
        None

        .OUTPUTS
        Status: Success/Failure

        .NOTES
        None

        .LINK
        https://learn.microsoft.com/en-us/mem/configmgr/osd/understand/task-sequence-variables

        #>

        [CmdletBinding()]
        Param(
            [Parameter(Mandatory=$true,ValueFromPipeline=$false,
            HelpMessage="Provide the name of the Task Sequence Variable.",
            Position=0)]
            [string]
                $Name,
            [Parameter(Mandatory=$true,ValueFromPipeline=$false,
            HelpMessage="Provide the value for the Task Sequence Variable.",
            Position=1)]
            [string]
                $Value
        )

        begin {
            # Verbose Output
                Write-Verbose "--------------------------------------------------------------------------------------------------"
                Write-Verbose "  Begin: $($MyInvocation.MyCommand)"
                Write-Verbose "--------------------------------------------------------------------------------------------------"

            # Verbose Output
                Write-Verbose "    Confirm TSEnvironment COM Object Exists"
                Write-Verbose "      - Variable Name: MECM_TSEnvironmentObject"

                # Check for Variable
                    try {
                        if (Get-Variable -Name MECM_TSEnvironmentObject -ErrorAction SilentlyContinue) {
                            Write-Verbose "          Status: Exists"
                        }
                        else {
                            Write-Verbose "          Status: Not Exists"
                            Write-Warning "          Warning: TSEnvironment COM Object does not exist. Creating now."

                            # Remediate Missing COM Object
                                Write-Verbose "      - Create Variable: MECM_TSEnvironmentObject"
                                $MECM_TSEnvironmentObject = New-MECM_TSEnvironmentObject -ErrorAction Stop
                                Write-Verbose "          Status: Success"
                        }
                    }
                    catch {
                        Write-Error "          Error: Failed to Confirm TSEnvironment COM Object Exists"
                        Write-Error "          $($PSItem.Exception.Message)"
                        Exit 1304
                    }
        }

        process {
            # Verbose Output
                Write-Verbose "    Set Task Sequence Variable Value"
                Write-Verbose "      - TS Variable Name: $($Name)"
                Write-Verbose "      - TS Variable Value: $($Value)"

            # Try/Catch Structure
                try {
                    $MECM_TSEnvironmentObject.Value("$($Name)") = $Value
                    $Return = "Success"
                    Write-Verbose "          Value: $($Return)"
                }
                catch {
                    Write-Error "          Error: Failed to set the value on the Specified Task Sequence Environment Variable"
                    Write-Error "          $($PSItem.Exception.Message)"
                    Exit 1306
                }

        }

        end {
            # Verbose Output
                Write-Verbose ""
                Write-Verbose "    Return: $($Return)"
                Write-Verbose "--------------------------------------------------------------------------------------------------"
                Write-Verbose "  End: $($MyInvocation.MyCommand)"
                Write-Verbose "--------------------------------------------------------------------------------------------------"

            # Return
                Return $Return
        }
    }

#EndRegion Helper Functions


#-------------------------------------------------------------------------------------------------------------#
# Main Functions
#-------------------------------------------------------------------------------------------------------------#
#Region

    function Invoke-MECM_SetTaskSequenceVariables {
        <#
        .SYNOPSIS
        The main process function for enumerating over the fields and setting the Task Sequence Variable values.

        .DESCRIPTION
        The main process function for enumerating over the fields and setting the Task Sequence Variable values. It performs the analysis of the fields, gathers the MECM settings from the feilds.json file, and then sets the Task Sequence if the requirements are met.

        .EXAMPLE
        Invoke-MECM_SetTaskSequenceVariables
        Sets the Task Sequence Environment Variables to theeir respective form field values.

        .INPUTS
        None

        .OUTPUTS
        System.Boolean

        .NOTES
        None

        .LINK
        AG_Imaging.ps1

        .LINK
        fields.json

        #>

        [CmdletBinding()]
        Param(
            # [Parameter(Mandatory=$true,ValueFromPipeline=$false,
            # HelpMessage="",
            # Position=0)]
            # [string]
            #     $Name
        )

        begin {
            # Verbose Output
                Write-Verbose "--------------------------------------------------------------------------------------------------"
                Write-Verbose "  Begin: $($MyInvocation.MyCommand)"
                Write-Verbose "--------------------------------------------------------------------------------------------------"

            # Set Variables
                $Return = $true
        }

        process {
            try {
                if (($MECM_TaskSequenceRunning -eq $true) -or ($Config_Initialize.debugging.enabled -eq $true) ) {
                    foreach ($Item in $Config_fields.psobject.properties) {
                        # Set Variables
                            $MECM_Continue = $true

                        # Iterate Through Fields
                            Write-Host "        $($Item.Name)"

                        # Determine if MECM Configuration is Enabled
                            if ($Item.Value.mecm.enabled -eq $false) {
                                Write-Host "            MECM Enabled: $($Item.Value.mecm.enabled)"
                                $MECM_Continue = $false
                            }
                            elseif ($Item.Value.mecm.enabled -in "",$null) {
                                Write-Host "            MECM Enabled: $($Item.Value.mecm.enabled)"
                                $MECM_Continue = $false
                            }
                            elseif ($Item.Value.mecm.enabled -eq $true) {
                                Write-Host "            MECM Enabled: $($Item.Value.mecm.enabled)"
                                $MECM_Continue = $true
                            }
                            else {
                                Write-Host "            MECM Enabled: $($Item.Value.mecm.enabled)"
                                Write-Host "            Error: An invalid value was found in the MECM Enabled field"
                                Exit 1308
                            }

                        # Determine if Variable Name is Set
                            if ($MECM_Continue -eq $true) {
                                if ($Item.Value.mecm.tsvariablename -notin "",$null) {
                                    Write-Host "            TS Variable Name: $($Item.Value.mecm.tsvariablename)"

                                    $Field_Type = Get-Variable -Name "AG_Field_$($Item.Name)_Type" -ValueOnly
                                    $MECM_TSVariable_Value = Get-Variable -Name "AG_Field_$($Item.Name)_control" -ValueOnly

                                    switch ($Field_Type) {
                                        'System.Windows.Forms.TextBox' {
                                            Write-Host "            Value: $($MECM_TSVariable_Value.Text)"
                                        }
                                        'System.Windows.Forms.ComboBox' {
                                            Write-Host "            Value: $($MECM_TSVariable_Value.SelectedItem)"
                                        }
                                        'System.Windows.Forms.CheckBox' {
                                            Write-Host "            Value: $($MECM_TSVariable_Value.Checked)"
                                        }
                                        Default {
                                            Write-Host "            Value: $($MECM_TSVariable_Value.Text)"
                                        }
                                    }

                                    $MECM_Continue = $true
                                }
                                elseif ($Item.Value.mecm.tsvariablename -in "",$null) {
                                    Write-Host "            TS Variable Name: Value Not Found"
                                    Write-Host "            Error: A value was not found in the TS Variable Name field"
                                    Exit 1309
                                }
                                else {
                                    Write-Host "            TS Variable Name: $($Item.Value.mecm.tsvariablename)"
                                    Write-Host "            Error: An invalid value was found in the MECM TSVariableName field"
                                    Exit 1310
                                }
                            }
                            else {
                                Write-Host "            Status: Not Processed"
                            }

                            if ($Item.Value.mecm.tsvariablename -eq "AG_AssignedUser") {
                                Write-Host "            Resolved Value: $($AG_Field_AssignedUser_Input_source_content.$($MECM_TSVariable_Value.SelectedItem).SMSID)"

                                if ($($AG_Field_AssignedUser_Input_source_content.$($MECM_TSVariable_Value.SelectedItem).SMSID) -in "",$null) {
                                    $MECM_Continue = $false
                                }
                            }

                        # Set TSVariable Unless Disabled Using mecm.json Configuration Setting
                            if (($MECM_Continue -eq $true) -and ($Config_mecm.configuration.tsinteractionwhendebugging -eq $true)) {
                                switch ($Field_Type) {
                                    'System.Windows.Forms.TextBox' {
                                        Set-MECM_TSEnvironmentVariable -Name $Item.Value.mecm.tsvariablename -Value $MECM_TSVariable_Value.Text -ErrorAction Stop
                                        Write-Host "            Status: Success"
                                    }
                                    'System.Windows.Forms.ComboBox' {
                                        if ($Item.Value.mecm.tsvariablename -eq "AG_AssignedUser") {
                                            Set-MECM_TSEnvironmentVariable -Name $Item.Value.mecm.tsvariablename -Value $AG_Field_AssignedUser_Input_source_content.$($MECM_TSVariable_Value.SelectedItem).SMSID -ErrorAction Stop
                                            Write-Host "            Resolved Value: $($AG_Field_AssignedUser_Input_source_content.$($MECM_TSVariable_Value.SelectedItem).SMSID)"
                                        }
                                        else {
                                            Set-MECM_TSEnvironmentVariable -Name $Item.Value.mecm.tsvariablename -Value $MECM_TSVariable_Value.SelectedItem -ErrorAction Stop
                                        }
                                        Write-Host "            Status: Success"
                                    }
                                    'System.Windows.Forms.CheckBox' {
                                        Set-MECM_TSEnvironmentVariable -Name $Item.Value.mecm.tsvariablename -Value $MECM_TSVariable_Value.Checked -ErrorAction Stop
                                        Write-Host "            Status: Success"
                                    }
                                    Default {
                                        Set-MECM_TSEnvironmentVariable -Name $Item.Value.mecm.tsvariablename -Value $MECM_TSVariable_Value.Text -ErrorAction Stop
                                        Write-Host "            Status: Success"
                                    }
                                }
                            }
                            elseif (($MECM_Continue -eq $true) -and ($Config_mecm.configuration.tsinteractionwhendebugging -eq $false)) {
                                Write-Host "            Status: Skipping because Task Sequence interaction is disabled in the mecm.json file."
                            }
                            elseif ($MECM_Continue -eq $false) {
                                Write-Host "            Status: Skipping because the MECM_Continue variable was set to FALSE."
                            }
                    }
                }
                elseif ($MECM_TaskSequenceRunning -eq $false) {
                    Write-Host "        Status: Skipping due to MECM Task Sequence Environment not running"
                }
                else {
                    Write-Host "        Error: Failed to perform the Set Task Sequence Variables steps"
                    Exit 1307
                }
            }
            catch {
                Write-Host "        Error: Failed to perform the Set Task Sequence Variables steps"
                Write-Host "            $($PSItem.Exception.Message)"
                Exit 1307
            }

            # If Successful, Set Return
                $Return = $true
        }

        end {
            # Verbose Output
                Write-Verbose ""
                Write-Verbose "    Return: $($Return)"
                Write-Verbose "--------------------------------------------------------------------------------------------------"
                Write-Verbose "  End: $($MyInvocation.MyCommand)"
                Write-Verbose "--------------------------------------------------------------------------------------------------"

            # Return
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
        Determines the device type by getting the Enclosure Chassis Type from WMI and comparing it to a list of known device types to determine the value.

        .EXAMPLE
        Get-Device_Type
        Gets the device type and returns it to the calling script.

        .INPUTS
        None

        .OUTPUTS
        System.Aray [string]DeviceType,[string]Status
            DeviceType: Laptop, Desktop, Server, Unknown
            Status: Success, Skipped because Task Sequence Environment is not running

        .LINK
        AG_ImagingLTI.ps1

        .LINK
        mecm.json

        #>

        [CmdletBinding()]
        Param(
            [Parameter(Mandatory=$true,ValueFromPipeline=$false,
            HelpMessage="Provide the key name in the mecm.json value field called customvariables",
            Position=0)]
            [string]
                $VariableName
        )

        begin {
            # Verbose Output
                Write-Verbose "--------------------------------------------------------------------------------------------------"
                Write-Verbose "  Begin: $($MyInvocation.MyCommand)"
                Write-Verbose "--------------------------------------------------------------------------------------------------"
                Write-Verbose ""

            # Set Variables
                $Return = @()
        }

        process {
            # Verbose Output
                Write-Verbose "    Determine Device Type"

            # Gather Device Information
                Write-Verbose "      - Get Device Information"

                # Logic Tables
                    $ChassisType_Laptop = @(
                        8, 9, 10, 11, 12, 14, 18, 21, 30, 31, 32
                    )

                    $ChassisType_Desktop = @(
                        3, 4, 5, 6, 7, 13, 15, 16, 35, 36
                    )
                    $ChassisType_Server = @(
                        23, 28
                    )

                # Get Data
                    $Temp_ChassisType = $((Get-CimInstance Win32_SystemEnclosure -Verbose:$false).ChassisTypes).ToString()
                    Write-Verbose "          Chassis Type: $($Temp_ChassisType)"

                # Determine Device Type
                    switch ($Temp_ChassisType) {
                        {$ChassisType_Laptop -eq $_} { $Device_Type = "Laptop" }
                        {$ChassisType_Desktop -eq $_} { $Device_Type = "Desktop" }
                        {$ChassisType_Server -eq $_} { $Device_Type = "Server" }
                        Default { $Device_Type = "Unknown" }
                    }
                    Write-Verbose "          Chassis Name: $($Device_Type)"



            # Set Task Sequence Variable
                Write-Verbose "      - Set Task Sequence Environment Variable"
                Write-Verbose "          Name: $($VariableName)"
                Write-Verbose "          Value: $($Device_Type)"

                if (($MECM_TaskSequenceRunning -eq $true) -or (($Config_Initialize.debugging.enabled -eq $true) -and ($Config_mecm.configuration.tsinteractionwhendebugging -eq $true)) ) {
                    Set-MECM_TSEnvironmentVariable -Name $VariableName -Value $Device_Type -ErrorAction Stop
                    Write-Verbose "          Status: Success"
                    $Status = "Success"
                }
                elseif (($Config_Initialize.debugging.enabled -eq $true) -and ($Config_mecm.configuration.tsinteractionwhendebugging -eq $false)) {
                    Write-Verbose "          Status: Skipped because Task Sequence Interaction When Debugging is not enabled in the mecm.json config file."
                    $Status = "Skipped because Task Sequence Interaction When Debugging is not enabled in the mecm.json config file."
                }
                else {
                    Write-Verbose "          Status: Skipped because Task Sequence Environment is not running"
                    $Status = "Skipped because Task Sequence Environment is not running"
                }

            # If Successful, Set Return
                $Return = $Device_Type,$Status
        }

        end {
            # Verbose Output
                Write-Verbose ""
                Write-Verbose "    Return: $($Return -join ",")"
                Write-Verbose "--------------------------------------------------------------------------------------------------"
                Write-Verbose "  End: $($MyInvocation.MyCommand)"
                Write-Verbose "--------------------------------------------------------------------------------------------------"

            # Return
                Return $Return
        }
    }

    function Get-MECM_DeviceIsVirtual {
        <#
        .SYNOPSIS
        Determines if the device is a Virtual Machine by comparing the Model information from WMI and comparing it to a list of known values to determine if it is a VM.

        .EXAMPLE
        Get-MECM_DeviceIsVirtual
        Determines if the device is a Virtual Machine and returns boolean value to the calling script.

        .INPUTS
        None

        .OUTPUTS
        System.Array [bool]IsVirtual,[string]Status

        .LINK
        AG_ImagingLTI.ps1

        .LINK
        mecm.json

        #>

        [CmdletBinding()]
        Param(
            [Parameter(Mandatory=$true,ValueFromPipeline=$false,
            HelpMessage="Provide the key name in the mecm.json value field called customvariables",
            Position=0)]
            [string]
                $VariableName
        )

        begin {
            # Verbose Output
                Write-Verbose "--------------------------------------------------------------------------------------------------"
                Write-Verbose "  Begin: $($MyInvocation.MyCommand)"
                Write-Verbose "--------------------------------------------------------------------------------------------------"
                Write-Verbose ""

            # Set Variables
                $Return = @()
        }

        process {
            # Verbose Output
                Write-Verbose "    Determine if Device is a Virtual Machine"

            # Gather Device Information
                Write-Verbose "      - Get Device Information"

                # Logic Tables
                    $Model_Virtual = @(
                        #"%Unknown%"                     # Oracle - Unkown
                        "%Virtual Machine%"             # Microsoft - Hyper-v
                        "%VirtualBox%"                  # Oracle - VirtualBox
                        "%VMware Virtual Platform%"     # VMware - Virtual Platform
                    )

                # Get Data
                    $Temp_Model = (Get-CimInstance Win32_ComputerSystem -Verbose:$false).Model
                    Write-Verbose "          Model: $($Temp_Model)"

                # Determine if Device Is Virtual
                    foreach ($Item in $Model_Virtual) {
                        if ($Item -match $Temp_Model) {
                            $Device_IsVirtual = $true
                        }
                        else {
                            $Device_IsVirtual = $false
                        }
                    }

            # Set Task Sequence Variable
                Write-Verbose "      - Set Task Sequence Environment Variable"
                Write-Verbose "          Name: $($VariableName)"
                Write-Verbose "          Value: $($Device_IsVirtual)"

                if (($MECM_TaskSequenceRunning -eq $true) -or (($Config_Initialize.debugging.enabled -eq $true) -and ($Config_mecm.configuration.tsinteractionwhendebugging -eq $true)) ) {
                    Set-MECM_TSEnvironmentVariable -Name $VariableName -Value $Device_IsVirtual -ErrorAction Stop
                    Write-Verbose "          Status: Success"
                    $Status = "Success"
                }
                elseif (($Config_Initialize.debugging.enabled -eq $true) -and ($Config_mecm.configuration.tsinteractionwhendebugging -eq $false)) {
                    Write-Verbose "          Status: Skipped because Task Sequence Interaction When Debugging is not enabled in the mecm.json config file."
                    $Status = "Skipped because Task Sequence Interaction When Debugging is not enabled in the mecm.json config file."
                }
                else {
                    Write-Verbose "          Status: Skipping due to MECM Task Sequence Environment not running"
                    $Status = "Skipping due to MECM Task Sequence Environment not running"
                }

            # If Successful, Set Return
                $Return = $Device_IsVirtual,$Status
        }

        end {
            # Verbose Output
                Write-Verbose ""
                Write-Verbose "    Return: $($Return -join ",")"
                Write-Verbose "--------------------------------------------------------------------------------------------------"
                Write-Verbose "  End: $($MyInvocation.MyCommand)"
                Write-Verbose "--------------------------------------------------------------------------------------------------"

            # Return
                Return $Return
        }
    }

#EndRegion Custom Variable Functions