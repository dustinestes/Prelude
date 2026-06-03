#-------------------------------------------------------------------------------------------------------------#
#    Prelude - Tests - Log Module
#-------------------------------------------------------------------------------------------------------------#

BeforeAll {
    $RepoRoot = Split-Path (Split-Path (Split-Path $PSScriptRoot -Parent) -Parent) -Parent
    Import-Module (Join-Path $RepoRoot 'modules' 'log.psm1') -Force
}

AfterAll {
    InModuleScope log {
        $Script:LogPath         = $null
        $Script:TimestampFormat = $null
        $Script:EntryFormat     = $null
        $Script:FileLevel       = 'Info'
        $Script:ConsoleEnabled  = $false
    }
}


#-------------------------------------------------------------------------------------------------------------#
# Start-Prelude_Logging
#-------------------------------------------------------------------------------------------------------------#

Describe "Start-Prelude_Logging" {

    AfterEach {
        InModuleScope log {
            $Script:LogPath         = $null
            $Script:TimestampFormat = $null
            $Script:EntryFormat     = $null
            $Script:FileLevel       = 'Info'
            $Script:ConsoleEnabled  = $false
        }
    }

    Context "directory and file creation" {

        It "creates the log directory" {
            $LogPath = Join-Path $TestDrive 'logs' 'session.log'
            Start-Prelude_Logging -LogPath $LogPath -Timestamp "2026-01-01" -Format "yyyy-MM-dd"
            (Split-Path $LogPath -Parent) | Should -Exist
        }

        It "creates the log file" {
            $LogPath = Join-Path $TestDrive 'logs' 'session.log'
            Start-Prelude_Logging -LogPath $LogPath -Timestamp "2026-01-01" -Format "yyyy-MM-dd"
            $LogPath | Should -Exist
        }
    }

    Context "log routing activation" {

        It "sets Script:LogPath after initialization" {
            $LogPath = Join-Path $TestDrive 'logs' 'session.log'
            Start-Prelude_Logging -LogPath $LogPath -Timestamp "2026-01-01" -Format "yyyy-MM-dd"
            InModuleScope log { $Script:LogPath } | Should -Be $LogPath
        }

        It "sets Script:TimestampFormat after initialization" {
            $LogPath = Join-Path $TestDrive 'logs' 'session.log'
            Start-Prelude_Logging -LogPath $LogPath -Timestamp "2026-01-01" -Format "yyyy-MM-dd"
            InModuleScope log { $Script:TimestampFormat } | Should -Be "yyyy-MM-dd"
        }

        It "uses the default entry format when EntryFormat is not provided" {
            $LogPath = Join-Path $TestDrive 'logs' 'session.log'
            Start-Prelude_Logging -LogPath $LogPath -Timestamp "2026-01-01" -Format "yyyy-MM-dd"
            InModuleScope log { $Script:EntryFormat } | Should -Not -BeNullOrEmpty
        }

        It "uses the custom entry format when EntryFormat is provided" {
            $LogPath   = Join-Path $TestDrive 'logs' 'session.log'
            $CustomFmt = '$($Message)'
            Start-Prelude_Logging -LogPath $LogPath -Timestamp "2026-01-01" -Format "yyyy-MM-dd" -EntryFormat $CustomFmt
            InModuleScope log { $Script:EntryFormat } | Should -Be $CustomFmt
        }

        It "sets Script:FileLevel to Info when FileLevel is not provided" {
            $LogPath = Join-Path $TestDrive 'logs' 'session.log'
            Start-Prelude_Logging -LogPath $LogPath -Timestamp "2026-01-01" -Format "yyyy-MM-dd"
            InModuleScope log { $Script:FileLevel } | Should -Be 'Info'
        }

        It "sets Script:FileLevel to the provided FileLevel value" {
            $LogPath = Join-Path $TestDrive 'logs' 'session.log'
            Start-Prelude_Logging -LogPath $LogPath -Timestamp "2026-01-01" -Format "yyyy-MM-dd" -FileLevel 'Debug'
            InModuleScope log { $Script:FileLevel } | Should -Be 'Debug'
        }
    }

    Context "header content" {

        It "writes at least one entry to the log file" {
            $LogPath = Join-Path $TestDrive 'logs' 'session.log'
            Start-Prelude_Logging -LogPath $LogPath -Timestamp "2026-01-01" -Format "yyyy-MM-dd"
            (Get-Content $LogPath).Count | Should -BeGreaterThan 0
        }

        It "includes the start timestamp in the log header" {
            $LogPath = Join-Path $TestDrive 'logs' 'session.log'
            Start-Prelude_Logging -LogPath $LogPath -Timestamp "2026-01-01_TESTMARKER" -Format "yyyy-MM-dd"
            Get-Content $LogPath -Raw | Should -Match "2026-01-01_TESTMARKER"
        }
    }

    Context "-WhatIf support" {

        It "does not create the log directory when -WhatIf is specified" {
            $LogPath = Join-Path $TestDrive 'whatif-logs' 'session.log'
            Start-Prelude_Logging -LogPath $LogPath -Timestamp "2026-01-01" -Format "yyyy-MM-dd" -WhatIf
            (Split-Path $LogPath -Parent) | Should -Not -Exist
        }

        It "does not activate log routing when -WhatIf is specified" {
            $LogPath = Join-Path $TestDrive 'whatif-logs' 'session.log'
            Start-Prelude_Logging -LogPath $LogPath -Timestamp "2026-01-01" -Format "yyyy-MM-dd" -WhatIf
            InModuleScope log { $Script:LogPath } | Should -BeNullOrEmpty
        }
    }

    Context "failure handling" {

        It "throws when the log directory cannot be created" {
            Mock -ModuleName log New-Item { throw "Simulated directory creation failure" }
            $LogPath = Join-Path $TestDrive 'mock-fail' 'session.log'
            { Start-Prelude_Logging -LogPath $LogPath -Timestamp "2026-01-01" -Format "yyyy-MM-dd" } | Should -Throw
        }
    }
}


