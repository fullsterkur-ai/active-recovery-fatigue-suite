# FullStrength Recovery Suite - PowerShell Easy Command Runner
param (
    [Parameter(Position = 0)]
    [string]$Command = "menu",

    [Parameter(ValueFromRemainingArguments = $true)]
    [string[]]$ExtraArgs
)

$ProjectRoot = $PSScriptRoot
Set-Location -Path $ProjectRoot

# Locate Python Virtual Environment
$VenvPython = Join-Path $ProjectRoot "recovery_backend\venv\Scripts\python.exe"
$VenvUvicorn = Join-Path $ProjectRoot "recovery_backend\venv\Scripts\uvicorn.exe"
$VenvPytest = Join-Path $ProjectRoot "recovery_backend\venv\Scripts\pytest.exe"

if (Test-Path $VenvPython) {
    $PythonExe = $VenvPython
    $UvicornExe = $VenvUvicorn
    $PytestExe = $VenvPytest
} else {
    $PythonExe = "python"
    $UvicornExe = "uvicorn"
    $PytestExe = "pytest"
}

function Show-Header {
    param([string]$Title)
    Write-Host ""
    Write-Host ("=" * 72) -ForegroundColor Cyan
    Write-Host "   $Title" -ForegroundColor Yellow -NoNewline
    Write-Host " [FullStrength AI Suite]" -ForegroundColor DarkGray
    Write-Host ("=" * 72) -ForegroundColor Cyan
    Write-Host ""
}

function Show-Menu {
    Clear-Host
    Write-Host "========================================================================" -ForegroundColor Cyan
    Write-Host "        FULLSTRENGTH RECOVERY SUITE - EASY COMMAND LAUNCHER             " -ForegroundColor Green
    Write-Host "========================================================================" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "  [1] Start Backend Server         (FastAPI on http://127.0.0.1:8000)  [Shortcut: b]" -ForegroundColor White
    Write-Host "  [2] Start Mobile Frontend        (Flutter App on Phone / Chrome)     [Shortcut: f]" -ForegroundColor White
    Write-Host "  [3] Run Automated Tests          (pytest Unit Testing Suite)         [Shortcut: t]" -ForegroundColor White
    Write-Host "  [4] Train Fatigue AI Model       (Train on WESAD Medical Dataset)    [Shortcut: tr]" -ForegroundColor White
    Write-Host "  [5] Evaluate Model Accuracy      (Generate 4 High-Res PNG Charts)    [Shortcut: ev]" -ForegroundColor White
    Write-Host "  [6] Export Model to ONNX Mobile  (Compress PyTorch to 2.5 MB ONNX)   [Shortcut: ex]" -ForegroundColor White
    Write-Host "  [7] Show Help and Command List" -ForegroundColor White
    Write-Host "  [8] Exit" -ForegroundColor White
    Write-Host ""
    Write-Host "========================================================================" -ForegroundColor Cyan
    $choice = Read-Host "Enter your choice (1-8)"
    switch ($choice) {
        "1" { Start-Backend }
        "2" { Start-Frontend }
        "3" { Run-Tests }
        "4" { Run-Train }
        "5" { Run-Evaluate }
        "6" { Run-Export }
        "7" { Show-Help }
        "8" { exit 0 }
        default { Write-Host "Invalid choice." -ForegroundColor Red; Start-Sleep -Seconds 1; Show-Menu }
    }
}

function Start-Backend {
    Show-Header "STARTING FASTAPI BACKEND SERVER (PORT 8000)"
    Write-Host "Swagger UI Documentation: http://127.0.0.1:8000/docs" -ForegroundColor Green
    Write-Host "Health Check:             http://127.0.0.1:8000/health" -ForegroundColor Green
    Write-Host "Press Ctrl+C to stop the server." -ForegroundColor Yellow
    Write-Host ""
    # Forward port 8000 over USB for connected Android devices
    try { adb reverse tcp:8000 tcp:8000 2>$null } catch {}
    & $UvicornExe recovery_backend.main:app --reload --host 0.0.0.0 --port 8000
}

function Start-Frontend {
    Show-Header "STARTING FLUTTER MOBILE FRONTEND APP"
    $MobileDir = Join-Path $ProjectRoot "recovery_mobile"
    Push-Location $MobileDir
    # Forward port 8000 over USB for connected Android devices
    try { adb reverse tcp:8000 tcp:8000 2>$null } catch {}
    Write-Host "Fetching Flutter packages (flutter pub get)..." -ForegroundColor Cyan
    flutter pub get
    Write-Host "Launching Flutter app..." -ForegroundColor Green
    flutter run
    Pop-Location
}

