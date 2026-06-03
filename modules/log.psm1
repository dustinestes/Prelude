#-------------------------------------------------------------------------------------------------------------#
#    Prelude - Modules - Logger
#-------------------------------------------------------------------------------------------------------------#

# Active log file path — set by Start-Prelude_Logging, cleared by Stop-Prelude_Logging.
$Script:LogPath         = $null
# Timestamp format string — set by Start-Prelude_Logging, used by Stop-Prelude_Logging.
$Script:TimestampFormat = $null
# Log entry format string — set by Start-Prelude_Logging, applied by Write-Prelude_Log.
$Script:EntryFormat     = $null
# Minimum severity written to the log file — set by Start-Prelude_Logging, cleared by Stop-Prelude_Logging.
$Script:FileLevel       = 'Info'
# Controls the console route. Module scope is isolated from the caller's $VerbosePreference,
# so Write-Prelude_Log uses this flag and passes -Verbose explicitly to force output.
# Set via Enable-Prelude_Console after importing the module.
$Script:ConsoleEnabled  = $false
# Built-in default used when format_logentry is absent or empty in config.
$Script:DefaultEntryFormat = '[$($Timestamp)] [$($Severity)] [$($CallingModule)] $($Message)'
# Numeric order used to compare severity levels for file routing threshold.
$Script:SeverityOrder   = @{ Debug = 0; Info = 1; Warning = 2; Error = 3 }


