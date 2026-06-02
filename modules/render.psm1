#-------------------------------------------------------------------------------------------------------------#
#    Prelude - Modules - Renderer
#-------------------------------------------------------------------------------------------------------------#

# Place Script scope variables here


#-------------------------------------------------------------------------------------------------------------#
# Helper Functions
#-------------------------------------------------------------------------------------------------------------#
#Region

    function Get-Prelude_BrandingConfig {
        <#
        .SYNOPSIS
        Extracts the branding configuration from the loaded workflow config.

        .DESCRIPTION
        Reads the optional branding node from a parsed workflow.json config object and returns a
        normalized hashtable suitable for serializing to /api/branding. All fields default to safe
        fallback values so the caller never needs to guard against null.

        .PARAMETER Config
        The parsed workflow config object (from workflow.json).

        .PARAMETER WorkflowPath
        Absolute path to the workflow directory. Used to resolve the logo path when set.

        .EXAMPLE
        Get-Prelude_BrandingConfig -Config $Config -WorkflowPath $WorkflowPath

        .INPUTS
        None

        .OUTPUTS
        Hashtable

        .NOTES
        None

        .LINK
        None
        #>

        [CmdletBinding()]
        [OutputType([hashtable])]
        Param(
            [Parameter(Mandatory=$true)]
            [PSCustomObject] $Config,
            [Parameter(Mandatory=$true)]
            [string] $WorkflowPath
        )

        begin {
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  Begin: [$(Split-Path $MyInvocation.MyCommand.ScriptBlock.File -Leaf)] $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "    - WorkflowPath: $WorkflowPath"
        }

        process {
            $Return = @{
                logo      = @{ dark = $false; light = $false }
                logo_path = @{ dark = $null;  light = $null  }
                theme     = 'system'
                colors    = @{
                    dark  = @{}
                    light = @{}
                }
            }

            if (-not $Config.PSObject.Properties['branding'] -or $null -eq $Config.branding) {
                return
            }

            $Branding = $Config.branding

            if ($Branding.PSObject.Properties['theme'] -and $Branding.theme) {
                $Return.theme = $Branding.theme
                Write-Verbose "    - Theme: $($Branding.theme)"
            }

            if ($Branding.PSObject.Properties['logo'] -and $null -ne $Branding.logo) {
                foreach ($ThemeKey in @('dark', 'light')) {
                    if ($Branding.logo.PSObject.Properties[$ThemeKey] -and
                        -not [string]::IsNullOrWhiteSpace($Branding.logo.$ThemeKey)) {
                        $ResolvedPath = Join-Path $WorkflowPath $Branding.logo.$ThemeKey
                        if (Test-Path $ResolvedPath) {
                            $Return.logo[$ThemeKey]      = $true
                            $Return.logo_path[$ThemeKey] = $ResolvedPath
                            Write-Verbose "    - Logo ($ThemeKey): $ResolvedPath"
                        }
                        else {
                            Write-Warning "          Warning: Branding logo ($ThemeKey) not found at '$ResolvedPath' — falling back to default mark"
                            Write-Verbose "    - Logo ($ThemeKey): not found — using default"
                        }
                    }
                }
            }

            if ($Branding.PSObject.Properties['colors'] -and $null -ne $Branding.colors) {
                foreach ($ThemeKey in @('dark', 'light')) {
                    if ($Branding.colors.PSObject.Properties[$ThemeKey] -and $null -ne $Branding.colors.$ThemeKey) {
                        $Slots = @{}
                        foreach ($Slot in @('primary', 'accent', 'background', 'text')) {
                            if ($Branding.colors.$ThemeKey.PSObject.Properties[$Slot] -and
                                -not [string]::IsNullOrWhiteSpace($Branding.colors.$ThemeKey.$Slot)) {
                                $Slots[$Slot] = $Branding.colors.$ThemeKey.$Slot
                            }
                        }
                        $Return.colors[$ThemeKey] = $Slots
                    }
                }
            }
        }

        end {
            Write-Verbose "    - Return: theme=$($Return.theme), logo.dark=$($Return.logo['dark']), logo.light=$($Return.logo['light'])"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  End: [$(Split-Path $MyInvocation.MyCommand.ScriptBlock.File -Leaf)] $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"

            Return $Return
        }
    }

    function Get-Prelude_FreePort {
        <#
        .SYNOPSIS
        Returns an available TCP port on the loopback interface.

        .DESCRIPTION
        Binds a TcpListener to port 0, reads the OS-assigned port number, then releases the listener.

        .EXAMPLE
        Get-Prelude_FreePort

        .INPUTS
        None

        .OUTPUTS
        Int32

        .NOTES
        None

        .LINK
        None
        #>

        [CmdletBinding()]
        [OutputType([int])]
        Param()

        begin {
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  Begin: [$(Split-Path $MyInvocation.MyCommand.ScriptBlock.File -Leaf)] $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
        }

        process {
            try {
                $Tcp = [System.Net.Sockets.TcpListener]::new([System.Net.IPAddress]::Loopback, 0)
                $Tcp.Start()
                $Return = $Tcp.LocalEndpoint.Port
                $Tcp.Stop()
            }
            catch {
                Write-Error "          Error: Failed to find a free TCP port"
                Write-Error "          $($PSItem.Exception.Message)"
                throw
            }
        }

        end {
            Write-Verbose "    - Return: $Return"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  End: [$(Split-Path $MyInvocation.MyCommand.ScriptBlock.File -Leaf)] $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"

            Return $Return
        }
    }

    function Build-Prelude_FormPayload {
        <#
        .SYNOPSIS
        Builds the JSON payload returned by GET /api/form.

        .DESCRIPTION
        Takes the parsed form definition, pre-loads all source files for select fields, and returns a
        combined object containing the enriched form definition and runtime status indicators. This is
        what the browser receives on load — no source loading is done client-side.

        .PARAMETER FormDef
        The parsed form definition object (from forms/*.json).

        .PARAMETER WorkflowPath
        Absolute path to the workflow directory. Used to resolve relative source file paths in field
        definitions. When omitted, source paths are used as-is (resolved against CWD).

        .PARAMETER StatusHooks
        Array of function names to call for status indicators, drawn from workflow.json → hooks.status.
        Each function is called in order; its return value is added to the status array. Functions that
        are not found are silently skipped.

        .EXAMPLE
        Build-Prelude_FormPayload -FormDef $Config_Form -WorkflowPath $WorkflowPath -StatusHooks $Config.hooks.status

        .INPUTS
        None

        .OUTPUTS
        Hashtable

        .NOTES
        None

        .LINK
        None
        #>

        [CmdletBinding()]
        [OutputType([hashtable])]
        Param(
            [Parameter(Mandatory=$true)]
            [PSCustomObject] $FormDef,
            [Parameter(Mandatory=$false)]
            [string] $WorkflowPath = "",
            [Parameter(Mandatory=$false)]
            [string[]] $StatusHooks = @(),
            [Parameter(Mandatory=$false)]
            [ValidateSet('full', 'minimal', 'message')]
            [string] $Layout = 'full'
        )

        begin {
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  Begin: [$(Split-Path $MyInvocation.MyCommand.ScriptBlock.File -Leaf)] $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "    - FormDef:     $($FormDef.title)"
            Write-Verbose "    - Layout:      $Layout"
            Write-Verbose "    - StatusHooks: $($StatusHooks.Count) hook(s)"
            Write-Verbose "    - WorkflowPath: $WorkflowPath"
        }

        process {
            # Enrich each step — resolve condition, then enrich each field's options
            $EnrichedSteps = @()

            foreach ($Step in $FormDef.steps) {
                # Resolve step condition — default to enabled/visible when no condition is defined
                $StepCondition = @{ enabled = $true; visible = $true }
                if ($Step.condition -and (Get-Command $Step.condition -ErrorAction SilentlyContinue)) {
                    $Result = & $Step.condition
                    if ($null -ne $Result.enabled) { $StepCondition.enabled = [bool]$Result.enabled }
                    if ($null -ne $Result.visible) { $StepCondition.visible = [bool]$Result.visible }
                }

                # Enrich each field in this step
                $EnrichedFields = @()
                foreach ($Src in $Step.fields) {
                    $Field = @{
                        id      = $Src.id
                        type    = $Src.type
                        label   = $Src.label
                        width   = if ($Src.width) { $Src.width } else { 'full' }
                        enabled = if ($null -ne $Src.PSObject.Properties['enabled']) { $Src.enabled } else { $true }
                    }
                    if ($Src.placeholder)           { $Field.placeholder = $Src.placeholder }
                    if ($Src.hint)                  { $Field.hint        = $Src.hint        }
                    if ($null -ne $Src.PSObject.Properties['default']) { $Field.default = $Src.default }
                    if ($Src.events)                { $Field.events      = $Src.events      }
                    if ($Src.validation)            { $Field.validation  = $Src.validation  }

                    # Load options for select and multiselect fields — from source file or inline static array
                    if ($Src.type -eq 'select' -or $Src.type -eq 'multiselect') {
                        if ($Src.source) {
                            $Field.options = Get-Prelude_FieldOptions -FieldDef $Src -WorkflowPath $WorkflowPath
                        } elseif ($null -ne $Src.PSObject.Properties['options']) {
                            $Field.options = @($Src.options)
                        }
                    }

                    $EnrichedFields += $Field
                }

                $EnrichedSteps += @{
                    id      = $Step.id
                    title   = $Step.title
                    enabled = $StepCondition.enabled
                    visible = $StepCondition.visible
                    fields  = $EnrichedFields
                }
            }

            Write-Verbose "    - Steps enriched: $($EnrichedSteps.Count)"

            # Build status indicators — call each function listed in workflow.json → hooks.status
            $Status = @()
            foreach ($FunctionName in $StatusHooks) {
                if (Get-Command $FunctionName -ErrorAction SilentlyContinue) {
                    Write-Verbose "    - Status hook: $FunctionName"
                    $Result = & $FunctionName
                    if ($null -ne $Result) { $Status += $Result }
                }
                else {
                    Write-Verbose "    - Status hook: $FunctionName — not found, skipped"
                }
            }

            $Return = @{
                layout = $Layout
                form   = @{
                    title       = $FormDef.title
                    description = $FormDef.description
                    steps       = $EnrichedSteps
                    buttons     = if ($FormDef.PSObject.Properties['buttons']) { $FormDef.buttons } else { $null }
                }
                status = $Status
            }
        }

        end {
            Write-Verbose "    - Return: layout=$Layout, steps=$($Return.form.steps.Count), status=$($Return.status.Count)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  End: [$(Split-Path $MyInvocation.MyCommand.ScriptBlock.File -Leaf)] $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"

            Return $Return
        }
    }

    function Build-Prelude_MenuPayload {
        <#
        .SYNOPSIS
        Builds the JSON payload returned by GET /api/menu.

        .DESCRIPTION
        Assembles the About data (framework version, workflow metadata, runtime info) and the
        author-defined menu entries from workflow.json → menu into a single hashtable. Entry titles
        default to the entry label when omitted. Returns a hashtable with 'about' and 'entries' keys.

        .PARAMETER Config
        The parsed workflow config object (from workflow.json).

        .PARAMETER PreludeVersion
        The running framework version string (e.g. "1.2.0").

        .PARAMETER WorkflowPath
        Absolute path to the workflow directory. Included in the runtime section of the About data.

        .EXAMPLE
        Build-Prelude_MenuPayload -Config $Config -PreludeVersion "1.0.0" -WorkflowPath $WorkflowPath

        .INPUTS
        None

        .OUTPUTS
        Hashtable

        .NOTES
        None

        .LINK
        None
        #>

        [CmdletBinding()]
        [OutputType([hashtable])]
        Param(
            [Parameter(Mandatory=$true)]
            [PSCustomObject] $Config,
            [Parameter(Mandatory=$true)]
            [string] $PreludeVersion,
            [Parameter(Mandatory=$true)]
            [string] $WorkflowPath
        )

        begin {
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  Begin: [$(Split-Path $MyInvocation.MyCommand.ScriptBlock.File -Leaf)] $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "    - WorkflowPath:    $WorkflowPath"
            Write-Verbose "    - PreludeVersion:  $PreludeVersion"
        }

        process {
            $MenuEntries = @()
            if ($Config.menu) {
                $MenuEntries = @($Config.menu | ForEach-Object {
                    $EntryTitle_Build = $_.label
                    if ($_.title) { $EntryTitle_Build = $_.title }
                    $EntryMap = @{
                        label = $_.label
                        type  = $_.type
                        title = $EntryTitle_Build
                    }
                    if ($_.type -eq 'link') { $EntryMap.url = $_.url }
                    $EntryMap
                })
            }

            $Return = @{
                about   = @{
                    framework_version = $PreludeVersion
                    workflow          = @{
                        name      = $Config.metadata.name
                        version   = $Config.metadata.version
                        publisher = $Config.metadata.publisher
                    }
                    runtime           = @{
                        workflow_path      = $WorkflowPath
                        powershell_version = $PSVersionTable.PSVersion.ToString()
                    }
                }
                entries = $MenuEntries
            }
        }

        end {
            Write-Verbose "    - Return: entries=$($Return.entries.Count)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  End: [$(Split-Path $MyInvocation.MyCommand.ScriptBlock.File -Leaf)] $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"

            Return $Return
        }
    }

    function Invoke-Prelude_MenuAction {
        <#
        .SYNOPSIS
        Executes a menu action and returns its output as a title/content hashtable.

        .DESCRIPTION
        Looks up the entry at the given index in workflow.json → menu, then either executes the
        script in the current PowerShell session (capturing all output streams) or reads the text
        file and returns its contents. Returns a hashtable with 'title' and 'content' keys. All
        error conditions (bad index, missing file, unknown type) return a descriptive message in
        the content field rather than throwing.

        .PARAMETER Config
        The parsed workflow config object (from workflow.json).

        .PARAMETER EntryIndex
        Zero-based index of the entry in workflow.json → menu.

        .PARAMETER WorkflowPath
        Absolute path to the workflow directory. Used to resolve the entry's relative path.

        .EXAMPLE
        Invoke-Prelude_MenuAction -Config $Config -EntryIndex 0 -WorkflowPath $WorkflowPath

        .INPUTS
        None

        .OUTPUTS
        Hashtable

        .NOTES
        None

        .LINK
        None
        #>

        [CmdletBinding()]
        [OutputType([hashtable])]
        Param(
            [Parameter(Mandatory=$true)]
            [PSCustomObject] $Config,
            [Parameter(Mandatory=$true)]
            [int] $EntryIndex,
            [Parameter(Mandatory=$true)]
            [string] $WorkflowPath
        )

        begin {
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  Begin: [$(Split-Path $MyInvocation.MyCommand.ScriptBlock.File -Leaf)] $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "    - EntryIndex:  $EntryIndex"
            Write-Verbose "    - WorkflowPath: $WorkflowPath"
        }

        process {
            $AllEntries = @()
            if ($Config.menu) { $AllEntries = @($Config.menu) }

            if ($EntryIndex -lt 0 -or $EntryIndex -ge $AllEntries.Count) {
                Write-Verbose "    - Error: invalid index $EntryIndex (total: $($AllEntries.Count))"
                $Return = @{ title = 'Error'; content = 'Invalid menu entry index.' }
            }
            else {
                $Entry      = $AllEntries[$EntryIndex]
                $EntryTitle = $Entry.label
                if ($Entry.title) { $EntryTitle = $Entry.title }
                Write-Verbose "    - Entry: '$EntryTitle' (type: $($Entry.type))"

                if ($Entry.type -eq "link") {
                    Write-Verbose "    - Action: open URL $($Entry.url)"
                    $Return = @{ type = 'link'; url = $Entry.url }
                }
                elseif ($Entry.type -eq "function") {
                    $FunctionName = $Entry.function
                    if (Get-Command $FunctionName -ErrorAction SilentlyContinue) {
                        Write-Verbose "    - Action: execute function $FunctionName"
                        try {
                            $Content = (& $FunctionName *>&1) | Out-String
                        }
                        catch {
                            $Content = "Error executing function: $($PSItem.Exception.Message)"
                        }
                    }
                    else {
                        Write-Verbose "    - Action: function $FunctionName not found"
                        $Content = "Error: function '$FunctionName' not found"
                    }
                    $Return = @{ title = $EntryTitle; content = $Content }
                }
                else {
                    $EntryPath = Join-Path $WorkflowPath $Entry.path

                    if (-not (Test-Path $EntryPath)) {
                        Write-Verbose "    - Action: file not found at $EntryPath"
                        $Content = "Error: file not found at path '$($Entry.path)'"
                    }
                    elseif ($Entry.type -eq "script") {
                        Write-Verbose "    - Action: execute script $EntryPath"
                        try {
                            $Content = (& $EntryPath *>&1) | Out-String
                        }
                        catch {
                            $Content = "Error executing script: $($PSItem.Exception.Message)"
                        }
                    }
                    elseif ($Entry.type -eq "text") {
                        Write-Verbose "    - Action: read file $EntryPath"
                        try {
                            $Content = Get-Content -Path $EntryPath -Raw -ErrorAction Stop
                        }
                        catch {
                            $Content = "Error reading file: $($PSItem.Exception.Message)"
                        }
                    }
                    else {
                        Write-Verbose "    - Action: unknown type '$($Entry.type)'"
                        $Content = "Error: unknown entry type '$($Entry.type)'"
                    }

                    $Return = @{ title = $EntryTitle; content = $Content }
                }
            }
        }

        end {
            Write-Verbose "    - Return: type=$($Return.type), title=$($Return.title)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  End: [$(Split-Path $MyInvocation.MyCommand.ScriptBlock.File -Leaf)] $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"

            Return $Return
        }
    }

    function Get-Prelude_FieldOptions {
        <#
        .SYNOPSIS
        Loads and returns the option list for a select field from its source definition.

        .PARAMETER FieldDef
        The field definition object from the form definition.

        .PARAMETER WorkflowPath
        Absolute path to the workflow directory. Relative source paths are resolved against this base.
        When omitted, source paths are used as-is.

        .EXAMPLE
        Get-Prelude_FieldOptions -FieldDef $FieldDef -WorkflowPath $WorkflowPath

        .INPUTS
        None

        .OUTPUTS
        Array of strings

        .NOTES
        None

        .LINK
        None
        #>

        [CmdletBinding()]
        [OutputType([System.Object[]])]
        Param(
            [Parameter(Mandatory=$true)]
            [PSCustomObject] $FieldDef,
            [Parameter(Mandatory=$false)]
            [string] $WorkflowPath = ""
        )

        begin {
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  Begin: [$(Split-Path $MyInvocation.MyCommand.ScriptBlock.File -Leaf)] $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "    - FieldDef.id:          $($FieldDef.id)"
            Write-Verbose "    - FieldDef.source.type: $($FieldDef.source.type)"
            Write-Verbose "    - WorkflowPath:         $WorkflowPath"
        }

        process {
            $Return = @()

            try {
                # Resolve source path relative to the workflow directory when not absolute
                $SourcePath = $FieldDef.source.path
                if ($WorkflowPath -and -not [IO.Path]::IsPathRooted($SourcePath)) {
                    $Relative   = $SourcePath -replace '\\', '/' -replace '^\./', ''
                    $SourcePath = Join-Path $WorkflowPath $Relative
                }

                Write-Verbose "    - Source path: $SourcePath"

                switch ($FieldDef.source.type) {
                    { $_ -ieq "file" } {
                        $Content = Get-Content -Path $SourcePath -Raw -ErrorAction Stop | ConvertFrom-Json -ErrorAction Stop
                        if ($Content.GetType().BaseType.FullName -eq 'System.Array') {
                            $Return = $Content | ForEach-Object { "$_" }
                        }
                        else {
                            $Return = $Content.psobject.Properties.Name
                        }
                    }
                    { $_ -ieq "property" } {
                        $Content   = Get-Content -Path $SourcePath -Raw -ErrorAction Stop | ConvertFrom-Json -ErrorAction Stop
                        $PropName  = $FieldDef.source.property
                        $Return    = $Content.psobject.Properties.Value.$PropName |
                                     ForEach-Object { $_.psobject.Properties.Value } |
                                     Where-Object   { $_ -ne "" } |
                                     Select-Object  -Unique |
                                     ForEach-Object { "$_" }
                    }
                    Default {
                        $Return = @()
                    }
                }
            }
            catch {
                Write-Warning "          Warning: Failed to load options for field — $($PSItem.Exception.Message)"
                $Return = @()
            }
        }

        end {
            Write-Verbose "    - Return: $($Return.Count) option(s)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  End: [$(Split-Path $MyInvocation.MyCommand.ScriptBlock.File -Leaf)] $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"

            Return $Return
        }
    }

    function Invoke-Prelude_FieldEvent {
        <#
        .SYNOPSIS
        Handles a field change event and returns field update instructions for the browser.

        .DESCRIPTION
        Called when the browser POSTs to /api/event. Looks up the named handler function and calls it
        with the triggering field name and value as positional arguments. The handler is expected to
        return a hashtable of field update patches (options, enabled state, value) keyed by field id.
        Handler functions may be framework-provided (event.psm1) or workflow-specific (e.g. template.psm1).

        .PARAMETER EventName
        The name of the handler function to call (matches the 'change' value in the form field's events
        definition). If no function with this name is loaded, a warning is emitted and an empty patch is returned.

        .PARAMETER FieldName
        The id of the field that triggered the event. Passed as the first positional argument to the handler.

        .PARAMETER Value
        The current value of the triggering field. Passed as the second positional argument to the handler.

        .EXAMPLE
        Invoke-Prelude_FieldEvent -EventName "AutomateSiteData" -FieldName "Site" -Value "Cleveland"

        .INPUTS
        None

        .OUTPUTS
        Hashtable

        .NOTES
        None

        .LINK
        None
        #>

        [CmdletBinding()]
        [OutputType([hashtable])]
        Param(
            [Parameter(Mandatory=$true)]
            [string] $EventName,
            [Parameter(Mandatory=$true)]
            [string] $FieldName,
            [Parameter(Mandatory=$true)]
            [string] $Value
        )

        begin {
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  Begin: [$(Split-Path $MyInvocation.MyCommand.ScriptBlock.File -Leaf)] $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "    - EventName: $EventName"
            Write-Verbose "    - FieldName: $FieldName"
            Write-Verbose "    - Value:     $Value"
        }

        process {
            $Return = @{}

            try {
                if (Get-Command $EventName -ErrorAction SilentlyContinue) {
                    Write-Verbose "    - Handler: $EventName found, invoking"
                    $Result = & $EventName $FieldName $Value
                    if ($null -ne $Result) { $Return = $Result }
                }
                else {
                    Write-Warning "          Warning: No handler found for event '$EventName'"
                }
            }
            catch {
                Write-Warning "          Warning: Event '$EventName' failed — $($PSItem.Exception.Message)"
            }
        }

        end {
            Write-Verbose "    - Return: $($Return.Count) field update(s)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  End: [$(Split-Path $MyInvocation.MyCommand.ScriptBlock.File -Leaf)] $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"

            Return $Return
        }
    }

    function Send-Prelude_HttpResponse {
        [CmdletBinding()]
        Param(
            [Parameter(Mandatory=$true)]
            $Response,
            [Parameter(Mandatory=$true)]
            [string] $Body,
            [string] $ContentType = "application/json; charset=utf-8",
            [int]    $StatusCode  = 200
        )

        begin {
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  Begin: [$(Split-Path $MyInvocation.MyCommand.ScriptBlock.File -Leaf)] $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "    - StatusCode:  $StatusCode"
            Write-Verbose "    - ContentType: $ContentType"
        }

        process {
            try {
                $Bytes = [System.Text.Encoding]::UTF8.GetBytes($Body)
                $Response.StatusCode      = $StatusCode
                $Response.ContentType     = $ContentType
                $Response.ContentLength64 = $Bytes.Length
                $Response.OutputStream.Write($Bytes, 0, $Bytes.Length)
            }
            finally {
                $Response.Close()
            }
        }

        end {
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  End: [$(Split-Path $MyInvocation.MyCommand.ScriptBlock.File -Leaf)] $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
        }
    }

    function Invoke-Prelude_FieldValidation {
        <#
        .SYNOPSIS
        Runs domain validation functions for a field and returns whether the value is valid.

        .DESCRIPTION
        Reads the field's validation.functions list from the loaded form definition, calls each
        PowerShell function with the submitted value as the first argument, and returns false on the
        first failure. Functions must return a boolean.

        .PARAMETER FieldName
        The field key from the form definition (e.g. "ComputerName").

        .PARAMETER Value
        The value to validate.

        .EXAMPLE
        Invoke-Prelude_FieldValidation -FieldName "ComputerName" -Value "WKS-CORP-0042"

        .INPUTS
        None

        .OUTPUTS
        Hashtable with a 'valid' boolean key.

        .NOTES
        None

        .LINK
        None
        #>

        [CmdletBinding()]
        [OutputType([hashtable])]
        Param(
            [Parameter(Mandatory=$true)]
            [string] $FieldName,
            [Parameter(Mandatory=$true)]
            [string] $Value
        )

        begin {
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  Begin: [$(Split-Path $MyInvocation.MyCommand.ScriptBlock.File -Leaf)] $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "    - FieldName: $FieldName"
            Write-Verbose "    - Value:     $Value"
        }

        process {
            $Return = @{ valid = $true }

            $Field = $null
            foreach ($Step in $Config_Form.steps) {
                $Match = $Step.fields | Where-Object { $_.id -eq $FieldName }
                if ($Match) { $Field = $Match; break }
            }
            if (-not $Field -or
                -not $Field.PSObject.Properties['validation'] -or
                -not $Field.validation.PSObject.Properties['functions']) {
                return
            }

            foreach ($FunctionName in $Field.validation.functions) {
                try {
                    if (-not (Get-Command $FunctionName -ErrorAction SilentlyContinue)) {
                        Write-Warning "          Warning: Validation function '$FunctionName' not found — skipping"
                        continue
                    }
                    $Result = & $FunctionName $Value
                    if (-not $Result) {
                        $Return = @{ valid = $false }
                        break
                    }
                }
                catch {
                    Write-Warning "          Warning: Validation function '$FunctionName' failed — $($PSItem.Exception.Message)"
                    $Return = @{ valid = $false }
                    break
                }
            }
        }

        end {
            Write-Verbose "    - Return: valid=$($Return.valid)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  End: [$(Split-Path $MyInvocation.MyCommand.ScriptBlock.File -Leaf)] $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"

            Return $Return
        }
    }

    function Send-Prelude_FileResponse {
        [CmdletBinding()]
        Param(
            [Parameter(Mandatory=$true)]
            $Response,
            [Parameter(Mandatory=$true)]
            [string] $FilePath,
            [string] $ContentType = "text/plain"
        )

        begin {
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  Begin: [$(Split-Path $MyInvocation.MyCommand.ScriptBlock.File -Leaf)] $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "    - FilePath:    $FilePath"
            Write-Verbose "    - ContentType: $ContentType"
        }

        process {
            try {
                if (Test-Path $FilePath) {
                    $Bytes = [System.IO.File]::ReadAllBytes($FilePath)
                    $Response.StatusCode      = 200
                    $Response.ContentType     = $ContentType
                    $Response.ContentLength64 = $Bytes.Length
                    $Response.OutputStream.Write($Bytes, 0, $Bytes.Length)
                }
                else {
                    $Response.StatusCode = 404
                }
            }
            finally {
                $Response.Close()
            }
        }

        end {
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  End: [$(Split-Path $MyInvocation.MyCommand.ScriptBlock.File -Leaf)] $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
        }
    }

#EndRegion Helper Functions


#-------------------------------------------------------------------------------------------------------------#
# Main Functions
#-------------------------------------------------------------------------------------------------------------#
#Region

    function Show-Prelude_Renderer {
        <#
        .SYNOPSIS
        Launches the Prelude configuration UI and blocks until the user submits or cancels.

        .DESCRIPTION
        Starts a System.Net.HttpListener on a random localhost port, serves the UI assets from the ui/
        directory, and launches Chromium in --app mode pointed at the listener. Handles /api/form,
        /api/event, /api/validate, /api/submit, /api/cancel, /api/menu, and /api/menu/action endpoints.
        On submit, stores field values in the global $Prelude_SubmittedValues hashtable and sets
        $Return_ButtonChoice. On cancel, exits with code 1001.

        .PARAMETER FormPath
        Path to the form definition JSON file (e.g. .\forms.json).

        .PARAMETER ChromiumPath
        Path to the Chromium executable. Defaults to the path in workflow.json.

        .EXAMPLE
        Show-Prelude_Renderer -FormPath $Path_Form -Config $Config

        .INPUTS
        None

        .OUTPUTS
        String: "OK" or "Cancel"

        .NOTES
        None

        .LINK
        modules/render.psm1

        .LINK
        ui/index.html
        #>

        [CmdletBinding()]
        [OutputType([string])]
        Param(
            [Parameter(Mandatory=$true)]
            [string] $FormPath,
            [Parameter(Mandatory=$true)]
            [PSCustomObject] $Config,
            [string] $ChromiumPath = "",
            [string] $PreludeVersion = "0.0.0"
        )

        begin {
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  Begin: [$(Split-Path $MyInvocation.MyCommand.ScriptBlock.File -Leaf)] $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "    - FormPath:      $FormPath"
            Write-Verbose "    - PreludeVersion: $PreludeVersion"
        }

        process {
            try {
                # Resolve Chromium path — strip .exe on non-Windows so the same config works cross-platform
                if (-not $ChromiumPath) {
                    $ChromiumPath = $Config.renderer.chromium
                }
                if ($IsLinux -or $IsMacOS) {
                    $ChromiumPath = $ChromiumPath -replace '\.exe$', '' -replace '\\', '/'
                }

                # Load form definition
                Write-Verbose "      - Load Form Definition: $FormPath"
                $Config_Form  = Get-Content -Path $FormPath -Raw -ErrorAction Stop | ConvertFrom-Json -ErrorAction Stop
                $WorkflowPath = Split-Path $FormPath -Parent
                New-Variable -Name "Config_Form" -Value $Config_Form -Scope Global -Force

                # Build enriched form payload (loads source files for all select fields)
                Write-Verbose "      - Build Form Payload"
                $Layout          = if ($Config.renderer.layout) { $Config.renderer.layout } else { 'full' }
                $FormPayload     = Build-Prelude_FormPayload -FormDef $Config_Form -WorkflowPath $WorkflowPath -StatusHooks $Config.hooks.status -Layout $Layout
                $FormPayloadJson = $FormPayload | ConvertTo-Json -Depth 10 -Compress

                # Build menu config (About data + author-defined entries)
                Write-Verbose "      - Build Menu Config"
                $MenuConfig     = Build-Prelude_MenuPayload -Config $Config -PreludeVersion $PreludeVersion -WorkflowPath $WorkflowPath
                $MenuConfigJson = $MenuConfig | ConvertTo-Json -Depth 5 -Compress

                # Build branding config (logo, theme, color overrides)
                Write-Verbose "      - Build Branding Config"
                $BrandingConfig     = Get-Prelude_BrandingConfig -Config $Config -WorkflowPath $WorkflowPath
                $BrandingConfigJson = @{
                    logo   = $BrandingConfig.logo
                    theme  = $BrandingConfig.theme
                    colors = $BrandingConfig.colors
                } | ConvertTo-Json -Depth 5 -Compress

                Write-Prelude_Log "Renderer: form loaded — '$($Config_Form.title)'"

                # Find free port and start listener
                $Port = Get-Prelude_FreePort
                Write-Verbose "      - Start Listener: http://localhost:$Port/"

                $Listener = [System.Net.HttpListener]::new()
                $Listener.Prefixes.Add("http://localhost:$Port/")

                try {
                    $Listener.Start()
                    Write-Prelude_Log "Renderer: listening on port $Port"
                }
                catch {
                    Write-Error "          Error: Failed to start HTTP listener"
                    Write-Error "          $($PSItem.Exception.Message)"
                    throw
                }

                # UI assets live at the framework root — always <modules_dir>/../ui/
                $UI_Path = Join-Path (Split-Path $PSScriptRoot -Parent) "ui"

                # Pre-inject theme class into index.html for forced themes so the correct
                # CSS variables apply before the first pixel is painted (eliminates FOUC).
                $IndexHtml = Get-Content -Path (Join-Path $UI_Path "index.html") -Raw
                if ($BrandingConfig.theme -eq 'dark' -or $BrandingConfig.theme -eq 'light') {
                    $IndexHtml = $IndexHtml -replace '<html ', "<html class=`"theme-$($BrandingConfig.theme)`" "
                }

                # Inject preload hints for configured logo images so the browser fetches them
                # in parallel with the initial page resources rather than waiting for the
                # /api/branding round trip (eliminates the sequential fetch delay).
                $LogoPreloads = ''
                if ($BrandingConfig.logo['dark'])  { $LogoPreloads += "`n<link rel=`"preload`" as=`"image`" href=`"/branding/logo/dark`">" }
                if ($BrandingConfig.logo['light']) { $LogoPreloads += "`n<link rel=`"preload`" as=`"image`" href=`"/branding/logo/light`">" }
                if ($LogoPreloads) {
                    $IndexHtml = $IndexHtml -replace '</head>', "$LogoPreloads`n</head>"
                }

                # Launch browser
                $BrowserProcess = $null

                if (-not [string]::IsNullOrWhiteSpace($ChromiumPath) -and (Test-Path $ChromiumPath)) {
                    Write-Verbose "      - Launch Chromium: $ChromiumPath"
                    $Width  = if ($Config.renderer.window.width)  { $Config.renderer.window.width  } else { 800 }
                    $Height = if ($Config.renderer.window.height) { $Config.renderer.window.height } else { 600 }
                    $ChromiumArgs = @(
                        "--app=http://localhost:$Port/"
                        "--window-size=$Width,$Height"
                        "--no-first-run"
                        "--disable-extensions"
                        "--disable-sync"
                        "--disable-default-apps"
                        "--disable-features=TranslateUI"
                        "--disable-infobars"
                        "--disable-background-networking"
                        # "--disable-blink-features=AutomationControlled"
                    )
                    if ($IsLinux) { $ChromiumArgs += "--ozone-platform=x11" }
                    $StderrSink = if ($IsWindows) { 'NUL' } else { '/dev/null' }
                    try {
                        $BrowserProcess = Start-Process -FilePath $ChromiumPath -ArgumentList $ChromiumArgs -PassThru -RedirectStandardError $StderrSink -ErrorAction Stop
                        Write-Verbose "          PID: $($BrowserProcess.Id)"
                    }
                    catch {
                        Write-Error "          Error: Failed to launch Chromium"
                        Write-Error "          $($PSItem.Exception.Message)"
                        $Listener.Stop()
                        throw
                    }
                }
                elseif ($IsLinux -or $IsMacOS) {
                    $OpenCmd = if ($IsLinux) { "xdg-open" } else { "open" }
                    Write-Verbose "      - Open System Browser: $OpenCmd http://localhost:$Port/"
                    Start-Process -FilePath $OpenCmd -ArgumentList "http://localhost:$Port/"
                    # xdg-open/open exit immediately after handing off to the browser.
                    # Leave $BrowserProcess null so the exit-detection loop is skipped.
                }
                else {
                    Write-Warning "          Warning: Chromium not found at '$ChromiumPath'. Navigate to http://localhost:$Port/ manually."
                }

                # Request processing loop
                Write-Verbose "      - Listening for requests"

                $ButtonChoice   = $null
                $SubmittedData  = $null

                while ($Listener.IsListening -and $null -eq $ButtonChoice) {

                    # Non-blocking async wait so browser-exit is detectable between requests
                    $ContextTask = $Listener.GetContextAsync()
                    while (-not $ContextTask.IsCompleted) {
                        if ($null -ne $BrowserProcess -and $BrowserProcess.HasExited) {
                            Write-Verbose "          Browser closed without submitting"
                            $ButtonChoice = "Cancel"
                            break
                        }
                        Start-Sleep -Milliseconds 250
                    }
                    if ($null -ne $ButtonChoice) { break }

                    $Context  = $ContextTask.Result
                    $Request  = $Context.Request
                    $Response = $Context.Response

                    $Method = $Request.HttpMethod
                    $Path   = $Request.Url.AbsolutePath

                    Write-Verbose "          $Method $Path"

                    try {
                        switch -Regex ($Path) {

                            "^/$" {
                                Send-Prelude_HttpResponse -Response $Response -Body $IndexHtml -ContentType "text/html; charset=utf-8"
                            }

                            "^/favicon\.svg$" {
                                Send-Prelude_FileResponse -Response $Response -FilePath (Join-Path $UI_Path "favicon.svg") -ContentType "image/svg+xml"
                            }

                            "^/prelude\.css$" {
                                Send-Prelude_FileResponse -Response $Response -FilePath (Join-Path $UI_Path "prelude.css") -ContentType "text/css; charset=utf-8"
                            }

                            "^/prelude\.js$" {
                                Send-Prelude_FileResponse -Response $Response -FilePath (Join-Path $UI_Path "prelude.js") -ContentType "application/javascript; charset=utf-8"
                            }

                            "^/api/form$" {
                                Send-Prelude_HttpResponse -Response $Response -Body $FormPayloadJson
                            }

                            "^/api/event$" {
                                if ($Method -eq "POST") {
                                    $Reader    = [System.IO.StreamReader]::new($Request.InputStream, [System.Text.Encoding]::UTF8)
                                    $EventBody = $Reader.ReadToEnd() | ConvertFrom-Json
                                    $Updates   = Invoke-Prelude_FieldEvent -EventName $EventBody.event -FieldName $EventBody.field -Value $EventBody.value
                                    Send-Prelude_HttpResponse -Response $Response -Body ($Updates | ConvertTo-Json -Depth 5 -Compress)
                                }
                                else {
                                    $Response.StatusCode = 405
                                    $Response.Close()
                                }
                            }

                            "^/api/validate$" {
                                if ($Method -eq "POST") {
                                    $Reader        = [System.IO.StreamReader]::new($Request.InputStream, [System.Text.Encoding]::UTF8)
                                    $ValidateBody  = $Reader.ReadToEnd() | ConvertFrom-Json
                                    $ValidateResult = Invoke-Prelude_FieldValidation -FieldName $ValidateBody.field -Value $ValidateBody.value
                                    Send-Prelude_HttpResponse -Response $Response -Body ($ValidateResult | ConvertTo-Json -Compress)
                                }
                                else {
                                    $Response.StatusCode = 405
                                    $Response.Close()
                                }
                            }

                            "^/api/submit$" {
                                if ($Method -eq "POST") {
                                    $Reader        = [System.IO.StreamReader]::new($Request.InputStream, [System.Text.Encoding]::UTF8)
                                    $SubmittedData = $Reader.ReadToEnd() | ConvertFrom-Json
                                    $ButtonChoice  = "OK"
                                    Send-Prelude_HttpResponse -Response $Response -Body '{"status":"ok"}'
                                }
                                else {
                                    $Response.StatusCode = 405
                                    $Response.Close()
                                }
                            }

                            "^/api/cancel$" {
                                if ($Method -eq "POST") {
                                    $ButtonChoice = "Cancel"
                                    Send-Prelude_HttpResponse -Response $Response -Body '{"status":"ok"}'
                                }
                                else {
                                    $Response.StatusCode = 405
                                    $Response.Close()
                                }
                            }

                            "^/api/menu$" {
                                if ($Method -eq "GET") {
                                    Send-Prelude_HttpResponse -Response $Response -Body $MenuConfigJson
                                }
                                else {
                                    $Response.StatusCode = 405
                                    $Response.Close()
                                }
                            }

                            "^/api/branding$" {
                                if ($Method -eq "GET") {
                                    Send-Prelude_HttpResponse -Response $Response -Body $BrandingConfigJson
                                }
                                else {
                                    $Response.StatusCode = 405
                                    $Response.Close()
                                }
                            }

                            "^/branding/logo/(dark|light)$" {
                                $LogoTheme = $Path -replace '^/branding/logo/', ''
                                if ($BrandingConfig.logo[$LogoTheme] -and $null -ne $BrandingConfig.logo_path[$LogoTheme]) {
                                    Send-Prelude_FileResponse -Response $Response -FilePath $BrandingConfig.logo_path[$LogoTheme] -ContentType "image/png"
                                }
                                else {
                                    $Response.StatusCode = 404
                                    $Response.Close()
                                }
                            }

                            "^/api/menu/action$" {
                                if ($Method -eq "POST") {
                                    $Reader       = [System.IO.StreamReader]::new($Request.InputStream, [System.Text.Encoding]::UTF8)
                                    $ActionBody   = $Reader.ReadToEnd() | ConvertFrom-Json
                                    $ActionResult = Invoke-Prelude_MenuAction -Config $Config -EntryIndex ([int]$ActionBody.index) -WorkflowPath $WorkflowPath
                                    Send-Prelude_HttpResponse -Response $Response -Body ($ActionResult | ConvertTo-Json -Compress)
                                }
                                else {
                                    $Response.StatusCode = 405
                                    $Response.Close()
                                }
                            }

                            Default {
                                $Response.StatusCode = 404
                                $Response.Close()
                            }
                        }
                    }
                    catch {
                        Write-Warning "          Warning: Error handling request $Method $Path — $($PSItem.Exception.Message)"
                        try { $Response.StatusCode = 500; $Response.Close() } catch { Write-Verbose "          Unable to send error response — $($PSItem.Exception.Message)" }
                    }
                }

                # Stop listener
                $Listener.Stop()
                Write-Verbose "      - Listener stopped"
                Write-Prelude_Log "Renderer: $ButtonChoice"

                # Close browser if still open
                if ($BrowserProcess -and -not $BrowserProcess.HasExited) {
                    $BrowserProcess.CloseMainWindow() | Out-Null
                    Start-Sleep -Milliseconds 500
                    if (-not $BrowserProcess.HasExited) { $BrowserProcess.Kill() }
                }

                # Store submitted values in global hashtable for workflow module access
                $ValueTable = @{}
                if ($SubmittedData) {
                    foreach ($Prop in $SubmittedData.PSObject.Properties) {
                        $ValueTable[$Prop.Name] = $Prop.Value
                    }
                }
                New-Variable -Name "Prelude_SubmittedValues" -Value $ValueTable -Scope Global -Force

                # Set button choice global (read by prelude.ps1 after return)
                New-Variable -Name "Return_ButtonChoice" -Value $ButtonChoice -Scope Global -Force

                $Return = $ButtonChoice
            }
            catch {
                Write-Error "          Error: Renderer failed unexpectedly"
                Write-Error "          $($PSItem.Exception.Message)"
                throw
            }
        }

        end {
            Write-Verbose "    - Return: $Return"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  End: [$(Split-Path $MyInvocation.MyCommand.ScriptBlock.File -Leaf)] $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"

            Return $Return
        }
    }

#EndRegion Main Functions
