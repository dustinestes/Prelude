#-------------------------------------------------------------------------------------------------------------#
#    Prelude - Modules - Logger
#-------------------------------------------------------------------------------------------------------------#

# Active log file path — set by Start-Prelude_Logging, cleared by Stop-Prelude_Logging.
$Script:LogPath         = $null
# Timestamp format string — set by Start-Prelude_Logging, used by Stop-Prelude_Logging.
$Script:TimestampFormat = $null
# Log entry format string — set by Start-Prelude_Logging, applied by Write-Prelude_Log.
$Script:EntryFormat     = $null
# Built-in default used when format_logentry is absent or empty in config.
$Script:DefaultEntryFormat = '[$($Timestamp)] [$($Severity)] [$($CallingModule)] $($Message)'


#-------------------------------------------------------------------------------------------------------------#
# Main Functions
#-------------------------------------------------------------------------------------------------------------#
#Region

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

        .EXAMPLE
        Start-Prelude_Logging -LogPath $Log_Path -Timestamp $Meta_Start_Formatted -Format $Config.logging.format_timestamp -EntryFormat $Config.logging.format_logentry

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
            [string] $EntryFormat
        )

        begin {
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  Begin: [$(Split-Path $MyInvocation.MyCommand.ScriptBlock.File -Leaf)] $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "    - LogPath:     $LogPath"
            Write-Verbose "    - Timestamp:   $Timestamp"
            Write-Verbose "    - Format:      $Format"
            Write-Verbose "    - EntryFormat: $(if ($EntryFormat) { $EntryFormat } else { '(default)' })"
        }

        process {
            if ($PSCmdlet.ShouldProcess($LogPath, "Initialize log session")) {
                # Create folder
                try {
                    $LogFolder = Split-Path $LogPath -Parent
                    Write-Verbose "    - Create Log Directory"
                    New-Item -ItemType Directory -Path $LogFolder -Force -ErrorAction Stop | Out-Null
                    Write-Verbose "        Status: Success"
                    Write-Verbose "        Folder: $LogFolder"
                    Write-Verbose "        File:   $(Split-Path $LogPath -Leaf)"
                    Write-Verbose "        Path:   $LogPath"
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

                # Write header
                try {
                    Write-Prelude_Log "------------------------------------------------------------------------------"
                    Write-Prelude_Log "  Prelude"
                    Write-Prelude_Log "------------------------------------------------------------------------------"
                    Write-Prelude_Log "Started:                   $($Timestamp)"
                    Write-Prelude_Log "Output Path:               $($LogPath)"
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
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  End: [$(Split-Path $MyInvocation.MyCommand.ScriptBlock.File -Leaf)] $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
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
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  Begin: [$(Split-Path $MyInvocation.MyCommand.ScriptBlock.File -Leaf)] $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "    - Start: $Start"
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
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  End: [$(Split-Path $MyInvocation.MyCommand.ScriptBlock.File -Leaf)] $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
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
          $($Severity)      — Info, Warning, or Error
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
        Writes a message to the verbose console route and the logging route.

        .DESCRIPTION
        Routes output independently to two destinations:
          - Verbose route: Write-Verbose — visible on console when -Verbose is active;
            always the raw message with no format applied
          - Logging route: Add-Content to the active log file — written to disk when
            Start-Prelude_Logging has been called (i.e. when -Log is active); the
            message is formatted using the active format_logentry template via
            Format-Prelude_LogEntry

        The following tokens are available in format_logentry templates:
          $($Timestamp)     — entry timestamp in format_timestamp format
          $($Severity)      — Info, Warning, or Error (from the -Severity parameter)
          $($ProcessId)     — PID of the current process
          $($CallingModule) — filename of the script or module that called Write-Prelude_Log
          $($Message)       — the message string

        .PARAMETER Message
        The message string to write.

        .PARAMETER Severity
        Optional. Severity classification for the log entry. Accepted values: Info,
        Warning, Error. Defaults to Info.

        .EXAMPLE
        Write-Prelude_Log "Assigned user: $Username"
        Write-Prelude_Log "Disk space below threshold" -Severity Warning
        Write-Prelude_Log "Failed to connect to site server" -Severity Error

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
            [ValidateSet('Info', 'Warning', 'Error')]
            [string] $Severity = 'Info'
        )

        process {
            # Verbose route — raw message, no format applied
            Write-Verbose $Message

            # Logging route — build token values, format the entry, write to disk
            if ($null -ne $Script:LogPath) {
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
