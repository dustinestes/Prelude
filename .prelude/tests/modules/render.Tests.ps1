#-------------------------------------------------------------------------------------------------------------#
#    Prelude - Tests - Render Module
#-------------------------------------------------------------------------------------------------------------#

BeforeAll {
    $RepoRoot = Split-Path (Split-Path (Split-Path $PSScriptRoot -Parent) -Parent) -Parent
    Import-Module (Join-Path $RepoRoot 'modules' 'log.psm1')    -Force
    Import-Module (Join-Path $RepoRoot 'modules' 'render.psm1') -Force
}

AfterAll {
    Remove-Variable -Name 'Config_Form' -Scope Global -ErrorAction SilentlyContinue
}


#-------------------------------------------------------------------------------------------------------------#
# Get-Prelude_BrandingConfig
#-------------------------------------------------------------------------------------------------------------#

Describe "Get-Prelude_BrandingConfig" {

    Context "no branding node" {

        It "returns system theme when branding node is absent" {
            $Config = [PSCustomObject]@{ metadata = [PSCustomObject]@{ name = 'Test' } }
            $Result = Get-Prelude_BrandingConfig -Config $Config -WorkflowPath $TestDrive
            $Result.theme | Should -Be 'system'
        }

        It "returns false for both logo keys when branding node is absent" {
            $Config = [PSCustomObject]@{ metadata = [PSCustomObject]@{ name = 'Test' } }
            $Result = Get-Prelude_BrandingConfig -Config $Config -WorkflowPath $TestDrive
            $Result.logo['dark']  | Should -Be $false
            $Result.logo['light'] | Should -Be $false
        }

        It "returns empty color maps when branding node is absent" {
            $Config = [PSCustomObject]@{ metadata = [PSCustomObject]@{ name = 'Test' } }
            $Result = Get-Prelude_BrandingConfig -Config $Config -WorkflowPath $TestDrive
            $Result.colors.dark.Count  | Should -Be 0
            $Result.colors.light.Count | Should -Be 0
        }

    }

    Context "theme" {

        It "returns the configured theme when set" {
            $Config = [PSCustomObject]@{
                branding = [PSCustomObject]@{ theme = 'dark' }
            }
            $Result = Get-Prelude_BrandingConfig -Config $Config -WorkflowPath $TestDrive
            $Result.theme | Should -Be 'dark'
        }

        It "defaults to system when theme is absent from branding node" {
            $Config = [PSCustomObject]@{
                branding = [PSCustomObject]@{}
            }
            $Result = Get-Prelude_BrandingConfig -Config $Config -WorkflowPath $TestDrive
            $Result.theme | Should -Be 'system'
        }

    }

    Context "logo" {

        It "returns true for dark logo and resolves its path when the file exists" {
            'PNG' | Set-Content -Path (Join-Path $TestDrive 'logo-dark.png')
            $Config = [PSCustomObject]@{
                branding = [PSCustomObject]@{
                    logo = [PSCustomObject]@{ dark = 'logo-dark.png' }
                }
            }
            $Result = Get-Prelude_BrandingConfig -Config $Config -WorkflowPath $TestDrive
            $Result.logo['dark']      | Should -Be $true
            $Result.logo_path['dark'] | Should -Not -BeNullOrEmpty
        }

        It "returns true for light logo and resolves its path when the file exists" {
            'PNG' | Set-Content -Path (Join-Path $TestDrive 'logo-light.png')
            $Config = [PSCustomObject]@{
                branding = [PSCustomObject]@{
                    logo = [PSCustomObject]@{ light = 'logo-light.png' }
                }
            }
            $Result = Get-Prelude_BrandingConfig -Config $Config -WorkflowPath $TestDrive
            $Result.logo['light']      | Should -Be $true
            $Result.logo_path['light'] | Should -Not -BeNullOrEmpty
        }

        It "returns false for a logo key when the configured file does not exist" {
            $Config = [PSCustomObject]@{
                branding = [PSCustomObject]@{
                    logo = [PSCustomObject]@{ dark = 'missing.png' }
                }
            }
            $Result = Get-Prelude_BrandingConfig -Config $Config -WorkflowPath $TestDrive
            $Result.logo['dark'] | Should -Be $false
        }

        It "returns false for both keys when logo values are empty strings" {
            $Config = [PSCustomObject]@{
                branding = [PSCustomObject]@{
                    logo = [PSCustomObject]@{ dark = ''; light = '' }
                }
            }
            $Result = Get-Prelude_BrandingConfig -Config $Config -WorkflowPath $TestDrive
            $Result.logo['dark']  | Should -Be $false
            $Result.logo['light'] | Should -Be $false
        }

        It "resolves both dark and light logos when both files exist" {
            'PNG' | Set-Content -Path (Join-Path $TestDrive 'logo-dark.png')
            'PNG' | Set-Content -Path (Join-Path $TestDrive 'logo-light.png')
            $Config = [PSCustomObject]@{
                branding = [PSCustomObject]@{
                    logo = [PSCustomObject]@{ dark = 'logo-dark.png'; light = 'logo-light.png' }
                }
            }
            $Result = Get-Prelude_BrandingConfig -Config $Config -WorkflowPath $TestDrive
            $Result.logo['dark']  | Should -Be $true
            $Result.logo['light'] | Should -Be $true
        }

    }

    Context "colors" {

        It "returns configured color slots for the dark theme" {
            $Config = [PSCustomObject]@{
                branding = [PSCustomObject]@{
                    colors = [PSCustomObject]@{
                        dark = [PSCustomObject]@{ primary = '#0052cc'; accent = '#0073e6' }
                    }
                }
            }
            $Result = Get-Prelude_BrandingConfig -Config $Config -WorkflowPath $TestDrive
            $Result.colors.dark['primary'] | Should -Be '#0052cc'
            $Result.colors.dark['accent']  | Should -Be '#0073e6'
        }

        It "returns configured color slots for the light theme" {
            $Config = [PSCustomObject]@{
                branding = [PSCustomObject]@{
                    colors = [PSCustomObject]@{
                        light = [PSCustomObject]@{ background = '#f0f4ff'; text = '#1a1a2e' }
                    }
                }
            }
            $Result = Get-Prelude_BrandingConfig -Config $Config -WorkflowPath $TestDrive
            $Result.colors.light['background'] | Should -Be '#f0f4ff'
            $Result.colors.light['text']       | Should -Be '#1a1a2e'
        }

        It "omits a color slot when its value is an empty string" {
            $Config = [PSCustomObject]@{
                branding = [PSCustomObject]@{
                    colors = [PSCustomObject]@{
                        dark = [PSCustomObject]@{ primary = ''; accent = '#0073e6' }
                    }
                }
            }
            $Result = Get-Prelude_BrandingConfig -Config $Config -WorkflowPath $TestDrive
            $Result.colors.dark.ContainsKey('primary') | Should -Be $false
            $Result.colors.dark['accent']              | Should -Be '#0073e6'
        }

        It "returns empty color maps when colors node is absent" {
            $Config = [PSCustomObject]@{
                branding = [PSCustomObject]@{ theme = 'system' }
            }
            $Result = Get-Prelude_BrandingConfig -Config $Config -WorkflowPath $TestDrive
            $Result.colors.dark.Count  | Should -Be 0
            $Result.colors.light.Count | Should -Be 0
        }

    }

}


