#-------------------------------------------------------------------------------------------------------------#
#    Prelude - Modules - Initialize
#-------------------------------------------------------------------------------------------------------------#
#
#    Module Name:  Prelude_Initialize
#    Description:  Module for standard initialization functions.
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


#EndRegion Helper Functions


#-------------------------------------------------------------------------------------------------------------#
# Main Functions
#-------------------------------------------------------------------------------------------------------------#
#Region

    function Get-Prelude_TimeStamp {
        <#
        .SYNOPSIS
        Gets the current timestamp in UTC and outputs using the desired format.

        .DESCRIPTION
        Gets the current timestamp in UTC and outputs using the desired format: yyyy-MM-dd_HHmmssZ

        .EXAMPLE
        Get-Prelude_TimeStamp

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
        Param()

        begin {
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  Begin: $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
        }

        process {
            Write-Verbose "    Get Timestamp"
            Write-Verbose "      - Format: yyyy-MM-dd_HHmmssZ"

            try {
                $Return = $($(Get-Date).ToUniversalTime().ToString("yyyy-MM-dd_HHmmssZ"))
            }
            catch {
                Write-Error "      - Error: Could not get Timestamp"
                Write-Error "          $($PSItem.Exception.Message)"
                Exit 1000
            }

            Write-Verbose "      - Return: $($Return)"
        }

        end {
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  End: $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"

            Return $Return
        }
    }

#EndRegion Main Functions
