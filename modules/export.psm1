#-------------------------------------------------------------------------------------------------------------#
#    Prelude - Modules - Export
#-------------------------------------------------------------------------------------------------------------#


#-------------------------------------------------------------------------------------------------------------#
# Export Functions
#-------------------------------------------------------------------------------------------------------------#
#Region

    function Export-Prelude_Json {
        <#
        .SYNOPSIS
        Writes submitted form values to a JSON file.

        .DESCRIPTION
        Serializes the submitted form values hashtable to a pretty-printed JSON file at the specified
        path. Creates the parent directory if it does not exist. Fails if the file already exists
        unless -Force is specified.

        Supported on Windows, macOS, and Linux. JSON serialization and UTF-8 file I/O are
        cross-platform; no platform-specific code paths are required. File encoding is UTF-8
        without BOM on all platforms.

        Reads from the global $Prelude_SubmittedValues hashtable populated by Show-Prelude_Renderer
        unless a hashtable is supplied via -Values.

        .PARAMETER Path
        The full path to the output JSON file.

        .PARAMETER Values
        Optional. Hashtable of field values to export. Defaults to $Prelude_SubmittedValues.

        .PARAMETER Force
        Overwrite the file if it already exists.

        .EXAMPLE
        Export-Prelude_Json -Path "C:\Logs\prelude-output.json"

        .EXAMPLE
        Export-Prelude_Json -Path "C:\Logs\prelude-output.json" -Force

        .INPUTS
        None

        .OUTPUTS
        None

        .LINK
        render.psm1
        #>

        [CmdletBinding(SupportsShouldProcess)]
        Param(
            [Parameter(Mandatory)] [string]    $Path,
            [Parameter()]          [hashtable] $Values,
            [Parameter()]          [switch]    $Force
        )

        begin {
            Write-Prelude_Log "--------------------------------------------------------------------------------------------------" -Severity Debug
            Write-Prelude_Log "  Begin: [$(Split-Path $MyInvocation.MyCommand.ScriptBlock.File -Leaf)] $($MyInvocation.MyCommand)" -Severity Debug
            Write-Prelude_Log "--------------------------------------------------------------------------------------------------" -Severity Debug
            Write-Prelude_Log "    - Path:  $Path" -Severity Debug
            Write-Prelude_Log "    - Force: $Force" -Severity Debug
        }

        process {
            if (-not $PSBoundParameters.ContainsKey('Values')) { $Values = $Prelude_SubmittedValues }

            if (-not $Values) {
                Write-Warning "$($MyInvocation.MyCommand): No values to export — `$Prelude_SubmittedValues is empty or null."
                return
            }

            Write-Prelude_Log "    - Values: $($Values.Count) field(s)" -Severity Debug

            $Parent = [System.IO.Path]::GetDirectoryName($Path)
            if ($Parent -and -not (Test-Path $Parent)) {
                if ($PSCmdlet.ShouldProcess($Parent, "Create directory")) {
                    New-Item -ItemType Directory -Path $Parent -Force | Out-Null
                    Write-Prelude_Log "    - Created directory: $Parent" -Severity Debug
                }
            }

            if ((Test-Path $Path) -and -not $Force) {
                Write-Error "$($MyInvocation.MyCommand): File already exists: $Path. Use -Force to overwrite."
                return
            }

            if ($PSCmdlet.ShouldProcess($Path, "Write JSON file")) {
                $Json     = $Values | ConvertTo-Json -Depth 5
                $Encoding = [System.Text.UTF8Encoding]::new($false)
                [System.IO.File]::WriteAllText($Path, $Json, $Encoding)
                Write-Prelude_Log "    - Written: $Path" -Severity Debug
                Write-Prelude_Log "JSON exported: $Path"
            }
        }

        end {
            Write-Prelude_Log "--------------------------------------------------------------------------------------------------" -Severity Debug
            Write-Prelude_Log "  End: [$(Split-Path $MyInvocation.MyCommand.ScriptBlock.File -Leaf)] $($MyInvocation.MyCommand)" -Severity Debug
            Write-Prelude_Log "--------------------------------------------------------------------------------------------------" -Severity Debug
        }
    }


    function Export-Prelude_Csv {
        <#
        .SYNOPSIS
        Writes submitted form values as a row in a CSV file.

        .DESCRIPTION
        Writes the submitted form values to a CSV file. Column order is sorted alphabetically by
        field name for consistency. Creates the parent directory if it does not exist.

        Without -Append: writes (or overwrites) the file with a header row followed by one data row.
        With -Append: adds a data row to an existing file, or creates the file with header if it
        does not yet exist.

        Platform behavior:
          Windows  — Line endings are CRLF.
          macOS    — Line endings are LF.
          Linux    — Line endings are LF.

        File encoding is UTF-8 without BOM on all platforms.

        Reads from the global $Prelude_SubmittedValues hashtable populated by Show-Prelude_Renderer
        unless a hashtable is supplied via -Values.

        .PARAMETER Path
        The full path to the output CSV file.

        .PARAMETER Values
        Optional. Hashtable of field values to export. Defaults to $Prelude_SubmittedValues.

        .PARAMETER Append
        Append a data row to an existing CSV. Creates the file with a header if it does not exist.

        .EXAMPLE
        Export-Prelude_Csv -Path "C:\Logs\prelude-output.csv"

        .EXAMPLE
        Export-Prelude_Csv -Path "C:\Logs\deployments.csv" -Append

        .INPUTS
        None

        .OUTPUTS
        None

        .LINK
        render.psm1
        #>

        [CmdletBinding(SupportsShouldProcess)]
        Param(
            [Parameter(Mandatory)] [string]    $Path,
            [Parameter()]          [hashtable] $Values,
            [Parameter()]          [switch]    $Append
        )

        begin {
            Write-Prelude_Log "--------------------------------------------------------------------------------------------------" -Severity Debug
            Write-Prelude_Log "  Begin: [$(Split-Path $MyInvocation.MyCommand.ScriptBlock.File -Leaf)] $($MyInvocation.MyCommand)" -Severity Debug
            Write-Prelude_Log "--------------------------------------------------------------------------------------------------" -Severity Debug
            Write-Prelude_Log "    - Path:   $Path" -Severity Debug
            Write-Prelude_Log "    - Append: $Append" -Severity Debug
        }

        process {
            if (-not $PSBoundParameters.ContainsKey('Values')) { $Values = $Prelude_SubmittedValues }

            if (-not $Values) {
                Write-Warning "$($MyInvocation.MyCommand): No values to export — `$Prelude_SubmittedValues is empty or null."
                return
            }

            Write-Prelude_Log "    - Values: $($Values.Count) field(s)" -Severity Debug

            $Parent = [System.IO.Path]::GetDirectoryName($Path)
            if ($Parent -and -not (Test-Path $Parent)) {
                if ($PSCmdlet.ShouldProcess($Parent, "Create directory")) {
                    New-Item -ItemType Directory -Path $Parent -Force | Out-Null
                    Write-Prelude_Log "    - Created directory: $Parent" -Severity Debug
                }
            }

            $SortedKeys = $Values.Keys | Sort-Object
            $Header     = $SortedKeys -join ","
            $Row        = ($SortedKeys | ForEach-Object { '"{0}"' -f ($Values[$_] -replace '"', '""') }) -join ","
            $Encoding   = [System.Text.UTF8Encoding]::new($false)

            if ($IsWindows) {
                $Eol = "`r`n"
            } elseif ($IsMacOS -or $IsLinux) {
                $Eol = "`n"
            }

            if ($Append -and (Test-Path $Path)) {
                if ($PSCmdlet.ShouldProcess($Path, "Append CSV row")) {
                    [System.IO.File]::AppendAllText($Path, "$Eol$Row", $Encoding)
                    Write-Prelude_Log "    - Appended row: $Path" -Severity Debug
                    Write-Prelude_Log "CSV appended: $Path"
                }
            } else {
                if ($PSCmdlet.ShouldProcess($Path, "Write CSV file")) {
                    [System.IO.File]::WriteAllText($Path, "$Header$Eol$Row$Eol", $Encoding)
                    Write-Prelude_Log "    - Written: $Path" -Severity Debug
                    Write-Prelude_Log "CSV written: $Path"
                }
            }
        }

        end {
            Write-Prelude_Log "--------------------------------------------------------------------------------------------------" -Severity Debug
            Write-Prelude_Log "  End: [$(Split-Path $MyInvocation.MyCommand.ScriptBlock.File -Leaf)] $($MyInvocation.MyCommand)" -Severity Debug
            Write-Prelude_Log "--------------------------------------------------------------------------------------------------" -Severity Debug
        }
    }


    function Export-Prelude_EnvVar {
        <#
        .SYNOPSIS
        Writes submitted form values as environment variables.

        .DESCRIPTION
        Sets each submitted field value as an environment variable using the field name as the
        variable name.

        Platform behavior:
          Windows  — Supports Process, User, and Machine scopes. User and Machine scopes persist
                     beyond the current session. Machine scope requires an elevated session.
          macOS    — Process scope only. Specifying User or Machine writes an error and exits.
          Linux    — Process scope only. Specifying User or Machine writes an error and exits.

        Reads from the global $Prelude_SubmittedValues hashtable populated by Show-Prelude_Renderer
        unless a hashtable is supplied via -Values.

        .PARAMETER Values
        Optional. Hashtable of field values to export. Defaults to $Prelude_SubmittedValues.

        .PARAMETER Scope
        The environment variable scope. Valid values: Process, User, Machine. Defaults to Process.
        User and Machine require Windows. Machine additionally requires elevation.

        .PARAMETER Prefix
        Optional. String prepended to each environment variable name (e.g. "Prelude_" yields
        "Prelude_ComputerName"). No prefix is applied by default.

        .EXAMPLE
        Export-Prelude_EnvVar

        .EXAMPLE
        Export-Prelude_EnvVar -Scope Machine -Prefix "Prelude_"

        .INPUTS
        None

        .OUTPUTS
        None

        .LINK
        render.psm1
        #>

        [CmdletBinding(SupportsShouldProcess)]
        Param(
            [Parameter()] [hashtable]                               $Values,
            [Parameter()] [ValidateSet("Process","User","Machine")] [string] $Scope  = "Process",
            [Parameter()] [string]                                  $Prefix = ""
        )

        begin {
            Write-Prelude_Log "--------------------------------------------------------------------------------------------------" -Severity Debug
            Write-Prelude_Log "  Begin: [$(Split-Path $MyInvocation.MyCommand.ScriptBlock.File -Leaf)] $($MyInvocation.MyCommand)" -Severity Debug
            Write-Prelude_Log "--------------------------------------------------------------------------------------------------" -Severity Debug
            Write-Prelude_Log "    - Scope:  $Scope" -Severity Debug
            Write-Prelude_Log "    - Prefix: $(if ($Prefix) { $Prefix } else { '(none)' })" -Severity Debug
        }

        process {
            if (-not $PSBoundParameters.ContainsKey('Values')) { $Values = $Prelude_SubmittedValues }

            if (-not $Values) {
                Write-Warning "$($MyInvocation.MyCommand): No values to export — `$Prelude_SubmittedValues is empty or null."
                return
            }

            Write-Prelude_Log "    - Values: $($Values.Count) field(s)" -Severity Debug

            if ($IsWindows) {
                if ($Scope -eq "Machine") {
                    $IsElevated = ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)
                    if (-not $IsElevated) {
                        Write-Error "$($MyInvocation.MyCommand): Machine scope requires an elevated session."
                        return
                    }
                }

                foreach ($Key in $Values.Keys) {
                    $VarName = "$Prefix$Key"
                    if ($PSCmdlet.ShouldProcess("[$Scope] $VarName", "Set environment variable")) {
                        [System.Environment]::SetEnvironmentVariable($VarName, $Values[$Key], $Scope)
                        Write-Prelude_Log "    - Set [$Scope] $VarName = $($Values[$Key])" -Severity Debug
                    }
                }
                Write-Prelude_Log "Environment variables set: $($Values.Count) variable(s) [$Scope]"
            } elseif ($IsMacOS -or $IsLinux) {
                if ($Scope -ne "Process") {
                    Write-Error "$($MyInvocation.MyCommand): Scope '$Scope' is not supported on this platform. Use Process."
                    return
                }

                foreach ($Key in $Values.Keys) {
                    $VarName = "$Prefix$Key"
                    if ($PSCmdlet.ShouldProcess("[Process] $VarName", "Set environment variable")) {
                        [System.Environment]::SetEnvironmentVariable($VarName, $Values[$Key], "Process")
                        Write-Prelude_Log "    - Set [Process] $VarName = $($Values[$Key])" -Severity Debug
                    }
                }
                Write-Prelude_Log "Environment variables set: $($Values.Count) variable(s) [Process]"
            }
        }

        end {
            Write-Prelude_Log "--------------------------------------------------------------------------------------------------" -Severity Debug
            Write-Prelude_Log "  End: [$(Split-Path $MyInvocation.MyCommand.ScriptBlock.File -Leaf)] $($MyInvocation.MyCommand)" -Severity Debug
            Write-Prelude_Log "--------------------------------------------------------------------------------------------------" -Severity Debug
        }
    }

#EndRegion Export Functions
