# ============================================================
#  QEMU x86_64 自动化运行脚本（PowerShell）
#  功能：构建 IFS → 启动 QEMU → 捕获串口输出 → 超时自动退出
#  用法：
#    scripts\run-qemu-auto.ps1                     # 默认运行 build/x86_64-debug/hello
#    scripts\run-qemu-auto.ps1 -Binary build\x86_64-release\hello
#    scripts\run-qemu-auto.ps1 -Binary build\x86_64-debug\hello -Timeout 20
# ============================================================
param(
    [string]$Binary = "build\x86_64-debug\hello",
    [int]$Timeout = 30
)

$ErrorActionPreference = "Stop"

# ---- 路径解析 ----
$projectRoot = Split-Path -Parent $PSScriptRoot
$workDir = Join-Path $projectRoot "qemu"
$skillScripts = Join-Path $projectRoot "skills\run-qemu-simulation\scripts"
$buildIfs = Join-Path $skillScripts "build-ifs.bat"

if (-not (Test-Path $workDir)) { New-Item -ItemType Directory -Path $workDir -Force | Out-Null }

# 解析二进制路径（支持相对路径）
if ([System.IO.Path]::IsPathRooted($Binary)) {
    $binaryPath = $Binary
} else {
    $binaryPath = Join-Path $projectRoot $Binary
}
if (-not (Test-Path $binaryPath)) {
    Write-Error "[ERROR] Binary not found: $binaryPath"
    exit 1
}
$binaryName = Split-Path $binaryPath -Leaf

# ---- QNX 环境变量 ----
$qnxBase = if ($env:QNX_BASE) { $env:QNX_BASE } else { "$env:USERPROFILE\qnx800" }
$qnxHost = "$qnxBase\host\win64\x86_64"
$qnxTarget = "$qnxBase\target\qnx"
$env:QNX_BASE = $qnxBase
$env:QNX_HOST = $qnxHost
$env:QNX_TARGET = $qnxTarget
$env:PATH = "$qnxHost\usr\bin;$qnxBase\host\common\bin;$env:PATH"

Write-Host "[run-qemu-auto] Binary   : $binaryPath"
Write-Host "[run-qemu-auto] Work dir : $workDir"
Write-Host "[run-qemu-auto] Timeout  : ${Timeout}s"

# ---- Step 1: 验证 ELF 架构 ----
$readelf = Join-Path $qnxHost "usr\bin\ntox86_64-readelf.exe"
if (-not (Test-Path $readelf)) { $readelf = "ntox86_64-readelf.exe" }
$elfHeader = & $readelf -h $binaryPath 2>&1 | Out-String
if ($elfHeader -notmatch "X86-64" -or $elfHeader -notmatch "ELF64") {
    Write-Error "[ERROR] Not a QNX x86_64 ELF binary: $binaryPath"
    exit 1
}
Write-Host "[run-qemu-auto] ELF verified: x86_64 ELF64"

# ---- Step 2: 检测动态依赖 ----
$objdump = Join-Path $qnxHost "usr\bin\ntox86_64-objdump.exe"
if (-not (Test-Path $objdump)) { $objdump = "ntox86_64-objdump.exe" }
$needed = & $objdump -p $binaryPath | Select-String "NEEDED" | ForEach-Object {
    ($_ -replace '.*NEEDED\s+', '').Trim()
}
Write-Host "[run-qemu-auto] Dependencies: $($needed -join ', ')"

# ---- Step 3: 准备工作目录 ----
Copy-Item $binaryPath (Join-Path $workDir $binaryName) -Force

# ---- Step 4: 生成 IFS buildfile ----
$buildfile = Join-Path $workDir "qemu-x86_64.build"
$libLines = $needed | ForEach-Object { "/usr/lib/$_ = $_" }
$buildContent = @"
[image=20m]
[virtual=x86_64,multiboot] .bootstrap = {
    startup-x86 -D8250..115200 -zz
    procnto-smp-instr
}
[+script] .script = {
    display_msg "=== QEMU Simulation: $binaryName ==="
    /sbin/devc-ser8250 -u1 3f8,4 &
    waitfor /dev/ser1 4
    reopen
    display_msg "[*] Running /$binaryName ..."
    LD_LIBRARY_PATH=/usr/lib /$binaryName
    display_msg "[*] Program finished"
    display_msg "=== End ==="
}
[type=link] /dev/tty = /dev/ser1
[type=link] /tmp = /dev/shmem
/sbin/devc-ser8250 = devc-ser8250
/$binaryName = ./$binaryName
/usr/lib/ldqnx-64.so.2 = ldqnx-64.so.2
$($libLines -join "`n")
/usr/lib/libsecpol.so.1 = libsecpol.so.1
"@
Set-Content -Path $buildfile -Value $buildContent -Encoding ASCII
Write-Host "[run-qemu-auto] Buildfile generated: $buildfile"