#-------------------------------------------------------------------------------------------------------------#
# Get-Prelude_FreePort
#-------------------------------------------------------------------------------------------------------------#

Describe "Get-Prelude_FreePort" {

    It "returns an integer port number" {
        $Port = Get-Prelude_FreePort
        $Port | Should -BeOfType [int]
    }

    It "returns a port in the valid OS-assigned range" {
        $Port = Get-Prelude_FreePort
        $Port | Should -BeGreaterThan 1023
        $Port | Should -BeLessThan 65536
    }

    It "returns a different port on successive calls" {
        $Port1 = Get-Prelude_FreePort
        $Port2 = Get-Prelude_FreePort
        # Each call requests a fresh ephemeral port; identical values are theoretically
        # possible but vanishingly unlikely in practice
        $Port1 -eq $Port2 | Should -Not -Be $true
    }

}


#-------------------------------------------------------------------------------------------------------------#
# Build-Prelude_FormPayload
#-------------------------------------------------------------------------------------------------------------#

Describe "Build-Prelude_FormPayload" {

    Context "field payload structure" {

        It "includes mandatory field properties in the payload" {
            $FormDef = [PSCustomObject]@{
                title       = 'Test'
                description = 'Test form'
                steps       = @(
                    [PSCustomObject]@{
                        id     = 'step-one'
                        title  = 'Step One'
                        fields = @(
                            [PSCustomObject]@{
                                id    = 'Name'
                                type  = 'text'
                                label = 'Name'
                            }
                        )
                    }
                )
            }

            $Result = Build-Prelude_FormPayload -FormDef $FormDef

            $Field = $Result.form.steps[0].fields[0]
            $Field.id    | Should -Be 'Name'
            $Field.type  | Should -Be 'text'
            $Field.label | Should -Be 'Name'
        }

        It "defaults width to 'full' when omitted" {
            $FormDef = [PSCustomObject]@{
                title       = 'Test'
                description = 'Test form'
                steps       = @(
                    [PSCustomObject]@{
                        id     = 'step-one'
                        title  = 'Step One'
                        fields = @(
                            [PSCustomObject]@{
                                id    = 'Name'
                                type  = 'text'
                                label = 'Name'
                            }
                        )
                    }
                )
            }

            $Result = Build-Prelude_FormPayload -FormDef $FormDef

            $Result.form.steps[0].fields[0].width | Should -Be 'full'
        }

        It "defaults enabled to true when omitted" {
            $FormDef = [PSCustomObject]@{
                title       = 'Test'
                description = 'Test form'
                steps       = @(
                    [PSCustomObject]@{
                        id     = 'step-one'
                        title  = 'Step One'
                        fields = @(
                            [PSCustomObject]@{
                                id    = 'Name'
                                type  = 'text'
                                label = 'Name'
                            }
                        )
                    }
                )
            }

            $Result = Build-Prelude_FormPayload -FormDef $FormDef

            $Result.form.steps[0].fields[0].enabled | Should -Be $true
        }

        It "propagates the explicit enabled=false when set on a field" {
            $FormDef = [PSCustomObject]@{
                title       = 'Test'
                description = 'Test form'
                steps       = @(
                    [PSCustomObject]@{
                        id     = 'step-one'
                        title  = 'Step One'
                        fields = @(
                            [PSCustomObject]@{
                                id      = 'Name'
                                type    = 'text'
                                label   = 'Name'
                                enabled = $false
                            }
                        )
                    }
                )
            }

            $Result = Build-Prelude_FormPayload -FormDef $FormDef

            $Result.form.steps[0].fields[0].enabled | Should -Be $false
        }

        It "includes optional hint and placeholder when present" {
            $FormDef = [PSCustomObject]@{
                title       = 'Test'
                description = 'Test form'
                steps       = @(
                    [PSCustomObject]@{
                        id     = 'step-one'
                        title  = 'Step One'
                        fields = @(
                            [PSCustomObject]@{
                                id          = 'Name'
                                type        = 'text'
                                label       = 'Name'
                                placeholder = 'Enter a name'
                                hint        = 'Letters only'
                            }
                        )
                    }
                )
            }

            $Result = Build-Prelude_FormPayload -FormDef $FormDef

            $Field = $Result.form.steps[0].fields[0]
            $Field.placeholder | Should -Be 'Enter a name'
            $Field.hint        | Should -Be 'Letters only'
        }

    }

    Context "step payload structure" {

        It "defaults step to enabled and visible when no condition is defined" {
            $FormDef = [PSCustomObject]@{
                title       = 'Test'
                description = 'Test form'
                steps       = @(
                    [PSCustomObject]@{
                        id     = 'step-one'
                        title  = 'Step One'
                        fields = @()
                    }
                )
            }

            $Result = Build-Prelude_FormPayload -FormDef $FormDef

            $Step = $Result.form.steps[0]
            $Step.enabled | Should -Be $true
            $Step.visible | Should -Be $true
        }

        It "includes form title and description in the payload" {
            $FormDef = [PSCustomObject]@{
                title       = 'My Form'
                description = 'My Description'
                steps       = @(
                    [PSCustomObject]@{
                        id     = 'step-one'
                        title  = 'Step One'
                        fields = @()
                    }
                )
            }

            $Result = Build-Prelude_FormPayload -FormDef $FormDef

            $Result.form.title       | Should -Be 'My Form'
            $Result.form.description | Should -Be 'My Description'
        }

    }

    Context "select field options" {

        It "includes static options for a select field" {
            $FormDef = [PSCustomObject]@{
                title       = 'Test'
                description = 'Test form'
                steps       = @(
                    [PSCustomObject]@{
                        id     = 'step-one'
                        title  = 'Step One'
                        fields = @(
                            [PSCustomObject]@{
                                id      = 'Color'
                                type    = 'select'
                                label   = 'Color'
                                options = @('Red', 'Green', 'Blue')
                            }
                        )
                    }
                )
            }

            $Result = Build-Prelude_FormPayload -FormDef $FormDef

            $Field = $Result.form.steps[0].fields[0]
            $Field.options | Should -HaveCount 3
            $Field.options[0] | Should -Be 'Red'
            $Field.options[1] | Should -Be 'Green'
            $Field.options[2] | Should -Be 'Blue'
        }

        It "omits the options key for a select field with no source or static options" {
            $FormDef = [PSCustomObject]@{
                title       = 'Test'
                description = 'Test form'
                steps       = @(
                    [PSCustomObject]@{
                        id     = 'step-one'
                        title  = 'Step One'
                        fields = @(
                            [PSCustomObject]@{
                                id    = 'Color'
                                type  = 'select'
                                label = 'Color'
                            }
                        )
                    }
                )
            }

            $Result = Build-Prelude_FormPayload -FormDef $FormDef

            $Field = $Result.form.steps[0].fields[0]
            $Field.ContainsKey('options') | Should -Be $false
        }

    }

    Context "multiselect field options" {

        It "includes static options for a multiselect field" {
            $FormDef = [PSCustomObject]@{
                title       = 'Test'
                description = 'Test form'
                steps       = @(
                    [PSCustomObject]@{
                        id     = 'step-one'
                        title  = 'Step One'
                        fields = @(
                            [PSCustomObject]@{
                                id      = 'Roles'
                                type    = 'multiselect'
                                label   = 'Roles'
                                options = @('Admin', 'Developer', 'Manager')
                            }
                        )
                    }
                )
            }

            $Result = Build-Prelude_FormPayload -FormDef $FormDef

            $Field = $Result.form.steps[0].fields[0]
            $Field.options | Should -HaveCount 3
            $Field.options[0] | Should -Be 'Admin'
            $Field.options[1] | Should -Be 'Developer'
            $Field.options[2] | Should -Be 'Manager'
        }

        It "omits the options key for a multiselect field with no source or static options" {
            $FormDef = [PSCustomObject]@{
                title       = 'Test'
                description = 'Test form'
                steps       = @(
                    [PSCustomObject]@{
                        id     = 'step-one'
                        title  = 'Step One'
                        fields = @(
                            [PSCustomObject]@{
                                id    = 'Roles'
                                type  = 'multiselect'
                                label = 'Roles'
                            }
                        )
                    }
                )
            }

            $Result = Build-Prelude_FormPayload -FormDef $FormDef

            $Field = $Result.form.steps[0].fields[0]
            $Field.ContainsKey('options') | Should -Be $false
        }

        It "preserves the multiselect type in the field payload" {
            $FormDef = [PSCustomObject]@{
                title       = 'Test'
                description = 'Test form'
                steps       = @(
                    [PSCustomObject]@{
                        id     = 'step-one'
                        title  = 'Step One'
                        fields = @(
                            [PSCustomObject]@{
                                id      = 'Roles'
                                type    = 'multiselect'
                                label   = 'Roles'
                                options = @('Admin', 'Developer')
                            }
                        )
                    }
                )
            }

            $Result = Build-Prelude_FormPayload -FormDef $FormDef

            $Result.form.steps[0].fields[0].type | Should -Be 'multiselect'
        }

    }

    Context "layout" {

        It "defaults layout to 'full' when not specified" {
            $FormDef = [PSCustomObject]@{
                title       = 'Test'
                description = 'Test form'
                steps       = @([PSCustomObject]@{ id = 'step-one'; title = 'Step One'; fields = @() })
            }

            $Result = Build-Prelude_FormPayload -FormDef $FormDef

            $Result.layout | Should -Be 'full'
        }

        It "passes through 'minimal' layout" {
            $FormDef = [PSCustomObject]@{
                title       = 'Test'
                description = 'Test form'
                steps       = @([PSCustomObject]@{ id = 'step-one'; title = 'Step One'; fields = @() })
            }

            $Result = Build-Prelude_FormPayload -FormDef $FormDef -Layout 'minimal'

            $Result.layout | Should -Be 'minimal'
        }

        It "passes through 'message' layout" {
            $FormDef = [PSCustomObject]@{
                title       = 'Test'
                description = 'Test form'
                steps       = @([PSCustomObject]@{ id = 'step-one'; title = 'Step One'; fields = @() })
            }

            $Result = Build-Prelude_FormPayload -FormDef $FormDef -Layout 'message'

            $Result.layout | Should -Be 'message'
        }

        It "includes buttons from forms.json when present" {
            $FormDef = [PSCustomObject]@{
                title       = 'Test'
                description = 'Test form'
                buttons     = [PSCustomObject]@{ submit = 'START'; cancel = 'POSTPONE' }
                steps       = @([PSCustomObject]@{ id = 'step-one'; title = 'Step One'; fields = @() })
            }

            $Result = Build-Prelude_FormPayload -FormDef $FormDef -Layout 'message'

            $Result.form.buttons.submit | Should -Be 'START'
            $Result.form.buttons.cancel | Should -Be 'POSTPONE'
        }

        It "sets buttons to null in the payload when not defined in forms.json" {
            $FormDef = [PSCustomObject]@{
                title       = 'Test'
                description = 'Test form'
                steps       = @([PSCustomObject]@{ id = 'step-one'; title = 'Step One'; fields = @() })
            }

            $Result = Build-Prelude_FormPayload -FormDef $FormDef

            $Result.form.buttons | Should -BeNullOrEmpty
        }

    }

    Context "status hooks" {

        It "returns an empty status array when no hooks are provided" {
            $FormDef = [PSCustomObject]@{
                title       = 'Test'
                description = 'Test form'
                steps       = @(
                    [PSCustomObject]@{
                        id     = 'step-one'
                        title  = 'Step One'
                        fields = @()
                    }
                )
            }

            $Result = Build-Prelude_FormPayload -FormDef $FormDef -StatusHooks @()

            $Result.status | Should -HaveCount 0
        }

        It "calls the named status hook and includes its result" {
            function global:Test_StatusHook { return @{ label = 'OK'; state = 'status-ok' } }

            $FormDef = [PSCustomObject]@{
                title       = 'Test'
                description = 'Test form'
                steps       = @(
                    [PSCustomObject]@{
                        id     = 'step-one'
                        title  = 'Step One'
                        fields = @()
                    }
                )
            }

            $Result = Build-Prelude_FormPayload -FormDef $FormDef -StatusHooks @('Test_StatusHook')

            $Result.status | Should -HaveCount 1
            $Result.status[0].label | Should -Be 'OK'
            $Result.status[0].state | Should -Be 'status-ok'

            Remove-Item -Path Function:\Test_StatusHook -ErrorAction SilentlyContinue
        }

        It "silently skips a status hook that is not a loaded function" {
            $FormDef = [PSCustomObject]@{
                title       = 'Test'
                description = 'Test form'
                steps       = @(
                    [PSCustomObject]@{
                        id     = 'step-one'
                        title  = 'Step One'
                        fields = @()
                    }
                )
            }

            { Build-Prelude_FormPayload -FormDef $FormDef -StatusHooks @('NoSuchHook') } | Should -Not -Throw

            $Result = Build-Prelude_FormPayload -FormDef $FormDef -StatusHooks @('NoSuchHook')
            $Result.status | Should -HaveCount 0
        }

    }

}


