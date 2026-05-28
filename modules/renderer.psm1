#-------------------------------------------------------------------------------------------------------------#
#    Prelude - Modules - Renderer
#-------------------------------------------------------------------------------------------------------------#
#
#    Module Name:  Prelude_Renderer
#    Description:  Module for serving the configuration UI via a local HTTP server and browser.
#    Version:      1.0.0
#    Author:       Dustin Estes
#    Created:      2026-05-26
#    Owner:        Dustin Estes | All rights reserved
#
#-------------------------------------------------------------------------------------------------------------#


#-------------------------------------------------------------------------------------------------------------#
# Helper Functions
#-------------------------------------------------------------------------------------------------------------#
#Region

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
        Param()

        begin {
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  Begin: $($MyInvocation.MyCommand)"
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
                Exit 1500
            }
        }

        end {
            Write-Verbose ""
            Write-Verbose "    Return: $($Return)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  End: $($MyInvocation.MyCommand)"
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

        .EXAMPLE
        Build-Prelude_FormPayload -FormDef $Config_Form -WorkflowPath $WorkflowPath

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
        Param(
            [Parameter(Mandatory=$true)]
            [PSCustomObject] $FormDef,
            [Parameter(Mandatory=$false)]
            [string] $WorkflowPath = ""
        )

        begin {
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  Begin: $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
        }

        process {
            # Deep-clone the form fields so we can add options without mutating the original
            $EnrichedFields = @{}

            foreach ($FieldName in $FormDef.fields.psobject.Properties.Name) {
                $Src = $FormDef.fields.$FieldName
                $Field = @{
                    type    = $Src.type
                    label   = $Src.label
                    enabled = if ($null -ne $Src.PSObject.Properties['enabled']) { $Src.enabled } else { $true }
                }
                if ($Src.placeholder) { $Field.placeholder = $Src.placeholder }
                if ($Src.hint)        { $Field.hint         = $Src.hint        }
                if ($null -ne $Src.default) { $Field.default = $Src.default   }
                if ($Src.events)      { $Field.events       = $Src.events      }
                if ($Src.validation)  { $Field.validation   = $Src.validation  }

                # Load options for select fields — from source file or inline static array
                if ($Src.type -eq 'select') {
                    if ($Src.source) {
                        $Field.options = Get-Prelude_FieldOptions -FieldDef $Src -WorkflowPath $WorkflowPath
                    } elseif ($null -ne $Src.PSObject.Properties['options']) {
                        $Field.options = @($Src.options)
                    }
                }

                $EnrichedFields[$FieldName] = $Field
            }

            # Build status indicators — delegated to workflow module if defined
            if (Get-Command 'Get-Prelude_StatusIndicators' -ErrorAction SilentlyContinue) {
                $Status = Get-Prelude_StatusIndicators
            }
            else {
                $Status = @()
            }

            $Return = @{
                form   = @{
                    title       = $FormDef.title
                    description = $FormDef.description
                    sequence    = $FormDef.sequence
                    currentStep = $FormDef.currentStep
                    fields      = $EnrichedFields
                    layout      = $FormDef.layout
                }
                status = $Status
            }
        }

        end {
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  End: $($MyInvocation.MyCommand)"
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
        Get-Prelude_FieldOptions -FieldDef $FormDef.fields.Site -WorkflowPath $WorkflowPath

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
        Param(
            [Parameter(Mandatory=$true)]
            [PSCustomObject] $FieldDef,
            [Parameter(Mandatory=$false)]
            [string] $WorkflowPath = ""
        )

        begin {
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  Begin: $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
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
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  End: $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"

            Return ,$Return
        }
    }

    function Invoke-Prelude_FieldEvent {
        <#
        .SYNOPSIS
        Handles a field change event and returns field update instructions for the browser.

        .DESCRIPTION
        Called when the browser POSTs to /api/event. Runs the named event handler and returns a hashtable
        of field updates: options to replace, enabled state to change, and/or values to set.

        .PARAMETER EventName
        The name of the event to handle (matches the 'change' value in the form field's events definition).

        .PARAMETER FieldName
        The name of the field that triggered the event.

        .PARAMETER Value
        The current value of the triggering field.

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
            Write-Verbose "  Begin: $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
        }

        process {
            $Return = @{}

            try {
                switch ($EventName) {
                    "AutomateSiteData" {
                        # Load site.json and find the selected site entry
                        $SiteDef  = $Config_Form.fields.Site
                        $Content  = Get-Content -Path $SiteDef.source.path -Raw -ErrorAction Stop | ConvertFrom-Json -ErrorAction Stop
                        $SiteData = $Content.$Value

                        if ($SiteData) {
                            # ActiveDirectoryOU: replace options and enable
                            $OUOptions = @($SiteData.activedirectoryou.psobject.Properties.Value | Where-Object { $_ -ne "" })
                            $Return["ActiveDirectoryOU"] = @{
                                options = $OUOptions
                                enabled = $true
                            }

                            # TimeZone: replace options and enable
                            $TZOptions = @($SiteData.timezone.psobject.Properties.Value | Where-Object { $_ -ne "" })
                            $Return["TimeZone"] = @{
                                options = $TZOptions
                                enabled = $true
                            }
                        }
                        else {
                            # No matching site — disable and clear dependent fields
                            $Return["ActiveDirectoryOU"] = @{ options = @(); enabled = $false }
                            $Return["TimeZone"]          = @{ options = @(); enabled = $false }
                        }
                    }
                    Default {
                        Write-Warning "          Warning: No handler defined for event '$EventName'"
                    }
                }
            }
            catch {
                Write-Warning "          Warning: Event '$EventName' failed — $($PSItem.Exception.Message)"
            }
        }

        end {
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  End: $($MyInvocation.MyCommand)"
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
        Param(
            [Parameter(Mandatory=$true)]
            [string] $FieldName,
            [Parameter(Mandatory=$true)]
            [string] $Value
        )

        begin {
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  Begin: $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
        }

        process {
            $Return = @{ valid = $true }

            $Field = $Config_Form.fields.$FieldName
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
            Write-Verbose ""
            Write-Verbose "    Return: valid=$($Return.valid)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  End: $($MyInvocation.MyCommand)"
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
        /api/event, /api/validate, /api/submit, and /api/cancel endpoints. On submit, stores field
        values in the global $Prelude_SubmittedValues hashtable and sets $Return_ButtonChoice. On
        cancel, exits with code 1001.

        .PARAMETER FormPath
        Path to the form definition JSON file (e.g. .\forms.json).

        .PARAMETER ChromiumPath
        Path to the Chromium executable. Defaults to the path in config.json.

        .EXAMPLE
        Show-Prelude_Renderer -FormPath $Path_Form -Config $Config

        .INPUTS
        None

        .OUTPUTS
        String: "OK" or "Cancel"

        .NOTES
        None

        .LINK
        modules/renderer.psm1

        .LINK
        ui/index.html
        #>

        [CmdletBinding()]
        Param(
            [Parameter(Mandatory=$true)]
            [string] $FormPath,
            [Parameter(Mandatory=$true)]
            [PSCustomObject] $Config,
            [string] $ChromiumPath = ""
        )

        begin {
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  Begin: $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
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
                $FormPayload     = Build-Prelude_FormPayload -FormDef $Config_Form -WorkflowPath $WorkflowPath
                $FormPayloadJson = $FormPayload | ConvertTo-Json -Depth 10 -Compress

                # Find free port and start listener
                $Port = Get-Prelude_FreePort
                Write-Verbose "      - Start Listener: http://localhost:$Port/"

                $Listener = [System.Net.HttpListener]::new()
                $Listener.Prefixes.Add("http://localhost:$Port/")

                try {
                    $Listener.Start()
                }
                catch {
                    Write-Error "          Error: Failed to start HTTP listener"
                    Write-Error "          $($PSItem.Exception.Message)"
                    Exit 1501
                }

                # Resolve UI directory relative to the script root (handles both .\ and ./ prefixes)
                $UI_Path = $Config.script.folders.ui
                if (-not [IO.Path]::IsPathRooted($UI_Path)) {
                    $UI_Relative = $UI_Path -replace '^\.[\\/]', ''
                    $UI_Path     = Join-Path (Split-Path $PSScriptRoot -Parent) $UI_Relative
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
                        # "--disable-blink-features=AutomationControlled"
                    )
                    try {
                        $BrowserProcess = Start-Process -FilePath $ChromiumPath -ArgumentList $ChromiumArgs -PassThru -ErrorAction Stop
                        Write-Verbose "          PID: $($BrowserProcess.Id)"
                    }
                    catch {
                        Write-Error "          Error: Failed to launch Chromium"
                        Write-Error "          $($PSItem.Exception.Message)"
                        $Listener.Stop()
                        Exit 1502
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
                                Send-Prelude_FileResponse -Response $Response -FilePath (Join-Path $UI_Path "index.html") -ContentType "text/html; charset=utf-8"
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

                            Default {
                                $Response.StatusCode = 404
                                $Response.Close()
                            }
                        }
                    }
                    catch {
                        Write-Warning "          Warning: Error handling request $Method $Path — $($PSItem.Exception.Message)"
                        try { $Response.StatusCode = 500; $Response.Close() } catch {}
                    }
                }

                # Stop listener
                $Listener.Stop()
                Write-Verbose "      - Listener stopped"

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

                if ($ButtonChoice -eq "Cancel") {
                    Exit 1001
                }

                $Return = $ButtonChoice
            }
            catch {
                Write-Error "          Error: Renderer failed unexpectedly"
                Write-Error "          $($PSItem.Exception.Message)"
                Exit 1505
            }
        }

        end {
            Write-Verbose ""
            Write-Verbose "    Return: $($Return)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"
            Write-Verbose "  End: $($MyInvocation.MyCommand)"
            Write-Verbose "--------------------------------------------------------------------------------------------------"

            Return $Return
        }
    }

#EndRegion Main Functions