# ---- Step 5: 构建 IFS ----
$ifsImage = Join-Path $workDir "ifs-x86_64.bin"
Push-Location $workDir
try {
    & cmd /c "`"$buildIfs`" qemu-x86_64.build ifs-x86_64.bin"
    if ($LASTEXITCODE -ne 0) { throw "mkifs failed" }
} finally {
    Pop-Location
}
if (-not (Test-Path $ifsImage)) {
    Write-Error "[ERROR] IFS image not generated"
    exit 1
}
$ifsSize = (Get-Item $ifsImage).Length
Write-Host "[run-qemu-auto] IFS built: $ifsSize bytes"

# ---- Step 6: 定位 QEMU ----
$qemuPath = $null
$cmd = Get-Command qemu-system-x86_64 -ErrorAction SilentlyContinue
if ($cmd) { $qemuPath = $cmd.Source }
if (-not $qemuPath) {
    foreach ($c in @("C:\Program Files\qemu\qemu-system-x86_64.exe",
                     "C:\Program Files (x86)\qemu\qemu-system-x86_64.exe")) {
        if (Test-Path $c) { $qemuPath = $c; break }
    }
}
if (-not $qemuPath) {
    Write-Error "[ERROR] qemu-system-x86_64 not found. Install via winget install --id SoftwareFreedomConservancy.QEMU"
    exit 1
}
Write-Host "[run-qemu-auto] QEMU: $qemuPath"

# ---- Step 7: 启动 QEMU 并捕获输出（监控结束标记，提前退出） ----
$outputFile = Join-Path $workDir "qemu_output.txt"
$stderrFile = Join-Path $workDir "qemu_stderr.txt"

Write-Host "[run-qemu-auto] Launching QEMU (timeout ${Timeout}s, early-exit on 'Program finished')..."
$proc = Start-Process -FilePath $qemuPath `
    -ArgumentList @(
        "-kernel", $ifsImage,
        "-m", "512", "-smp", "2", "-cpu", "max",
        "-nographic", "-serial", "mon:stdio", "-no-reboot"
    ) `
    -RedirectStandardOutput $outputFile `
    -RedirectStandardError $stderrFile `
    -NoNewWindow -PassThru

$startTime = Get-Date
$killed = $false
while (-not $proc.HasExited) {
    if (Test-Path $outputFile) {
        $content = Get-Content $outputFile -Raw -ErrorAction SilentlyContinue
        if ($content -match "Program finished" -or $content -match "=== End ===") {
            Stop-Process -Id $proc.Id -Force
            $killed = $true
            break
        }
    }
    if (((Get-Date) - $startTime).TotalSeconds -gt $Timeout) {
        Stop-Process -Id $proc.Id -Force
        $killed = $true
        break
    }
    Start-Sleep -Milliseconds 500
}

# ---- Step 8: 读取输出并判断结果 ----
$output = Get-Content $outputFile -Raw
Write-Host ""
Write-Host "==================== QEMU OUTPUT ===================="
Write-Host $output
Write-Host "======================================================"
Write-Host ""

if ($killed) {
    Write-Host "[run-qemu-auto] QEMU killed after ${Timeout}s timeout"
} else {
    Write-Host "[run-qemu-auto] QEMU exited normally (code $($proc.ExitCode))"
}

# 检查关键输出
if ($output -match "Hello QNX SDP 8.0") {
    Write-Host "[SUCCESS] Target program output detected: Hello QNX SDP 8.0 (C++20)"
    exit 0
} elseif ($output -match "Program finished") {
    Write-Host "[SUCCESS] Program finished marker detected"
    exit 0
} else {
    Write-Host "[FAIL] Target output not found in QEMU output"
    exit 1
}