#-------------------------------------------------------------------------------------------------------------#
# Build-Prelude_MenuPayload
#-------------------------------------------------------------------------------------------------------------#

Describe "Build-Prelude_MenuPayload" {

    BeforeAll {
        $script:BaseConfig = [PSCustomObject]@{
            metadata = [PSCustomObject]@{ name = 'Test Workflow'; version = '1.0.0'; publisher = 'Acme' }
            menu     = $null
        }
    }

    Context "about data" {

        It "includes the framework version in the about section" {
            $Result = Build-Prelude_MenuPayload -Config $script:BaseConfig -PreludeVersion '2.3.4' -WorkflowPath 'C:\workflows\test'
            $Result.about.framework_version | Should -Be '2.3.4'
        }

        It "includes workflow metadata in the about section" {
            $Result = Build-Prelude_MenuPayload -Config $script:BaseConfig -PreludeVersion '1.0.0' -WorkflowPath 'C:\workflows\test'
            $Result.about.workflow.name      | Should -Be 'Test Workflow'
            $Result.about.workflow.version   | Should -Be '1.0.0'
            $Result.about.workflow.publisher | Should -Be 'Acme'
        }

        It "includes the workflow path in the runtime section" {
            $Result = Build-Prelude_MenuPayload -Config $script:BaseConfig -PreludeVersion '1.0.0' -WorkflowPath 'C:\workflows\test'
            $Result.about.runtime.workflow_path | Should -Be 'C:\workflows\test'
        }

        It "includes a non-empty powershell_version in the runtime section" {
            $Result = Build-Prelude_MenuPayload -Config $script:BaseConfig -PreludeVersion '1.0.0' -WorkflowPath 'C:\workflows\test'
            $Result.about.runtime.powershell_version | Should -Not -BeNullOrEmpty
        }

    }

    Context "entries — no menu defined" {

        It "returns an empty entries array when menu is null" {
            $Result = Build-Prelude_MenuPayload -Config $script:BaseConfig -PreludeVersion '1.0.0' -WorkflowPath 'C:\workflows\test'
            $Result.entries | Should -HaveCount 0
        }

        It "returns an empty entries array when menu is an empty array" {
            $Config = [PSCustomObject]@{
                metadata = $BaseConfig.metadata
                menu     = @()
            }
            $Result = Build-Prelude_MenuPayload -Config $Config -PreludeVersion '1.0.0' -WorkflowPath 'C:\workflows\test'
            $Result.entries | Should -HaveCount 0
        }

    }

    Context "entries — author-defined entries" {

        It "maps label and type from each menu entry" {
            $Config = [PSCustomObject]@{
                metadata = $BaseConfig.metadata
                menu     = @(
                    [PSCustomObject]@{ label = 'Help'; type = 'text'; path = 'docs/help.txt' }
                )
            }
            $Result = Build-Prelude_MenuPayload -Config $Config -PreludeVersion '1.0.0' -WorkflowPath 'C:\workflows\test'
            $Result.entries | Should -HaveCount 1
            $Result.entries[0].label | Should -Be 'Help'
            $Result.entries[0].type  | Should -Be 'text'
        }

        It "uses the entry label as title when title is omitted" {
            $Config = [PSCustomObject]@{
                metadata = $BaseConfig.metadata
                menu     = @(
                    [PSCustomObject]@{ label = 'Help'; type = 'text'; path = 'docs/help.txt' }
                )
            }
            $Result = Build-Prelude_MenuPayload -Config $Config -PreludeVersion '1.0.0' -WorkflowPath 'C:\workflows\test'
            $Result.entries[0].title | Should -Be 'Help'
        }

        It "uses the explicit title when provided" {
            $Config = [PSCustomObject]@{
                metadata = $BaseConfig.metadata
                menu     = @(
                    [PSCustomObject]@{ label = 'Help'; type = 'text'; title = 'Field Reference'; path = 'docs/help.txt' }
                )
            }
            $Result = Build-Prelude_MenuPayload -Config $Config -PreludeVersion '1.0.0' -WorkflowPath 'C:\workflows\test'
            $Result.entries[0].title | Should -Be 'Field Reference'
        }

        It "returns all entries when multiple are defined" {
            $Config = [PSCustomObject]@{
                metadata = $BaseConfig.metadata
                menu     = @(
                    [PSCustomObject]@{ label = 'Help';        type = 'text';   path = 'docs/help.txt' }
                    [PSCustomObject]@{ label = 'Diagnostics'; type = 'script'; path = 'scripts/diag.ps1' }
                )
            }
            $Result = Build-Prelude_MenuPayload -Config $Config -PreludeVersion '1.0.0' -WorkflowPath 'C:\workflows\test'
            $Result.entries | Should -HaveCount 2
            $Result.entries[0].label | Should -Be 'Help'
            $Result.entries[1].label | Should -Be 'Diagnostics'
        }

        It "includes url in the entry payload for link entries" {
            $Config = [PSCustomObject]@{
                metadata = $BaseConfig.metadata
                menu     = @( [PSCustomObject]@{ label = 'Docs'; type = 'link'; url = 'https://example.com/docs' } )
            }
            $Result = Build-Prelude_MenuPayload -Config $Config -PreludeVersion '1.0.0' -WorkflowPath 'C:\workflows\test'
            $Result.entries[0].type | Should -Be 'link'
            $Result.entries[0].url  | Should -Be 'https://example.com/docs'
        }

    }

}


