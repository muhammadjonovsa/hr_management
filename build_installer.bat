@echo off
setlocal EnableDelayedExpansion

echo ============================================================
echo   HR Management - Professional Installer Builder
echo ============================================================
echo.

:: Configuration
set "ISCC=C:\Users\saydu\AppData\Local\Programs\Inno Setup 6\ISCC.exe"
set "PROJECT_DIR=%~dp0"
set "ISS_SCRIPT=%PROJECT_DIR%installer\setup.iss"
set "DIST_DIR=%PROJECT_DIR%dist"
set "RELEASE_DIR=%PROJECT_DIR%build\windows\x64\runner\Release"
set "BUILD_MODE=release"

:: Optional first argument "debug" packages the debug build (JIT) instead of release (AOT).
if /i "%~1"=="debug" set "BUILD_MODE=debug"
if /i "%BUILD_MODE%"=="debug" set "RELEASE_DIR=%PROJECT_DIR%build\windows\x64\runner\Debug"

:: Check ISCC exists
if not exist "%ISCC%" (
    echo [ERROR] Inno Setup not found at %ISCC%
    echo Install from: https://jrsoftware.org/isinfo.php
    exit /b 1
)

:: Step 1: Flutter Build
echo [1/3] Building Flutter %BUILD_MODE%...
echo ------------------------------------------------------------
cd /d "%PROJECT_DIR%"
call flutter build windows --%BUILD_MODE%
if errorlevel 1 (
    echo [ERROR] Flutter build failed!
    exit /b 1
)
echo [OK] %BUILD_MODE% build complete.
echo.

:: Step 2: Verify artifacts
echo [2/3] Verifying %BUILD_MODE% artifacts...
echo ------------------------------------------------------------
if not exist "%RELEASE_DIR%\hr_management.exe" (
    echo [ERROR] hr_management.exe not found in %BUILD_MODE% folder!
    exit /b 1
)
if not exist "%RELEASE_DIR%\flutter_windows.dll" (
    echo [ERROR] flutter_windows.dll not found!
    exit /b 1
)
if not exist "%RELEASE_DIR%\data" (
    echo [ERROR] data folder not found!
    exit /b 1
)
echo [OK] All artifacts verified.
echo.

:: Step 3: Build Installer
echo [3/3] Building Inno Setup Installer...
echo ------------------------------------------------------------
if not exist "%DIST_DIR%" mkdir "%DIST_DIR%"
"%ISCC%" "/DBuildSrcRoot=..\build\windows\x64\runner\%BUILD_MODE%" "%ISS_SCRIPT%"
if errorlevel 1 (
    echo [ERROR] Inno Setup build failed!
    exit /b 1
)
echo.

:: Verify output
if exist "%DIST_DIR%\Setup.exe" (
    echo ============================================================
    echo   SUCCESS! Installer created.
    echo ============================================================
    echo.
    echo   Output: %DIST_DIR%\Setup.exe
    for %%A in ("%DIST_DIR%\Setup.exe") do echo   Size:   %%~zA bytes
    echo.
) else (
    echo [ERROR] Setup.exe was not created!
    exit /b 1
)

endlocal