#-------------------------------------------------------------------------------------------------------------#
# Enable-Prelude_Console
#-------------------------------------------------------------------------------------------------------------#

Describe "Enable-Prelude_Console" {

    AfterEach {
        InModuleScope log { $Script:ConsoleEnabled = $false }
    }

    Context "console routing activation" {

        It "sets Script:ConsoleEnabled to true" {
            Enable-Prelude_Console
            InModuleScope log { $Script:ConsoleEnabled } | Should -Be $true
        }

        It "Script:ConsoleEnabled is false before Enable-Prelude_Console is called" {
            InModuleScope log { $Script:ConsoleEnabled } | Should -Be $false
        }
    }
}


#-------------------------------------------------------------------------------------------------------------#
# Stop-Prelude_Logging
#-------------------------------------------------------------------------------------------------------------#

Describe "Stop-Prelude_Logging" {

    BeforeEach {
        $LogPath = Join-Path $TestDrive 'logs' 'session.log'
        Start-Prelude_Logging -LogPath $LogPath -Timestamp "2026-01-01" -Format "yyyy-MM-dd"
    }

    Context "footer writing" {

        It "appends footer entries to the log file" {
            $LogPath     = InModuleScope log { $Script:LogPath }
            $LinesBefore = (Get-Content $LogPath).Count
            Stop-Prelude_Logging -Start (Get-Date).AddMinutes(-1)
            (Get-Content $LogPath).Count | Should -BeGreaterThan $LinesBefore
        }

        It "includes a stop timestamp in the footer" {
            $LogPath = InModuleScope log { $Script:LogPath }
            Stop-Prelude_Logging -Start (Get-Date).AddMinutes(-1)
            Get-Content $LogPath -Raw | Should -Match "Stopped:"
        }

        It "includes the session duration in the footer" {
            $LogPath = InModuleScope log { $Script:LogPath }
            Stop-Prelude_Logging -Start (Get-Date).AddMinutes(-1)
            Get-Content $LogPath -Raw | Should -Match "Duration:"
        }
    }

    Context "routing deactivation" {

        It "clears Script:LogPath after closing the session" {
            Stop-Prelude_Logging -Start (Get-Date).AddMinutes(-1)
            InModuleScope log { $Script:LogPath } | Should -BeNullOrEmpty
        }

        It "clears Script:TimestampFormat after closing the session" {
            Stop-Prelude_Logging -Start (Get-Date).AddMinutes(-1)
            InModuleScope log { $Script:TimestampFormat } | Should -BeNullOrEmpty
        }

        It "clears Script:EntryFormat after closing the session" {
            Stop-Prelude_Logging -Start (Get-Date).AddMinutes(-1)
            InModuleScope log { $Script:EntryFormat } | Should -BeNullOrEmpty
        }

        It "resets Script:FileLevel to Info after closing the session" {
            InModuleScope log { $Script:FileLevel = 'Debug' }
            Stop-Prelude_Logging -Start (Get-Date).AddMinutes(-1)
            InModuleScope log { $Script:FileLevel } | Should -Be 'Info'
        }

        It "resets Script:ConsoleEnabled to false after closing the session" {
            InModuleScope log { $Script:ConsoleEnabled = $true }
            Stop-Prelude_Logging -Start (Get-Date).AddMinutes(-1)
            InModuleScope log { $Script:ConsoleEnabled } | Should -Be $false
        }
    }

    Context "-WhatIf support" {

        It "does not write footer entries when -WhatIf is specified" {
            $LogPath     = InModuleScope log { $Script:LogPath }
            $LinesBefore = (Get-Content $LogPath).Count
            Stop-Prelude_Logging -Start (Get-Date).AddMinutes(-1) -WhatIf
            (Get-Content $LogPath).Count | Should -Be $LinesBefore
        }

        It "still clears routing state when -WhatIf is specified" {
            Stop-Prelude_Logging -Start (Get-Date).AddMinutes(-1) -WhatIf
            InModuleScope log { $Script:LogPath } | Should -BeNullOrEmpty
        }
    }
}


