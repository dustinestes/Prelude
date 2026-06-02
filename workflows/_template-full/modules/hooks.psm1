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
        [CmdletBinding()]
        Param()

        begin {
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  Begin: [$(Split-Path $MyInvocation.MyCommand.ScriptBlock.File -Leaf)] $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
        }

        process {
            try {
                Write-Verbose "    - Submitted Values"
                foreach ($Key in $Prelude_SubmittedValues.Keys) {
                    Write-Verbose "        $Key = $($Prelude_SubmittedValues[$Key])"
                }

                Export-Prelude_Json -Path (Join-Path $Config.logging.path "submitted-values.json") -Force

                Write-Verbose "    - Status: Complete"
            }
            catch {
                # Re-throw with Prelude.WorkflowError to signal exit code 3 to the framework.
                # Use exit code 3 for workflow-layer failures (e.g. a required resource was
                # not found, a precondition was not met). Framework failures use exit code 1.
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
