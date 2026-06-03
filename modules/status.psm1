#-------------------------------------------------------------------------------------------------------------#
#    Prelude - Modules - Status Checks
#-------------------------------------------------------------------------------------------------------------#


#-------------------------------------------------------------------------------------------------------------#
# Status Check Functions
#-------------------------------------------------------------------------------------------------------------#
#Region

    function Get-Prelude_StatusCheck_Network {
        <#
        .SYNOPSIS
        Returns a status indicator for network connectivity.

        .DESCRIPTION
        Tests reachability of 8.8.8.8 (Google DNS) with a single ICMP ping. Returns a green indicator
        if the host responds, amber if unreachable or the test fails.

        .EXAMPLE
        Get-Prelude_StatusCheck_Network

        .OUTPUTS
        Hashtable with 'label' and 'state' keys.
        #>

        [CmdletBinding()]
        [OutputType([hashtable])]
        Param()

        begin {
            Write-Prelude_Log "--------------------------------------------------------------------------------------------------" -Severity Debug
            Write-Prelude_Log "  Begin: [$(Split-Path $MyInvocation.MyCommand.ScriptBlock.File -Leaf)] $($MyInvocation.MyCommand)" -Severity Debug
            Write-Prelude_Log "--------------------------------------------------------------------------------------------------" -Severity Debug
        }

        process {
            $Status_Network = @{ label = "NETWORK: UNKNOWN"; state = "status-warn" }

            Write-Prelude_Log "    - Testing: 8.8.8.8 (ICMP, 1 packet)" -Severity Debug
            if (Test-Connection -TargetName "8.8.8.8" -Count 1 -Quiet -ErrorAction SilentlyContinue) {
                $Status_Network.label = "NETWORK: CONNECTED"
                $Status_Network.state = "status-ok"
            } else {
                $Status_Network.label = "NETWORK: ERROR"
                $Status_Network.state = "status-warn"
            }
            Write-Prelude_Log "    - Result: $($Status_Network.label)" -Severity Debug
            Write-Prelude_Log "Status: $($Status_Network.label)"
        }

        end {
            Write-Prelude_Log "    - Return: label=$($Status_Network.label), state=$($Status_Network.state)" -Severity Debug
            Write-Prelude_Log "--------------------------------------------------------------------------------------------------" -Severity Debug
            Write-Prelude_Log "  End: [$(Split-Path $MyInvocation.MyCommand.ScriptBlock.File -Leaf)] $($MyInvocation.MyCommand)" -Severity Debug
            Write-Prelude_Log "--------------------------------------------------------------------------------------------------" -Severity Debug

            return $Status_Network
        }
    }

    function Get-Prelude_StatusCheck_Power {
        <#
        .SYNOPSIS
        Returns a status indicator for AC power / battery state.

        .DESCRIPTION
        Detects whether the device is running on AC power or battery. Works across Windows, macOS,
        and Linux using platform-native methods:

          Windows  — Win32_Battery via CIM. No battery instance = desktop (always-on). BatteryStatus 1
                     = discharging; all other values = plugged in or charging.
          macOS    — pmset -g batt, reads the "Drawing from" power source string.
          Linux    — /sys/class/power_supply/AC*/online (sysfs). Falls back to upower if sysfs path
                     is absent. Globs AC* to cover naming variants (AC, AC0, ACAD, etc.).

        .EXAMPLE
        Get-Prelude_StatusCheck_Power

        .OUTPUTS
        Hashtable with 'label' and 'state' keys.
        #>

        [CmdletBinding()]
        [OutputType([hashtable])]
        Param()

        begin {
            Write-Prelude_Log "--------------------------------------------------------------------------------------------------" -Severity Debug
            Write-Prelude_Log "  Begin: [$(Split-Path $MyInvocation.MyCommand.ScriptBlock.File -Leaf)] $($MyInvocation.MyCommand)" -Severity Debug
            Write-Prelude_Log "--------------------------------------------------------------------------------------------------" -Severity Debug
        }

        process {
            $Status_Power = @{ label = "POWER: UNKNOWN"; state = "status-warn" }

            if ($IsWindows) {
                Write-Prelude_Log "    - Platform: Windows (CIM Win32_Battery)" -Severity Debug
                # No Win32_Battery instance means a desktop/always-on device — no chassis check needed.
                # BatteryStatus 1 = Discharging; anything else = plugged in or charging.
                $Battery = Get-CimInstance -ClassName Win32_Battery -ErrorAction SilentlyContinue
                if (-not $Battery) {
                    Write-Prelude_Log "    - Source: no battery instance (desktop)" -Severity Debug
                    $Status_Power.label = "POWER: PLUGGED IN"
                    $Status_Power.state = "status-ok"
                } elseif ($Battery.BatteryStatus -eq 1) {
                    Write-Prelude_Log "    - Source: BatteryStatus=1 (discharging)" -Severity Debug
                    $Status_Power.label = "POWER: ON BATTERY"
                    $Status_Power.state = "status-warn"
                } else {
                    Write-Prelude_Log "    - Source: BatteryStatus=$($Battery.BatteryStatus) (plugged in)" -Severity Debug
                    $Status_Power.label = "POWER: PLUGGED IN"
                    $Status_Power.state = "status-ok"
                }
            } elseif ($IsMacOS) {
                Write-Prelude_Log "    - Platform: macOS (pmset -g batt)" -Severity Debug
                # pmset -g batt reports the active power source by name.
                $pmset  = pmset -g batt
                $Source = if ($pmset -match "Drawing from '([^']+)'") { $Matches[1] } else { "Unknown" }
                Write-Prelude_Log "    - Source: $Source" -Severity Debug
                if ($Source -eq "AC Power") {
                    $Status_Power.label = "POWER: PLUGGED IN"
                    $Status_Power.state = "status-ok"
                } elseif ($Source -eq "Battery Power") {
                    $Status_Power.label = "POWER: ON BATTERY"
                    $Status_Power.state = "status-warn"
                } else {
                    $Status_Power.label = "POWER: ERROR"
                    $Status_Power.state = "status-warn"
                }
            } elseif ($IsLinux) {
                Write-Prelude_Log "    - Platform: Linux (sysfs /sys/class/power_supply/AC*/online)" -Severity Debug
                # Glob AC*/online to cover adapter naming variants (AC, AC0, ACAD, etc.).
                # Falls back to upower if the sysfs path is absent.
                $ACPath = Get-Item /sys/class/power_supply/AC*/online -ErrorAction SilentlyContinue | Select-Object -First 1
                if ($ACPath) {
                    $Online = Get-Content $ACPath.FullName
                    Write-Prelude_Log "    - Source: sysfs $($ACPath.FullName) = $Online" -Severity Debug
                    if ($Online -eq "1") {
                        $Status_Power.label = "POWER: PLUGGED IN"
                        $Status_Power.state = "status-ok"
                    } else {
                        $Status_Power.label = "POWER: ON BATTERY"
                        $Status_Power.state = "status-warn"
                    }
                } elseif (Get-Command upower -ErrorAction SilentlyContinue) {
                    Write-Prelude_Log "    - Source: upower fallback" -Severity Debug
                    if ((upower -i (upower -e | Select-String line_power)) -match "online:\s+yes") {
                        $Status_Power.label = "POWER: PLUGGED IN"
                        $Status_Power.state = "status-ok"
                    } else {
                        $Status_Power.label = "POWER: ON BATTERY"
                        $Status_Power.state = "status-warn"
                    }
                } else {
                    Write-Prelude_Log "    - Source: no sysfs path and upower not found" -Severity Debug
                    $Status_Power.label = "POWER: ERROR"
                    $Status_Power.state = "status-warn"
                }
            }

            Write-Prelude_Log "    - Result: $($Status_Power.label)" -Severity Debug
            Write-Prelude_Log "Status: $($Status_Power.label)"
        }

        end {
            Write-Prelude_Log "    - Return: label=$($Status_Power.label), state=$($Status_Power.state)" -Severity Debug
            Write-Prelude_Log "--------------------------------------------------------------------------------------------------" -Severity Debug
            Write-Prelude_Log "  End: [$(Split-Path $MyInvocation.MyCommand.ScriptBlock.File -Leaf)] $($MyInvocation.MyCommand)" -Severity Debug
            Write-Prelude_Log "--------------------------------------------------------------------------------------------------" -Severity Debug

            return $Status_Power
        }
    }

    function Get-Prelude_StatusCheck_AwaitingInput {
        <#
        .SYNOPSIS
        Returns a static amber indicator signalling that the form is waiting for operator input.

        .DESCRIPTION
        Always returns an amber "AWAITING INPUT" indicator. Include this as the last entry in
        hooks.status to signal to the operator that the form requires their attention.

        .EXAMPLE
        Get-Prelude_StatusCheck_AwaitingInput

        .OUTPUTS
        Hashtable with 'label' and 'state' keys.
        #>

        [CmdletBinding()]
        [OutputType([hashtable])]
        Param()

        begin {
            Write-Prelude_Log "--------------------------------------------------------------------------------------------------" -Severity Debug
            Write-Prelude_Log "  Begin: [$(Split-Path $MyInvocation.MyCommand.ScriptBlock.File -Leaf)] $($MyInvocation.MyCommand)" -Severity Debug
            Write-Prelude_Log "--------------------------------------------------------------------------------------------------" -Severity Debug
        }

        process {
            Write-Prelude_Log "    - Result: AWAITING INPUT" -Severity Debug
            Write-Prelude_Log "Status: AWAITING INPUT"
        }

        end {
            Write-Prelude_Log "    - Return: label=AWAITING INPUT, state=status-warn" -Severity Debug
            Write-Prelude_Log "--------------------------------------------------------------------------------------------------" -Severity Debug
            Write-Prelude_Log "  End: [$(Split-Path $MyInvocation.MyCommand.ScriptBlock.File -Leaf)] $($MyInvocation.MyCommand)" -Severity Debug
            Write-Prelude_Log "--------------------------------------------------------------------------------------------------" -Severity Debug

            return @{ label = "AWAITING INPUT"; state = "status-warn" }
        }
    }

#EndRegion Status Check Functions
