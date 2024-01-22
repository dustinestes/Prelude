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

#End Region Helper Functions


#-------------------------------------------------------------------------------------------------------------#
# Main Functions
#-------------------------------------------------------------------------------------------------------------#
#Region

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
    
#End Region Main Functions

