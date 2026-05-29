#-------------------------------------------------------------------------------------------------------------#
#    Prelude - Workflow Template - Modules
#-------------------------------------------------------------------------------------------------------------#

#-------------------------------------------------------------------------------------------------------------#
# Lifecycle Hook Functions
#-------------------------------------------------------------------------------------------------------------#
#Region

    function Invoke-Prelude_PreShow {
        <#
        .SYNOPSIS
        Lifecycle hook called by prelude.ps1 before the form is shown.

        .DESCRIPTION
        Runs any setup work required before the operator sees the form — environment
        validation, external data pre-loading, prerequisite checks, etc. The form
        will not open until this function completes successfully.

        Exit codes 1301–1399 are reserved for pre-show hook failures.

        .EXAMPLE
        Invoke-Prelude_PreShow

        .INPUTS
        None

        .OUTPUTS
        None

        .LINK
        prelude.ps1

        .LINK
        workflow.json
        #>

        [CmdletBinding()]
        Param()

        begin {
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  Begin: $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
        }

        process {
            # ---------------------------------------------------------------------------
            # Example: Environment / prerequisite check
            # ---------------------------------------------------------------------------
            # Verify that any required conditions are met before showing the form.
            # Exit with a non-zero code to abort if a critical requirement is not met.
            #
            # Write-Verbose "    - Check Prerequisites"
            # try {
            #     $Ready = Test-<YourCondition> -ErrorAction Stop
            #     Write-Verbose "        Status: $(if ($Ready) { 'Ready' } else { 'Not Ready' })"
            #     if (-not $Ready) { Exit 1301 }
            # }
            # catch {
            #     Write-Verbose "        Error: $($PSItem.Exception.Message)"
            #     Exit 1301
            # }

            # ---------------------------------------------------------------------------
            # Example: Pre-load data into global variables
            # ---------------------------------------------------------------------------
            # Fetch or compute any data that hooks, status indicators, or the post-submit
            # handler will need. Store results in $Global: variables so other functions
            # in this module can access them.
            #
            # Write-Verbose "    - Pre-load Data"
            # $Global:MyWorkflow_SomeData = Get-<YourData> -ErrorAction SilentlyContinue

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
        .SYNOPSIS
        Lifecycle hook called by prelude.ps1 after the operator submits the form.

        .DESCRIPTION
        Runs after the operator submits the form. Use this hook to write submitted
        values to an external system, set environment variables, trigger downstream
        processes, or perform any other post-submit work.

        Submitted field values are available in the global hashtable
        $Prelude_SubmittedValues, keyed by field name as defined in forms.json.

        Exit codes 1401–1499 are reserved for post-submit hook failures.

        .EXAMPLE
        Invoke-Prelude_PostSubmit

        .INPUTS
        None

        .OUTPUTS
        None

        .LINK
        prelude.ps1
        #>

        [CmdletBinding()]
        Param()

        begin {
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  Begin: $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
        }

        process {
            # ---------------------------------------------------------------------------
            # Example: Write submitted values to an external system
            # ---------------------------------------------------------------------------
            # $Prelude_SubmittedValues is a hashtable keyed by field name.
            # Iterate it or access individual fields by name.
            #
            # Write-Verbose "    - Write Values"
            # foreach ($Key in $Prelude_SubmittedValues.Keys) {
            #     Write-Verbose "        $Key = $($Prelude_SubmittedValues[$Key])"
            #     # Set-<YourTarget> -Name $Key -Value $Prelude_SubmittedValues[$Key]
            # }

            # ---------------------------------------------------------------------------
            # Example: Export submitted values using the export module
            # ---------------------------------------------------------------------------
            # export.psm1 provides pre-built functions for common output targets.
            # Each function reads $Prelude_SubmittedValues automatically — no need to
            # pass the hashtable unless you want to override it.
            #
            # Write-Verbose "    - Export Values"
            Export-Prelude_Json -Path (Join-Path $Config.logging.path "submitted-values.json") -Force
            Export-Prelude_Csv  -Path (Join-Path $Config.logging.path "submitted-values.csv") -Append

            Write-Verbose "    - Status: Complete"
        }

        end {
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  End: $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
        }
    }

#EndRegion Lifecycle Hook Functions


#-------------------------------------------------------------------------------------------------------------#
# Helper Functions
#-------------------------------------------------------------------------------------------------------------#
#Region

    # ---------------------------------------------------------------------------
    # Example: Domain-specific status check
    # ---------------------------------------------------------------------------
    # Define workflow-specific checks not covered by the library in modules/status.psm1.
    # Each function must return a hashtable with 'label' and 'state' keys.
    # Register the function name in workflow.json → hooks.status to include it in the sidebar.
    #
    # Valid states: status-ok (green), status-warn (amber)
    #
    # function Get-Prelude_StatusCheck_<YourCheck> {
    #     $Status_<YourCheck> = @{ label = "<CHECK>: UNKNOWN"; state = "status-warn" }
    #     if (<your condition>) {
    #         $Status_<YourCheck>.label = "<CHECK>: OK"
    #         $Status_<YourCheck>.state = "status-ok"
    #     } else {
    #         $Status_<YourCheck>.label = "<CHECK>: ERROR"
    #         $Status_<YourCheck>.state = "status-warn"
    #     }
    #     return $Status_<YourCheck>
    # }

#EndRegion Helper Functions


#-------------------------------------------------------------------------------------------------------------#
# Main Functions
#-------------------------------------------------------------------------------------------------------------#
#Region



#EndRegion Main Functions
