#-------------------------------------------------------------------------------------------------------------#
#    Prelude - Tests - Status Module
#-------------------------------------------------------------------------------------------------------------#

BeforeAll {
    $RepoRoot = Split-Path (Split-Path (Split-Path $PSScriptRoot -Parent) -Parent) -Parent
    Import-Module (Join-Path $RepoRoot 'modules' 'log.psm1')    -Force
    Import-Module (Join-Path $RepoRoot 'modules' 'status.psm1') -Force
}


#-------------------------------------------------------------------------------------------------------------#
# Get-Prelude_StatusCheck_Network
#-------------------------------------------------------------------------------------------------------------#

Describe "Get-Prelude_StatusCheck_Network" {

    Context "network reachable" {

        It "returns a status-ok indicator when the host responds" {
            InModuleScope 'status' {
                Mock Test-Connection { $true }
                $Result = Get-Prelude_StatusCheck_Network
                $Result.state | Should -Be 'status-ok'
                $Result.label | Should -Be 'NETWORK: CONNECTED'
            }
        }

    }

    Context "network unreachable" {

        It "returns a status-warn indicator when the host does not respond" {
            InModuleScope 'status' {
                Mock Test-Connection { $false }
                $Result = Get-Prelude_StatusCheck_Network
                $Result.state | Should -Be 'status-warn'
                $Result.label | Should -Be 'NETWORK: ERROR'
            }
        }

    }

}


#-------------------------------------------------------------------------------------------------------------#
# Get-Prelude_StatusCheck_Power
#-------------------------------------------------------------------------------------------------------------#

Describe "Get-Prelude_StatusCheck_Power" {

    Context "Windows power detection" {

        It "returns status-ok when no battery instance is found (desktop)" -Skip:(!$IsWindows) {
            InModuleScope 'status' {
                Mock Get-CimInstance { $null }
                $Result = Get-Prelude_StatusCheck_Power
                $Result.state | Should -Be 'status-ok'
                $Result.label | Should -Be 'POWER: PLUGGED IN'
            }
        }

        It "returns status-warn when BatteryStatus is 1 (discharging)" -Skip:(!$IsWindows) {
            InModuleScope 'status' {
                Mock Get-CimInstance { [PSCustomObject]@{ BatteryStatus = 1 } }
                $Result = Get-Prelude_StatusCheck_Power
                $Result.state | Should -Be 'status-warn'
                $Result.label | Should -Be 'POWER: ON BATTERY'
            }
        }

        It "returns status-ok when BatteryStatus is 2 (plugged in or charging)" -Skip:(!$IsWindows) {
            InModuleScope 'status' {
                Mock Get-CimInstance { [PSCustomObject]@{ BatteryStatus = 2 } }
                $Result = Get-Prelude_StatusCheck_Power
                $Result.state | Should -Be 'status-ok'
                $Result.label | Should -Be 'POWER: PLUGGED IN'
            }
        }

    }

    Context "macOS power detection" {

        It "returns status-ok when drawing from AC Power" -Skip:(!$IsMacOS) {
            InModuleScope 'status' {
                Mock pmset { "Now drawing from 'AC Power'" }
                $Result = Get-Prelude_StatusCheck_Power
                $Result.state | Should -Be 'status-ok'
                $Result.label | Should -Be 'POWER: PLUGGED IN'
            }
        }

        It "returns status-warn when drawing from Battery Power" -Skip:(!$IsMacOS) {
            InModuleScope 'status' {
                Mock pmset { "Now drawing from 'Battery Power'" }
                $Result = Get-Prelude_StatusCheck_Power
                $Result.state | Should -Be 'status-warn'
                $Result.label | Should -Be 'POWER: ON BATTERY'
            }
        }

        It "returns status-warn when the power source is unrecognized" -Skip:(!$IsMacOS) {
            InModuleScope 'status' {
                Mock pmset { "Drawing from 'Unknown Adapter'" }
                $Result = Get-Prelude_StatusCheck_Power
                $Result.state | Should -Be 'status-warn'
                $Result.label | Should -Be 'POWER: ERROR'
            }
        }

    }

    Context "Linux power detection" {

        It "returns status-ok when the AC adapter sysfs file reports online" -Skip:(!$IsLinux) {
            InModuleScope 'status' {
                Mock Get-Item    { [PSCustomObject]@{ FullName = '/fake/AC/online' } } -ParameterFilter { $Path -like '*AC*/online' }
                Mock Get-Content { '1'                                               } -ParameterFilter { $Path -eq '/fake/AC/online' }
                $Result = Get-Prelude_StatusCheck_Power
                $Result.state | Should -Be 'status-ok'
                $Result.label | Should -Be 'POWER: PLUGGED IN'
            }
        }

        It "returns status-warn when the AC adapter sysfs file reports offline" -Skip:(!$IsLinux) {
            InModuleScope 'status' {
                Mock Get-Item    { [PSCustomObject]@{ FullName = '/fake/AC/online' } } -ParameterFilter { $Path -like '*AC*/online' }
                Mock Get-Content { '0'                                               } -ParameterFilter { $Path -eq '/fake/AC/online' }
                $Result = Get-Prelude_StatusCheck_Power
                $Result.state | Should -Be 'status-warn'
                $Result.label | Should -Be 'POWER: ON BATTERY'
            }
        }

        It "returns status-warn when sysfs is absent and upower is unavailable" -Skip:(!$IsLinux) {
            InModuleScope 'status' {
                Mock Get-Item    { $null } -ParameterFilter { $Path -like '*AC*/online' }
                Mock Get-Command { $null } -ParameterFilter { $Name -eq 'upower' }
                $Result = Get-Prelude_StatusCheck_Power
                $Result.state | Should -Be 'status-warn'
            }
        }

    }

}


#-------------------------------------------------------------------------------------------------------------#
# Get-Prelude_StatusCheck_AwaitingInput
#-------------------------------------------------------------------------------------------------------------#

Describe "Get-Prelude_StatusCheck_AwaitingInput" {

    It "always returns a status-warn indicator" {
        $Result = Get-Prelude_StatusCheck_AwaitingInput
        $Result.state | Should -Be 'status-warn'
        $Result.label | Should -Be 'AWAITING INPUT'
    }

}
