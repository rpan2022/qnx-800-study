---
name: run-qemu-simulation
description: 在 QEMU 中运行 QNX SDP 8.0 x86_64 交叉编译的 ELF 二进制程序。自动检测动态依赖库、生成 IFS 镜像、启动 QEMU 并捕获串口输出。适用于验证交叉编译产物能否在目标环境运行、快速回归测试单个可执行文件、捕获程序在 QNX 上的实际 stdout/stderr。不负责编译或交叉编译环境配置。
---

# Run QEMU Simulation

在 QEMU 虚拟机中运行 QNX SDP 8.0 x86_64 交叉编译的二进制程序，捕获完整串口输出。

## Inputs / Outputs

**Input:** `binary_path` (string, required) — QNX x86_64 ELF 二进制文件路径（绝对路径，或相对于项目根目录的路径）。

**Input:** `build_type` (string, optional, default: `debug`) — 仅用于内部标识，不影响输入二进制本身。可选 `debug` / `release`。

**Output:** `qemu_output` (string) — QEMU 运行的完整串口输出，包含 QNX 启动日志和目标程序的 stdout/stderr。

## Scope

**Does:** 验证二进制 → 检测依赖库 → 生成 IFS buildfile → 构建 IFS 镜像 → 启动 QEMU → 捕获输出 → 清理。

**Does not:** 编译、交叉编译环境配置、CMake 构建。调用方须确保二进制已存在且为 QNX x86_64 ELF。

## Path Conventions

No hardcoded absolute paths. Resolve these variables before execution:

```powershell
# Project root: prefer git top-level, fall back to CWD
$projectRoot = if (Get-Command git -ErrorAction SilentlyContinue) {
    git rev-parse --show-toplevel 2>$null
}
if (-not $projectRoot) { $projectRoot = (Get-Location).Path }

# Working directory: IFS build artifacts go here (created if missing)
$workDir = Join-Path $projectRoot "qemu"
if (-not (Test-Path $workDir)) { New-Item -ItemType Directory -Path $workDir -Force | Out-Null }

# Skill scripts directory (this skill's bundled scripts/)
$skillDir = Split-Path -Parent $PSScriptRoot  # if running from skill; otherwise:
# $skillDir = "<path-to>/run-qemu-simulation"
$scriptsDir = Join-Path $skillDir "scripts"
```

- `$workDir` — runtime working directory. Binary, generated buildfile, IFS image, and output files all live here.
- `$scriptsDir` — read-only skill resources. `build-ifs.bat`, `run-qemu.bat`, and the default `qemu-x86_64.build` template are here.
- Scripts are invoked by absolute path from `$scriptsDir`, but executed with `$workDir` as CWD.

## Prerequisites (self-check before execution)

