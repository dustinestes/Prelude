#-------------------------------------------------------------------------------------------------------------#
#    Prelude - Tests - Export Module
#-------------------------------------------------------------------------------------------------------------#

BeforeAll {
    $RepoRoot = Split-Path (Split-Path (Split-Path $PSScriptRoot -Parent) -Parent) -Parent
    Import-Module (Join-Path $RepoRoot 'modules' 'log.psm1')    -Force
    Import-Module (Join-Path $RepoRoot 'modules' 'export.psm1') -Force
}


#-------------------------------------------------------------------------------------------------------------#
# Export-Prelude_Json
#-------------------------------------------------------------------------------------------------------------#

Describe "Export-Prelude_Json" {

    Context "file creation" {

        It "creates a JSON file at the specified path" {
            $Path = Join-Path $TestDrive 'create.json'
            Export-Prelude_Json -Path $Path -Values @{ Name = "TestDevice" }
            $Path | Should -Exist
        }

        It "serializes all values to the JSON file" {
            $Path = Join-Path $TestDrive 'serialize.json'
            Export-Prelude_Json -Path $Path -Values @{ Name = "TestDevice"; Role = "Workstation" }
            $Json = Get-Content $Path -Raw | ConvertFrom-Json
            $Json.Name | Should -Be "TestDevice"
            $Json.Role | Should -Be "Workstation"
        }

        It "creates the parent directory when it does not exist" {
            $Path = Join-Path $TestDrive 'subdir' 'nested' 'output.json'
            Export-Prelude_Json -Path $Path -Values @{ Key = "Value" }
            $Path | Should -Exist
        }

        It "writes UTF-8 without BOM" {
            $Path = Join-Path $TestDrive 'bom.json'
            Export-Prelude_Json -Path $Path -Values @{ Key = "Value" }
            $Bytes = [System.IO.File]::ReadAllBytes($Path)
            $Bytes[0] | Should -Not -Be 0xEF
        }
    }

    Context "overwrite behaviour" {

        It "writes an error when the file already exists and -Force is not specified" {
            $Path = Join-Path $TestDrive 'existing.json'
            Set-Content $Path '{}' -Encoding UTF8
            { Export-Prelude_Json -Path $Path -Values @{ Key = "Value" } -ErrorAction Stop } | Should -Throw
        }

        It "overwrites the file when -Force is specified" {
            $Path = Join-Path $TestDrive 'existing.json'
            Set-Content $Path '{}' -Encoding UTF8
            Export-Prelude_Json -Path $Path -Values @{ Key = "Updated" } -Force
            $Json = Get-Content $Path -Raw | ConvertFrom-Json
            $Json.Key | Should -Be "Updated"
        }
    }

    Context "-WhatIf support" {

        It "does not create the file when -WhatIf is specified" {
            $Path = Join-Path $TestDrive 'whatif.json'
            Export-Prelude_Json -Path $Path -Values @{ Key = "Value" } -WhatIf
            $Path | Should -Not -Exist
        }
    }

    Context "empty values" {

        It "writes a warning and does not create the file when values are null" {
            $Path = Join-Path $TestDrive 'null.json'
            $Warnings = @()
            Export-Prelude_Json -Path $Path -Values $null -WarningVariable Warnings 3>$null
            $Path     | Should -Not -Exist
            $Warnings | Should -Not -BeNullOrEmpty
        }
    }
}


#-------------------------------------------------------------------------------------------------------------#
# Export-Prelude_Csv
#-------------------------------------------------------------------------------------------------------------#

