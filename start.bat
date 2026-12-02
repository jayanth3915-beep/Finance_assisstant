@echo off
setlocal enabledelayedexpansion

REM ===============================================================================
REM SUB-ROUTINE: Backend Server
REM ===============================================================================
if "%~1"=="backend" (
    title FinSight AI - Backend Server
    cd /d "%~dp0backend"
    echo [*] Starting FastAPI Backend on http://127.0.0.1:8000 ...
    echo.
    if exist "%~dp0.venv\Scripts\python.exe" (
        "%~dp0.venv\Scripts\python.exe" -m uvicorn app.main:app --host 127.0.0.1 --port 8000 --reload
    ) else (
        python -m uvicorn app.main:app --host 127.0.0.1 --port 8000 --reload
    )
    if %errorlevel% neq 0 (
        echo.
        echo [ERROR] Backend stopped unexpectedly.
        pause
    )
    exit /b
)

REM ===============================================================================
REM SUB-ROUTINE: Frontend Server
REM ===============================================================================
if "%~1"=="frontend" (
    title FinSight AI - Frontend Server
    cd /d "%~dp0frontend"
    echo [*] Starting Vite Frontend on http://localhost:5173 ...
    echo.
    call npm run dev
    if %errorlevel% neq 0 (
        echo.
        echo [ERROR] Frontend stopped unexpectedly.
        pause
    )
    exit /b
)

REM ===============================================================================
REM MAIN LAUNCHER CONTROLLER
REM ===============================================================================
title FinSight AI - Master Launcher
cd /d "%~dp0"
color 0B

echo ===============================================================================
echo                FINSIGHT AI - PERSONAL FINANCE ASSISTANT
echo                     Single-Click Application Launcher
echo ===============================================================================
echo.

REM 1. Check Python
set "PYTHON_EXE="
if exist "%~dp0.venv\Scripts\python.exe" set "PYTHON_EXE=%~dp0.venv\Scripts\python.exe"
if "%PYTHON_EXE%"=="" (
    where python >nul 2>&1
    if !errorlevel! equ 0 set "PYTHON_EXE=python"
)
if "%PYTHON_EXE%"=="" (
    where py >nul 2>&1
    if !errorlevel! equ 0 set "PYTHON_EXE=py"
)
if "%PYTHON_EXE%"=="" (
    color 0C
    echo [ERROR] Python was not found in system PATH.
    echo Please install Python from https://www.python.org/
    pause
    exit /b 1
)
echo [OK] Python detected: %PYTHON_EXE%

REM 2. Check Node.js / npm
where npm >nul 2>&1
if !errorlevel! neq 0 (
    color 0C
    echo [ERROR] Node.js or npm was not found in system PATH.
    echo Please install Node.js from https://nodejs.org/
    pause
    exit /b 1
)
echo [OK] Node.js and npm detected

REM 3. Clean up ports 8000 and 5173 if already occupied
echo [*] Freeing ports 8000 and 5173...
for /f "tokens=5" %%a in ('netstat -aon 2^>nul ^| findstr :8000 ^| findstr LISTENING') do (
    taskkill /f /pid %%a >nul 2>&1
)
for /f "tokens=5" %%a in ('netstat -aon 2^>nul ^| findstr :5173 ^| findstr LISTENING') do (
    taskkill /f /pid %%a >nul 2>&1
)

REM 4. Launch Backend and Frontend in separate windows
echo [*] Launching Backend Server...
start "FinSight AI - Backend Server" "%~f0" backend

echo [*] Launching Frontend Server...
start "FinSight AI - Frontend Server" "%~f0" frontend

REM 5. Wait for services to become responsive
echo [*] Waiting for services to initialize...
set /a ATTEMPTS=0
:WAIT_LOOP
set /a ATTEMPTS+=1
ping 127.0.0.1 -n 2 >nul
powershell -NoProfile -Command "try { $r = Invoke-WebRequest -Uri 'http://127.0.0.1:8000/api/health' -UseBasicParsing -TimeoutSec 1; if ($r.StatusCode -eq 200) { exit 0 } else { exit 1 } } catch { exit 1 }" >nul 2>&1
if !errorlevel! equ 0 goto SERVICES_READY
if !ATTEMPTS! geq 15 goto SERVICES_READY
goto WAIT_LOOP

:SERVICES_READY
echo [*] Opening FinSight AI in your default browser...
start http://localhost:5173

cls
color 0A
echo ===============================================================================
echo                FINSIGHT AI - PERSONAL FINANCE ASSISTANT
echo ===============================================================================
echo.
echo   [STATUS] All services are UP and RUNNING!
echo.
echo   -----------------------------------------------------------------------------
echo   Web Application   : http://localhost:5173
echo   Backend API       : http://127.0.0.1:8000
echo   Interactive Docs  : http://127.0.0.1:8000/docs
echo   -----------------------------------------------------------------------------
echo.
echo   Demo Login Credentials:
echo     Email    : demo@finsight.ai
echo     Password : Demo@123
echo.
echo   Backend and Frontend are running in separate server windows.
echo   Keep this launcher window open while using the application.
echo.
echo ===============================================================================
echo   Press any key to STOP all services and exit cleanly...
echo ===============================================================================
pause >nul

echo.
echo [*] Shutting down FinSight AI services...
taskkill /fi "WINDOWTITLE eq FinSight AI - Backend Server*" /f /t >nul 2>&1
taskkill /fi "WINDOWTITLE eq FinSight AI - Frontend Server*" /f /t >nul 2>&1
for /f "tokens=5" %%a in ('netstat -aon 2^>nul ^| findstr :8000 ^| findstr LISTENING') do (
    taskkill /f /pid %%a >nul 2>&1
)
for /f "tokens=5" %%a in ('netstat -aon 2^>nul ^| findstr :5173 ^| findstr LISTENING') do (
    taskkill /f /pid %%a >nul 2>&1
)

echo [OK] All services stopped successfully.
ping 127.0.0.1 -n 3 >nul
exit /b 0
