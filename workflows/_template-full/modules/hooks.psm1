#-------------------------------------------------------------------------------------------------------------#
#    Prelude - Template (Full Layout) - Modules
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
        [CmdletBinding()]
        Param()

        begin {
            Write-Prelude_Log "--------------------------------------------------------------------------------------------------" -Severity Debug
            Write-Prelude_Log "  Begin: [$(Split-Path $MyInvocation.MyCommand.ScriptBlock.File -Leaf)] $($MyInvocation.MyCommand)" -Severity Debug
            Write-Prelude_Log "--------------------------------------------------------------------------------------------------" -Severity Debug
        }

        process {
            try {
                foreach ($Key in $Prelude_SubmittedValues.Keys) {
                    Write-Prelude_Log "Submitted value: $Key = $($Prelude_SubmittedValues[$Key])" -Severity Debug
                }

                Export-Prelude_Json -Path (Join-Path $Config.logging.path "submitted-values.json") -Force
                Write-Prelude_Log "Submitted values exported to: $(Join-Path $Config.logging.path 'submitted-values.json')" -Severity Debug
            }
            catch {
                # Re-throw with Prelude.WorkflowError to signal exit code 3 to the framework.
                # Use exit code 3 for workflow-layer failures (e.g. a required resource was
                # not found, a precondition was not met). Framework failures use exit code 1.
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
