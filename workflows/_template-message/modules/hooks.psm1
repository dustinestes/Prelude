#-------------------------------------------------------------------------------------------------------------#
#    Prelude - Template (Message Layout) - Modules
#-------------------------------------------------------------------------------------------------------------#

#-------------------------------------------------------------------------------------------------------------#
# Lifecycle Hook Functions
#-------------------------------------------------------------------------------------------------------------#
#Region

    function Invoke-Prelude_PreShow {
        [CmdletBinding()]
        Param()

        begin {
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  Begin: [$(Split-Path $MyInvocation.MyCommand.ScriptBlock.File -Leaf)] $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
        }

        process {
            try {
                Write-Verbose "    - Checking preconditions"
                # ---------------------------------------------------------------------------
                # Place pre-show logic here.
                # Example: validate environment, check prerequisites, populate dynamic values.
                # ---------------------------------------------------------------------------
                Write-Verbose "    - Status: Complete"
            }
            catch {
                # Re-throw with Prelude.WorkflowError to signal exit code 3 to the framework.
                Write-Error -Message $PSItem.Exception.Message -ErrorId "Prelude.WorkflowError" -ErrorAction Stop
            }
        }

        end {
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  End: [$(Split-Path $MyInvocation.MyCommand.ScriptBlock.File -Leaf)] $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
        }
    }

    function Invoke-Prelude_PostSubmit {
        <#
        In the message layout, $Return_ButtonChoice indicates which button the operator
        clicked: "Submit" (primary/proceed) or "Cancel" (secondary/dismiss).

        Use this to branch your post-submit logic based on the operator's choice.
        #>

        [CmdletBinding()]
        Param()

        begin {
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  Begin: [$(Split-Path $MyInvocation.MyCommand.ScriptBlock.File -Leaf)] $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
        }

        process {
            try {
                Write-Verbose "    - Button Choice: $Return_ButtonChoice"

                if ($Return_ButtonChoice -eq 'Submit') {
                    Write-Verbose "    - Action: Proceeding"
                    # ---------------------------------------------------------------------------
                    # Place your proceed logic here.
                    # Example: trigger the update process, log the decision, etc.
                    # ---------------------------------------------------------------------------
                }
                else {
                    Write-Verbose "    - Action: Deferring"
                    # ---------------------------------------------------------------------------
                    # Place your defer logic here.
                    # Example: schedule a re-run, log the deferral, notify a system, etc.
                    # ---------------------------------------------------------------------------
                }

                Write-Verbose "    - Status: Complete"
            }
            catch {
                # Re-throw with Prelude.WorkflowError to signal exit code 3 to the framework.
                Write-Error -Message $PSItem.Exception.Message -ErrorId "Prelude.WorkflowError" -ErrorAction Stop
            }
        }

        end {
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  End: [$(Split-Path $MyInvocation.MyCommand.ScriptBlock.File -Leaf)] $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
        }
    }

#EndRegion Lifecycle Hook Functions