1. QNX SDP 8.0 at `%USERPROFILE%\qnx800` (override via `QNX_BASE` env var).
2. QEMU installed. `qemu-system-x86_64` does not need to be in PATH — Step 6 auto-detects common install locations (`C:\Program Files\qemu\`, `C:\Program Files (x86)\qemu\`). Install via `winget install --id SoftwareFreedomConservancy.QEMU`.
3. `$scriptsDir` contains `build-ifs.bat` and `qemu-x86_64.build`.
4. Input binary exists and is a QNX x86_64 ELF.

## Execution Flow

### Step 1: Validate Input Binary

Must run. Do not proceed on failure.

```powershell
# Resolve to absolute path (supports project-relative paths)
$binary = if ([System.IO.Path]::IsPathRooted($binary_path)) {
    Resolve-Path $binary_path -ErrorAction Stop
} else {
    Resolve-Path (Join-Path $projectRoot $binary_path) -ErrorAction Stop
}

# Verify ELF64 x86-64 via QNX readelf
$env:QNX_BASE = "$env:USERPROFILE\qnx800"
$env:QNX_HOST = "$env:QNX_BASE\host\win64\x86_64"
$env:PATH = "$env:QNX_HOST\usr\bin;$env:PATH"
$elfHeader = (& ntox86_64-readelf.exe -h $binary 2>&1) | Out-String
if ($elfHeader -notmatch "X86-64" -or $elfHeader -notmatch "ELF64") {
    throw "Input file is not a QNX x86_64 ELF binary: $binary"
}
```

### Step 2: Detect Dynamic Dependencies

```powershell
$needed = ntox86_64-objdump.exe -p $binary | Select-String "NEEDED" | ForEach-Object {
    ($_ -replace '.*NEEDED\s+', '').Trim()
}
# $needed is an array, e.g. @("libc++.so.2", "libm.so.3", "libgcc_s.so.1", "libc.so.6")
```

### Step 3: Prepare Working Directory

```powershell
$binaryName = Split-Path $binary -Leaf
Copy-Item $binary (Join-Path $workDir $binaryName) -Force
```

### Step 4: Generate IFS Buildfile

Write to `(Join-Path $workDir "qemu-x86_64.build")`, overwriting any existing file.

Template structure (substitute `<binaryName>` and inject all `$needed` libraries):

```
[image=20m]
[virtual=x86_64,multiboot] .bootstrap = {
    startup-x86 -D8250..115200 -zz
    procnto-smp-instr
}

[+script] .script = {
    display_msg "=== QEMU Simulation: <binaryName> ==="
    /sbin/devc-ser8250 -u1 3f8,4 &
    waitfor /dev/ser1 4
    reopen
    display_msg "[*] Running /<binaryName> ..."
    LD_LIBRARY_PATH=/usr/lib /<binaryName>
    display_msg "[*] Program finished"
    display_msg "=== End ==="
}

[type=link] /dev/tty = /dev/ser1
[type=link] /tmp = /dev/shmem

/sbin/devc-ser8250 = devc-ser8250
/<binaryName> = ./<binaryName>

/usr/lib/ldqnx-64.so.2 = ldqnx-64.so.2
# -- every library from Step 2 $needed, one line each --
/usr/lib/libc++.so.2 = libc++.so.2
/usr/lib/libm.so.3 = libm.so.3
/usr/lib/libgcc_s.so.1 = libgcc_s.so.1
/usr/lib/libc.so.6 = libc.so.6
# -- fixed devc-ser8250 dependency --
/usr/lib/libsecpol.so.1 = libsecpol.so.1
```

**Rules:**
- Binary IFS path: `/<binaryName>`, host source: `./<binaryName>` (relative to `$workDir`).
- All libraries under `/usr/lib/`; runtime lookup via `LD_LIBRARY_PATH=/usr/lib`.
- `devc-ser8250` and `libsecpol.so.1` are always included (fixed dependencies).
- Every `NEEDED` entry from Step 2 must have a corresponding line, even if duplicated in the example.
- A default hello-world template exists at `$scriptsDir/qemu-x86_64.build` for reference.

### Step 5: Build IFS Image

Invoke the skill's `build-ifs.bat` from the working directory:

```powershell
Push-Location $workDir
$buildScript = Join-Path $scriptsDir "build-ifs.bat"
cmd /c "`"$buildScript`" qemu-x86_64.build ifs-x86_64.bin"
$buildResult = $LASTEXITCODE
Pop-Location

$ifsImage = Join-Path $workDir "ifs-x86_64.bin"
if (-not (Test-Path $ifsImage)) {
    throw "IFS image not generated. Check build-ifs.bat output above."
}
```

`build-ifs.bat` handles QNX environment setup (`QNX_BASE`/`QNX_HOST`/PATH) and runs `mkifs -v -r .` from CWD. See `scripts/build-ifs.bat` for details.

### Step 6: Launch QEMU and Capture Output

QEMU runs in `-nographic` mode with serial to stdio. Use background launch + timeout + force-kill:

```powershell
$outputFile = Join-Path $workDir "qemu_output.txt"
$stderrFile = Join-Path $workDir "qemu_stderr.txt"
$ifsImage = Join-Path $workDir "ifs-x86_64.bin"

# ---- Locate qemu-system-x86_64 (PATH -> common install dirs) ----
$qemuPath = $null
$cmd = Get-Command qemu-system-x86_64 -ErrorAction SilentlyContinue
if ($cmd) { $qemuPath = $cmd.Source }
if (-not $qemuPath) {
    $candidates = @(
        "C:\Program Files\qemu\qemu-system-x86_64.exe",
        "C:\Program Files (x86)\qemu\qemu-system-x86_64.exe"
    )
    foreach ($c in $candidates) {
        if (Test-Path $c) { $qemuPath = $c; break }
    }
}
if (-not $qemuPath) {
    throw "qemu-system-x86_64 not found. Install via winget install --id SoftwareFreedomConservancy.QEMU"
}

$proc = Start-Process -FilePath $qemuPath `
    -ArgumentList @(
        "-kernel", $ifsImage,
        "-m", "512", "-smp", "2", "-cpu", "max",
        "-nographic", "-serial", "mon:stdio", "-no-reboot"
    ) `
    -RedirectStandardOutput $outputFile `
    -RedirectStandardError $stderrFile `
    -NoNewWindow -PassThru

$proc | Wait-Process -Timeout 30 -ErrorAction SilentlyContinue
if (-not $proc.HasExited) { Stop-Process -Id $proc.Id -Force }

$qemu_output = Get-Content $outputFile -Raw
```

Default timeout: 30 seconds. QNX boot + program run typically takes < 10 seconds.
For interactive or long-running programs, use `scripts/run-qemu.bat` manually instead.

### Step 7: Cleanup

```powershell
Remove-Item (Join-Path $workDir $binaryName) -Force -ErrorAction SilentlyContinue
# Optionally remove IFS and output files:
# Remove-Item (Join-Path $workDir "ifs-x86_64.bin") -Force -ErrorAction SilentlyContinue
# Remove-Item $outputFile -Force -ErrorAction SilentlyContinue
```

The generated `qemu-x86_64.build` in `$workDir` is overwritten on each run. This is expected.
To preserve the original hello-world template, back up `$scriptsDir/qemu-x86_64.build` before running.

## Output Parsing

Focus on these markers in `$qemu_output`:

1. **Boot success**: `startup-x86` debug lines appear, no kernel panic.
2. **Target output**: content between `[*] Running /<binaryName> ...` and `[*] Program finished`.
3. **Errors**:
   - `ldd:FATAL: Could not load library xxx` → missing dependency, revisit Step 2.
   - `Unable to start` → wrong binary path or permissions.
   - QEMU stuck at `Booting from ROM..` → IFS/multiboot build issue.

For detailed error diagnosis, boot mechanics, and IFS composition, read `references/qemu-technical-notes.md`.

## Constraints

- **x86_64 only**. AArch64 needs separate buildfile + `qemu-system-aarch64`.
- **No interactive programs** in capture mode (timeout + kill). Use `run-qemu.bat` for interactive.
- **No network** — minimal IFS excludes `io-sock` and NIC drivers.
- **Read-only filesystem** — `/tmp` maps to `/dev/shmem` (RAM, lost on reboot).
- **Single binary per run**.
- **QNX SDP path**: default `%USERPROFILE%\qnx800`; override via `QNX_BASE` env var. No hardcoded SDP paths.

## Resource Index

| Path | Purpose |
|------|---------|
| `scripts/build-ifs.bat` | Generic IFS builder (QNX env setup + mkifs). Invoked from working dir. |
| `scripts/run-qemu.bat` | Interactive QEMU launcher for manual debugging. Not used in automated capture. |
| `scripts/qemu-x86_64.build` | Default hello-world buildfile template. Reference only; runtime buildfile is generated in `$workDir`. |
| `references/qemu-technical-notes.md` | Deep technical reference: boot mechanics, serial config, IFS composition, troubleshooting, running arbitrary binaries. Load when needed. |
