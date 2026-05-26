#-------------------------------------------------------------------------------------------------------------#
#    Prelude - Modules - Events
#-------------------------------------------------------------------------------------------------------------#
#
#    Module Name:  Prelude_Events
#    Description:  Module for standard event functions.
#    Version:      1.0
#    Author:       Dustin Estes
#    Created:      2015-07-22
#    Owner:        Dustin Estes | All rights reserved
#
#-------------------------------------------------------------------------------------------------------------#


#-------------------------------------------------------------------------------------------------------------#
# Function Template
#-------------------------------------------------------------------------------------------------------------#
#Region

    # function Set-Prelude_Event_SiteInformation {
    #     <#
    #     .SYNOPSIS
    #     This is a basic, user defined function for performing event-driven actions when called by an event on a field.

    #     .LINK
    #     fields.json
    #     #>

    #     # [CmdletBinding()]
    #     # Param(
    #     #     [Parameter(Mandatory=$true,ValueFromPipeline=$false,
    #     #     HelpMessage="",
    #     #     Position=0)]
    #     #     [string]
    #     #         $Name
    #     # )

    #     begin {
    #         # Verbose Output
    #             Write-Verbose "--------------------------------------------------------------------------------------------------"
    #             Write-Verbose "  Begin: $($MyInvocation.MyCommand)"
    #             Write-Verbose "--------------------------------------------------------------------------------------------------"
    #     }

    #     process {
    #         # Verbose Output
    #             # Indent Level 1
    #                 Write-Verbose "    Operation Name"

    #             # Indent Level 2
    #                 Write-Verbose "      - Step Name within Operation"

    #             # Indent Level 3
    #                 Write-Verbose "          Value: $(<#Some Value#>)"

    #         # Try/Catch Structure
    #             try {

    #             }
    #             catch {
    #                 Write-Warning "          Warning: Message content goes here"
    #                 Write-Error "          Error: Message content goes here"
    #                 Write-Error "          $($PSItem.Exception.Message)"
    #                 Exit 1000
    #             }
    #     }

    #     end {
    #         # Verbose Output
    #             Write-Verbose ""
    #             Write-Verbose "    Return: $($Return)"
    #             Write-Verbose "--------------------------------------------------------------------------------------------------"
    #             Write-Verbose "  End: $($MyInvocation.MyCommand)"
    #             Write-Verbose "--------------------------------------------------------------------------------------------------"

    #         # Return
    #             Return $Return
    #     }
    # }

#EndRegion Function Template


