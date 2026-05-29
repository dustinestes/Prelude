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

        $Status_Network = @{ label = "NETWORK: UNKNOWN"; state = "status-warn" }

        if (Test-Connection -TargetName "8.8.8.8" -Count 1 -Quiet -ErrorAction SilentlyContinue) {
            $Status_Network.label = "NETWORK: CONNECTED"
            $Status_Network.state = "status-ok"
        } else {
            $Status_Network.label = "NETWORK: ERROR"
            $Status_Network.state = "status-warn"
        }

        return $Status_Network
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

        $Status_Power = @{ label = "POWER: UNKNOWN"; state = "status-warn" }

        if ($IsWindows) {
            # No Win32_Battery instance means a desktop/always-on device — no chassis check needed.
            # BatteryStatus 1 = Discharging; anything else = plugged in or charging.
            $Battery = Get-CimInstance -ClassName Win32_Battery -ErrorAction SilentlyContinue
            if (-not $Battery) {
                $Status_Power.label = "POWER: PLUGGED IN"
                $Status_Power.state = "status-ok"
            } elseif ($Battery.BatteryStatus -eq 1) {
                $Status_Power.label = "POWER: ON BATTERY"
                $Status_Power.state = "status-warn"
            } else {
                $Status_Power.label = "POWER: PLUGGED IN"
                $Status_Power.state = "status-ok"
            }
        } elseif ($IsMacOS) {
            # pmset -g batt reports the active power source by name.
            $pmset  = pmset -g batt
            $Source = if ($pmset -match "Drawing from '([^']+)'") { $Matches[1] } else { "Unknown" }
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
            # Glob AC*/online to cover adapter naming variants (AC, AC0, ACAD, etc.).
            # Falls back to upower if the sysfs path is absent.
            $ACPath = Get-Item /sys/class/power_supply/AC*/online -ErrorAction SilentlyContinue | Select-Object -First 1
            if ($ACPath) {
                if ((Get-Content $ACPath.FullName) -eq "1") {
                    $Status_Power.label = "POWER: PLUGGED IN"
                    $Status_Power.state = "status-ok"
                } else {
                    $Status_Power.label = "POWER: ON BATTERY"
                    $Status_Power.state = "status-warn"
                }
            } elseif (Get-Command upower -ErrorAction SilentlyContinue) {
                if ((upower -i (upower -e | Select-String line_power)) -match "online:\s+yes") {
                    $Status_Power.label = "POWER: PLUGGED IN"
                    $Status_Power.state = "status-ok"
                } else {
                    $Status_Power.label = "POWER: ON BATTERY"
                    $Status_Power.state = "status-warn"
                }
            } else {
                $Status_Power.label = "POWER: ERROR"
                $Status_Power.state = "status-warn"
            }
        }

        return $Status_Power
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

        return @{ label = "AWAITING INPUT"; state = "status-warn" }
    }

#EndRegion Status Check Functions
