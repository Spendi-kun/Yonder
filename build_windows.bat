@echo off
setlocal
cd /d "%~dp0"

where py >nul 2>nul
if errorlevel 1 (
    echo Python 3.10 or later and the Python launcher are required.
    pause
    exit /b 1
)

py -c "import sys; raise SystemExit(sys.version_info < (3, 10))"
if errorlevel 1 (
    echo Python 3.10 or later is required to build Yonder.
    pause
    exit /b 1
)

py -c "import yt_dlp, imageio_ffmpeg, PyInstaller" >nul 2>nul
if errorlevel 1 (
    echo Installing build and runtime dependencies...
    py -m pip install -r requirements.txt -r requirements-build.txt
    if errorlevel 1 (
        echo Could not install build dependencies. Check Python and your internet connection.
        pause
        exit /b 1
    )
)

echo Building Yonder.exe...
py -m PyInstaller --clean --noconfirm yonder.spec
if errorlevel 1 (
    echo The Windows executable build failed.
    pause
    exit /b 1
)

echo Creating the release ZIP...
powershell -NoProfile -ExecutionPolicy Bypass -Command "Compress-Archive -Path '.\dist\Yonder.exe','.\README.md','.\THIRD_PARTY_NOTICES.md' -DestinationPath '.\Yonder-Windows-v1.0.zip' -Force"
if errorlevel 1 (
    echo The release ZIP could not be created.
    pause
    exit /b 1
)

echo.
echo Release ready: Yonder-Windows-v1.0.zip
pause
