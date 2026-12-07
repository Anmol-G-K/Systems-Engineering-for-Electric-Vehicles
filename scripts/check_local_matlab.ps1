param(
  [switch]$Run
)

$ErrorActionPreference = "Stop"
$root = Split-Path -Parent $PSScriptRoot
Set-Location $root

$model = Join-Path $root "twin\SyrosEV_HighFidelity.slx"
if (-not (Test-Path $model)) {
  Write-Host "ERROR: model not found at $model" -ForegroundColor Red
  exit 2
}

$matlab = $null
$command = Get-Command matlab.exe -ErrorAction SilentlyContinue
if ($command) {
  $matlab = $command.Source
}

if (-not $matlab) {
  $roots = @(
    (Join-Path $env:ProgramFiles "MATLAB"),
    (Join-Path ${env:ProgramFiles(x86)} "MATLAB"),
    (Join-Path $env:LOCALAPPDATA "Programs\MATLAB")
  )
  foreach ($rootDir in $roots) {
    if (-not (Test-Path $rootDir)) { continue }
    $versions = Get-ChildItem -Path $rootDir -Directory -Filter "R20*" -ErrorAction SilentlyContinue |
      Sort-Object Name -Descending
    foreach ($version in $versions) {
      $candidate = Join-Path $version.FullName "bin\matlab.exe"
      if (Test-Path $candidate) {
        $matlab = $candidate
        break
      }
    }
    if ($matlab) { break }
  }
}

if (-not $matlab) {
  Write-Host ""
  Write-Host "MATLAB was not found on PATH or in the usual Windows install locations." -ForegroundColor Yellow
  Write-Host "Install or activate MATLAB with a MathWorks licence, then run this script again."
  Write-Host "Download: https://www.mathworks.com/downloads/"
  Write-Host "No browser page can inspect your local MATLAB installation directly." -ForegroundColor DarkGray
  exit 1
}

Write-Host ""
Write-Host "MATLAB found: $matlab" -ForegroundColor Green
Write-Host "Checking required products (Simulink, Simscape)..." -ForegroundColor DarkGray
$productCheck = "v=ver; n=string({v.Name}); req={'Simulink','Simscape'}; missing=req(~ismember(req,n)); if isempty(missing); disp('PRODUCTS_OK'); else; fprintf('MISSING:%s\n',strjoin(missing,',')); end"
$productOutput = & $matlab -batch $productCheck 2>&1
$productOutput | ForEach-Object { Write-Host "  $_" }

$suggested = "& `"$matlab`" -batch `"run('scripts/live_simulink_test.m')`""
Write-Host ""
Write-Host "Suggested command from the repository root:" -ForegroundColor Cyan
Write-Host "  $suggested"
Write-Host ""
Write-Host "This runs the 2 s constant-speed model smoke test and writes live-results/." -ForegroundColor DarkGray

if ($Run) {
  Write-Host ""
  Write-Host "Running the actual model..." -ForegroundColor Cyan
  & $matlab -batch "run('scripts/live_simulink_test.m')"
  exit $LASTEXITCODE
}

Write-Host "Re-run with -Run to execute the model:" -ForegroundColor DarkGray
Write-Host "  powershell -ExecutionPolicy Bypass -File scripts/check_local_matlab.ps1 -Run"
