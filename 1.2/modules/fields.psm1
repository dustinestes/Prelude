#-------------------------------------------------------------------------------------------------------------#
#    American Greetings - Modules - Fields
#-------------------------------------------------------------------------------------------------------------#
#
#    Module Name:  ag_Fields
#    Description:  Module for standard form field functions.
#    Version:      1.0
#    Author:       Dustin Estes | Insight
#    Created:      2023-07-22
#    Owner:        Insight Direct USA | All rights reserved
#
#-------------------------------------------------------------------------------------------------------------#


#-------------------------------------------------------------------------------------------------------------#
# User-Defined Functions
#-------------------------------------------------------------------------------------------------------------#
#Region


#EndRegion User-Defined Functions


#-------------------------------------------------------------------------------------------------------------#
# Main Functions
#-------------------------------------------------------------------------------------------------------------#
#Region

    function Set-ag_FieldEvent {
        <#
        .SYNOPSIS
        A function called by the form.psm1 module to set the defined event and action on the specified form field.

        .DESCRIPTION
        A function called by the form.psm1 module to set the defined event and action on the specified form field. The events are defined within the events section of a specific field within the fields.json file. This is read by the form.psm1 file while constructing the windows.form object and then passed to this function.

        .PARAMETER Field
        The name of the field that the event should be added to.

        .PARAMETER Event
        The type of the event that will be added to the field.

        .PARAMETER Function
        The function to be perfomed when the event is triggered on the field.

        .EXAMPLE
        Set-ag_FieldEvent -Field "Site_Input" -Event Add_SelectedIndexChanged
        A sample command that uses the function or script, optionally followed by sample output and a description. Repeat this keyword for each example.

        .INPUTS
        None. Piped objects are not supported.

        .OUTPUTS
        System.Boolean

        .NOTES
        None.

        .LINK
        Show-ag_Form

        .LINK
        events.psm1
        #>

        [CmdletBinding()]
        Param(
            [Parameter(Mandatory=$true,ValueFromPipeline=$false,
            HelpMessage="The name of the field that the event should be added to.",
            Position=0)]
            [string]
                $Field,

            [Parameter(Mandatory=$true,ValueFromPipeline=$false,
            HelpMessage="The type of the event that will be added to the field.",
            Position=0)]
            [ValidateSet("Add_SelectedIndexedChanged", "Temp", "Temp")]
            [string]
                $Event
        )

        begin {
            # Verbose Output
                Write-Verbose "--------------------------------------------------------------------------------------------------"
                Write-Verbose "  Begin: $($MyInvocation.MyCommand)"
                Write-Verbose "--------------------------------------------------------------------------------------------------"
        }

        process {
            # WhatIf Processing
                # $PSCmdlet.ShouldProcess('TARGET')
                    # What if: Performing the operation "FUNCTION_NAME" on target "TARGET".
                # $PSCmdlet.ShouldProcess('TARGET','OPERATION')
                    # What if: Performing the operation "OPERATION" on target "TARGET".
                # $PSCmdlet.ShouldProcess('MESSAGE','TARGET','OPERATION')
                    #What if: MESSAGE
                if($PSCmdlet.ShouldProcess($file.Name)){
                    $file.Delete()
                }

            # Verbose Output
                # Indent Level 1
                    Write-Verbose "    Operation Name"

                # Indent Level 2
                    Write-Verbose "      - Step Name within Operation"

                # Indent Level 3
                    Write-Verbose "          Value: $(<#Some Value#>)"

            # Try/Catch Structure
                try {

                }
                catch {
                    Write-Warning "          Warning: Message content goes here"
                    Write-Error "          Error: Message content goes here"
                    Write-Error "          $($PSItem.Exception.Message)"
                    Exit 1000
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

    function Confirm-ag_FieldInput {
        <#
        .SYNOPSIS
        A function called by the form.psm1 module to validate the input on the specified form field.

        .DESCRIPTION
        A function called by the form.psm1 module to validate the input on the specified form field. The validation types are set by configuring the validation section of the fields.json file. This is read by the form.psm1 file while inputing data into the windows.form object and then passed to this function.

        .PARAMETER Field
        The name of the field that the validation should be performed on.

        .PARAMETER Validation
        The type of validation that will be performed on the field.

        .EXAMPLE
        Confirm-ag_FieldInput -Field "Site_Input" -Validation "required"
        This will validate the input on the field named Site_Input and ensure it meets the requirements of the requied validation ruleset.

        .INPUTS
        None. Piped objects are not supported.

        .OUTPUTS
        System.Boolean

        .NOTES
        None.

        .LINK
        Show-ag_Form

        #>

        [CmdletBinding()]
        Param(
            [Parameter(Mandatory=$true,ValueFromPipeline=$false,
            HelpMessage="The name of the field that the validation should be performed on.",
            Position=0)]
            [string]
                $Field,

            [Parameter(Mandatory=$true,ValueFromPipeline=$false,
            HelpMessage="The type of validation that will be performed on the field.",
            Position=0)]
            [ValidateSet("required", "notnull", "regex")]
            [string]
                $Event
        )

        begin {
            # Verbose Output
                Write-Verbose "--------------------------------------------------------------------------------------------------"
                Write-Verbose "  Begin: $($MyInvocation.MyCommand)"
                Write-Verbose "--------------------------------------------------------------------------------------------------"
        }

        process {
            # WhatIf Processing
                # $PSCmdlet.ShouldProcess('TARGET')
                    # What if: Performing the operation "FUNCTION_NAME" on target "TARGET".
                # $PSCmdlet.ShouldProcess('TARGET','OPERATION')
                    # What if: Performing the operation "OPERATION" on target "TARGET".
                # $PSCmdlet.ShouldProcess('MESSAGE','TARGET','OPERATION')
                    #What if: MESSAGE
                if($PSCmdlet.ShouldProcess($file.Name)){
                    $file.Delete()
                }

            # Verbose Output
                # Indent Level 1
                    Write-Verbose "    Operation Name"

                # Indent Level 2
                    Write-Verbose "      - Step Name within Operation"

                # Indent Level 3
                    Write-Verbose "          Value: $(<#Some Value#>)"

            # Try/Catch Structure
                try {

                }
                catch {
                    Write-Warning "          Warning: Message content goes here"
                    Write-Error "          Error: Message content goes here"
                    Write-Error "          $($PSItem.Exception.Message)"
                    Exit 1000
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

#EndRegion Main Functions

