# EDGE-3 Virtual Environment Setup Script (Windows PowerShell)
$ErrorActionPreference = "Stop"

Write-Host "=== EDGE-3 Virtual Environment Setup ===" -ForegroundColor Cyan

# 1. Check Python availability
$pythonCmd = $null
foreach ($candidate in @("py -3.12", "py -3.11", "py -3.10", "python")) {
    try {
        $parts = $candidate -split " "
        if ($parts.Length -eq 2) {
            $out = & $parts[0] $parts[1] --version 2>&1
        } else {
            $out = & $parts[0] --version 2>&1
        }
        if ($LASTEXITCODE -eq 0 -and $out -match "Python (\d+)\.(\d+)\.(\d+)") {
            $maj = [int]$Matches[1]
            $min = [int]$Matches[2]
            if ($maj -eq 3 -and $min -ge 10 -and $min -le 12) {
                $pythonCmd = $candidate
                Write-Host "Found compatible $out (via '$candidate')" -ForegroundColor Green
                break
            } else {
                Write-Host "Skipping incompatible $out (requires Python 3.10 - 3.12)" -ForegroundColor Yellow
            }
        }
    } catch {
        # Candidate not found; continue checking
    }
}

if (-not $pythonCmd) {
    Write-Host "ERROR: No compatible Python (3.10 - 3.12) was found." -ForegroundColor Red
    Write-Host "Install Python 3.11 or 3.12 from https://www.python.org/downloads/ (enable 'Add python.exe to PATH'), then re-run this script."
    exit 1
}

# 2. Create .venv if absent (never delete an existing .venv automatically)
if (Test-Path ".venv") {
    Write-Host "Existing .venv detected; reusing it." -ForegroundColor Yellow
} else {
    Write-Host "Creating .venv..." -ForegroundColor Cyan
    $parts = $pythonCmd -split " "
    if ($parts.Length -eq 2) {
        & $parts[0] $parts[1] -m venv .venv
    } else {
        & $parts[0] -m venv .venv
    }
    if ($LASTEXITCODE -ne 0) {
        Write-Host "ERROR: Failed to create .venv." -ForegroundColor Red
        exit 1
    }
}

$venvPython = Join-Path ".venv" "Scripts\python.exe"
if (-not (Test-Path $venvPython)) {
    Write-Host "ERROR: $venvPython not found. Check your existing .venv or remove it manually and retry." -ForegroundColor Red
    exit 1
}

# 3. Upgrade pip and install requirements
Write-Host "Upgrading pip..." -ForegroundColor Cyan
& $venvPython -m pip install --upgrade pip
if ($LASTEXITCODE -ne 0) {
    Write-Host "ERROR: pip upgrade failed." -ForegroundColor Red
    exit 1
}

Write-Host "Installing requirements.txt..." -ForegroundColor Cyan
& $venvPython -m pip install -r requirements.txt
if ($LASTEXITCODE -ne 0) {
    Write-Host "ERROR: Failed to install dependencies from requirements.txt." -ForegroundColor Red
    exit 1
}

# 4. Verify imports and versions
Write-Host "Verifying installed packages..." -ForegroundColor Cyan
& $venvPython -c "import numpy, serial, matplotlib, torch, jupyter, ipykernel; print('numpy:', numpy.__version__); print('pyserial:', serial.__version__); print('matplotlib:', matplotlib.__version__); print('torch:', torch.__version__)"
if ($LASTEXITCODE -ne 0) {
    Write-Host "ERROR: Package import verification failed." -ForegroundColor Red
    exit 1
}

# 5. Register Jupyter kernel
Write-Host "Registering Jupyter kernel 'EDGE-3-Python'..." -ForegroundColor Cyan
& $venvPython -m ipykernel install --user --name EDGE-3-Python --display-name "EDGE-3-Python"
if ($LASTEXITCODE -ne 0) {
    Write-Host "ERROR: Failed to register Jupyter kernel." -ForegroundColor Red
    exit 1
}

Write-Host ""
Write-Host "Setup complete!" -ForegroundColor Green
Write-Host "To activate in PowerShell: .venv\Scripts\Activate.ps1"
Write-Host "To activate in CMD:        .venv\Scripts\activate.bat"
Write-Host "Then open edge_ai_assignment3_4\doorbell_gesture.ipynb and select kernel 'EDGE-3-Python'."
