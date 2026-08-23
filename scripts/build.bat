@echo off
setlocal

cd /d "%~dp0.."

REM 加载 .env 环境变量（QNX_BASE / QNX_HOST / PATH 等）
call scripts\load-env.bat
echo.

if /i "%~1" == "clean" (
    echo [CLEAN] Removing build directory...
    if exist build rmdir /s /q build
    echo [OK] Done.
    exit /b 0
)

REM 确定 cmake 可执行文件：优先 .env 中的 CMAKE_EXE，其次 PATH 中的 cmake
if defined CMAKE_EXE (
    set "CMAKE_CMD=%CMAKE_EXE%"
) else (
    where cmake >nul 2>nul
    if errorlevel 1 (
        echo [ERROR] cmake not found. Set CMAKE_EXE in .env or add cmake to PATH.
        exit /b 1
    )
    set "CMAKE_CMD=cmake"
)
echo [build] Using cmake: %CMAKE_CMD%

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
"%CMAKE_CMD%" --preset %1
if errorlevel 1 (echo [ERROR] Configure failed: %1 & set "FAILED=1" & goto :eof)
"%CMAKE_CMD%" --build --preset %1
if errorlevel 1 (echo [ERROR] Build failed: %1 & set "FAILED=1" & goto :eof)
echo [OK] %1 built.
goto :eof