#-------------------------------------------------------------------------------------------------------------#
# Invoke-Prelude_MenuAction
#-------------------------------------------------------------------------------------------------------------#

Describe "Invoke-Prelude_MenuAction" {

    BeforeAll {
        $script:MenuConfig = [PSCustomObject]@{
            metadata = [PSCustomObject]@{ name = 'Test'; version = '1.0.0'; publisher = 'Test' }
            menu     = $null
        }
    }

    Context "invalid index" {

        It "returns an error result when the index is negative" {
            $Result = Invoke-Prelude_MenuAction -Config $script:MenuConfig -EntryIndex -1 -WorkflowPath $TestDrive
            $Result.title   | Should -Be 'Error'
            $Result.content | Should -BeLike '*Invalid*'
        }

        It "returns an error result when menu is null and any index is given" {
            $Result = Invoke-Prelude_MenuAction -Config $script:MenuConfig -EntryIndex 0 -WorkflowPath $TestDrive
            $Result.title   | Should -Be 'Error'
            $Result.content | Should -BeLike '*Invalid*'
        }

        It "returns an error result when the index exceeds the entry count" {
            $Config = [PSCustomObject]@{
                metadata = $script:MenuConfig.metadata
                menu     = @( [PSCustomObject]@{ label = 'Help'; type = 'text'; path = 'help.txt' } )
            }
            $Result = Invoke-Prelude_MenuAction -Config $Config -EntryIndex 5 -WorkflowPath $TestDrive
            $Result.title   | Should -Be 'Error'
            $Result.content | Should -BeLike '*Invalid*'
        }

    }

    Context "missing file" {

        It "returns an error result when the entry path does not exist" {
            $Config = [PSCustomObject]@{
                metadata = $script:MenuConfig.metadata
                menu     = @( [PSCustomObject]@{ label = 'Help'; type = 'text'; path = 'nonexistent.txt' } )
            }
            $Result = Invoke-Prelude_MenuAction -Config $Config -EntryIndex 0 -WorkflowPath $TestDrive
            $Result.content | Should -BeLike '*not found*'
        }

    }

    Context "text entry" {

        It "returns file contents for a text entry" {
            'Field reference content.' | Set-Content -Path (Join-Path $TestDrive 'help.txt') -NoNewline
            $Config = [PSCustomObject]@{
                metadata = $script:MenuConfig.metadata
                menu     = @( [PSCustomObject]@{ label = 'Help'; type = 'text'; path = 'help.txt' } )
            }
            $Result = Invoke-Prelude_MenuAction -Config $Config -EntryIndex 0 -WorkflowPath $TestDrive
            $Result.content | Should -Be 'Field reference content.'
        }

        It "uses the label as title when title is omitted" {
            'content' | Set-Content -Path (Join-Path $TestDrive 'help.txt')
            $Config = [PSCustomObject]@{
                metadata = $script:MenuConfig.metadata
                menu     = @( [PSCustomObject]@{ label = 'Help'; type = 'text'; path = 'help.txt' } )
            }
            $Result = Invoke-Prelude_MenuAction -Config $Config -EntryIndex 0 -WorkflowPath $TestDrive
            $Result.title | Should -Be 'Help'
        }

        It "uses the explicit title when provided" {
            'content' | Set-Content -Path (Join-Path $TestDrive 'help.txt')
            $Config = [PSCustomObject]@{
                metadata = $script:MenuConfig.metadata
                menu     = @( [PSCustomObject]@{ label = 'Help'; type = 'text'; title = 'Field Reference'; path = 'help.txt' } )
            }
            $Result = Invoke-Prelude_MenuAction -Config $Config -EntryIndex 0 -WorkflowPath $TestDrive
            $Result.title | Should -Be 'Field Reference'
        }

    }

    Context "script entry" {

        It "returns stdout from a script entry" {
            '"hello from script"' | Set-Content -Path (Join-Path $TestDrive 'diag.ps1')
            $Config = [PSCustomObject]@{
                metadata = $script:MenuConfig.metadata
                menu     = @( [PSCustomObject]@{ label = 'Diag'; type = 'script'; path = 'diag.ps1' } )
            }
            $Result = Invoke-Prelude_MenuAction -Config $Config -EntryIndex 0 -WorkflowPath $TestDrive
            $Result.content | Should -BeLike '*hello from script*'
        }

    }

    Context "unknown entry type" {

        It "returns an error result for an unrecognised type" {
            'content' | Set-Content -Path (Join-Path $TestDrive 'file.xyz')
            $Config = [PSCustomObject]@{
                metadata = $script:MenuConfig.metadata
                menu     = @( [PSCustomObject]@{ label = 'X'; type = 'unknown'; path = 'file.xyz' } )
            }
            $Result = Invoke-Prelude_MenuAction -Config $Config -EntryIndex 0 -WorkflowPath $TestDrive
            $Result.content | Should -BeLike "*unknown entry type*"
        }

    }

    Context "link entry" {

        It "returns a link result with the url" {
            $Config = [PSCustomObject]@{
                metadata = $script:MenuConfig.metadata
                menu     = @( [PSCustomObject]@{ label = 'Docs'; type = 'link'; url = 'https://example.com/docs' } )
            }
            $Result = Invoke-Prelude_MenuAction -Config $Config -EntryIndex 0 -WorkflowPath $TestDrive
            $Result.type | Should -Be 'link'
            $Result.url  | Should -Be 'https://example.com/docs'
        }

        It "does not include title or content in a link result" {
            $Config = [PSCustomObject]@{
                metadata = $script:MenuConfig.metadata
                menu     = @( [PSCustomObject]@{ label = 'Docs'; type = 'link'; url = 'https://example.com/docs' } )
            }
            $Result = Invoke-Prelude_MenuAction -Config $Config -EntryIndex 0 -WorkflowPath $TestDrive
            $Result.ContainsKey('content') | Should -Be $false
        }

    }

    Context "function entry" {

        It "returns output from a function entry" {
            function global:Test-Prelude_MenuFunction { "hello from function" }
            $Config = [PSCustomObject]@{
                metadata = $script:MenuConfig.metadata
                menu     = @( [PSCustomObject]@{ label = 'Status'; type = 'function'; function = 'Test-Prelude_MenuFunction' } )
            }
            $Result = Invoke-Prelude_MenuAction -Config $Config -EntryIndex 0 -WorkflowPath $TestDrive
            $Result.content | Should -BeLike '*hello from function*'
        }

        It "uses the label as title when title is omitted" {
            function global:Test-Prelude_MenuFunction { "output" }
            $Config = [PSCustomObject]@{
                metadata = $script:MenuConfig.metadata
                menu     = @( [PSCustomObject]@{ label = 'Status'; type = 'function'; function = 'Test-Prelude_MenuFunction' } )
            }
            $Result = Invoke-Prelude_MenuAction -Config $Config -EntryIndex 0 -WorkflowPath $TestDrive
            $Result.title | Should -Be 'Status'
        }

        It "returns an error result when the function is not found" {
            $Config = [PSCustomObject]@{
                metadata = $script:MenuConfig.metadata
                menu     = @( [PSCustomObject]@{ label = 'Status'; type = 'function'; function = 'Invoke-Nonexistent_Function' } )
            }
            $Result = Invoke-Prelude_MenuAction -Config $Config -EntryIndex 0 -WorkflowPath $TestDrive
            $Result.content | Should -BeLike '*not found*'
        }

    }

}


