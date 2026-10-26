@echo off
set "PROJECT_ROOT=%~dp0"
cd /d "%PROJECT_ROOT%"
if exist "%PROJECT_ROOT%recovery_backend\venv\Scripts\python.exe" (
    set "PY_EXE=%PROJECT_ROOT%recovery_backend\venv\Scripts\python.exe"
) else (
    set "PY_EXE=python"
)

echo.
echo =====================================================================
echo   TRAINING FATIGUE AI MODEL ON WESAD MEDICAL DATASET
echo =====================================================================
if "%*"=="" (
    echo Using default WESAD directory: C:\Users\user\Downloads\WESAD\WESAD
    "%PY_EXE%" recovery_backend\train_fatigue_model.py --data-dir "C:\Users\user\Downloads\WESAD\WESAD"
) else (
    echo Custom arguments: %*
    "%PY_EXE%" recovery_backend\train_fatigue_model.py %*
)
