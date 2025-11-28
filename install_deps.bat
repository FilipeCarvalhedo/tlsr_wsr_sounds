@echo off
REM ============================================
REM  Telink TLSR8258 Development Setup (Windows)
REM  Run as Administrator
REM ============================================

echo.
echo ==============================================
echo   Telink TLSR8258 Development Setup (Windows)
echo ==============================================
echo.

REM Check for admin privileges
net session >nul 2>&1
if %errorLevel% neq 0 (
    echo [ERROR] Please run this script as Administrator!
    echo Right-click and select "Run as administrator"
    pause
    exit /b 1
)

set TC32_DIR=%USERPROFILE%\.tc32
set TC32_BIN=%TC32_DIR%\bin

REM Create directories
echo [1/4] Creating directories...
if not exist "%TC32_DIR%" mkdir "%TC32_DIR%"
if not exist "%USERPROFILE%\Downloads" mkdir "%USERPROFILE%\Downloads"

REM Check if TC32 already installed
if exist "%TC32_BIN%\tc32-elf-gcc.exe" (
    echo [OK] TC32 toolchain already installed at %TC32_DIR%
    goto :check_make
)

REM Download TC32 toolchain
echo [2/4] Downloading TC32 toolchain...
echo This may take a few minutes...

set TC32_URL=http://shyboy.oss-cn-shenzhen.aliyuncs.com/readonly/tc32_gcc_v2.0.tar.bz2
set TC32_ARCHIVE=%USERPROFILE%\Downloads\tc32_gcc.tar.bz2

REM Try PowerShell download
powershell -Command "& {[Net.ServicePointManager]::SecurityProtocol = [Net.SecurityProtocolType]::Tls12; Invoke-WebRequest -Uri '%TC32_URL%' -OutFile '%TC32_ARCHIVE%'}" 2>nul

if not exist "%TC32_ARCHIVE%" (
    echo [ERROR] Failed to download TC32 toolchain.
    echo Please download manually from:
    echo   %TC32_URL%
    echo And extract to: %TC32_DIR%
    goto :check_make
)

REM Extract toolchain
echo [3/4] Extracting TC32 toolchain...
echo Extracting %TC32_ARCHIVE%...

REM Try using tar (available in Windows 10+)
tar -xjf "%TC32_ARCHIVE%" -C "%TC32_DIR%" --strip-components=1 2>nul
if %errorLevel% neq 0 (
    echo [WARNING] tar extraction failed.
    echo Please extract manually:
    echo   Archive: %TC32_ARCHIVE%
    echo   Destination: %TC32_DIR%
    echo.
    echo You can use 7-Zip or similar tool.
) else (
    echo [OK] TC32 toolchain extracted successfully.
    del "%TC32_ARCHIVE%" 2>nul
)

:check_make
REM Check for make
echo [4/4] Checking for make...

where make >nul 2>&1
if %errorLevel% equ 0 (
    echo [OK] make is already installed.
    goto :setup_path
)

echo [WARNING] make not found!
echo.
echo Please install make using ONE of these options:
echo.
echo Option 1 - Chocolatey (recommended):
echo   1. Install Chocolatey: https://chocolatey.org/install
echo   2. Run: choco install make
echo.
echo Option 2 - MSYS2/MinGW:
echo   1. Install MSYS2: https://www.msys2.org/
echo   2. Run in MSYS2: pacman -S make
echo   3. Add MSYS2/mingw64/bin to PATH
echo.
echo Option 3 - Git for Windows (includes make):
echo   1. Install Git for Windows
echo   2. Use Git Bash to run make commands
echo.

:setup_path
REM Add TC32 to PATH
echo.
echo Setting up PATH...

REM Check if already in PATH
echo %PATH% | findstr /C:"%TC32_BIN%" >nul
if %errorLevel% equ 0 (
    echo [OK] TC32 already in PATH.
    goto :done
)

REM Add to user PATH permanently
echo Adding TC32 to user PATH...
setx PATH "%PATH%;%TC32_BIN%" >nul 2>&1

REM Add to current session
set PATH=%PATH%;%TC32_BIN%

echo [OK] TC32 added to PATH.
echo     (Restart terminal for changes to take effect)

:done
echo.
echo ==============================================
echo   Setup complete!
echo ==============================================
echo.
echo TC32 location: %TC32_DIR%
echo.
echo Next steps:
echo   1. Open a NEW Command Prompt or PowerShell
echo   2. Navigate to your project folder
echo   3. Run: make clean
echo   4. Run: make
echo.
echo The firmware will be in: out\testsound.bin
echo.

pause

