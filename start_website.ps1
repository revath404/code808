# One-step Windows setup, test, and launch script for CS06 Safe Link Analyzer
$ErrorActionPreference = "Stop"

$ProjectRoot = Split-Path -Parent $MyInvocation.MyCommand.Path
Set-Location $ProjectRoot

function Find-Python {
    foreach ($cmd in @("py", "python", "python3")) {
        $found = Get-Command $cmd -ErrorAction SilentlyContinue
        if ($found -and $found.Source -notlike "*\WindowsApps\*") {
            return $cmd
        }
    }
    $candidates = Get-ChildItem -Path "$env:LOCALAPPDATA\Programs\Python\Python*\python.exe", "C:\Python*\python.exe" -ErrorAction SilentlyContinue
    if ($candidates) {
        return $candidates[0].FullName
    }
    return $null
}

$PythonExe = Find-Python
if (-not $PythonExe) {
    Write-Host "Python not found. Installing Python 3.12 via winget..." -ForegroundColor Yellow
    winget install --id Python.Python.3.12 -e --source winget --accept-package-agreements --accept-source-agreements
    $PythonExe = Find-Python
    if (-not $PythonExe) {
        Write-Error "Python was installed but not yet on PATH. Close and reopen PowerShell, then run .\start_website.ps1 again."
    }
}

Write-Host "Using Python: $PythonExe" -ForegroundColor Cyan

if (-not (Test-Path ".venv\Scripts\python.exe")) {
    Write-Host "Creating virtual environment (.venv)..." -ForegroundColor Cyan
    & $PythonExe -m venv .venv
}

$VenvPython = Join-Path $ProjectRoot ".venv\Scripts\python.exe"

Write-Host "Installing website dependencies..." -ForegroundColor Cyan
& $VenvPython -m pip install -r website\requirements.txt

Write-Host "Running unit tests..." -ForegroundColor Cyan
& $VenvPython -m unittest discover -s website\tests -v

Write-Host "Starting CS06 Safe Link Analyzer at http://127.0.0.1:5000 ..." -ForegroundColor Green
& $VenvPython website\app.py