#-------------------------------------------------------------------------------------------------------------#
# Get-Prelude_FieldOptions
#-------------------------------------------------------------------------------------------------------------#

Describe "Get-Prelude_FieldOptions" {

    Context "file source type" {

        It "returns the array elements from a JSON array source file" {
            @'
["Option A", "Option B", "Option C"]
'@ | Set-Content -Path (Join-Path $TestDrive 'options.json')

            $FieldDef = [PSCustomObject]@{
                source = [PSCustomObject]@{
                    type = 'file'
                    path = (Join-Path $TestDrive 'options.json')
                }
            }

            $Result = Get-Prelude_FieldOptions -FieldDef $FieldDef

            $Result | Should -HaveCount 3
            $Result | Should -Contain 'Option A'
            $Result | Should -Contain 'Option B'
            $Result | Should -Contain 'Option C'
        }

    }

    Context "property source type" {

        It "returns the property values from each top-level key in the source file" {
            @'
{
  "Austin": {
    "activedirectoryou": {
      "0": "OU=Computers,OU=Austin,DC=corp,DC=com"
    }
  },
  "Denver": {
    "activedirectoryou": {
      "0": "OU=Computers,OU=Denver,DC=corp,DC=com"
    }
  }
}
'@ | Set-Content -Path (Join-Path $TestDrive 'sites.json')

            $FieldDef = [PSCustomObject]@{
                source = [PSCustomObject]@{
                    type     = 'property'
                    path     = (Join-Path $TestDrive 'sites.json')
                    property = 'activedirectoryou'
                }
            }

            $Result = Get-Prelude_FieldOptions -FieldDef $FieldDef

            $Result | Should -HaveCount 2
            $Result | Should -Contain 'OU=Computers,OU=Austin,DC=corp,DC=com'
            $Result | Should -Contain 'OU=Computers,OU=Denver,DC=corp,DC=com'
        }

    }

    Context "error handling" {

        It "returns an empty array when the source file does not exist" {
            $FieldDef = [PSCustomObject]@{
                source = [PSCustomObject]@{
                    type = 'file'
                    path = (Join-Path $TestDrive 'nonexistent.json')
                }
            }

            $Result = Get-Prelude_FieldOptions -FieldDef $FieldDef

            $Result | Should -HaveCount 0
        }

    }

}


