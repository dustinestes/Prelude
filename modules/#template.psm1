#-------------------------------------------------------------------------------------------------------------#
#    Prelude - Modules - [ModuleName]
#-------------------------------------------------------------------------------------------------------------#
#
#    Module Name:  Prelude_[ModuleName]
#    Description:  [Description]
#    Version:      1.0.0
#    Author:       Dustin Estes
#    Created:      [yyyy-MM-dd]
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

    # function Verb-Prelude_Noun {
    #     <#
    #     .SYNOPSIS
    #     Brief description.
    #
    #     .DESCRIPTION
    #     Detailed description.
    #
    #     .PARAMETER Name
    #     Description of the parameter.
    #
    #     .EXAMPLE
    #     Verb-Prelude_Noun -Name "Value"
    #
    #     .INPUTS
    #     None
    #
    #     .OUTPUTS
    #     None
    #
    #     .NOTES
    #     None
    #
    #     .LINK
    #     None
    #     #>
    #
    #     [CmdletBinding()]
    #     Param(
    #         [Parameter(Mandatory=$true,ValueFromPipeline=$false,
    #         HelpMessage="",
    #         Position=0)]
    #         [string]
    #             $Name
    #     )
    #
    #     begin {
    #         Write-Verbose "--------------------------------------------------------------------------------------------------"
    #         Write-Verbose "  Begin: $($MyInvocation.MyCommand)"
    #         Write-Verbose "--------------------------------------------------------------------------------------------------"
    #     }
    #
    #     process {
    #         try {
    #
    #         }
    #         catch {
    #             Write-Error "          Error: Message content goes here"
    #             Write-Error "          $($PSItem.Exception.Message)"
    #             Exit 1000
    #         }
    #     }
    #
    #     end {
    #         Write-Verbose ""
    #         Write-Verbose "    Return: $($Return)"
    #         Write-Verbose "--------------------------------------------------------------------------------------------------"
    #         Write-Verbose "  End: $($MyInvocation.MyCommand)"
    #         Write-Verbose "--------------------------------------------------------------------------------------------------"
    #
    #         Return $Return
    #     }
    # }

#EndRegion Main Functions
