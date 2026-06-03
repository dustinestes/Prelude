#-------------------------------------------------------------------------------------------------------------#
#    Prelude - Framework - Event Handlers
#-------------------------------------------------------------------------------------------------------------#

#-------------------------------------------------------------------------------------------------------------#
# Change Event Handlers
#-------------------------------------------------------------------------------------------------------------#
#Region

    function Invoke-Prelude_FieldEvent_Change_FilterDependent {
        <#
        .SYNOPSIS
        Change-event handler — filters dependent select fields based on a parent selection.

        .DESCRIPTION
        Called by the render module when a field fires a change event wired to this handler. Scans
        Config_Form for all fields that declare a 'parent' property matching the triggering field's id,
        then for each dependent field loads its source file, extracts the subproperty for the selected
        value, and returns an update patch enabling and populating the dependent field.

        If no match is found for the selected value the dependent field is cleared and disabled.

        Dependent fields must declare:
          "parent":  "<parentFieldId>"
          "source":  { "type": "property", "path": "<relative path>", "property": "<key>" }

        .PARAMETER FieldName
        The id of the field that triggered the event. Passed by the render module as the first
        positional argument.

        .PARAMETER Value
        The selected value of the triggering field. Passed by the render module as the second
        positional argument.

        .EXAMPLE
        Invoke-Prelude_FieldEvent_Change_FilterDependent "ExampleSelect" "Option A"

        .INPUTS
        None

        .OUTPUTS
        Hashtable keyed by field id, each value a hashtable with 'options' and 'enabled' keys.

        .LINK
        render.psm1
        #>

        [CmdletBinding()]
        [OutputType([hashtable])]
        Param(
            [Parameter(Position=0)] [string] $FieldName,
            [Parameter(Position=1)] [string] $Value
        )

        begin {
            Write-Prelude_Log "--------------------------------------------------------------------------------------------------" -Severity Debug
            Write-Prelude_Log "  Begin: [$(Split-Path $MyInvocation.MyCommand.ScriptBlock.File -Leaf)] $($MyInvocation.MyCommand)" -Severity Debug
            Write-Prelude_Log "--------------------------------------------------------------------------------------------------" -Severity Debug
            Write-Prelude_Log "    - FieldName: $FieldName" -Severity Debug
            Write-Prelude_Log "    - Value:     $Value" -Severity Debug
        }

        process {
            $Return = @{}

            try {
                # Collect all fields that declare this field as their parent
                $DependentFields = @()
                foreach ($Step in $Config_Form.steps) {
                    $DependentFields += $Step.fields | Where-Object { $_.parent -eq $FieldName }
                }
                Write-Prelude_Log "    - Dependent fields: $($DependentFields.Count)" -Severity Debug

                foreach ($Field in $DependentFields) {
                    if (-not $Field.source -or -not $Field.source.path -or -not $Field.source.property) {
                        Write-Warning "          Warning: Dependent field '$($Field.id)' is missing source.path or source.property — skipped"
                        continue
                    }

                    $SourcePath = Join-Path $WorkflowPath ($Field.source.path -replace '\\', '/')
                    Write-Prelude_Log "    - Field: $($Field.id) — loading source: $SourcePath" -Severity Debug
                    $Content    = Get-Content -Path $SourcePath -Raw -ErrorAction Stop | ConvertFrom-Json -ErrorAction Stop
                    $ParentData = $Content.$Value

                    if ($ParentData -and $ParentData.($Field.source.property)) {
                        $Options           = @($ParentData.($Field.source.property).psobject.Properties.Value | Where-Object { $_ -ne "" })
                        $Return[$Field.id] = @{ options = $Options; enabled = $true }
                        Write-Prelude_Log "        $($Field.id): $($Options.Count) options loaded" -Severity Debug
                    }
                    else {
                        $Return[$Field.id] = @{ options = @(); enabled = $false }
                        Write-Prelude_Log "        $($Field.id): cleared — no match for '$Value'" -Severity Debug
                    }
                }

                Write-Prelude_Log "Field event: $FieldName changed to '$Value' — $($Return.Count) dependent field(s) updated"
            }
            catch {
                Write-Warning "          Warning: $($MyInvocation.MyCommand) failed — $($PSItem.Exception.Message)"
            }
        }

        end {
            Write-Prelude_Log "    - Return: $($Return.Count) field update(s)" -Severity Debug
            Write-Prelude_Log "--------------------------------------------------------------------------------------------------" -Severity Debug
            Write-Prelude_Log "  End: [$(Split-Path $MyInvocation.MyCommand.ScriptBlock.File -Leaf)] $($MyInvocation.MyCommand)" -Severity Debug
            Write-Prelude_Log "--------------------------------------------------------------------------------------------------" -Severity Debug

            Return $Return
        }
    }

#EndRegion Change Event Handlers
