$RepoRoot  = Split-Path (Split-Path $PSScriptRoot -Parent) -Parent
$OutputDir = Join-Path $RepoRoot '.temp'

$null = New-Item -ItemType Directory -Force -Path $OutputDir

$cfg = New-PesterConfiguration
$cfg.Run.Path          = Join-Path $RepoRoot '.prelude' 'tests'
$cfg.Run.PassThru      = [bool]$env:CI
$cfg.Output.Verbosity  = 'Detailed'
$cfg.TestResult.Enabled      = $true
$cfg.TestResult.OutputPath   = Join-Path $OutputDir 'pester-results.xml'
$cfg.TestResult.OutputFormat = 'NUnitXml'
$cfg.CodeCoverage.Enabled               = $true
$cfg.CodeCoverage.Path                  = Join-Path $RepoRoot 'modules'
$cfg.CodeCoverage.OutputFormat          = 'JaCoCo'
$cfg.CodeCoverage.OutputPath            = Join-Path $OutputDir 'coverage.xml'
$cfg.CodeCoverage.CoveragePercentTarget = 60

return $cfg
