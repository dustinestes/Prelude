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

        [CmdletBinding()]
        Param(
            [Parameter(Mandatory)] [string]    $Path,
            [Parameter()]          [hashtable] $Values,
            [Parameter()]          [switch]    $Force
        )

        begin {
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  Begin: $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
        }

        process {
            if (-not $PSBoundParameters.ContainsKey('Values')) { $Values = $Prelude_SubmittedValues }

            if (-not $Values) {
                Write-Warning "$($MyInvocation.MyCommand): No values to export — `$Prelude_SubmittedValues is empty or null."
                return
            }

            $Parent = Split-Path -Path $Path -Parent
            if ($Parent -and -not (Test-Path $Parent)) {
                New-Item -ItemType Directory -Path $Parent -Force | Out-Null
                Write-Verbose "    - Created directory: $Parent"
            }

            if ((Test-Path $Path) -and -not $Force) {
                Write-Error "$($MyInvocation.MyCommand): File already exists: $Path. Use -Force to overwrite."
                return
            }

            $Values | ConvertTo-Json -Depth 5 | Set-Content -Path $Path -Encoding UTF8
            Write-Verbose "    - Written: $Path"
        }

        end {
            Write-Verbose ""
            Write-Verbose "    Return: $($Return)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  End: $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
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

        [CmdletBinding()]
        Param(
            [Parameter(Mandatory)] [string]    $Path,
            [Parameter()]          [hashtable] $Values,
            [Parameter()]          [switch]    $Append
        )

        begin {
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  Begin: $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
        }

        process {
            if (-not $PSBoundParameters.ContainsKey('Values')) { $Values = $Prelude_SubmittedValues }

            if (-not $Values) {
                Write-Warning "$($MyInvocation.MyCommand): No values to export — `$Prelude_SubmittedValues is empty or null."
                return
            }

            $Parent = Split-Path -Path $Path -Parent
            if ($Parent -and -not (Test-Path $Parent)) {
                New-Item -ItemType Directory -Path $Parent -Force | Out-Null
                Write-Verbose "    - Created directory: $Parent"
            }

            $SortedKeys = $Values.Keys | Sort-Object
            $Header     = $SortedKeys -join ","
            $Row        = ($SortedKeys | ForEach-Object { '"{0}"' -f ($Values[$_] -replace '"', '""') }) -join ","

            if ($Append -and (Test-Path $Path)) {
                Add-Content -Path $Path -Value $Row -Encoding UTF8
                Write-Verbose "    - Appended row: $Path"
            } else {
                Set-Content -Path $Path -Value "$Header`n$Row" -Encoding UTF8
                Write-Verbose "    - Written: $Path"
            }
        }

        end {
            Write-Verbose ""
            Write-Verbose "    Return: $($Return)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  End: $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
        }
    }


    function Export-Prelude_EnvVar {
        <#
        .SYNOPSIS
        Writes submitted form values as environment variables.

        .DESCRIPTION
        Sets each submitted field value as an environment variable using the field name as the
        variable name. Supports Process (default), User, and Machine scopes.

        Process scope is safe cross-platform and requires no elevation. User and Machine scopes
        persist beyond the current session on Windows but are not available on Linux or macOS.

        Reads from the global $Prelude_SubmittedValues hashtable populated by Show-Prelude_Renderer
        unless a hashtable is supplied via -Values.

        .PARAMETER Values
        Optional. Hashtable of field values to export. Defaults to $Prelude_SubmittedValues.

        .PARAMETER Scope
        The environment variable scope. Valid values: Process, User, Machine. Defaults to Process.
        User and Machine require Windows. Machine requires elevation.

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

        [CmdletBinding()]
        Param(
            [Parameter()]          [hashtable]                          $Values,
            [Parameter()]          [ValidateSet("Process","User","Machine")] [string] $Scope  = "Process",
            [Parameter()]          [string]                             $Prefix = ""
        )

        begin {
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  Begin: $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
        }

        process {
            if (-not $PSBoundParameters.ContainsKey('Values')) { $Values = $Prelude_SubmittedValues }

            if (-not $Values) {
                Write-Warning "$($MyInvocation.MyCommand): No values to export — `$Prelude_SubmittedValues is empty or null."
                return
            }

            if ($Scope -ne "Process" -and -not $IsWindows) {
                Write-Warning "$($MyInvocation.MyCommand): Scope '$Scope' is only supported on Windows. Falling back to Process."
                $Scope = "Process"
            }

            foreach ($Key in $Values.Keys) {
                $VarName = "$Prefix$Key"
                [System.Environment]::SetEnvironmentVariable($VarName, $Values[$Key], $Scope)
                Write-Verbose "    - Set [$Scope] $VarName = $($Values[$Key])"
            }
        }

        end {
            Write-Verbose ""
            Write-Verbose "    Return: $($Return)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  End: $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
        }
    }

#EndRegion Export Functions
