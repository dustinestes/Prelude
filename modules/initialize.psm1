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
        Returns the current UTC date/time as a sortable timestamp string.

        .DESCRIPTION
        Returns the current UTC date/time formatted as yyyy-MM-dd_HHmmssZ for use in log filenames and audit output.

        .EXAMPLE
        Get-Prelude_TimeStamp

        .INPUTS
        None

        .OUTPUTS
        String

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
                $Return = $(Get-Date).ToUniversalTime().ToString("yyyy-MM-dd_HHmmssZ")
            }
            catch {
                Write-Error "          Error: Failed to generate timestamp"
                Write-Error "          $($PSItem.Exception.Message)"
                Exit 1000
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