#-------------------------------------------------------------------------------------------------------------#
# User Defined Functions
#-------------------------------------------------------------------------------------------------------------#
#Region

    # function Invoke-Prelude_Event_AssignedUser {
    #     <#
    #     .SYNOPSIS
    #     This function executes when an event is triggered on the fields.json form to utilize this function.

    #     .DESCRIPTION
    #     This is a basic, user defined function for performing event-driven actions when called by an event on a field.

    #     .LINK
    #     fields.json
    #     #>

    #     [CmdletBinding()]
    #     Param(
    #     #     [Parameter(Mandatory=$true,ValueFromPipeline=$false,
    #     #     HelpMessage="",
    #     #     Position=0)]
    #     #     [string]
    #     #         $Name
    #     )

    #     begin {
    #         # Verbose Output
    #             Write-Verbose "--------------------------------------------------------------------------------------------------"
    #             Write-Verbose "  Begin: $($MyInvocation.MyCommand)"
    #             Write-Verbose "--------------------------------------------------------------------------------------------------"

    #         # Console Output
    #             Write-Verbose "    - Event Triggered"
    #             Write-Host "    - Event Triggered"
    #             Write-Host "        Function: $($MyInvocation.MyCommand)"
    #     }

    #     process {

    #             try {
    #                 # Reconstruct Computer Name
    #                     Write-Host "        Running Sub Functions: Invoke-Prelude_Event_ConstructComputerName"
    #                     Invoke-Prelude_Event_ConstructComputerName -ErrorAction Stop
    #             }
    #             catch {
    #                 Write-Error "          Error: Failed to update the control when the event was triggered"
    #                 Write-Error "          $($PSItem.Exception.Message)"
    #                 Exit 1402
    #             }
    #     }

    #     end {
    #         # Verbose Output
    #             Write-Verbose ""
    #             Write-Verbose "    Return: $($Return)"
    #             Write-Verbose "--------------------------------------------------------------------------------------------------"
    #             Write-Verbose "  End: $($MyInvocation.MyCommand)"
    #             Write-Verbose "--------------------------------------------------------------------------------------------------"

    #         # Return
    #             Return $Return
    #     }
    # }

    # function Invoke-Prelude_Event_AutomateSiteData {
    #     <#
    #     .SYNOPSIS
    #     This function configures the Site field with an event that causes the AD OU and Time Zone fields to update their values when the Site field is updated. The values chosen for AD OU and Time Zone are determined by comparing the choice in the Site field to the options in the sites.json file.

    #     .DESCRIPTION
    #     This is a basic, user defined function for performing event-driven actions when called by an event on a field.

    #     .LINK
    #     fields.json
    #     #>

    #     [CmdletBinding()]
    #     Param(
    #     #     [Parameter(Mandatory=$true,ValueFromPipeline=$false,
    #     #     HelpMessage="",
    #     #     Position=0)]
    #     #     [string]
    #     #         $Name
    #     )

    #     begin {
    #         # Verbose Output
    #             Write-Verbose "--------------------------------------------------------------------------------------------------"
    #             Write-Verbose "  Begin: $($MyInvocation.MyCommand)"
    #             Write-Verbose "--------------------------------------------------------------------------------------------------"

    #         # Console Output
    #             Write-Verbose "    - Event Triggered"
    #             Write-Host "    - Event Triggered"
    #             Write-Host "        Function: $($MyInvocation.MyCommand)"
    #     }

    #     process {

    #             try {
    #                 # -----------------------------------------------------------------------------------------------------------------------
    #                 # Active Directory OU
    #                 # -----------------------------------------------------------------------------------------------------------------------
    #                 #Region Active Directory OU
    #                     # Clear Previous Field Entries
    #                         $Prelude_Field_ActiveDirectoryOU_Input_control.Items.Clear()

    #                     # Set Variables
    #                         $Temp_Source_Items = $Prelude_Field_ActiveDirectoryOU_Input_source_content.$($Prelude_Field_Site_Input_control.SelectedItem).$($Prelude_Field_ActiveDirectoryOU_Input_source.propertyname)

    #                     # Add Items
    #                         switch ($Temp_Source_Items.GetType().Name) {
    #                             'Object[]' {
    #                                 foreach ($Item in $Temp_Source_Items) {
    #                                     if ($Item -notin "",$null) {
    #                                         [void] $Prelude_Field_ActiveDirectoryOU_Input_control.Items.Add($Item)
    #                                     }
    #                                     else {
    #                                         # Do Nothing. The Value is empty or null and should not appear in list of items.
    #                                     }
    #                                 }
    #                             }
    #                             'PSCustomObject' {
    #                                 foreach ($Item in $Temp_Source_Items.psobject.Properties.Value) {
    #                                     if ($Item -notin "",$null) {
    #                                         [void] $Prelude_Field_ActiveDirectoryOU_Input_control.Items.Add($Item)
    #                                     }
    #                                     else {
    #                                         # Do Nothing. The Value is empty or null and should not appear in list of items.
    #                                     }
    #                                 }
    #                             }
    #                             'String' {
    #                                 [void] $Prelude_Field_ActiveDirectoryOU_Input_control.Items.Add($Item)
    #                             }
    #                             Default {}
    #                         }

    #                     # Set Form Field Selected Item
    #                         switch ($Prelude_DeviceType) {
    #                             'Desktop' {
    #                                 if ($($Prelude_Field_Site_Input_Source_Content.$($Prelude_Field_Site_Input_Control.SelectedItem).activedirectoryou.Desktop) -notin "",$null) {
    #                                     $Prelude_Field_ActiveDirectoryOU_Input_control.SelectedItem = $($Prelude_Field_Site_Input_Source_Content.$($Prelude_Field_Site_Input_Control.SelectedItem).activedirectoryou.Desktop)
    #                                 }
    #                                 else {
    #                                     $Prelude_Field_ActiveDirectoryOU_Input_control.SelectedItem = $null
    #                                 }
    #                             }
    #                             'Laptop' {
    #                                 if ($($Prelude_Field_Site_Input_Source_Content.$($Prelude_Field_Site_Input_Control.SelectedItem).activedirectoryou.Desktop) -notin "",$null) {
    #                                     $Prelude_Field_ActiveDirectoryOU_Input_control.SelectedItem = $($Prelude_Field_Site_Input_Source_Content.$($Prelude_Field_Site_Input_Control.SelectedItem).activedirectoryou.Laptop)
    #                                 }
    #                                 else {
    #                                     $Prelude_Field_ActiveDirectoryOU_Input_control.SelectedItem = $null
    #                                 }
    #                             }
    #                             'Server' {
    #                                 if ($($Prelude_Field_Site_Input_Source_Content.$($Prelude_Field_Site_Input_Control.SelectedItem).activedirectoryou.Desktop) -notin "",$null) {
    #                                     $Prelude_Field_ActiveDirectoryOU_Input_control.SelectedItem = $($Prelude_Field_Site_Input_Source_Content.$($Prelude_Field_Site_Input_Control.SelectedItem).activedirectoryou.Server)
    #                                 }
    #                                 else {
    #                                     $Prelude_Field_ActiveDirectoryOU_Input_control.SelectedItem = $null
    #                                 }
    #                             }
    #                             Default {
    #                                 $Prelude_Field_ActiveDirectoryOU_Input_control.SelectedItem = $null
    #                             }
    #                         }

    #                         # Override Above Device Type OU if the Guest is a Virtual Device
    #                         switch ($Prelude_Device_Virtual) {
    #                             $true {
    #                                 if ($($Prelude_Field_Site_Input_Source_Content.$($Prelude_Field_Site_Input_Control.SelectedItem).activedirectoryou.VM) -notin "",$null) {
    #                                     $Prelude_Field_ActiveDirectoryOU_Input_control.SelectedItem = $($Prelude_Field_Site_Input_Source_Content.$($Prelude_Field_Site_Input_Control.SelectedItem).activedirectoryou.VM)
    #                                 }
    #                                 else {
    #                                     # Do Nothing. We want to keep the selection made by the above Device Type logic if the device is not virtual.
    #                                 }
    #                             }
    #                             $false {
    #                                 # Do Nothing. We want to keep the selection made by the above Device Type logic if the device is not virtual.
    #                             }
    #                             Default {
    #                                 # Do Nothing. We want to keep the selection made by the above Device Type logic if the device is not virtual.
    #                             }
    #                         }

    #                         # Clear Field if No Valid Choice Was Found
    #                             if (($Prelude_Field_ActiveDirectoryOU_Input_control.SelectedItem -in "",$null) -and ($Prelude_Field_ActiveDirectoryOU_Input_control.Text -notin "",$null)) {
    #                                 $Prelude_Field_ActiveDirectoryOU_Input_control.Text = $null
    #                             }

    #                 #EndRegion Active Directory OU
    #                 # -----------------------------------------------------------------------------------------------------------------------

    #                 # -----------------------------------------------------------------------------------------------------------------------
    #                 # Time Zone
    #                 # -----------------------------------------------------------------------------------------------------------------------
    #                 #Region Time Zone
    #                     # Clear Previous Field Entries
    #                         $Prelude_Field_TimeZone_Input_control.Items.Clear()

    #                     # Set Variables
    #                         $Temp_Source_Items = $Prelude_Field_TimeZone_Input_source_content.$($Prelude_Field_Site_Input_control.SelectedItem).$($Prelude_Field_TimeZone_Input_source.propertyname)

    #                     # Set DropDown Value
    #                         [void] $Prelude_Field_TimeZone_Input_control.Items.Add($Temp_Source_Items)

    #                     # Set Form Field Selected Item
    #                         $Prelude_Field_TimeZone_Input_control.SelectedItem = $($Prelude_Field_Site_Input_Source_Content.$($Prelude_Field_Site_Input_Control.SelectedItem).timezone)

    #                     # Clear Field if No Valid Choice Was Found
    #                         if (($Prelude_Field_TimeZone_Input_control.SelectedItem -in "",$null) -and ($Prelude_Field_TimeZone_Input_control.Text -notin "",$null)) {
    #                             $Prelude_Field_TimeZone_Input_control.Text = $null
    #                         }

    #                 #EndRegion Time Zone
    #                 # -----------------------------------------------------------------------------------------------------------------------

    #                     # #$Prelude_Field_ActiveDirectoryOU_Input_control.SelectedItem = $($Prelude_Field_Site_Input_Source_Content.$($Prelude_Field_Site_Input_Control.SelectedItem).activedirectoryou)
    #                     # Write-Verbose "      Active Directory OU: $($Prelude_Field_Site_Input_Source_Content.$($Prelude_Field_Site_Input_Control.SelectedItem).activedirectoryou)"
    #                     # # Write-Host "          Active Directory OU: $($Prelude_Field_Site_Input_Source_Content.$($Prelude_Field_Site_Input_Control.SelectedItem).activedirectoryou)"
    #                     # Write-Host "          Active Directory OUs: $($Prelude_Field_Site_Input_Source_Content.$($Prelude_Field_Site_Input_Control.SelectedItem).activedirectoryou.psobject.Properties.Value.Count)"
    #                     # Write-Verbose "          Success"

    #                     # $Prelude_Field_TimeZone_Input_control.SelectedItem = $($Prelude_Field_Site_Input_Source_Content.$($Prelude_Field_Site_Input_Control.SelectedItem).timezone)
    #                     # Write-Verbose "      Time Zone: $($Prelude_Field_Site_Input_Source_Content.$($Prelude_Field_Site_Input_Control.SelectedItem).timezone)"
    #                     # Write-Host "          Time Zone: $($Prelude_Field_Site_Input_Source_Content.$($Prelude_Field_Site_Input_Control.SelectedItem).timezone)"
    #                     # Write-Verbose "          Success"

    #                 # Reconstruct Computer Name
    #                     Write-Host "        Running Sub Functions: Invoke-Prelude_Event_ConstructComputerName"
    #                     Invoke-Prelude_Event_ConstructComputerName -ErrorAction Stop
    #             }
    #             catch {
    #                 Write-Error "          Error: Failed to update the control when the event was triggered"
    #                 Write-Error "          $($PSItem.Exception.Message)"
    #                 Exit 1402
    #             }
    #     }

    #     end {
    #         # Verbose Output
    #             Write-Verbose ""
    #             Write-Verbose "    Return: $($Return)"
    #             Write-Verbose "--------------------------------------------------------------------------------------------------"
    #             Write-Verbose "  End: $($MyInvocation.MyCommand)"
    #             Write-Verbose "--------------------------------------------------------------------------------------------------"

    #         # Return
    #             Return $Return
    #     }
    # }

    # function Invoke-Prelude_Event_ConstructComputerName {
    #     <#
    #     .SYNOPSIS
    #     This function runs the event configured on the Computer Name field. It enables the field if it was previously disabled. If it as already enabled, there is no observable change.

    #     .DESCRIPTION
    #     This is a basic, user defined function for performing event-driven actions when called by an event on a field.

    #     .LINK
    #     fields.json
    #     #>

    #     [CmdletBinding()]
    #     Param(
    #     #     [Parameter(Mandatory=$true,ValueFromPipeline=$false,
    #     #     HelpMessage="",
    #     #     Position=0)]
    #     #     [string]
    #     #         $Name
    #     )

    #     begin {
    #         # Verbose Output
    #             Write-Verbose "--------------------------------------------------------------------------------------------------"
    #             Write-Verbose "  Begin: $($MyInvocation.MyCommand)"
    #             Write-Verbose "--------------------------------------------------------------------------------------------------"

    #         # Console Output
    #             Write-Verbose "    - Event Triggered"
    #             Write-Host "    - Event Triggered"
    #             Write-Host "        Function: $($MyInvocation.MyCommand)"
    #     }

    #     process {
    #         # Determine if Should Run
    #             if ($Prelude_Field_CustomizeName_Input_control.Checked -eq $True) {
    #                 Write-Host "          Customize Name: Enabled"
    #                 Write-Host "          Status: Skipping Automatic Name Construction"
    #                 Return
    #             }

    #         # Use OSDComputerName
    #             try {
    #                 $Prelude_TSEnvironment = New-Object -ComObject Microsoft.SMS.TSEnvironment

    #                 $Temp_ComputerName = $Prelude_TSEnvironment.Value("OSDComputerName")
    #             }
    #             catch {
    #                 Write-Host "    - Error: Could not get computer name from OSDComputerName"
    #                 Write-Host "          $($PSItem.Exception.Message)"
    #             }

    #         # # Set Variables
    #         #     $Temp_Location = "XXX"
    #         #     $Temp_DeviceType = "X"
    #         #     $Temp_OperatingSystem = "XX"
    #         #     $Temp_Hyphen = "-"
    #         #     $Temp_UID = "XXXXXX"

    #         # # Get Data
    #         #     # Location = Abbreviation of the Selected Site found in the site.json
    #         #         $Temp_Location = $Prelude_Field_Site_Input_source_content.($Prelude_Field_Site_Input_control.SelectedItem).abbreviation

    #         #         if ($Temp_Location -in "",$null) {
    #         #             $Temp_Location = "XXX"
    #         #         }

    #         #     # Device Type = Single Digit Code for Device Type
    #         #         $Temp_DeviceType = $Prelude_DeviceType

    #         #         switch ($Temp_DeviceType) {
    #         #             'Laptop' {$Temp_DeviceType = "L"}
    #         #             'Desktop' {$Temp_DeviceType = "D"}
    #         #             'Server' {$Temp_DeviceType = "S"}
    #         #             Default {$Temp_DeviceType = "X"}
    #         #         }

    #         #         if ($Prelude_Device_Virtual -eq $true) {
    #         #             $Temp_DeviceType = "V"
    #         #         }

    #         #     # Operating System = Version Number of Windows OS
    #         #         $Temp_OperatingSystem = $Prelude_Field_OperatingSystem_Input_control.SelectedItem

    #         #         switch ($Temp_OperatingSystem) {
    #         #             'Windows 7' {$Temp_OperatingSystem = "07"}
    #         #             'Windows 8.1' {$Temp_OperatingSystem = "81"}
    #         #             'Windows 10' {$Temp_OperatingSystem = "10"}
    #         #             'Windows 11' {$Temp_OperatingSystem = "11"}
    #         #             Default {$Temp_OperatingSystem = "00"}
    #         #         }

    #         #     # Hyphen = Static Value
    #         #         # Do Nothing

    #         #     # UID Prefix = Static Value Defined by Corporate Standard
    #         #         # Do Nothing

    #         #     # UID = Last 6 Characters of Serial Number
    #         #         $Temp_UID = (Get-CimInstance -ClassName Win32_SystemEnclosure).SerialNumber
    #         #         $Temp_UID = $Temp_UID.Substring($Temp_UID.Length - 6)

    #         # # Concatenate Computer Name
    #         #     $Temp_ComputerName = $Temp_Location + $Temp_DeviceType + $Temp_OperatingSystem + $Temp_Hyphen + $Temp_UID

    #         # Add to Form Field
    #             $Prelude_Field_ComputerName_Input_control.Text = $Temp_ComputerName
    #     }

    #     end {
    #         # Verbose Output
    #             Write-Verbose ""
    #             Write-Verbose "    Return: $($Return)"
    #             Write-Verbose "--------------------------------------------------------------------------------------------------"
    #             Write-Verbose "  End: $($MyInvocation.MyCommand)"
    #             Write-Verbose "--------------------------------------------------------------------------------------------------"

    #         # Return
    #             Return $Return
    #     }
    # }

    # function Invoke-Prelude_Event_CustomizeName {
    #     <#
    #     .SYNOPSIS
    #     This function runs the event configured on the Computer Name field. It enables the field if it was previously disabled. If it as already enabled, there is no observable change.

    #     .DESCRIPTION
    #     This is a basic, user defined function for performing event-driven actions when called by an event on a field.

    #     .LINK
    #     fields.json
    #     #>

    #     [CmdletBinding()]
    #     Param(
    #     #     [Parameter(Mandatory=$true,ValueFromPipeline=$false,
    #     #     HelpMessage="",
    #     #     Position=0)]
    #     #     [string]
    #     #         $Name
    #     )

    #     begin {
    #         # Verbose Output
    #             Write-Verbose "--------------------------------------------------------------------------------------------------"
    #             Write-Verbose "  Begin: $($MyInvocation.MyCommand)"
    #             Write-Verbose "--------------------------------------------------------------------------------------------------"

    #         # Console Output
    #             Write-Verbose "    - Event Triggered"
    #             Write-Host "    - Event Triggered"
    #             Write-Host "        Function: $($MyInvocation.MyCommand)"
    #     }

    #     process {
    #         # CheckBox Event Triggered
    #             Write-Verbose "    CheckBox Event Triggered"

    #             try {
    #                 if ($Prelude_Field_CustomizeName_Input_control.checked -eq $true) {
    #                     # Set Label to Enabled
    #                         $Prelude_Field_ComputerName_Label_control.enabled = $true
    #                         Write-Verbose "      - Enable Computer Name Label Field"
    #                         Write-Host "        Computer Name (Label): Enabled"
    #                         Write-Verbose "          Success"

    #                     # Set Input to Enabled
    #                         $Prelude_Field_ComputerName_Input_control.enabled = $true
    #                         Write-Verbose "      - Enable Computer Name Input Field"
    #                         Write-Host "        Computer Name (Input): Enabled"
    #                         Write-Verbose "          Success"
    #                 }
    #                 elseif ($Prelude_Field_CustomizeName_Input_control.checked -eq $false) {
    #                     # Set Label to Disabled
    #                         $Prelude_Field_ComputerName_Label_control.enabled = $false
    #                         Write-Verbose "      - Enable Computer Name Label Field"
    #                         Write-Host "        Computer Name (Label): Disabled"
    #                         Write-Verbose "          Success"

    #                     # Set Input to Disabled
    #                         $Prelude_Field_ComputerName_Input_control.enabled = $false
    #                         Write-Verbose "      - Enable Computer Name Input Field"
    #                         Write-Host "        Computer Name (Input): Disabled"
    #                         Write-Verbose "          Success"

    #                     # Reconstruct Computer Name
    #                         Write-Host "        Running Sub Functions: Invoke-Prelude_Event_ConstructComputerName"
    #                         Invoke-Prelude_Event_ConstructComputerName -ErrorAction Stop
    #                 }
    #             }
    #             catch {
    #                 Write-Error "          Error: Failed to update the control when the event was triggered"
    #                 Write-Error "          $($PSItem.Exception.Message)"
    #                 Exit 1402
    #             }
    #     }

    #     end {
    #         # Verbose Output
    #             Write-Verbose ""
    #             Write-Verbose "    Return: $($Return)"
    #             Write-Verbose "--------------------------------------------------------------------------------------------------"
    #             Write-Verbose "  End: $($MyInvocation.MyCommand)"
    #             Write-Verbose "--------------------------------------------------------------------------------------------------"

    #         # Return
    #             Return $Return
    #     }
    # }

    # function Invoke-Prelude_Event_CustomizeSiteData {
    #     <#
    #     .SYNOPSIS
    #     This function runs the event configured on the Customize Site field. It enables the Active Directory OU and Time Zone fields if they were previously disabled. If they were already enabled, there is no observable change.

    #     .DESCRIPTION
    #     This is a basic, user defined function for performing event-driven actions when called by an event on a field.

    #     .LINK
    #     fields.json
    #     #>

    #     [CmdletBinding()]
    #     Param(
    #     #     [Parameter(Mandatory=$true,ValueFromPipeline=$false,
    #     #     HelpMessage="",
    #     #     Position=0)]
    #     #     [string]
    #     #         $Name
    #     )

    #     begin {
    #         # Verbose Output
    #             Write-Verbose "--------------------------------------------------------------------------------------------------"
    #             Write-Verbose "  Begin: $($MyInvocation.MyCommand)"
    #             Write-Verbose "--------------------------------------------------------------------------------------------------"

    #         # Console Output
    #             Write-Verbose "    - Event Triggered"
    #             Write-Host "    - Event Triggered"
    #             Write-Host "        Function: $($MyInvocation.MyCommand)"
    #     }

    #     process {
    #         # CheckBox Event Triggered
    #             Write-Verbose "    CheckBox Event Triggered"
    #             try {
    #                 if ($Prelude_Field_CustomizeSiteData_Input_control.checked -eq $true) {
    #                     # Set Label to Enabled
    #                         $Prelude_Field_ActiveDirectoryOU_Label_control.enabled = $true
    #                         Write-Verbose "      - Enable Active Directory OU Label Field"
    #                         Write-Host "        Active Directory OU (Label): Enabled"
    #                         Write-Verbose "          Success"

    #                     # Set Input to Enabled
    #                         $Prelude_Field_ActiveDirectoryOU_Input_control.enabled = $true
    #                         Write-Verbose "      - Enable Active Directory OU Input Field"
    #                         Write-Host "        Active Directory OU (Input): Enabled"
    #                         Write-Verbose "          Success"

    #                     # Set Label to Enabled
    #                         $Prelude_Field_TimeZone_Label_control.enabled = $true
    #                         Write-Verbose "      - Enable Time Zone Label Field"
    #                         Write-Host "        Time Zone (Label): Enabled"
    #                         Write-Verbose "          Success"

    #                     # Set Input to Enabled
    #                         $Prelude_Field_TimeZone_Input_control.enabled = $true
    #                         Write-Verbose "      - Enable Time Zone Input Field"
    #                         Write-Host "        Time Zone (Label): Enabled"
    #                         Write-Verbose "          Success"
    #                 }
    #                 elseif ($Prelude_Field_CustomizeSiteData_Input_control.checked -eq $false) {
    #                     # Set Label to Disabled
    #                         $Prelude_Field_ActiveDirectoryOU_Label_control.enabled = $false
    #                         Write-Verbose "      - Enable Active Directory OU Label Field"
    #                         Write-Host "        Active Directory OU (Label): Disabled"
    #                         Write-Verbose "          Success"

    #                     # Set Input to Disabled
    #                         $Prelude_Field_ActiveDirectoryOU_Input_control.enabled = $false
    #                         Write-Verbose "      - Enable Active Directory OU Input Field"
    #                         Write-Host "        Active Directory OU (Input): Disabled"
    #                         Write-Verbose "          Success"

    #                     # Set Label to Disabled
    #                         $Prelude_Field_TimeZone_Label_control.enabled = $false
    #                         Write-Verbose "      - Enable Time Zone Label Field"
    #                         Write-Host "        Time Zone (Label): Disabled"
    #                         Write-Verbose "          Success"

    #                     # Set Input to Disabled
    #                         $Prelude_Field_TimeZone_Input_control.enabled = $false
    #                         Write-Verbose "      - Enable Time Zone Input Field"
    #                         Write-Host "        Time Zone (Label): Disabled"
    #                         Write-Verbose "          Success"

    #                     # Reset Fields to Site Data from site.json
    #                         Invoke-Prelude_Event_AutomateSiteData -ErrorAction Stop
    #                 }
    #             }
    #             catch {
    #                 Write-Error "          Error: Failed to update the control when the event was triggered"
    #                 Write-Error "          $($PSItem.Exception.Message)"
    #                 Exit 1402
    #             }
    #     }

    #     end {
    #         # Verbose Output
    #             Write-Verbose ""
    #             Write-Verbose "    Return: $($Return)"
    #             Write-Verbose "--------------------------------------------------------------------------------------------------"
    #             Write-Verbose "  End: $($MyInvocation.MyCommand)"
    #             Write-Verbose "--------------------------------------------------------------------------------------------------"

    #         # Return
    #             Return $Return
    #     }
    # }

    # function Invoke-Prelude_Event_OperatingSystem {
    #     <#
    #     .SYNOPSIS
    #     This function executes when an event is triggered on the fields.json form to utilize this function.

    #     .DESCRIPTION
    #     This is a basic, user defined function for performing event-driven actions when called by an event on a field.

    #     .LINK
    #     fields.json
    #     #>

    #     [CmdletBinding()]
    #     Param(
    #     #     [Parameter(Mandatory=$true,ValueFromPipeline=$false,
    #     #     HelpMessage="",
    #     #     Position=0)]
    #     #     [string]
    #     #         $Name
    #     )

    #     begin {
    #         # Verbose Output
    #             Write-Verbose "--------------------------------------------------------------------------------------------------"
    #             Write-Verbose "  Begin: $($MyInvocation.MyCommand)"
    #             Write-Verbose "--------------------------------------------------------------------------------------------------"

    #         # Console Output
    #             Write-Verbose "    - Event Triggered"
    #             Write-Host "    - Event Triggered"
    #             Write-Host "        Function: $($MyInvocation.MyCommand)"
    #     }

    #     process {

    #             try {
    #                 # Reconstruct Computer Name
    #                     Write-Host "        Running Sub Functions: Invoke-Prelude_Event_ConstructComputerName"
    #                     Invoke-Prelude_Event_ConstructComputerName -ErrorAction Stop
    #             }
    #             catch {
    #                 Write-Error "          Error: Failed to update the control when the event was triggered"
    #                 Write-Error "          $($PSItem.Exception.Message)"
    #                 Exit 1402
    #             }
    #     }

    #     end {
    #         # Verbose Output
    #             Write-Verbose ""
    #             Write-Verbose "    Return: $($Return)"
    #             Write-Verbose "--------------------------------------------------------------------------------------------------"
    #             Write-Verbose "  End: $($MyInvocation.MyCommand)"
    #             Write-Verbose "--------------------------------------------------------------------------------------------------"

    #         # Return
    #             Return $Return
    #     }
    # }

