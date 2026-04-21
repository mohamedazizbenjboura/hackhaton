@echo off
setlocal
echo ============================================================
echo   AUTONOMOUS CYBER BATTLE - TRAINING CHAMBER STARTUP
echo ============================================================
echo.

rem 1. Start the platform with 1 team for training
echo [1/3] Starting core platform and Team 1...
call "%~dp0start-platform.bat" 1

if %ERRORLEVEL% NEQ 0 (
    echo [ERROR] Platform failed to start.
    pause
    exit /b %ERRORLEVEL%
)

echo.
echo [2/3] Launching Team 1 Training Chamber in browser...
timeout /t 2 /nobreak >nul
start http://localhost:8100/chamber

echo.
echo [3/3] Running initial training simulation check...
powershell -NoProfile -ExecutionPolicy Bypass -File "%~dp0simulate-training.ps1"

echo.
echo ============================================================
echo   TRAINING CHAMBER IS READY!
echo   Team 1 IDE: http://localhost:8100
echo   Chamber:    http://localhost:8100/chamber
echo ============================================================
echo.
pause
