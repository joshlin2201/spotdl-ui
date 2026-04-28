@echo off
title Build spotDL.exe
echo === Building spotDL.exe ===
echo.

cd /d "%~dp0"

:: Check Python
where python >nul 2>&1
if %errorlevel% neq 0 (
    echo [!!] Python not found. Install from python.org first.
    pause
    exit /b 1
)

:: Create venv if needed
if not exist ".venv" (
    echo [1/4] Creating Python environment...
    python -m venv .venv
)

:: Activate venv
call .venv\Scripts\activate.bat

:: Install dependencies
echo [2/4] Installing dependencies...
pip install spotdl pyinstaller --quiet --upgrade

:: Build
echo [3/4] Building exe (this takes a few minutes)...
pyinstaller spotdl-app.spec --noconfirm --clean

:: Check output
if exist "dist\spotDL.exe" (
    echo.
    echo === Build complete ===
    echo   Executable: dist\spotDL.exe
    echo.
    echo   To test: double-click dist\spotDL.exe
    echo   To distribute: share dist\spotDL.exe
) else (
    echo.
    echo [!!] Build failed. Check output above.
)

echo.
pause
