#-------------------------------------------------------------------------------------------------------------#
#    Prelude - Modules - Logger
#-------------------------------------------------------------------------------------------------------------#

# Active log file path — set by Start-Prelude_Logging, cleared by Stop-Prelude_Logging.
$Script:LogPath         = $null
# Timestamp format string — set by Start-Prelude_Logging, used by Stop-Prelude_Logging.
$Script:TimestampFormat = $null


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
        Stop-Prelude_Logging when formatting the session stop time.

        .EXAMPLE
        Start-Prelude_Logging -LogPath $Log_Path -Timestamp $Meta_Start_Formatted -Format $Config.logging.format_timestamp

        .INPUTS
        None

        .OUTPUTS
        None

        .LINK
        prelude.ps1
        #>

        [CmdletBinding()]
        Param(
            [Parameter(Mandatory=$true)]
            [string] $LogPath,
            [Parameter(Mandatory=$true)]
            [string] $Timestamp,
            [Parameter(Mandatory=$true)]
            [string] $Format
        )

        begin {
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  Begin: $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
        }

        process {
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
                Exit 1101
            }

            # Activate log routing
            $Script:LogPath         = $LogPath
            $Script:TimestampFormat = $Format

            # Write header
            try {
                Write-Prelude_Log "------------------------------------------------------------------------------"
                Write-Prelude_Log "  Prelude"
                Write-Prelude_Log "------------------------------------------------------------------------------`n"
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
                Write-Prelude_Log "WSManStackVersion:         $($PSVersionTable.WSManStackVersion -join ".")`n"
                Write-Prelude_Log "------------------------------------------------------------------------------`n"
            }
            catch {
                Write-Error "          Error: Failed to write log header"
                Write-Error "          $($PSItem.Exception.Message)"
                Exit 1102
            }
        }

        end {
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  End: $($MyInvocation.MyCommand)"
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

        [CmdletBinding()]
        Param(
            [Parameter(Mandatory=$true)]
            [datetime] $Start
        )

        begin {
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  Begin: $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
        }

        process {
            $Meta_Stop           = (Get-Date).ToUniversalTime()
            $Meta_Stop_Formatted = $Meta_Stop.ToString($Script:TimestampFormat)
            $Meta_Duration       = New-TimeSpan -Start $Start -End $Meta_Stop

            Write-Prelude_Log "------------------------------------------------------------------------------"
            Write-Prelude_Log "Stopped:          $($Meta_Stop_Formatted)"
            Write-Prelude_Log "Duration:         $($Meta_Duration.Days)d $($Meta_Duration.Hours)h $($Meta_Duration.Minutes)m $($Meta_Duration.Seconds)s $($Meta_Duration.Milliseconds)ms"
            Write-Prelude_Log "------------------------------------------------------------------------------"
            Write-Prelude_Log "  End Prelude"
            Write-Prelude_Log "------------------------------------------------------------------------------"
            Write-Prelude_Log "`n"
        }

        end {
            $Script:LogPath         = $null
            $Script:TimestampFormat = $null
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  End: $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
        }
    }

    function Write-Prelude_Log {
        <#
        .SYNOPSIS
        Writes a message to the verbose console route and the logging route.

        .DESCRIPTION
        Routes output independently to two destinations:
          - Verbose route: Write-Verbose — visible on console when -Verbose is active
          - Logging route: Add-Content to the active log file — written to disk when
            Start-Prelude_Logging has been called (i.e. when -Log is active)

        Use this for structured session content (headers, footers) that should appear
        in the log file regardless of whether -Verbose is active.

        .PARAMETER Message
        The message string to write.

        .EXAMPLE
        Write-Prelude_Log "    Start Date: $Meta_Start_Formatted"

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
            [string] $Message
        )

        process {
            # Verbose route — shows on console when -Verbose is active
            Write-Verbose $Message

            # Logging route — writes directly to log file when -Log is active
            if ($null -ne $Script:LogPath) {
                Add-Content -Path $Script:LogPath -Value $Message -ErrorAction SilentlyContinue
            }
        }
    }

#EndRegion Main Functions