function Run-Tests {
    Show-Header "RUNNING AUTOMATED UNIT TESTS WITH PYTEST"
    $TestDir = Join-Path $ProjectRoot "recovery_backend\tests\"
    & $PytestExe $TestDir -v
}

function Run-Train {
    Show-Header "TRAINING FATIGUE AI MODEL ON WESAD DATASET"
    $TrainScript = Join-Path $ProjectRoot "recovery_backend\train_fatigue_model.py"
    $DefaultData = "C:\Users\user\Downloads\WESAD\WESAD"
    
    if ($ExtraArgs -and $ExtraArgs.Count -gt 0) {
        if ($ExtraArgs.Count -eq 1 -and -not ($ExtraArgs[0].StartsWith("-"))) {
            Write-Host "Running with custom data directory: $($ExtraArgs[0])" -ForegroundColor Cyan
            & $PythonExe $TrainScript --data-dir $ExtraArgs[0]
        } else {
            Write-Host "Running with custom arguments: $ExtraArgs" -ForegroundColor Cyan
            & $PythonExe $TrainScript $ExtraArgs
        }
    } else {
        Write-Host "Using default WESAD data directory: $DefaultData" -ForegroundColor Cyan
        & $PythonExe $TrainScript --data-dir $DefaultData
    }
}

function Run-Evaluate {
    Show-Header "RUNNING ACCURACY EVALUATION AND GENERATING 4 CHARTS"
    $EvalScript = Join-Path $ProjectRoot "evaluate_model_accuracy.py"
    & $PythonExe $EvalScript
}

function Run-Export {
    Show-Header "EXPORTING COMPRESSED 2.5 MB ONNX MODEL FOR MOBILE"
    $ExportScript = Join-Path $ProjectRoot "export_onnx.py"
    & $PythonExe $ExportScript
}

function Show-Help {
    Show-Header "EASY COMMAND REFERENCE GUIDE"
    Write-Host "Shortcuts for PowerShell (super easy to type!):" -ForegroundColor Yellow
    Write-Host "  .\run b    or  .\run backend    - Start the FastAPI backend on port 8000" -ForegroundColor Cyan
    Write-Host "  .\run f    or  .\run frontend   - Start the Flutter mobile app" -ForegroundColor Cyan
    Write-Host "  .\run t    or  .\run test       - Run all unit tests with pytest" -ForegroundColor Cyan
    Write-Host "  .\run tr   or  .\run train      - Train the model on WESAD dataset" -ForegroundColor Cyan
    Write-Host "  .\run ev   or  .\run evaluate   - Run accuracy test and plot 4 charts" -ForegroundColor Cyan
    Write-Host "  .\run ex   or  .\run export     - Export model to 2.5 MB ONNX format" -ForegroundColor Cyan
    Write-Host "  .\run      or  .\run menu       - Open the interactive menu" -ForegroundColor Cyan
    Write-Host ""
    Write-Host "Even Easier Dedicated Scripts:" -ForegroundColor Yellow
    Write-Host "  .\backend   - Instantly starts backend" -ForegroundColor Green
    Write-Host "  .\frontend  - Instantly starts mobile app" -ForegroundColor Green
    Write-Host "  .\test      - Instantly runs tests" -ForegroundColor Green
    Write-Host "  .\train     - Instantly trains model" -ForegroundColor Green
    Write-Host ""
    Write-Host "Custom Training Examples:" -ForegroundColor White
    Write-Host "  .\run tr --data-dir `"C:\path\to\WESAD`" --modality bvp" -ForegroundColor Gray
    Write-Host "  .\run tr --window-sec 45.0 --step-sec 15.0 --cv-splits 5" -ForegroundColor Gray
    Write-Host ""
}

# Command Dispatcher with Short Aliases
switch ($Command.ToLower()) {
    "backend"   { Start-Backend }
    "b"         { Start-Backend }
    "server"    { Start-Backend }
    "frontend"  { Start-Frontend }
    "f"         { Start-Frontend }
    "mobile"    { Start-Frontend }
    "app"       { Start-Frontend }
    "test"      { Run-Tests }
    "t"         { Run-Tests }
    "tests"     { Run-Tests }
    "train"     { Run-Train }
    "tr"        { Run-Train }
    "evaluate"  { Run-Evaluate }
    "eval"      { Run-Evaluate }
    "ev"        { Run-Evaluate }
    "e"         { Run-Evaluate }
    "export"    { Run-Export }
    "ex"        { Run-Export }
    "x"         { Run-Export }
    "help"      { Show-Help }
    "menu"      { Show-Menu }
    default     {
        Write-Host "[ERROR] Unknown command: '$Command'" -ForegroundColor Red
        Show-Help
    }
}