#-------------------------------------------------------------------------------------------------------------#
# Write-Prelude_Log
#-------------------------------------------------------------------------------------------------------------#

Describe "Write-Prelude_Log" {

    BeforeEach {
        $LogPath = Join-Path $TestDrive 'write-log-test.log'
        New-Item -ItemType File -Path $LogPath -Force | Out-Null
        InModuleScope log -Parameters @{ LogPath = $LogPath } {
            param($LogPath)
            $Script:LogPath         = $LogPath
            $Script:TimestampFormat = 'yyyy-MM-dd'
            $Script:EntryFormat     = '[$($Severity)] $($Message)'
        }
    }

    AfterEach {
        InModuleScope log {
            $Script:LogPath         = $null
            $Script:TimestampFormat = $null
            $Script:EntryFormat     = $null
            $Script:FileLevel       = 'Info'
            $Script:ConsoleEnabled  = $false
        }
    }

    Context "log file routing" {

        It "writes the message to the log file when routing is active" {
            Write-Prelude_Log "TESTMARKER_ACTIVE"
            Get-Content $LogPath -Raw | Should -Match "TESTMARKER_ACTIVE"
        }

        It "does not write to the file when routing is inactive" {
            InModuleScope log { $Script:LogPath = $null }
            Write-Prelude_Log "TESTMARKER_INACTIVE"
            Get-Content $LogPath -Raw | Should -Not -Match "TESTMARKER_INACTIVE"
        }
    }

    Context "entry format application" {

        It "applies the active entry format when writing to the log file" {
            Write-Prelude_Log "FormatCheck" -Severity Warning
            # EntryFormat is '[$($Severity)] $($Message)' — verify both tokens appear in the output
            Get-Content $LogPath -Raw | Should -Match '\[Warning\] FormatCheck'
        }
    }

    Context "file routing threshold (file_level)" {

        It "writes an Info message to the file when file_level is Info" {
            InModuleScope log { $Script:FileLevel = 'Info' }
            Write-Prelude_Log "THRESHOLD_INFO_WRITTEN"
            Get-Content $LogPath -Raw | Should -Match "THRESHOLD_INFO_WRITTEN"
        }

        It "does not write a Debug message to the file when file_level is Info" {
            InModuleScope log { $Script:FileLevel = 'Info' }
            Write-Prelude_Log "THRESHOLD_DEBUG_SUPPRESSED" -Severity Debug
            Get-Content $LogPath -Raw | Should -Not -Match "THRESHOLD_DEBUG_SUPPRESSED"
        }

        It "writes a Debug message to the file when file_level is Debug" {
            InModuleScope log { $Script:FileLevel = 'Debug' }
            Write-Prelude_Log "THRESHOLD_DEBUG_WRITTEN" -Severity Debug
            Get-Content $LogPath -Raw | Should -Match "THRESHOLD_DEBUG_WRITTEN"
        }

        It "writes a Warning message to the file regardless of file_level being Info" {
            InModuleScope log { $Script:FileLevel = 'Info' }
            Write-Prelude_Log "THRESHOLD_WARNING_WRITTEN" -Severity Warning
            Get-Content $LogPath -Raw | Should -Match "THRESHOLD_WARNING_WRITTEN"
        }

        It "does not write an Info message to the file when file_level is Warning" {
            InModuleScope log { $Script:FileLevel = 'Warning' }
            Write-Prelude_Log "THRESHOLD_INFO_SUPPRESSED_AT_WARNING"
            Get-Content $LogPath -Raw | Should -Not -Match "THRESHOLD_INFO_SUPPRESSED_AT_WARNING"
        }
    }
}


