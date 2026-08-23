@echo off
setlocal

cd /d "%~dp0.."

if /i "%~1" == "clean" (
    echo [CLEAN] Removing build directory...
    if exist build rmdir /s /q build
    echo [OK] Done.
    exit /b 0
)

where cmake >nul 2>nul
if errorlevel 1 (
    echo [ERROR] cmake not found in PATH.
    exit /b 1
)

if "%~1" neq "" (
    set "PRESETS=%~1"
) else (
    set "PRESETS=qnx-x86_64-debug qnx-x86_64-release qnx-aarch64le-debug qnx-aarch64le-release"
)

set "FAILED=0"
for %%P in (%PRESETS%) do call :build_one %%P

echo.
echo ============================================================
if "%FAILED%" == "0" (echo [DONE] All builds passed.) else (echo [DONE] Some builds failed.)
echo ============================================================
exit /b %FAILED%

:build_one
echo.
echo [BUILD] %1
cmake --preset %1
if errorlevel 1 (echo [ERROR] Configure failed: %1 & set "FAILED=1" & goto :eof)
cmake --build --preset %1
if errorlevel 1 (echo [ERROR] Build failed: %1 & set "FAILED=1" & goto :eof)
echo [OK] %1 built.
goto :eof