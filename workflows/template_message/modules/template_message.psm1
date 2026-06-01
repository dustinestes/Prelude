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
            Write-Verbose "  Begin: $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
        }

        process {
            Write-Verbose "    - Status: Complete"
        }

        end {
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  End: $($MyInvocation.MyCommand)"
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
            Write-Verbose "  Begin: $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
        }

        process {
            Write-Verbose "    - Button Choice: $Return_ButtonChoice"

            if ($Return_ButtonChoice -eq 'Submit') {
                Write-Verbose "    - Action: Proceeding with maintenance"
                # ---------------------------------------------------------------------------
                # Place your proceed logic here.
                # Example: trigger the update process, log the decision, etc.
                # ---------------------------------------------------------------------------
            }
            else {
                Write-Verbose "    - Action: Postponing — scheduling reminder"
                # ---------------------------------------------------------------------------
                # Place your postpone logic here.
                # Example: schedule a re-run, log the deferral, notify a system, etc.
                # ---------------------------------------------------------------------------
            }

            Write-Verbose "    - Status: Complete"
        }

        end {
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  End: $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
        }
    }

#EndRegion Lifecycle Hook Functions