#-------------------------------------------------------------------------------------------------------------#
# Format-Prelude_LogEntry
#-------------------------------------------------------------------------------------------------------------#

Describe "Format-Prelude_LogEntry" {

    Context "token substitution" {

        It "substitutes all five supported tokens" {
            $Result = InModuleScope log {
                $Template = '[$($Timestamp)] [$($Severity)] [$($CallingModule)] [$($ProcessId)] $($Message)'
                $Values   = @{
                    Timestamp     = '2026-01-01'
                    Severity      = 'Info'
                    CallingModule = 'prelude.ps1'
                    ProcessId     = '1234'
                    Message       = 'Hello'
                }
                Format-Prelude_LogEntry -Template $Template -Values $Values
            }
            $Result | Should -Be '[2026-01-01] [Info] [prelude.ps1] [1234] Hello'
        }

        It "substitutes only the Timestamp token" {
            $Result = InModuleScope log {
                Format-Prelude_LogEntry -Template '$($Timestamp)' -Values @{ Timestamp = '2026-06-15' }
            }
            $Result | Should -Be '2026-06-15'
        }

        It "substitutes only the Severity token" {
            $Result = InModuleScope log {
                Format-Prelude_LogEntry -Template '[$($Severity)]' -Values @{ Severity = 'Warning' }
            }
            $Result | Should -Be '[Warning]'
        }

        It "substitutes only the Message token" {
            $Result = InModuleScope log {
                Format-Prelude_LogEntry -Template '$($Message)' -Values @{ Message = 'Test message' }
            }
            $Result | Should -Be 'Test message'
        }

        It "leaves unmatched tokens unchanged" {
            $Result = InModuleScope log {
                Format-Prelude_LogEntry -Template '$($Timestamp) $($Unknown)' -Values @{ Timestamp = '2026-01-01' }
            }
            $Result | Should -Be '2026-01-01 $($Unknown)'
        }

        It "handles a custom format string with no tokens" {
            $Result = InModuleScope log {
                Format-Prelude_LogEntry -Template 'static entry' -Values @{ Message = 'ignored' }
            }
            $Result | Should -Be 'static entry'
        }

        It "handles the default entry format used by the logger" {
            $Result = InModuleScope log {
                $Template = '[$($Timestamp)] [$($Severity)] [$($CallingModule)] $($Message)'
                $Values   = @{
                    Timestamp     = '2026-01-01T00:00:00Z'
                    Severity      = 'Error'
                    CallingModule = 'log.psm1'
                    Message       = 'Something failed'
                }
                Format-Prelude_LogEntry -Template $Template -Values $Values
            }
            $Result | Should -Be '[2026-01-01T00:00:00Z] [Error] [log.psm1] Something failed'
        }
    }
}
