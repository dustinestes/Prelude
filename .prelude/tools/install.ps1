$Requirements = Import-PowerShellDataFile (Join-Path $PSScriptRoot 'requirements.psd1')

foreach ($Module in $Requirements.Modules) {
    Install-Module -Name $Module.Name -MinimumVersion $Module.MinimumVersion -Scope CurrentUser -Force
}
