@echo off
setlocal EnableDelayedExpansion
title spotDL Setup

echo.
echo ============================
echo    spotDL Setup Installer
echo         (Windows)
echo ============================
echo.

set "INSTALL_DIR=%USERPROFILE%\Music\spotdl"
set "CONFIG_DIR=%USERPROFILE%\.spotdl"

:: ── Step 1: Check Python ──
echo [..] Checking for Python...
where python >nul 2>&1
if %errorlevel% neq 0 (
    echo [!!] Python is not installed.
    echo.
    echo     Download it from: https://www.python.org/downloads/
    echo.
    echo     IMPORTANT: On the installer, check the box that says
    echo     "Add Python to PATH" at the bottom before clicking Install.
    echo.
    echo     After installing Python, close this window and run setup again.
    echo.
    pause
    exit /b 1
)

:: Verify Python version is 3.10+
for /f "tokens=2 delims= " %%v in ('python --version 2^>^&1') do set PYVER=%%v
for /f "tokens=1,2 delims=." %%a in ("%PYVER%") do (
    set PYMAJOR=%%a
    set PYMINOR=%%b
)
if %PYMAJOR% lss 3 (
    echo [!!] Python %PYVER% is too old. Need 3.10 or newer.
    echo     Download from: https://www.python.org/downloads/
    pause
    exit /b 1
)
if %PYMINOR% lss 10 (
    echo [!!] Python %PYVER% is too old. Need 3.10 or newer.
    echo     Download from: https://www.python.org/downloads/
    pause
    exit /b 1
)
echo [OK] Python %PYVER% found

:: ── Step 2: Check FFmpeg ──
echo [..] Checking for FFmpeg...
where ffmpeg >nul 2>&1
if %errorlevel% neq 0 (
    echo [..] FFmpeg not found. Installing via pip...
    pip install ffmpeg-downloader >nul 2>&1
    ffdl install --add-path >nul 2>&1
    where ffmpeg >nul 2>&1
    if %errorlevel% neq 0 (
        echo [!!] Could not auto-install FFmpeg.
        echo.
        echo     Option 1: Run these commands:
        echo       pip install ffmpeg-downloader
        echo       ffdl install --add-path
        echo.
        echo     Option 2: Download from https://ffmpeg.org/download.html
        echo       and add it to your PATH.
        echo.
        echo     Then re-run this setup.
        pause
        exit /b 1
    )
    echo [OK] FFmpeg installed
) else (
    echo [OK] FFmpeg found
)

:: ── Step 3: Create folders ──
echo [..] Setting up folders...
if not exist "%INSTALL_DIR%" mkdir "%INSTALL_DIR%"
if not exist "%CONFIG_DIR%" mkdir "%CONFIG_DIR%"
echo [OK] Folders ready

:: ── Step 4: Install spotdl ──
echo [..] Installing spotDL...
pip install --upgrade spotdl >nul 2>&1
for /f "tokens=*" %%v in ('spotdl --version 2^>^&1') do set SDVER=%%v
echo [OK] spotDL v%SDVER% installed

:: ── Step 5: Spotify credentials ──
echo.
set NEED_CREDS=1
if exist "%CONFIG_DIR%\config.json" (
    findstr /c:"client_id" "%CONFIG_DIR%\config.json" >nul 2>&1
    if !errorlevel! equ 0 (
        findstr /c:"5f573c9620494bae87890c0f08a60293" "%CONFIG_DIR%\config.json" >nul 2>&1
        if !errorlevel! neq 0 (
            echo [OK] Spotify credentials already configured
            set NEED_CREDS=0
        ) else (
            echo [!!] You're using shared default credentials (will get rate-limited^).
        )
    )
)

if %NEED_CREDS% equ 1 (
    echo.
    echo You need free Spotify API credentials:
    echo.
    echo   1. Go to: https://developer.spotify.com/dashboard
    echo   2. Log in with your Spotify account (or create one free^)
    echo   3. Click "Create App"
    echo   4. Name: anything    Description: anything
    echo      Redirect URI: http://localhost:8888/callback
    echo   5. Check "Web API", click Save
    echo   6. Click "Settings", copy Client ID and Client Secret
    echo.
    set /p CLIENT_ID="Paste your Client ID: "
    set /p CLIENT_SECRET="Paste your Client Secret: "

    if "!CLIENT_ID!"=="" (
        echo [!!] Client ID can't be empty. Re-run setup when ready.
        pause
        exit /b 1
    )
    if "!CLIENT_SECRET!"=="" (
        echo [!!] Client Secret can't be empty. Re-run setup when ready.
        pause
        exit /b 1
    )

    :: Write config
    (
        echo {
        echo     "client_id": "!CLIENT_ID!",
        echo     "client_secret": "!CLIENT_SECRET!",
        echo     "auth_token": null,
        echo     "user_auth": false,
        echo     "headless": false,
        echo     "no_cache": false,
        echo     "max_retries": 3,
        echo     "use_cache_file": false,
        echo     "audio_providers": ["youtube-music"],
        echo     "lyrics_providers": ["genius", "azlyrics", "musixmatch"],
        echo     "format": "mp3",
        echo     "output": "%INSTALL_DIR:\=\\%\\{artists} - {title}.{output-ext}",
        echo     "overwrite": "skip",
        echo     "threads": 4,
        echo     "bitrate": null,
        echo     "web_use_output_dir": true,
        echo     "port": 8800,
        echo     "host": "localhost"
        echo }
    ) > "%CONFIG_DIR%\config.json"
    echo [OK] Spotify credentials saved
)

:: ── Step 6: Create launcher ──
(
    echo @echo off
    echo title spotDL
    echo echo.
    echo echo   spotDL is starting...
    echo echo   Opening http://localhost:8800 in your browser.
    echo echo   Close this window to stop.
    echo echo.
    echo start http://localhost:8800
    echo spotdl web
) > "%INSTALL_DIR%\Start spotDL.bat"
echo [OK] Launcher created

:: ── Step 7: Create desktop shortcut ──
set "SHORTCUT=%USERPROFILE%\Desktop\spotDL.bat"
(
    echo @echo off
    echo title spotDL
    echo echo   spotDL is starting...
    echo start http://localhost:8800
    echo spotdl web
) > "%SHORTCUT%"
echo [OK] Desktop shortcut created

:: ── Done ──
echo.
echo ============================
echo       Setup Complete!
echo ============================
echo.
echo   To start spotDL, do ONE of these:
echo.
echo     Option A:  Double-click "spotDL" on your Desktop
echo.
echo     Option B:  Double-click "Start spotDL.bat" in:
echo                %INSTALL_DIR%
echo.
echo     Option C:  Open Command Prompt and type:
echo                spotdl web
echo.
echo   Your browser will open to http://localhost:8800
echo   Paste any Spotify link and click Download.
echo.
echo   Songs are saved to: %INSTALL_DIR%
echo.
pause
