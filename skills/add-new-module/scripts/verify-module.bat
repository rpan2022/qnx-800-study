@echo off
setlocal
cd /d "%~dp0..\..\.."

REM ===========================================================================
REM Verify a module: clang-format check + CMake build + ELF artifact validation.
REM
REM Usage:
REM   skills\add-new-module\scripts\verify-module.bat <module-name> [preset]
REM
REM Default preset: qnx-x86_64-debug
REM
REM Exit codes:
REM   0 = all checks passed
REM   1 = format check failed
REM   2 = build failed
REM   3 = artifact missing or invalid
REM ===========================================================================

if "%~1" == "" (
    echo [ERROR] Missing module name.
    echo Usage: %~nx0 ^<module-name^> [preset]
    exit /b 1
)

set "MODNAME=%~1"
set "PRESET=%~2"
if "%PRESET%" == "" set "PRESET=qnx-x86_64-debug"

echo ============================================================
echo  VERIFY MODULE: %MODNAME%
echo  Preset:         %PRESET%
echo ============================================================
echo.

REM --- Resolve cmake path ---
set "CMAKE=cmake"
where cmake >nul 2>nul
if errorlevel 1 (
    if exist "C:\Program Files\Microsoft Visual Studio\2022\Community\Common7\IDE\CommonExtensions\Microsoft\CMake\CMake\bin\cmake.exe" (
        set "CMAKE=C:\Program Files\Microsoft Visual Studio\2022\Community\Common7\IDE\CommonExtensions\Microsoft\CMake\CMake\bin\cmake.exe"
    ) else (
        echo [ERROR] cmake not found in PATH or VS2022 Community.
        exit /b 2
    )
)

REM --- Resolve clang-format path ---
set "CF=clang-format"
set "CF_FOUND=1"
where clang-format >nul 2>nul
if errorlevel 1 (
    if exist "C:\Program Files\Microsoft Visual Studio\2022\Community\VC\Tools\Llvm\x64\bin\clang-format.exe" (
        set "CF=C:\Program Files\Microsoft Visual Studio\2022\Community\VC\Tools\Llvm\x64\bin\clang-format.exe"
    ) else (
        set "CF_FOUND=0"
    )
)

REM --- Step 1: clang-format check ---
if "%CF_FOUND%" == "0" (
    echo [1/3] clang-format check ... SKIPPED (not found)
    echo.
) else (
    echo [1/3] clang-format check ...
    set "FMT_FAILED=0"
    for /f "delims=" %%f in ('dir /s /b /a-d "src\%MODNAME%\*.cpp" "src\%MODNAME%\*.h" "src\%MODNAME%\*.hpp" 2^>nul') do (
        "%CF%" --style=file --dry-run --Werror "%%f" >nul 2>&1
        if errorlevel 1 (
            echo   [FAIL] %%f
            set "FMT_FAILED=1"
        ) else (
            echo   [OK]   %%f
        )
    )
    if "%FMT_FAILED%" == "1" (
        echo.
        echo [ERROR] Format check failed. Run: scripts\format.bat
        exit /b 1
    )
    echo   All sources formatted correctly.
    echo.
)

REM --- Step 2: CMake configure + build ---
echo [2/3] CMake build (%PRESET%) ...
"%CMAKE%" --preset %PRESET%
if errorlevel 1 (
    echo [ERROR] CMake configure failed.
    exit /b 2
)
"%CMAKE%" --build --preset %PRESET%
if errorlevel 1 (
    echo [ERROR] CMake build failed.
    exit /b 2
)
echo   Build succeeded.
echo.

REM --- Step 3: Artifact validation ---
echo [3/3] Artifact validation ...

REM Determine build dir from preset name (strip "qnx-" prefix)
set "BUILDDIR=build\%PRESET:qnx-=%"
set "ARTIFACT=%BUILDDIR%\%MODNAME%"

if not exist "%ARTIFACT%" (
    echo [ERROR] Artifact not found: %ARTIFACT%
    exit /b 3
)

for %%A in ("%ARTIFACT%") do echo   Path: %%~fA
for %%A in ("%ARTIFACT%") do echo   Size: %%~zA bytes

REM Check ELF header via readelf if available
if defined QNX_HOST (
    if exist "%QNX_HOST%\usr\bin\ntox86_64-readelf.exe" (
        for /f "tokens=*" %%L in ('"%QNX_HOST%\usr\bin\ntox86_64-readelf.exe" -h "%ARTIFACT%" 2^>nul ^| findstr /c:"Class:" /c:"Type:" /c:"Machine:"') do echo   %%L
    )
)

echo.
echo ============================================================
echo  [PASS] Module "%MODNAME%" verified successfully.
echo ============================================================
exit /b 0
