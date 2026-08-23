@echo off
REM ============================================================
REM  Launch QNX x86_64 IFS in QEMU (interactive, manual debug)
REM  Usage: run-qemu.bat [ifs_image]
REM  Default: ifs-x86_64.bin (in current directory)
REM
REM  QNX IFS uses multiboot format; QEMU -kernel loads it directly.
REM  startup-x86 -D8250..115200 routes serial to stdio.
REM  Exit QEMU: Ctrl-A then X
REM
REM  NOTE: For automated output capture, the calling agent should
REM  invoke qemu-system-x86_64 directly (see SKILL.md Step 6)
REM  rather than this interactive script.
REM ============================================================
setlocal

set IFS_IMAGE=%1
if "%IFS_IMAGE%"=="" set IFS_IMAGE=ifs-x86_64.bin

if not exist "%IFS_IMAGE%" (
    echo [ERROR] IFS image not found: %IFS_IMAGE%
    echo         Build it first: build-ifs.bat
    exit /b 1
)

REM ---- Locate qemu-system-x86_64 (PATH -> common install dirs) ----
set QEMU_EXE=qemu-system-x86_64
where %QEMU_EXE% >nul 2>&1
if errorlevel 1 (
    if exist "C:\Program Files\qemu\qemu-system-x86_64.exe" (
        set QEMU_EXE=C:\Program Files\qemu\qemu-system-x86_64.exe
    ) else if exist "C:\Program Files (x86)\qemu\qemu-system-x86_64.exe" (
        set QEMU_EXE=C:\Program Files (x86)\qemu\qemu-system-x86_64.exe
    ) else (
        echo [ERROR] qemu-system-x86_64 not found in PATH or common install dirs.
        echo         Install via winget install --id SoftwareFreedomConservancy.QEMU
        exit /b 1
    )
)
echo [*] QEMU: %QEMU_EXE%

echo [*] Starting QEMU with QNX multiboot IFS ...
echo [*] IFS: %IFS_IMAGE%
echo [*] Exit: Ctrl-A, then X
echo.

"%QEMU_EXE%" ^
    -kernel "%IFS_IMAGE%" ^
    -m 512 ^
    -smp 2 ^
    -cpu max ^
    -nographic ^
    -serial mon:stdio ^
    -no-reboot

echo.
echo [*] QEMU exited.
endlocal