#-------------------------------------------------------------------------------------------------------------#
# Invoke-Prelude_FieldEvent
#-------------------------------------------------------------------------------------------------------------#

Describe "Invoke-Prelude_FieldEvent" {

    Context "handler found" {

        It "calls the named handler and returns its patch" {
            function global:Test_ChangeHandler {
                return @{ DependentField = @{ enabled = $true; options = @('A', 'B') } }
            }

            $Result = Invoke-Prelude_FieldEvent -EventName 'Test_ChangeHandler' -FieldName 'Site' -Value 'Austin'

            $Result['DependentField'].enabled       | Should -Be $true
            $Result['DependentField'].options        | Should -HaveCount 2

            Remove-Item -Path Function:\Test_ChangeHandler -ErrorAction SilentlyContinue
        }

    }

    Context "handler not found" {

        It "returns an empty hashtable when no function with the given name is loaded" {
            $Result = Invoke-Prelude_FieldEvent -EventName 'NoSuchHandler' -FieldName 'Site' -Value 'Austin'

            $Result             | Should -BeOfType [hashtable]
            $Result.Count       | Should -Be 0
        }

    }

}


#-------------------------------------------------------------------------------------------------------------#
# Invoke-Prelude_FieldValidation
#-------------------------------------------------------------------------------------------------------------#

