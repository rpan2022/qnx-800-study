@echo off
REM ============================================================
REM  加载项目根目录的 .env 文件
REM
REM  用法1（交互终端，加载环境到当前 shell）：
REM    call scripts\load-env.bat
REM
REM  用法2（加载环境后执行命令，agent 推荐）：
REM    scripts\load-env.bat <command> [args...]
REM    示例：scripts\load-env.bat ntox86_64-g++ --version
REM          scripts\load-env.bat mkifs -v qemu-x86_64.build ifs.bin
REM
REM  .env 不存在时使用默认值（%USERPROFILE%\qnx800）
REM  支持 .env 中 %VAR% 变量引用（如 %QNX_BASE%）
REM ============================================================
setlocal enabledelayedexpansion

cd /d "%~dp0.."
set "ENV_FILE=%CD%\.env"

REM ---- 加载 .env（不存在则用默认值） ----
if not exist "%ENV_FILE%" (
    set "QNX_BASE=%USERPROFILE%\qnx800"
    set "QNX_HOST=%USERPROFILE%\qnx800\host\win64\x86_64"
    set "QNX_TARGET=%USERPROFILE%\qnx800\target\qnx"
    set "QNX_CONFIGURATION=%USERPROFILE%\.qnx"
    set "QNX_CONFIGURATION_EXCLUSIVE=%USERPROFILE%\.qnx"
    set "MAKEFLAGS=-I%USERPROFILE%\qnx800\target\qnx\usr\include"
    set "PYTHONDONTWRITEBYTECODE=1"
) else (
    REM eol=# 跳过注释；tokens=1,* delims== 取 KEY 和 VALUE（VALUE 可包含 =）
    for /f "usebackq eol=# tokens=1,* delims==" %%K in ("%ENV_FILE%") do (
        if not "%%K"=="" call set "%%K=%%L"
    )
)

REM ---- 追加 QNX 工具链到 PATH（去重） ----
echo %PATH% | findstr /c:"%QNX_HOST%\usr\bin" >nul
if errorlevel 1 set "PATH=%QNX_HOST%\usr\bin;%QNX_BASE%\host\common\bin;%PATH%"

REM ---- 追加 Ninja 到 PATH（子例程，避免括号块内 PATH 含 (x86) 解析错误） ----
call :setup_ninja

REM ---- 有参数则执行命令（exec 模式，静默） ----
if not "%~1"=="" (
    %*
    exit /b %ERRORLEVEL%
)

REM ---- 无参数则交互模式：输出状态并传递变量到调用者 ----
echo [load-env] QNX_BASE   = %QNX_BASE%
echo [load-env] QNX_HOST   = %QNX_HOST%
echo [load-env] QNX_TARGET = %QNX_TARGET%
if defined NINJA_PATH echo [load-env] NINJA_PATH = %NINJA_PATH%
echo [load-env] PATH updated with QNX toolchain ^& Ninja.

REM 单行链式传递变量（不能用多行括号块，PATH 中含 (x86) 会破坏解析）
endlocal & set "QNX_BASE=%QNX_BASE%" & set "QNX_HOST=%QNX_HOST%" & set "QNX_TARGET=%QNX_TARGET%" & set "QNX_CONFIGURATION=%QNX_CONFIGURATION%" & set "QNX_CONFIGURATION_EXCLUSIVE=%QNX_CONFIGURATION_EXCLUSIVE%" & set "MAKEFLAGS=%MAKEFLAGS%" & set "PYTHONDONTWRITEBYTECODE=%PYTHONDONTWRITEBYTECODE%" & set "NINJA_PATH=%NINJA_PATH%" & set "PATH=%PATH%"
goto :eof

REM ============================================================
REM  子例程：设置 NINJA_PATH 并追加到 PATH
REM  优先用 .env 中定义的 NINJA_PATH，否则自动检测 VS2022
REM ============================================================
:setup_ninja
if defined NINJA_PATH goto :ninja_apply
set "VS_CMAKE=%ProgramFiles%\Microsoft Visual Studio\2022"
if exist "%VS_CMAKE%\Community\Common7\IDE\CommonExtensions\Microsoft\CMake\Ninja\ninja.exe" set "NINJA_PATH=%VS_CMAKE%\Community\Common7\IDE\CommonExtensions\Microsoft\CMake\Ninja" & goto :ninja_apply
if exist "%VS_CMAKE%\Professional\Common7\IDE\CommonExtensions\Microsoft\CMake\Ninja\ninja.exe" set "NINJA_PATH=%VS_CMAKE%\Professional\Common7\IDE\CommonExtensions\Microsoft\CMake\Ninja" & goto :ninja_apply
if exist "%VS_CMAKE%\Enterprise\Common7\IDE\CommonExtensions\Microsoft\CMake\Ninja\ninja.exe" set "NINJA_PATH=%VS_CMAKE%\Enterprise\Common7\IDE\CommonExtensions\Microsoft\CMake\Ninja" & goto :ninja_apply
if exist "%VS_CMAKE%\BuildTools\Common7\IDE\CommonExtensions\Microsoft\CMake\Ninja\ninja.exe" set "NINJA_PATH=%VS_CMAKE%\BuildTools\Common7\IDE\CommonExtensions\Microsoft\CMake\Ninja" & goto :ninja_apply
goto :eof

:ninja_apply
if not exist "%NINJA_PATH%\ninja.exe" goto :eof
echo !PATH! | findstr /c:"%NINJA_PATH%" >nul
if errorlevel 1 set "PATH=%NINJA_PATH%;!PATH!"
goto :eof
