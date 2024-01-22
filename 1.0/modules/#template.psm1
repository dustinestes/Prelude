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
# Sample Functions
#-------------------------------------------------------------------------------------------------------------#
#Region

    # function Verb-Noun {
    #     <#
    #     .SYNOPSIS
    #     A brief description of the function or script. This keyword can be used only once in each topic.

    #     .DESCRIPTION
    #     A detailed description of the function or script. This keyword can be used only once in each topic.

    #     .PARAMETER Name
    #     The description of a parameter. Add a .PARAMETER keyword for each parameter in the function or script syntax.
    #     You can also specify a parameter description by placing a comment in the function or script syntax immediately before the parameter variable name. For this to work, you must also have a comment block with at least one keyword. If you use both a syntax comment and a .PARAMETER keyword, the description associated with the .PARAMETER keyword is used, and the syntax comment is ignored.

    #     .EXAMPLE
    #     Verb-Noun -Name Value
    #     A sample command that uses the function or script, optionally followed by sample output and a description. Repeat this keyword for each example.

    #     .INPUTS
    #     The .NET types of objects that can be piped to the function or script. You can also include a description of the input objects.

    #     .OUTPUTS
    #     The .NET type of the objects that the cmdlet returns. You can also include a description of the returned objects.

    #     .NOTES
    #     Additional information about the function or script.

    #     .LINK
    #     https://docs.microsoft.com/en-us/powershell/module/microsoft.powershell.core/about/about_comment_based_help?view=powershell-7.2

    #     #>

    #     [CmdletBinding(
    #         SupportsShouldProcess,
    #         ConfirmImpact = 'High')]
    #     Param(
    #         [Parameter(Mandatory=$true,ValueFromPipeline=$false,
    #         HelpMessage="",
    #         Position=0)]
    #         [string]
    #             $Name
    #     )

    #     begin {
    #         # Verbose Output
    #             Write-Verbose "--------------------------------------------------------------------------------------------------"
    #             Write-Verbose "  Begin: $($MyInvocation.MyCommand)"
    #             Write-Verbose "--------------------------------------------------------------------------------------------------"
    #     }

    #     process {
    #         # WhatIf Processing
    #             # $PSCmdlet.ShouldProcess('TARGET')
    #                 # What if: Performing the operation "FUNCTION_NAME" on target "TARGET".
    #             # $PSCmdlet.ShouldProcess('TARGET','OPERATION')
    #                 # What if: Performing the operation "OPERATION" on target "TARGET".
    #             # $PSCmdlet.ShouldProcess('MESSAGE','TARGET','OPERATION')
    #                 #What if: MESSAGE
    #             if($PSCmdlet.ShouldProcess($file.Name)){
    #                 $file.Delete()
    #             }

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

#EndRegion Sample Functions


#-------------------------------------------------------------------------------------------------------------#
# Helper Functions
#-------------------------------------------------------------------------------------------------------------#
#Region


#End Region Helper Functions


#-------------------------------------------------------------------------------------------------------------#
# Main Functions
#-------------------------------------------------------------------------------------------------------------#
#Region


#End Region Main Functions

