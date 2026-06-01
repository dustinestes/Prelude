# Template workflow — system diagnostics
# Replace or extend with checks relevant to your deployment environment.

[Diagnostics.CodeAnalysis.SuppressMessageAttribute('PSAvoidUsingComputerNameHardcoded', '', Justification='Hardcoded public DNS is intentional for connectivity testing.')]
param()

"SYSTEM"
"-------"
"Hostname    : $([Environment]::MachineName)"
"OS          : $([System.Runtime.InteropServices.RuntimeInformation]::OSDescription)"
"PowerShell  : $($PSVersionTable.PSVersion)"
"Platform    : $(if ($IsWindows) { 'Windows' } elseif ($IsMacOS) { 'macOS' } else { 'Linux' })"
""

"WORKFLOW"
"--------"
"Path        : $WorkflowPath"
"Form        : $($Config_Form.title)"
""

"NETWORK"
"-------"
$PingResult = Test-Connection -ComputerName "8.8.8.8" -Count 1 -Quiet -ErrorAction SilentlyContinue

"Internet    : $(if ($PingResult) { 'reachable' } else { 'unreachable' })"
[System.Net.NetworkInformation.NetworkInterface]::GetAllNetworkInterfaces() | 
    Where-Object { $_.OperationalStatus -eq 'Up' } | 
    ForEach-Object {
        $props = $_.GetIPProperties()
        [PSCustomObject]@{
            Interface  = $_.Name
            Type       = $_.NetworkInterfaceType
            IPAddress  = ($props.UnicastAddresses.Address | Where-Object { $_.AddressFamily -eq 'InterNetwork' }) -join ', '
            Gateway    = ($props.GatewayAddresses.Address) -join ', '
            DNSServer  = ($props.DnsAddresses) -join ', '
        }
    } | Format-List
