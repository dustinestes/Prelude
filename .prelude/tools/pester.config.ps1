$RepoRoot = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent

$cfg = New-PesterConfiguration
$cfg.Run.Path          = Join-Path $RepoRoot 'tests'
$cfg.Output.Verbosity  = 'Detailed'
$cfg.TestResult.Enabled      = $true
$cfg.TestResult.OutputPath   = Join-Path $RepoRoot 'pester-results.xml'
$cfg.TestResult.OutputFormat = 'NUnitXml'

return $cfg
