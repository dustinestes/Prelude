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
            Write-Prelude_Log "--------------------------------------------------------------------------------------------------" -Severity Debug
            Write-Prelude_Log "  Begin: [$(Split-Path $MyInvocation.MyCommand.ScriptBlock.File -Leaf)] $($MyInvocation.MyCommand)" -Severity Debug
            Write-Prelude_Log "--------------------------------------------------------------------------------------------------" -Severity Debug
        }

        process {
            try {
                # ---------------------------------------------------------------------------
                # Place pre-show logic here.
                # Example: validate environment, check prerequisites, populate dynamic values.
                # ---------------------------------------------------------------------------
            }
            catch {
                # Re-throw with Prelude.WorkflowError to signal exit code 3 to the framework.
                Write-Error -Message $PSItem.Exception.Message -ErrorId "Prelude.WorkflowError" -ErrorAction Stop
            }
        }

        end {
            Write-Prelude_Log "--------------------------------------------------------------------------------------------------" -Severity Debug
            Write-Prelude_Log "  End: [$(Split-Path $MyInvocation.MyCommand.ScriptBlock.File -Leaf)] $($MyInvocation.MyCommand)" -Severity Debug
            Write-Prelude_Log "--------------------------------------------------------------------------------------------------" -Severity Debug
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
            Write-Prelude_Log "--------------------------------------------------------------------------------------------------" -Severity Debug
            Write-Prelude_Log "  Begin: [$(Split-Path $MyInvocation.MyCommand.ScriptBlock.File -Leaf)] $($MyInvocation.MyCommand)" -Severity Debug
            Write-Prelude_Log "--------------------------------------------------------------------------------------------------" -Severity Debug
        }

        process {
            Write-Prelude_Log "Return_ButtonChoice: $Return_ButtonChoice" -Severity Debug
            try {
                if ($Return_ButtonChoice -eq 'Submit') {
                    # ---------------------------------------------------------------------------
                    # Place your proceed logic here.
                    # Example: trigger the update process, log the decision, etc.
                    # ---------------------------------------------------------------------------
                }
                else {
                    # ---------------------------------------------------------------------------
                    # Place your defer logic here.
                    # Example: schedule a re-run, log the deferral, notify a system, etc.
                    # ---------------------------------------------------------------------------
                }
            }
            catch {
                # Re-throw with Prelude.WorkflowError to signal exit code 3 to the framework.
                Write-Error -Message $PSItem.Exception.Message -ErrorId "Prelude.WorkflowError" -ErrorAction Stop
            }
        }

        end {
            Write-Prelude_Log "--------------------------------------------------------------------------------------------------" -Severity Debug
            Write-Prelude_Log "  End: [$(Split-Path $MyInvocation.MyCommand.ScriptBlock.File -Leaf)] $($MyInvocation.MyCommand)" -Severity Debug
            Write-Prelude_Log "--------------------------------------------------------------------------------------------------" -Severity Debug
        }
    }

#EndRegion Lifecycle Hook Functions