#-------------------------------------------------------------------------------------------------------------#
# Main Functions
#-------------------------------------------------------------------------------------------------------------#
#Region

    function Enable-Prelude_Console {
        <#
        .SYNOPSIS
        Activates the console output route for Write-Prelude_Log.

        .DESCRIPTION
        Sets the module-level console flag so that Write-Prelude_Log routes all messages to
        Write-Verbose. Call this immediately after importing log.psm1, based on the
        logging.console_enabled property in workflow.json. Must be called before the first
        Write-Prelude_Log call to ensure console output is active during module imports.

        Module scope is isolated from the caller's $VerbosePreference, so this flag is the
        reliable way to enable console output regardless of how the caller was invoked.

        .EXAMPLE
        if ($Config.logging.console_enabled) { Enable-Prelude_Console }

        .INPUTS
        None

        .OUTPUTS
        None

        .LINK
        prelude.ps1
        #>

        [CmdletBinding()]
        Param()

        process {
            $Script:ConsoleEnabled = $true
        }
    }

    function Start-Prelude_Logging {
        <#
        .SYNOPSIS
        Creates the log directory and initializes the active log session.

        .DESCRIPTION
        Creates the log directory if it does not exist, activates internal log
        routing so that Write-Prelude_Log begins writing to disk, and writes the
        session header to the log file. All inputs are pre-resolved by prelude.ps1
        and passed as parameters — the logger performs no path computation or
        config interpretation.

        .PARAMETER LogPath
        The fully resolved path to the log file.

        .PARAMETER Timestamp
        The session start timestamp string, written to the session header.

        .PARAMETER Format
        The timestamp format string (e.g. "yyyy-MM-dd_HHmmssZ") stored for use by
        Stop-Prelude_Logging when formatting the session stop time, and by
        Write-Prelude_Log when stamping each log entry.

        .PARAMETER EntryFormat
        Optional. PowerShell expression string defining the log entry format written
        to the log file by Write-Prelude_Log. Defaults to the built-in format when
        absent or empty. See Write-Prelude_Log for available tokens.

        .PARAMETER FileLevel
        Optional. Minimum severity level written to the log file. Messages below this
        level go to the verbose console only. Accepted values: Debug, Info, Warning,
        Error. Defaults to Info.

        .EXAMPLE
        Start-Prelude_Logging -LogPath $Log_Path -Timestamp $Meta_Start_Formatted -Format $Config.logging.format_timestamp -EntryFormat $Config.logging.format_logentry -FileLevel $Config.logging.file_level

        .INPUTS
        None

        .OUTPUTS
        None

        .LINK
        prelude.ps1
        #>

        [CmdletBinding(SupportsShouldProcess)]
        Param(
            [Parameter(Mandatory=$true)]
            [string] $LogPath,
            [Parameter(Mandatory=$true)]
            [string] $Timestamp,
            [Parameter(Mandatory=$true)]
            [string] $Format,
            [Parameter(Mandatory=$false)]
            [string] $EntryFormat,
            [Parameter(Mandatory=$false)]
            [ValidateSet('Debug', 'Info', 'Warning', 'Error')]
            [string] $FileLevel = 'Info'
        )

        begin {
            Write-Prelude_Log "--------------------------------------------------------------------------------------------------" -Severity Debug
            Write-Prelude_Log "  Begin: [$(Split-Path $MyInvocation.MyCommand.ScriptBlock.File -Leaf)] $($MyInvocation.MyCommand)" -Severity Debug
            Write-Prelude_Log "--------------------------------------------------------------------------------------------------" -Severity Debug
            Write-Prelude_Log "    - LogPath:     $LogPath" -Severity Debug
            Write-Prelude_Log "    - Timestamp:   $Timestamp" -Severity Debug
            Write-Prelude_Log "    - Format:      $Format" -Severity Debug
            Write-Prelude_Log "    - EntryFormat: $(if ($EntryFormat) { $EntryFormat } else { '(default)' })" -Severity Debug
            Write-Prelude_Log "    - FileLevel:   $FileLevel" -Severity Debug
        }

        process {
            if ($PSCmdlet.ShouldProcess($LogPath, "Initialize log session")) {
                # Create folder
                try {
                    $LogFolder = Split-Path $LogPath -Parent
                    Write-Prelude_Log "    - Create Log Directory" -Severity Debug
                    New-Item -ItemType Directory -Path $LogFolder -Force -ErrorAction Stop | Out-Null
                    Write-Prelude_Log "        Status: Success" -Severity Debug
                    Write-Prelude_Log "        Folder: $LogFolder" -Severity Debug
                    Write-Prelude_Log "        File:   $(Split-Path $LogPath -Leaf)" -Severity Debug
                    Write-Prelude_Log "        Path:   $LogPath" -Severity Debug
                }
                catch {
                    Write-Error "          Error: Failed to create log directory"
                    Write-Error "          $($PSItem.Exception.Message)"
                    throw
                }

                # Activate log routing
                $Script:LogPath         = $LogPath
                $Script:TimestampFormat = $Format
                $Script:EntryFormat     = if ([string]::IsNullOrEmpty($EntryFormat)) { $Script:DefaultEntryFormat } else { $EntryFormat }
                $Script:FileLevel       = $FileLevel

                # Write header
                try {
                    Write-Prelude_Log "------------------------------------------------------------------------------"
                    Write-Prelude_Log "  Prelude"
                    Write-Prelude_Log "------------------------------------------------------------------------------"
                    Write-Prelude_Log "Started:                   $($Timestamp)"
                    Write-Prelude_Log "Output Path:               $($LogPath)"
                    Write-Prelude_Log "File Level:                $($FileLevel)"
                    Write-Prelude_Log "Username:                  $([System.Environment]::UserName)"
                    Write-Prelude_Log "RunAs User:                $(if($IsWindows) {[System.Security.Principal.WindowsIdentity]::GetCurrent().Name} else {[System.Environment]::UserName})"
                    Write-Prelude_Log "Configuration Name:        $($PSSessionConfigurationName)"
                    Write-Prelude_Log "Machine:                   $("$([System.Environment]::MachineName) ($([System.Environment]::OSVersion.VersionString))")"
                    Write-Prelude_Log "Process ID:                $([System.Diagnostics.Process]::GetCurrentProcess().Id)"
                    Write-Prelude_Log "PSVersion:                 $($PSVersionTable.PSVersion -join ".")"
                    Write-Prelude_Log "PSEdition:                 $($PSVersionTable.PSEdition)"
                    Write-Prelude_Log "GitCommitId:               $($PSVersionTable.GitCommitId)"
                    Write-Prelude_Log "OS:                        $($PSVersionTable.OS)"
                    Write-Prelude_Log "Platform:                  $($PSVersionTable.Platform)"
                    Write-Prelude_Log "PSCompatibleVersions:      $($PSVersionTable.PSCompatibleVersions -join ', ')"
                    Write-Prelude_Log "PSRemotingProtocolVersion: $($PSVersionTable.PSRemotingProtocolVersion -join ".")"
                    Write-Prelude_Log "SerializationVersion:      $($PSVersionTable.SerializationVersion -join ".")"
                    Write-Prelude_Log "WSManStackVersion:         $($PSVersionTable.WSManStackVersion -join ".")"
                    Write-Prelude_Log "------------------------------------------------------------------------------"
                }
                catch {
                    Write-Error "          Error: Failed to write log header"
                    Write-Error "          $($PSItem.Exception.Message)"
                    throw
                }
            }
        }

        end {
            Write-Prelude_Log "--------------------------------------------------------------------------------------------------" -Severity Debug
            Write-Prelude_Log "  End: [$(Split-Path $MyInvocation.MyCommand.ScriptBlock.File -Leaf)] $($MyInvocation.MyCommand)" -Severity Debug
            Write-Prelude_Log "--------------------------------------------------------------------------------------------------" -Severity Debug
        }
    }

    function Stop-Prelude_Logging {
        <#
        .SYNOPSIS
        Writes the session footer and closes the active log session.

        .DESCRIPTION
        Writes the session stop time and duration to the log file, then clears
        the internal log path and format so subsequent Write-Prelude_Log calls
        no longer write to disk. The log file itself is left intact.

        .PARAMETER Start
        The session start DateTime, used to calculate the total run duration.

        .EXAMPLE
        Stop-Prelude_Logging -Start $Meta_Start

        .INPUTS
        None

        .OUTPUTS
        None

        .LINK
        prelude.ps1
        #>

        [CmdletBinding(SupportsShouldProcess)]
        Param(
            [Parameter(Mandatory=$true)]
            [datetime] $Start
        )

        begin {
            Write-Prelude_Log "--------------------------------------------------------------------------------------------------" -Severity Debug
            Write-Prelude_Log "  Begin: [$(Split-Path $MyInvocation.MyCommand.ScriptBlock.File -Leaf)] $($MyInvocation.MyCommand)" -Severity Debug
            Write-Prelude_Log "--------------------------------------------------------------------------------------------------" -Severity Debug
            Write-Prelude_Log "    - Start: $Start" -Severity Debug
        }

        process {
            $Meta_Stop           = (Get-Date).ToUniversalTime()
            $Meta_Stop_Formatted = $Meta_Stop.ToString($Script:TimestampFormat)
            $Meta_Duration       = New-TimeSpan -Start $Start -End $Meta_Stop

            if ($PSCmdlet.ShouldProcess($Script:LogPath, "Write log footer and close session")) {
                Write-Prelude_Log "------------------------------------------------------------------------------"
                Write-Prelude_Log "Stopped:          $($Meta_Stop_Formatted)"
                Write-Prelude_Log "Duration:         $($Meta_Duration.Days)d $($Meta_Duration.Hours)h $($Meta_Duration.Minutes)m $($Meta_Duration.Seconds)s $($Meta_Duration.Milliseconds)ms"
                Write-Prelude_Log "------------------------------------------------------------------------------"
                Write-Prelude_Log "  End Prelude"
                Write-Prelude_Log "------------------------------------------------------------------------------"
            }
        }

        end {
            $Script:LogPath         = $null
            $Script:TimestampFormat = $null
            $Script:EntryFormat     = $null
            $Script:FileLevel       = 'Info'
            $Script:ConsoleEnabled  = $false
            Write-Prelude_Log "--------------------------------------------------------------------------------------------------" -Severity Debug
            Write-Prelude_Log "  End: [$(Split-Path $MyInvocation.MyCommand.ScriptBlock.File -Leaf)] $($MyInvocation.MyCommand)" -Severity Debug
            Write-Prelude_Log "--------------------------------------------------------------------------------------------------" -Severity Debug
        }
    }

    function Format-Prelude_LogEntry {
        <#
        .SYNOPSIS
        Applies a log entry format template by substituting token placeholders with supplied values.

        .DESCRIPTION
        Replaces each token of the form $($TokenName) in the template string with the corresponding
        value from the supplied hashtable. Tokens with no matching key are left unchanged.

        Supported tokens when called from Write-Prelude_Log:
          $($Timestamp)     — entry timestamp
          $($Severity)      — Debug, Info, Warning, or Error
          $($ProcessId)     — PID of the current process
          $($CallingModule) — filename of the calling script or module
          $($Message)       — the log message

        .PARAMETER Template
        The format string containing $($TokenName) placeholders.

        .PARAMETER Values
        Hashtable mapping token names to replacement strings.

        .EXAMPLE
        Format-Prelude_LogEntry -Template '[$($Severity)] $($Message)' -Values @{ Severity = 'Info'; Message = 'Started' }

        .OUTPUTS
        String
        #>

        [CmdletBinding()]
        Param(
            [Parameter(Mandatory=$true)]
            [string] $Template,
            [Parameter(Mandatory=$true)]
            [hashtable] $Values
        )

        process {
            $Result = $Template
            foreach ($Key in $Values.Keys) {
                $Result = $Result -replace [regex]::Escape('$($' + $Key + ')'), $Values[$Key]
            }
        }

        end {
            return $Result
        }
    }

    function Write-Prelude_Log {
        <#
        .SYNOPSIS
        Writes a message to the verbose console route and, when active, the log file route.

        .DESCRIPTION
        Routes output to two destinations based on severity:

          - Verbose route: Write-Verbose — always active; visible on console when -Verbose is
            passed or $VerbosePreference is Continue. Raw message, no format applied.
          - File route: Add-Content to the active log file — written when Start-Prelude_Logging
            has been called AND the message severity is >= the configured file_level threshold.
            The message is formatted using the active format_logentry template.

        This is the single write function for all instrumentation. Callers specify what and at
        what level; the function decides where it goes.

        The following tokens are available in format_logentry templates:
          $($Timestamp)     — entry timestamp in format_timestamp format
          $($Severity)      — Debug, Info, Warning, or Error
          $($ProcessId)     — PID of the current process
          $($CallingModule) — filename of the script or module that called Write-Prelude_Log
          $($Message)       — the message string

        .PARAMETER Message
        The message string to write.

        .PARAMETER Severity
        Optional. Severity classification for the log entry. Accepted values: Debug, Info,
        Warning, Error. Defaults to Info. Debug messages are written to the file only when
        file_level is set to Debug.

        .EXAMPLE
        Write-Prelude_Log "Renderer: listening on port 8421"
        Write-Prelude_Log "Begin: [render.psm1] Show-Prelude_Renderer" -Severity Debug
        Write-Prelude_Log "Branding logo not found — using default" -Severity Warning
        Write-Prelude_Log "Failed to start HTTP listener" -Severity Error

        .INPUTS
        None

        .OUTPUTS
        None

        .LINK
        prelude.ps1
        #>

        [CmdletBinding()]
        Param(
            [Parameter(Mandatory=$true, Position=0)]
            [string] $Message,
            [Parameter(Mandatory=$false)]
            [ValidateSet('Debug', 'Info', 'Warning', 'Error')]
            [string] $Severity = 'Info'
        )

        process {
            # Console route — write when console_enabled is true; -Verbose forces output past module
            # scope isolation ($VerbosePreference in a module scope is independent of the caller's)
            if ($Script:ConsoleEnabled) { Write-Verbose $Message -Verbose }

            # File route — write only when routing is active and severity meets the configured threshold
            if ($null -ne $Script:LogPath -and $Script:SeverityOrder[$Severity] -ge $Script:SeverityOrder[$Script:FileLevel]) {
                $CallStack   = Get-PSCallStack
                $EntryValues = @{
                    Timestamp     = (Get-Date).ToUniversalTime().ToString($Script:TimestampFormat)
                    Severity      = $Severity
                    ProcessId     = [string][System.Diagnostics.Process]::GetCurrentProcess().Id
                    CallingModule = if ($CallStack.Count -gt 1 -and $CallStack[1].ScriptName) {
                                        Split-Path $CallStack[1].ScriptName -Leaf
                                    } else { '<unknown>' }
                    Message       = $Message
                }
                $FormattedEntry = Format-Prelude_LogEntry -Template $Script:EntryFormat -Values $EntryValues
                Add-Content -Path $Script:LogPath -Value $FormattedEntry -ErrorAction SilentlyContinue
            }
        }
    }

#EndRegion Main Functions