Describe "Export-Prelude_Csv" {

    Context "file creation" {

        It "creates a CSV file at the specified path" {
            $Path = Join-Path $TestDrive 'output.csv'
            Export-Prelude_Csv -Path $Path -Values @{ Name = "TestDevice" }
            $Path | Should -Exist
        }

        It "writes a header row followed by a data row" {
            $Path = Join-Path $TestDrive 'output.csv'
            Export-Prelude_Csv -Path $Path -Values @{ Name = "TestDevice" }
            $Lines = Get-Content $Path
            $Lines.Count | Should -BeGreaterOrEqual 2
        }

        It "sorts column headers alphabetically" {
            $Path = Join-Path $TestDrive 'output.csv'
            Export-Prelude_Csv -Path $Path -Values @{ Zebra = "Z"; Apple = "A"; Mango = "M" }
            $Header = (Get-Content $Path)[0]
            $Header | Should -Be "Apple,Mango,Zebra"
        }

        It "creates the parent directory when it does not exist" {
            $Path = Join-Path $TestDrive 'subdir' 'output.csv'
            Export-Prelude_Csv -Path $Path -Values @{ Key = "Value" }
            $Path | Should -Exist
        }

        It "wraps values containing commas in quotes" {
            $Path = Join-Path $TestDrive 'output.csv'
            Export-Prelude_Csv -Path $Path -Values @{ Name = "Smith, John" }
            $DataRow = (Get-Content $Path)[1]
            $DataRow | Should -Be '"Smith, John"'
        }

        It "escapes embedded double-quotes in values" {
            $Path = Join-Path $TestDrive 'output.csv'
            Export-Prelude_Csv -Path $Path -Values @{ Name = 'He said "hello"' }
            $DataRow = (Get-Content $Path)[1]
            $DataRow | Should -Be '"He said ""hello"""'
        }

        It "uses CRLF line endings on Windows" -Skip:(!$IsWindows) {
            $Path = Join-Path $TestDrive 'output.csv'
            Export-Prelude_Csv -Path $Path -Values @{ Key = "Value" }
            $Raw = [System.IO.File]::ReadAllText($Path)
            $Raw | Should -Match "`r`n"
        }

        It "uses LF line endings on macOS and Linux" -Skip:($IsWindows) {
            $Path = Join-Path $TestDrive 'output.csv'
            Export-Prelude_Csv -Path $Path -Values @{ Key = "Value" }
            $Raw = [System.IO.File]::ReadAllText($Path)
            $Raw | Should -Not -Match "`r`n"
            $Raw | Should -Match "`n"
        }
    }

    Context "-Append behaviour" {

        It "creates the file with a header when -Append is specified and file does not exist" {
            $Path = Join-Path $TestDrive 'append-new.csv'
            Export-Prelude_Csv -Path $Path -Values @{ Name = "TestDevice" } -Append
            $Lines = Get-Content $Path
            $Lines[0] | Should -Be "Name"
        }

        It "appends a data row without adding a second header when file exists" {
            $Path = Join-Path $TestDrive 'append-existing.csv'
            Export-Prelude_Csv -Path $Path -Values @{ Name = "First" }
            Export-Prelude_Csv -Path $Path -Values @{ Name = "Second" } -Append
            $Lines = Get-Content $Path
            ($Lines | Where-Object { $_ -eq "Name" }).Count | Should -Be 1
            $Lines[-1] | Should -Be '"Second"'
        }
    }

    Context "-WhatIf support" {

        It "does not create the file when -WhatIf is specified" {
            $Path = Join-Path $TestDrive 'whatif.csv'
            Export-Prelude_Csv -Path $Path -Values @{ Key = "Value" } -WhatIf
            $Path | Should -Not -Exist
        }
    }

    Context "empty values" {

        It "writes a warning and does not create the file when values are null" {
            $Path = Join-Path $TestDrive 'null.csv'
            $Warnings = @()
            Export-Prelude_Csv -Path $Path -Values $null -WarningVariable Warnings 3>$null
            $Path     | Should -Not -Exist
            $Warnings | Should -Not -BeNullOrEmpty
        }
    }
}


#-------------------------------------------------------------------------------------------------------------#
# Export-Prelude_EnvVar
#-------------------------------------------------------------------------------------------------------------#

Describe "Export-Prelude_EnvVar" {

    AfterEach {
        [System.Environment]::SetEnvironmentVariable('Prelude_TestKey', $null, 'Process')
        [System.Environment]::SetEnvironmentVariable('TestKey', $null, 'Process')
    }

    Context "Process scope" {

        It "sets the environment variable in Process scope" {
            Export-Prelude_EnvVar -Values @{ TestKey = "TestValue" }
            [System.Environment]::GetEnvironmentVariable('TestKey', 'Process') | Should -Be "TestValue"
        }

        It "applies the prefix to the variable name" {
            Export-Prelude_EnvVar -Values @{ TestKey = "TestValue" } -Prefix "Prelude_"
            [System.Environment]::GetEnvironmentVariable('Prelude_TestKey', 'Process') | Should -Be "TestValue"
        }
    }

    Context "platform scope restrictions" {

        It "writes an error when User scope is specified on macOS or Linux" -Skip:($IsWindows) {
            { Export-Prelude_EnvVar -Values @{ TestKey = "Val" } -Scope User -ErrorAction Stop } | Should -Throw
        }

        It "writes an error when Machine scope is specified on macOS or Linux" -Skip:($IsWindows) {
            { Export-Prelude_EnvVar -Values @{ TestKey = "Val" } -Scope Machine -ErrorAction Stop } | Should -Throw
        }
    }

    Context "Windows elevation requirement" {

        # IsInRole is a .NET method and cannot be mocked via Pester. This test runs only on
        # Windows when the current process is NOT elevated — CI runners are elevated and skip it.
        It "writes an error when Machine scope is used without elevation on Windows" -Skip:(!$IsWindows -or ([Security.Principal.WindowsPrincipal][Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole]::Administrator)) {
            { Export-Prelude_EnvVar -Values @{ TestKey = "Val" } -Scope Machine -ErrorAction Stop } | Should -Throw
        }
    }

    Context "-WhatIf support" {

        It "does not set the variable when -WhatIf is specified" {
            Export-Prelude_EnvVar -Values @{ TestKey = "ShouldNotExist" } -WhatIf
            [System.Environment]::GetEnvironmentVariable('TestKey', 'Process') | Should -BeNullOrEmpty
        }
    }

    Context "empty values" {

        It "writes a warning and returns early when values are null" {
            $Warnings = @()
            Export-Prelude_EnvVar -Values $null -WarningVariable Warnings 3>$null
            $Warnings | Should -Not -BeNullOrEmpty
        }
    }
}
