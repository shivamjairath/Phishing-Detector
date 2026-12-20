$ErrorActionPreference = "Stop"

# Run the Phishing Detector Flask app on Windows (PowerShell).
# Requires: uv (https://github.com/astral-sh/uv)

$ProjectDir = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $ProjectDir

$PyVersion = if ($env:PY_VERSION) { $env:PY_VERSION } else { "3.12" }
$VenvDir   = if ($env:VENV_DIR)   { $env:VENV_DIR }   else { ".venv312" }
$VenvPy    = Join-Path $VenvDir "Scripts\python.exe"

if (-not (Get-Command uv -ErrorAction SilentlyContinue)) {
  Write-Host "Error: 'uv' is not installed. Install it first, then re-run." -ForegroundColor Red
  Write-Host "See: https://github.com/astral-sh/uv"
  exit 1
}

Write-Host "==> Ensuring Python $PyVersion is available via uv"
uv python install $PyVersion | Out-Null

if (-not (Test-Path $VenvDir)) {
  Write-Host "==> Creating virtual environment at $VenvDir"
  uv venv --python $PyVersion $VenvDir | Out-Null
}

Write-Host "==> Installing dependencies from requirements.txt"
uv pip install -r requirements.txt --python $VenvPy

Write-Host "==> Starting app on http://localhost:5001"
& $VenvPy app.py

