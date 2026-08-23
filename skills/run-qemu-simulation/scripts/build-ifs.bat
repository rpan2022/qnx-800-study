@echo off
REM ============================================================
REM  Generic QNX SDP 8.0 IFS image builder for QEMU
REM  Usage: build-ifs.bat [buildfile] [output_ifs]
REM  Default: buildfile=qemu-x86_64.build, output=ifs-x86_64.bin
REM
REM  Must be executed from the working directory that contains
REM  the target binary and all referenced library files.
REM  QNX SDP 8.0 is expected at %USERPROFILE%\qnx800
REM  (override with QNX_BASE environment variable).
REM ============================================================
setlocal enabledelayedexpansion

set BUILDFILE=%1
if "%BUILDFILE%"=="" set BUILDFILE=qemu-x86_64.build

set OUTPUT_IFS=%2
if "%OUTPUT_IFS%"=="" set OUTPUT_IFS=ifs-x86_64.bin

REM ---- QNX SDP path resolution (env -> default) ----
if "%QNX_BASE%"=="" set QNX_BASE=%USERPROFILE%\qnx800
set QNX_HOST=%QNX_BASE%\host\win64\x86_64
set QNX_TARGET=%QNX_BASE%\target\qnx

if not exist "%QNX_BASE%" (
    echo [ERROR] QNX SDP 8.0 not found at: %QNX_BASE%
    echo         Install QNX SDP 8.0 or set QNX_BASE env var.
    exit /b 1
)

set PATH=%QNX_HOST%\usr\bin;%PATH%

REM ---- Validate buildfile ----
if not exist "%BUILDFILE%" (
    echo [ERROR] Buildfile not found: %BUILDFILE%
    echo         Current directory: %CD%
    exit /b 1
)

REM ---- Build IFS ----
REM -r . : add current directory to mkifs search path so project
REM        files (binary, libraries) alongside the buildfile are found.
echo [*] Building IFS image ...
echo [*]   Buildfile : %BUILDFILE%
echo [*]   Output    : %OUTPUT_IFS%
echo [*]   Work dir  : %CD%
mkifs -v -r . "%BUILDFILE%" "%OUTPUT_IFS%"
set RC=%ERRORLEVEL%

if %RC% neq 0 (
    echo [ERROR] mkifs failed with exit code %RC%
    exit /b %RC%
)

echo.
echo [SUCCESS] IFS image created: %OUTPUT_IFS%
for %%A in ("%OUTPUT_IFS%") do echo           Size: %%~zA bytes
endlocal
