@echo off
setlocal
cd /d "%~dp0.."

REM ===========================================================================
REM clang-format batch runner for QNX SDP 8.0 C++20 project
REM
REM Usage:
REM   scripts\format.bat          :: format all C/C++ sources in-place
REM   scripts\format.bat check    :: dry-run, report files that need formatting
REM   scripts\format.bat <path>   :: format a specific file or directory
REM ===========================================================================

where clang-format >nul 2>nul
if errorlevel 1 (
    echo [ERROR] clang-format not found in PATH.
    echo.
    echo Install one of:
    echo   - LLVM (add bin\ to PATH): https://releases.llvm.org/
    echo   - Or use VS Code C/C++ extension ^(bundles clang-format^)
    echo.
    echo VS Code users: just save a .cpp/.h file ^(formatOnSave is enabled^).
    exit /b 1
)

set "MODE=-i"
set "TARGET=src"

if /i "%~1" == "check" (
    set "MODE=--dry-run --Werror"
    shift
)
if not "%~1" == "" (
    set "TARGET=%~1"
)

echo [FMT] Using style: .clang-format
echo [FMT] Mode: %MODE%
echo [FMT] Target: %TARGET%
echo.

for /f "delims=" %%f in ('dir /s /b /a-d "%TARGET%\*.cpp" "%TARGET%\*.h" "%TARGET%\*.hpp" "%TARGET%\*.cc" 2^>nul') do (
    echo   formatting: %%f
    clang-format %MODE% --style=file "%%f"
    if errorlevel 1 (
        echo [ERROR] Failed: %%f
        exit /b 1
    )
)

echo.
echo [DONE] Format complete.
exit /b 0
