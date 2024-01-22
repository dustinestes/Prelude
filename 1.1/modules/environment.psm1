#-------------------------------------------------------------------------------------------------------------#
#    American Greetings - Modules - Environment
#-------------------------------------------------------------------------------------------------------------#
#
#    Module Name:  ag_Environment
#    Description:  Module for standard environment functions.
#    Version:      1.0
#    Author:       Dustin Estes | Insight
#    Created:      2023-06-28
#    Owner:        Insight Direct USA | All rights reserved
#
#-------------------------------------------------------------------------------------------------------------#


#-------------------------------------------------------------------------------------------------------------#
# Helper Functions
#-------------------------------------------------------------------------------------------------------------#
#Region


#End Region Helper Functions


#-------------------------------------------------------------------------------------------------------------#
# Main Functions
#-------------------------------------------------------------------------------------------------------------#
#Region

    function Get-ag_TimeStamp {
        <#
        .SYNOPSIS
        Gets the current timestamp in UTC and outputs using the desired format.

        .DESCRIPTION
        Gets the current timestamp in UTC and outputs using the desired format: yyyy-MM-dd_HHmmssZ

        .EXAMPLE
        Get-ag_TimeStamp

        .INPUTS
        None

        .OUTPUTS
        UTC Timestamp in the format: yyyy-MM-dd_HHmmssZ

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
            # Write Output
                Write-Verbose "--------------------------------------------------------------------------------------------------"
                Write-Verbose "  Begin: $($MyInvocation.MyCommand)"
                Write-Verbose "--------------------------------------------------------------------------------------------------"
        }

        process {
            # Verbose Output
                Write-Verbose "    Get Timestamp"
                Write-Verbose "      - Format: yyyy-MM-dd_HHmmssZ"

            # Try/Catch
                try {
                    $Return      = $($(Get-Date).ToUniversalTime().ToString("yyyy-MM-dd_HHmmssZ"))
                }
                catch {
                    Write-Error "      - Error: Could not get Timestamp"
                    Write-Error "          $($PSItem.Exception.Message)"
                    Exit 1000
                }

            # Verbose Output
                Write-Verbose "      - Return: $($Return)"
        }

        end {
            # Return Value
                Return $Return

            # Write Output
                Write-Verbose "--------------------------------------------------------------------------------------------------"
                Write-Verbose "  End: $($MyInvocation.MyCommand)"
                Write-Verbose "--------------------------------------------------------------------------------------------------"
        }
    }

#End Region Main Functions