Describe "Invoke-Prelude_FieldValidation" {

    BeforeEach {
        $Global:Config_Form = $null
    }

    AfterEach {
        $Global:Config_Form = $null
    }

    Context "validation passes" {

        It "returns valid=true when all validation functions return true" {
            function global:Test_ValidatePass { return $true }

            $Global:Config_Form = [PSCustomObject]@{
                steps = @(
                    [PSCustomObject]@{
                        fields = @(
                            [PSCustomObject]@{
                                id         = 'Name'
                                type       = 'text'
                                label      = 'Name'
                                validation = [PSCustomObject]@{
                                    functions = @('Test_ValidatePass')
                                }
                            }
                        )
                    }
                )
            }

            $Result = Invoke-Prelude_FieldValidation -FieldName 'Name' -Value 'ValidValue'

            $Result.valid | Should -Be $true

            Remove-Item -Path Function:\Test_ValidatePass -ErrorAction SilentlyContinue
        }

    }

    Context "validation fails" {

        It "returns valid=false when a validation function returns false" {
            function global:Test_ValidateFail { return $false }

            $Global:Config_Form = [PSCustomObject]@{
                steps = @(
                    [PSCustomObject]@{
                        fields = @(
                            [PSCustomObject]@{
                                id         = 'Name'
                                type       = 'text'
                                label      = 'Name'
                                validation = [PSCustomObject]@{
                                    functions = @('Test_ValidateFail')
                                }
                            }
                        )
                    }
                )
            }

            $Result = Invoke-Prelude_FieldValidation -FieldName 'Name' -Value 'BadValue'

            $Result.valid | Should -Be $false

            Remove-Item -Path Function:\Test_ValidateFail -ErrorAction SilentlyContinue
        }

    }

    Context "field not found or no validation defined" {

        It "returns valid=true when the field is not in Config_Form" {
            $Global:Config_Form = [PSCustomObject]@{
                steps = @(
                    [PSCustomObject]@{
                        fields = @(
                            [PSCustomObject]@{ id = 'Other'; type = 'text'; label = 'Other' }
                        )
                    }
                )
            }

            $Result = Invoke-Prelude_FieldValidation -FieldName 'NonExistent' -Value 'SomeValue'

            $Result.valid | Should -Be $true
        }

    }

}
