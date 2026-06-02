#-------------------------------------------------------------------------------------------------------------#
#    Prelude - Tests - Event Module
#-------------------------------------------------------------------------------------------------------------#

BeforeAll {
    $RepoRoot = Split-Path (Split-Path (Split-Path $PSScriptRoot -Parent) -Parent) -Parent
    Import-Module (Join-Path $RepoRoot 'modules' 'log.psm1')   -Force
    Import-Module (Join-Path $RepoRoot 'modules' 'event.psm1') -Force
}

AfterAll {
    Remove-Variable -Name 'Config_Form'  -Scope Global -ErrorAction SilentlyContinue
    Remove-Variable -Name 'WorkflowPath' -Scope Global -ErrorAction SilentlyContinue
}


#-------------------------------------------------------------------------------------------------------------#
# Invoke-Prelude_FieldEvent_Change_FilterDependent
#-------------------------------------------------------------------------------------------------------------#

Describe "Invoke-Prelude_FieldEvent_Change_FilterDependent" {

    BeforeEach {
        $Global:WorkflowPath = $TestDrive
        $Global:Config_Form  = $null
    }

    AfterEach {
        $Global:Config_Form  = $null
        $Global:WorkflowPath = $null
    }

    Context "no dependent fields declared" {

        It "returns an empty hashtable when no fields declare the triggering field as parent" {
            $Global:Config_Form = [PSCustomObject]@{
                steps = @(
                    [PSCustomObject]@{
                        fields = @(
                            [PSCustomObject]@{ id = 'Site'; type = 'select' }
                        )
                    }
                )
            }

            $Result = Invoke-Prelude_FieldEvent_Change_FilterDependent -FieldName 'Site' -Value 'Austin'

            $Result             | Should -BeOfType [hashtable]
            $Result.Count       | Should -Be 0
        }

    }

    Context "dependent field with matching parent value" {

        It "returns options and enabled=true when the parent value has source data" {
            $SourceDir = New-Item -ItemType Directory -Path (Join-Path $TestDrive 'source') -Force
            @'
{
  "Austin": {
    "timezone": {
      "0": "CST",
      "1": "CDT"
    }
  }
}
'@ | Set-Content -Path (Join-Path $SourceDir 'site.json')

            $Global:Config_Form = [PSCustomObject]@{
                steps = @(
                    [PSCustomObject]@{
                        fields = @(
                            [PSCustomObject]@{ id = 'Site'; type = 'select' },
                            [PSCustomObject]@{
                                id     = 'TimeZone'
                                type   = 'select'
                                parent = 'Site'
                                source = [PSCustomObject]@{
                                    type     = 'property'
                                    path     = 'source/site.json'
                                    property = 'timezone'
                                }
                            }
                        )
                    }
                )
            }

            $Result = Invoke-Prelude_FieldEvent_Change_FilterDependent -FieldName 'Site' -Value 'Austin'

            $Result['TimeZone'].enabled      | Should -Be $true
            $Result['TimeZone'].options      | Should -HaveCount 2
            $Result['TimeZone'].options      | Should -Contain 'CST'
            $Result['TimeZone'].options      | Should -Contain 'CDT'
        }

    }

    Context "dependent field with no matching parent value" {

        It "returns empty options and enabled=false when the parent value is absent from the source" {
            $SourceDir = New-Item -ItemType Directory -Path (Join-Path $TestDrive 'source') -Force
            @'
{
  "Austin": {
    "timezone": {
      "0": "CST",
      "1": "CDT"
    }
  }
}
'@ | Set-Content -Path (Join-Path $SourceDir 'site.json')

            $Global:Config_Form = [PSCustomObject]@{
                steps = @(
                    [PSCustomObject]@{
                        fields = @(
                            [PSCustomObject]@{ id = 'Site'; type = 'select' },
                            [PSCustomObject]@{
                                id     = 'TimeZone'
                                type   = 'select'
                                parent = 'Site'
                                source = [PSCustomObject]@{
                                    type     = 'property'
                                    path     = 'source/site.json'
                                    property = 'timezone'
                                }
                            }
                        )
                    }
                )
            }

            $Result = Invoke-Prelude_FieldEvent_Change_FilterDependent -FieldName 'Site' -Value 'UnknownCity'

            $Result['TimeZone'].enabled | Should -Be $false
            $Result['TimeZone'].options | Should -HaveCount 0
        }

    }

    Context "dependent field missing source configuration" {

        It "skips and returns an empty patch for fields that lack source.path or source.property" {
            $Global:Config_Form = [PSCustomObject]@{
                steps = @(
                    [PSCustomObject]@{
                        fields = @(
                            [PSCustomObject]@{ id = 'Site'; type = 'select' },
                            [PSCustomObject]@{
                                id     = 'TimeZone'
                                type   = 'select'
                                parent = 'Site'
                            }
                        )
                    }
                )
            }

            $Result = Invoke-Prelude_FieldEvent_Change_FilterDependent -FieldName 'Site' -Value 'Austin'

            $Result.Count | Should -Be 0
        }

    }

}
