@echo off
setlocal enabledelayedexpansion
title FullStrength Recovery Suite - Easy Launcher

:: Resolve project root directory
set "PROJECT_ROOT=%~dp0"
cd /d "%PROJECT_ROOT%"

:: Locate Python Virtual Environment
if exist "%PROJECT_ROOT%recovery_backend\venv\Scripts\python.exe" (
    set "PY_EXE=%PROJECT_ROOT%recovery_backend\venv\Scripts\python.exe"
    set "UVICORN_EXE=%PROJECT_ROOT%recovery_backend\venv\Scripts\uvicorn.exe"
    set "PYTEST_EXE=%PROJECT_ROOT%recovery_backend\venv\Scripts\pytest.exe"
) else (
    set "PY_EXE=python"
    set "UVICORN_EXE=uvicorn"
    set "PYTEST_EXE=pytest"
)

:: Get command argument (convert to lowercase)
set "COMMAND=%~1"

if "%COMMAND%"=="" goto MENU
if /i "%COMMAND%"=="menu" goto MENU
if /i "%COMMAND%"=="help" goto HELP

:: Backend shortcuts
if /i "%COMMAND%"=="backend" goto RUN_BACKEND
if /i "%COMMAND%"=="b" goto RUN_BACKEND
if /i "%COMMAND%"=="server" goto RUN_BACKEND

:: Frontend shortcuts
if /i "%COMMAND%"=="frontend" goto RUN_FRONTEND
if /i "%COMMAND%"=="f" goto RUN_FRONTEND
if /i "%COMMAND%"=="mobile" goto RUN_FRONTEND
if /i "%COMMAND%"=="app" goto RUN_FRONTEND

:: Test shortcuts
if /i "%COMMAND%"=="test" goto RUN_TESTS
if /i "%COMMAND%"=="t" goto RUN_TESTS
if /i "%COMMAND%"=="tests" goto RUN_TESTS

:: Train shortcuts
if /i "%COMMAND%"=="train" goto RUN_TRAIN
if /i "%COMMAND%"=="tr" goto RUN_TRAIN

:: Evaluate shortcuts
if /i "%COMMAND%"=="evaluate" goto RUN_EVALUATE
if /i "%COMMAND%"=="eval" goto RUN_EVALUATE
if /i "%COMMAND%"=="e" goto RUN_EVALUATE

:: Export shortcuts
if /i "%COMMAND%"=="export" goto RUN_EXPORT
if /i "%COMMAND%"=="ex" goto RUN_EXPORT
if /i "%COMMAND%"=="x" goto RUN_EXPORT

echo [ERROR] Unknown command: '%COMMAND%'
echo.
goto HELP

:MENU
cls
echo =====================================================================
echo           FULLSTRENGTH RECOVERY SUITE - EASY COMMAND LAUNCHER        
echo =====================================================================
echo.
echo   [1] Start Backend Server         (FastAPI on http://127.0.0.1:8000)
echo   [2] Start Mobile Frontend        (Flutter App on Phone / Chrome)
echo   [3] Run Automated Tests          (pytest Unit Testing Suite)
echo   [4] Train Fatigue AI Model       (Train on WESAD Medical Dataset)
echo   [5] Evaluate Model Accuracy      (Generate 4 High-Res PNG Charts)
echo   [6] Export Model to ONNX Mobile  (Compress PyTorch to 2.5 MB ONNX)
echo   [7] Show Help and Command List
echo   [8] Exit
echo.
echo =====================================================================
set /p "CHOICE=Enter your choice (1-8): "

if "%CHOICE%"=="1" goto RUN_BACKEND
if "%CHOICE%"=="2" goto RUN_FRONTEND
if "%CHOICE%"=="3" goto RUN_TESTS
if "%CHOICE%"=="4" goto RUN_TRAIN
if "%CHOICE%"=="5" goto RUN_EVALUATE
if "%CHOICE%"=="6" goto RUN_EXPORT
if "%CHOICE%"=="7" goto HELP
if "%CHOICE%"=="8" goto EXIT
goto MENU

:RUN_BACKEND
echo.
echo =====================================================================
echo   STARTING FASTAPI BACKEND SERVER ON http://127.0.0.1:8000
echo =====================================================================
echo Swagger UI Docs: http://127.0.0.1:8000/docs
echo Press Ctrl+C to stop the server.
echo.
:: Automatically forward port 8000 to connected USB Android devices
adb reverse tcp:8000 tcp:8000 >nul 2>&1
"%UVICORN_EXE%" recovery_backend.main:app --reload --host 0.0.0.0 --port 8000
goto END

:RUN_FRONTEND
echo.
echo =====================================================================
echo   STARTING FLUTTER MOBILE FRONTEND APP
echo =====================================================================
:: Automatically forward port 8000 to connected USB Android devices
adb reverse tcp:8000 tcp:8000 >nul 2>&1
cd /d "%PROJECT_ROOT%recovery_mobile"
call flutter pub get
echo Starting Flutter application...
call flutter run
cd /d "%PROJECT_ROOT%"
goto END

:RUN_TESTS
echo.
echo =====================================================================
echo   RUNNING AUTOMATED UNIT TESTS WITH PYTEST
echo =====================================================================
"%PYTEST_EXE%" recovery_backend\tests\ -v
goto END

:RUN_TRAIN
echo.
echo =====================================================================
echo   TRAINING FATIGUE AI MODEL ON WESAD MEDICAL DATASET
echo =====================================================================
set "TRAIN_ARGS="
for /f "tokens=1,* delims= " %%a in ("%*") do set "TRAIN_ARGS=%%b"
if "%TRAIN_ARGS%"=="" (
    echo Using default WESAD directory: C:\Users\user\Downloads\WESAD\WESAD
    "%PY_EXE%" recovery_backend\train_fatigue_model.py --data-dir "C:\Users\user\Downloads\WESAD\WESAD"
) else (
    echo Custom training arguments: %TRAIN_ARGS%
    "%PY_EXE%" recovery_backend\train_fatigue_model.py %TRAIN_ARGS%
)
goto END

:RUN_EVALUATE
echo.
echo =====================================================================
echo   RUNNING ACCURACY EVALUATION AND GENERATING 4 CHARTS
echo =====================================================================
"%PY_EXE%" evaluate_model_accuracy.py
goto END

:RUN_EXPORT
echo.
echo =====================================================================
echo   EXPORTING COMPRESSED 2.5 MB ONNX MODEL FOR MOBILE
echo =====================================================================
"%PY_EXE%" export_onnx.py
goto END

:HELP
echo =====================================================================
echo           FULLSTRENGTH EASY COMMAND REFERENCE GUIDE                  
echo =====================================================================
echo.
echo You can run any command directly from your terminal or command prompt:
echo.
echo   run backend   (or: run b)   -- Start the FastAPI backend (port 8000)
echo   run frontend  (or: run f)   -- Start the Flutter mobile application
echo   run test      (or: run t)   -- Run all automated unit tests
echo   run train     (or: run tr)  -- Train the AI model on WESAD dataset
echo   run evaluate  (or: run ev)  -- Run 5-fold evaluation and plot charts
echo   run export    (or: run ex)  -- Export model to tiny 2.5 MB ONNX file
echo   run menu                    -- Show the interactive menu
echo.
echo You can also pass custom arguments to train:
echo   run train --data-dir "C:\path\to\your\WESAD" --modality bvp
echo.
echo =====================================================================
goto END

:EXIT
echo Exiting launcher. Have a great session!
exit /b 0

:END
if "%COMMAND%"=="" pause
exit /b 0
