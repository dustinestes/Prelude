#-------------------------------------------------------------------------------------------------------------#
#    American Greetings - Modules - Events
#-------------------------------------------------------------------------------------------------------------#
#
#    Module Name:  ag_Events
#    Description:  Module for standard event functions.
#    Version:      1.0
#    Author:       Dustin Estes | Insight
#    Created:      2023-07-22
#    Owner:        Insight Direct USA | All rights reserved
#
#-------------------------------------------------------------------------------------------------------------#


#-------------------------------------------------------------------------------------------------------------#
# Function Template
#-------------------------------------------------------------------------------------------------------------#
#Region

    # function Set-ag_Event_SiteInformation {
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

    function Invoke-ag_Event_AutomateSiteData {
        <#
        .SYNOPSIS
        This function configures the Site field with an event that causes the AD OU and Time Zone fields to update their values when the Site field is updated. The values chosen for AD OU and Time Zone are determined by comparing the choice in the Site field to the options in the sites.json file. 

        .DESCRIPTION
        This is a basic, user defined function for performing event-driven actions when called by an event on a field.

        .LINK
        fields.json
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
        }

        process {
     
            # Run the Triggered Event
                Write-Verbose "    Run Event"

                try {
                    # Set Form Field Values
                        Write-Verbose "      - Set Active Directory OU Field"
                        $AG_Field_ActiveDirectoryOU_Input_control.SelectedItem = $($AG_Field_Site_Input_Source_Content.$($AG_Field_Site_Input_Control.SelectedItem).activedirectoryou)
                        Write-Verbose "          Success"

                        Write-Verbose "      - Set Time Zone Field"
                        $AG_Field_TimeZone_Input_control.SelectedItem = $($AG_Field_Site_Input_Source_Content.$($AG_Field_Site_Input_Control.SelectedItem).timezone)
                        Write-Verbose "          Success"
                }
                catch {
                    Write-Error "          Error: Failed to update the control when the event was triggered"
                    Write-Error "          $($PSItem.Exception.Message)"
                    Exit 1402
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

    function Invoke-ag_Event_ConstructComputerName {
        <#
        .SYNOPSIS
        This function runs the event configured on the Computer Name field. It enables the field if it was previously disabled. If it as already enabled, there is no observable change. 

        .DESCRIPTION
        This is a basic, user defined function for performing event-driven actions when called by an event on a field.

        .LINK
        fields.json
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
        }

        process {

            Write-Host "Construct Computer Name"
            $AG_Field_ComputerName_Input_control.Text = "ItWorked"

            # # CheckBox Event Triggered
            #     Write-Verbose "    CheckBox Event Triggered"

            #     try {
            #         if ($AG_Field_CustomizeName_Input_control.checked -eq $true) {
            #             # Set Label to Enabled
            #                 Write-Verbose "      - Enable Computer Name Label Field"
            #                 $AG_Field_ComputerName_Label_control.enabled = $true
            #                 Write-Verbose "          Success"

            #             # Set Input to Enabled
            #                 Write-Verbose "      - Enable Computer Name Input Field"
            #                 $AG_Field_ComputerName_Input_control.enabled = $true
            #                 Write-Verbose "          Success"
            #         }
            #         elseif ($AG_Field_CustomizeName_Input_control.checked -eq $false) {
            #             # Set Label to Enabled
            #                 Write-Verbose "      - Enable Computer Name Label Field"
            #                 $AG_Field_ComputerName_Label_control.enabled = $false
            #                 Write-Verbose "          Success"

            #             # Set Input to Enabled
            #                 Write-Verbose "      - Enable Computer Name Input Field"
            #                 $AG_Field_ComputerName_Input_control.enabled = $false
            #                 Write-Verbose "          Success"
            #         }
            #     }
            #     catch {
            #         Write-Error "          Error: Failed to update the control when the event was triggered"
            #         Write-Error "          $($PSItem.Exception.Message)"
            #         Exit 1402
            #     }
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

    function Invoke-ag_Event_CustomizeName {
        <#
        .SYNOPSIS
        This function runs the event configured on the Computer Name field. It enables the field if it was previously disabled. If it as already enabled, there is no observable change. 

        .DESCRIPTION
        This is a basic, user defined function for performing event-driven actions when called by an event on a field.

        .LINK
        fields.json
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
        }

        process {
            # CheckBox Event Triggered
                Write-Verbose "    CheckBox Event Triggered"

                try {
                    if ($AG_Field_CustomizeName_Input_control.checked -eq $true) {
                        # Set Label to Enabled
                            Write-Verbose "      - Enable Computer Name Label Field"
                            $AG_Field_ComputerName_Label_control.enabled = $true
                            Write-Verbose "          Success"

                        # Set Input to Enabled
                            Write-Verbose "      - Enable Computer Name Input Field"
                            $AG_Field_ComputerName_Input_control.enabled = $true
                            Write-Verbose "          Success"
                    }
                    elseif ($AG_Field_CustomizeName_Input_control.checked -eq $false) {
                        # Set Label to Disabled
                            Write-Verbose "      - Enable Computer Name Label Field"
                            $AG_Field_ComputerName_Label_control.enabled = $false
                            Write-Verbose "          Success"

                        # Set Input to Disabled
                            Write-Verbose "      - Enable Computer Name Input Field"
                            $AG_Field_ComputerName_Input_control.enabled = $false
                            Write-Verbose "          Success"

                        # Reconstruct Computer Name
                            Invoke-ag_Event_ConstructComputerName -ErrorAction Stop
                    }
                }
                catch {
                    Write-Error "          Error: Failed to update the control when the event was triggered"
                    Write-Error "          $($PSItem.Exception.Message)"
                    Exit 1402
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

    function Invoke-ag_Event_CustomizeSiteData {
        <#
        .SYNOPSIS
        This function runs the event configured on the Customize Site field. It enables the Active Directory OU and Time Zone fields if they were previously disabled. If they were already enabled, there is no observable change. 

        .DESCRIPTION
        This is a basic, user defined function for performing event-driven actions when called by an event on a field.

        .LINK
        fields.json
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
        }

        process {
            # CheckBox Event Triggered
                Write-Verbose "    CheckBox Event Triggered"
                try {
                    if ($AG_Field_CustomizeSiteData_Input_control.checked -eq $true) {
                        # Set Label to Enabled
                            Write-Verbose "      - Enable Active Directory OU Label Field"
                            $AG_Field_ActiveDirectoryOU_Label_control.enabled = $true
                            Write-Verbose "          Success"

                        # Set Input to Enabled
                            Write-Verbose "      - Enable Active Directory OU Input Field"
                            $AG_Field_ActiveDirectoryOU_Input_control.enabled = $true
                            Write-Verbose "          Success"

                        # Set Label to Enabled
                            Write-Verbose "      - Enable Time Zone Label Field"
                            $AG_Field_TimeZone_Label_control.enabled = $true
                            Write-Verbose "          Success"

                        # Set Input to Enabled
                            Write-Verbose "      - Enable Time Zone Input Field"
                            $AG_Field_TimeZone_Input_control.enabled = $true
                            Write-Verbose "          Success"
                    }
                    elseif ($AG_Field_CustomizeSiteData_Input_control.checked -eq $false) {
                        # Set Label to Disabled
                            Write-Verbose "      - Enable Active Directory OU Label Field"
                            $AG_Field_ActiveDirectoryOU_Label_control.enabled = $false
                            Write-Verbose "          Success"

                        # Set Input to Disabled
                            Write-Verbose "      - Enable Active Directory OU Input Field"
                            $AG_Field_ActiveDirectoryOU_Input_control.enabled = $false
                            Write-Verbose "          Success"

                        # Set Label to Disabled
                            Write-Verbose "      - Enable Time Zone Label Field"
                            $AG_Field_TimeZone_Label_control.enabled = $false
                            Write-Verbose "          Success"

                        # Set Input to Disabled
                            Write-Verbose "      - Enable Time Zone Input Field"
                            $AG_Field_TimeZone_Input_control.enabled = $false
                            Write-Verbose "          Success"

                        # Reset Fields to Site Data from site.json
                            Invoke-ag_Event_AutomateSiteData -ErrorAction Stop
                    }
                }
                catch {
                    Write-Error "          Error: Failed to update the control when the event was triggered"
                    Write-Error "          $($PSItem.Exception.Message)"
                    Exit 1402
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


#EndRegion User Defined Functions