#EndRegion User Defined Functions


#-------------------------------------------------------------------------------------------------------------#
# Built-In Functions (Do Not Rename or Modify)
#-------------------------------------------------------------------------------------------------------------#
#Region

    function Invoke-Prelude_Event_FormShown {
        <#
        .SYNOPSIS
        This function runs when the form is first shown and performs all of the actions defined below.

        .DESCRIPTION
        This is a built-in function and should not be renamed. You can add or modify the code herein to perform the functions you want during the form shown event.

        .LINK
        form.psm1
        #>

        [CmdletBinding()]
        Param(
        #     [Parameter(Mandatory=$true,ValueFromPipeline=$false,
        #     HelpMessage="",
        #     Position=0)]
        #     [string]
        #         $Name
        )

        begin {
            # Verbose Output
                Write-Verbose "--------------------------------------------------------------------------------------------------"
                Write-Verbose "  Begin: $($MyInvocation.MyCommand)"
                Write-Verbose "--------------------------------------------------------------------------------------------------"

            # Console Output
                Write-Verbose "    - Event Triggered"
                Write-Host "    - Event Triggered"
                Write-Host "        Function: $($MyInvocation.MyCommand)"
        }

        process {

            try {

                # Determine Device Type
                    # Set Variables
                        $Temp_Variable_Name = "Prelude_DeviceType"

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
                        $Temp_Device_ChassisType = $((Get-CimInstance Win32_SystemEnclosure -Verbose:$false).ChassisTypes).ToString()
                        Write-Host "          Chassis Type: $($Temp_Device_ChassisType)"
                        Write-Verbose "          Chassis Type: $($Temp_Device_ChassisType)"

                        switch ($Temp_Device_ChassisType) {
                            {$ChassisType_Laptop -eq $_} { $Temp_Variable_Value = "Laptop" }
                            {$ChassisType_Desktop -eq $_} { $Temp_Variable_Value = "Desktop" }
                            {$ChassisType_Server -eq $_} { $Temp_Variable_Value = "Server" }
                            Default { $Temp_Variable_Value = "Unknown" }
                        }
                        Write-Host "          Chassis Name: $($Temp_Variable_Value)"

                    # Output Information
                        Write-Host "          Variable Name: $($Temp_Variable_Name)"
                        Write-Host "          Variable Value: $($Temp_Variable_Value)"
                        Write-Verbose "          Variable Name: $($Temp_Variable_Name)"
                        Write-Verbose "          Variable Value: $($Temp_Variable_Value)"

                    # Set Variable in PowerShell Environment
                        New-Variable -Name $Temp_Variable_Name -Value $Temp_Variable_Value -Scope Global -Force

                # Determine if Device is Virtual
                    # Set Variables
                        $Temp_Variable_Name = "Prelude_Device_Virtual"

                    # Get Data
                        $Temp_Device_Model = (Get-CimInstance Win32_ComputerSystem -Verbose:$false).Model
                        Write-Host "          Model: $($Temp_Device_Model)"
                        Write-Verbose "          Model: $($Temp_Device_Model)"

                        switch -Wildcard ($Temp_Device_Model) {
                            # Microsoft - Hyper-v
                            ("*Virtual Machine*") {
                                $Temp_Variable_Value = $true
                                Continue
                            }
                            # Oracle - VirtualBox
                            ("*VirtualBox*") {
                                $Temp_Variable_Value = $true
                                Continue
                            }
                            # VMware - Virtual Platform
                            ("*VMware Virtual Platform*") {
                                $Temp_Variable_Value = $true
                                Continue
                            }
                            # Oracle - Citrix
                            <#
                            ("*Unknown*") {

                            }
                            #>
                            Default {
                                $Temp_Variable_Value = $false
                            }
                        }

                    # Output Information
                        Write-Host "          Variable Name: $($Temp_Variable_Name)"
                        Write-Host "          Variable Value: $($Temp_Variable_Value)"
                        Write-Verbose "          Variable Name: $($Temp_Variable_Name)"
                        Write-Verbose "          Variable Value: $($Temp_Variable_Value)"

                    # Set Variable in PowerShell Environment
                        New-Variable -Name $Temp_Variable_Name -Value $Temp_Variable_Value -Scope Global -Force

                # Set Form Field Defaults
                    $Temp_Field_Controls = Get-Variable -Name "Prelude_Field_*_Input_control"

                    foreach ($Item in $Temp_Field_Controls) {
                        if (($Item.Value.Text -notin "",$null) -and ($Item.Value.GetType().Name -eq "ComboBox")) {
                            $Item.Value.SelectedItem = $Item.Value.Text
                        }
                    }
            }
            catch {
                Write-Error "          Error: Failed to run the event when the form was shown (Invoke-Prelude_Event_FormShown)"
                Write-Error "          $($PSItem.Exception.Message)"
                Exit 1402
            }

        # Get USMT State Stores
            try {
                $Temp_StorePath = Get-MECM_TSEnvironmentVariable -Name "Prelude_USMT_StorePath" -ErrorAction Stop
                $Temp_SourceComputers = (Get-ChildItem -Path $Temp_StorePath -Directory -ErrorAction Stop).Name
            }
            catch {
                Write-Host "        Error: Failed to get list of USMT State Stores from Prelude_USMT_StorePath"
                Exit 1401
            }

        # Add Form Items
            try {
                $Temp_Field_Control = Get-Variable -Name "Prelude_Field_SourceComputerName_Input_control"
                $Temp_Field_Control.Value.Items.AddRange($Temp_SourceComputers)
            }
            catch {
                Write-Host "        Error: Failed to add USMT State Store options to form control"
                Exit 1402
            }
        }

        end {
            # Verbose Output
                Write-Verbose ""
                Write-Verbose "--------------------------------------------------------------------------------------------------"
                Write-Verbose "  End: $($MyInvocation.MyCommand)"
                Write-Verbose "--------------------------------------------------------------------------------------------------"
        }
    }

#EndRegion Built-In Functions (Do Not Rename or Modify)