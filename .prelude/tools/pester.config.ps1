$RepoRoot  = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$OutputDir = Join-Path $RepoRoot '.temp'

$null = New-Item -ItemType Directory -Force -Path $OutputDir

$cfg = New-PesterConfiguration
$cfg.Run.Path          = Join-Path $RepoRoot 'tests'
$cfg.Output.Verbosity  = 'Detailed'
$cfg.TestResult.Enabled      = $true
$cfg.TestResult.OutputPath   = Join-Path $OutputDir 'pester-results.xml'
$cfg.TestResult.OutputFormat = 'NUnitXml'

return $cfg
