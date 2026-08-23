@echo off
setlocal
cd /d "%~dp0..\..\.."

REM ===========================================================================
REM Scaffold a new executable module by copying src/hello as template.
REM
REM Usage:
REM   skills\add-new-module\scripts\add-module.bat ^<module-name^>
REM
REM Template: src/hello/ (directory copied, then target name + greeting renamed)
REM ===========================================================================

if "%~1" == "" (
    echo [ERROR] Missing module name.
    echo Usage: %~nx0 ^<module-name^>
    exit /b 1
)

set "MODNAME=%~1"
set "MODDIR=src\%MODNAME%"
set "TEMPLATE=src\hello"
set "SCRIPTDIR=%~dp0"

if exist "%MODDIR%" (
    echo [ERROR] Module directory already exists: %MODDIR%
    exit /b 1
)

if not exist "%TEMPLATE%" (
    echo [ERROR] Template module not found: %TEMPLATE%
    exit /b 1
)

REM --- Copy template module (robocopy exit code 0-7 = success) ---
echo [SCAFFOLD] Copying template from %TEMPLATE% ...
robocopy "%TEMPLATE%" "%MODDIR%" /E /NFL /NDL /NJH /NJS /NC /NS >nul
if errorlevel 8 (
    echo [ERROR] Failed to copy template.
    exit /b 1
)

REM --- Rename source file hello.cpp to main.cpp ---
if exist "%MODDIR%\src\hello.cpp" (
    ren "%MODDIR%\src\hello.cpp" "main.cpp"
)

REM --- Rename header hello.h to ^<module-name^>.h ---
if exist "%MODDIR%\include\hello.h" (
    ren "%MODDIR%\include\hello.h" "%MODNAME%.h"
)

REM --- Replace target name, source path, and greeting via PowerShell script ---
powershell -NoProfile -ExecutionPolicy Bypass -File "%SCRIPTDIR%rename-template.ps1" -ModuleDir "%MODDIR%" -ModuleName "%MODNAME%"
if errorlevel 1 (
    echo [ERROR] Template rename failed.
    exit /b 1
)

REM --- Register in src/CMakeLists.txt ---
set "AGGLIST=src\CMakeLists.txt"
findstr /c:"add_subdirectory(%MODNAME%)" "%AGGLIST%" >nul
if not errorlevel 1 (
    echo [WARN] %MODNAME% already registered in %AGGLIST%, skipping.
) else (
    >> "%AGGLIST%" echo add_subdirectory(%MODNAME%^)
    echo [REGISTER] Registered %MODNAME% in %AGGLIST%
)

echo.
echo [DONE] Module "%MODNAME%" scaffolded from template "hello".
echo   Source: %MODDIR%\src\main.cpp
echo   CMake:  %MODDIR%\CMakeLists.txt
echo.
echo Next steps:
echo   1. Edit %MODDIR%\src\main.cpp with your implementation
echo   2. scripts\format.bat
echo   3. skills\add-new-module\scripts\verify-module.bat %MODNAME%
exit /b 0
