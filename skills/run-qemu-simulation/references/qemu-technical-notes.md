# QEMU Simulation Technical Notes

Technical reference for the `run-qemu-simulation` skill. Load this file
when you need deep details on boot mechanics, IFS composition, troubleshooting,
or extending the buildfile for non-hello binaries.

## Table of Contents

- [Boot Method: multiboot + QEMU -kernel](#boot-method-multiboot--qemu--kernel)
- [Serial Output Configuration](#serial-output-configuration)
- [IFS Image Composition](#ifs-image-composition)
- [Running Arbitrary Binaries](#running-arbitrary-binaries)
- [Output Parsing Guide](#output-parsing-guide)
- [Known Limitations](#known-limitations)
- [Troubleshooting Quick Reference](#troubleshooting-quick-reference)

---

## Boot Method: multiboot + QEMU -kernel

QNX IFS images use the **multiboot** boot format (`[virtual=x86_64,multiboot]`),
which QEMU loads directly via `-kernel`. No disk image or BIOS boot sector is needed.

Key parameters (from QNX official `mkqnximage qemu/snippets/definitions.type_qemu`):

| Parameter | Value | Purpose |
|-----------|-------|---------|
| `[image=20m]` | 20 MB | IFS load address |
| `startup-x86 -D8250..115200 -zz` | — | x86 HW init + 8250 serial debug @ 115200 baud |
| `procnto-smp-instr` | — | QNX 8.0 SMP microkernel (instrumented build) |

The `-zz` flag on `startup-x86` enables verbose kernel debug output on the serial port.

---

## Serial Output Configuration

QEMU flags `-nographic -serial mon:stdio` redirect the serial port to the current terminal.

Two serial channels are active:

1. **Kernel-level**: configured by `startup-x86 -D8250..115200` — outputs boot diagnostics
   before any driver loads. `display_msg` calls in the IFS startup script use this channel.
2. **User-level**: `devc-ser8250` driver creates `/dev/ser1`; `reopen` redirects process
   stdout/stderr to it. The target binary's printf/output goes through this channel.

Both channels share the same physical UART (COM1, port 0x3f8, IRQ4), so all output
appears interleaved in the QEMU stdio stream.

---

## IFS Image Composition

The default `qemu-x86_64.build` template includes these components:

| Component | IFS Path | Source | Purpose |
|-----------|----------|--------|---------|
| Microkernel | (embedded in bootstrap) | `procnto-smp-instr` | QNX 8.0 SMP kernel |
| Startup loader | (embedded in bootstrap) | `startup-x86` | HW init + serial config |
| Serial driver | `/sbin/devc-ser8250` | `devc-ser8250` | COM1 driver (0x3f8, IRQ4) |
| Target binary | `/hello` | `./hello` (CWD) | Cross-compiled C++20 program |
| Dynamic linker | `/usr/lib/ldqnx-64.so.2` | QNX target | ELF interpreter |
| C++ stdlib | `/usr/lib/libc++.so.2` | QNX target | LLVM libc++ |
| C stdlib | `/usr/lib/libc.so.6` | QNX target | libc |
| Math library | `/usr/lib/libm.so.3` | QNX target | libm |
| GCC support | `/usr/lib/libgcc_s.so.1` | QNX target | libgcc_s |
| Security policy | `/usr/lib/libsecpol.so.1` | QNX target | devc-ser8250 dependency |

**Library search path**: QNX 8.0's default runtime search path may not include `/usr/lib`.
Always prefix target binary execution with `LD_LIBRARY_PATH=/usr/lib` in the startup script.

---

## Running Arbitrary Binaries

To run a binary other than the default hello-world:

1. Copy the cross-compiled binary into the working directory (alongside the buildfile).
2. Generate a buildfile with these changes:
   - Replace `/hello = ./hello` with `/<binaryName> = ./<binaryName>`
   - In the startup script, replace `/hello` with `/<binaryName>`
   - Update `display_msg` strings to reflect the binary name
3. Detect all dynamic dependencies with `ntox86_64-objdump -p <binary> | findstr NEEDED`
   and add each as `/usr/lib/<lib> = <lib>` in the buildfile.
4. Always include `ldqnx-64.so.2` and `libsecpol.so.1` (the latter is a fixed dependency
   of `devc-ser8250`).
5. Run `build-ifs.bat` from the working directory, then launch QEMU.

The skill automates steps 1-4 via PowerShell (see SKILL.md Steps 2-4).

---

## Output Parsing Guide

When capturing QEMU serial output, look for these markers:

### Success indicators

- `startup-x86` debug lines appear (e.g. `non UEFI or UEFI+CSM boot`) — kernel started
- No kernel panic or fatal boot error
- `[*] Running /<binaryName> ...` appears — startup script reached target execution
- `[*] Program exited with code 0` — target binary ran to completion

### Target program output

Everything between `[*] Running /<binaryName> ...` and `[*] Program exited`
is the target binary's stdout/stderr.

### Error indicators

| Output | Meaning | Action |
|--------|---------|--------|
| `ldd:FATAL: Could not load library xxx` | Missing shared library | Re-run dependency detection, add lib to buildfile |
| `Unable to start "/xxx"` | Wrong binary path or permissions | Verify buildfile `/<binaryName>` line matches copied file |
| QEMU hangs at `Booting from ROM..` | multiboot IFS not recognized | Check `[virtual=x86_64,multiboot]` in buildfile; verify IFS was generated |
| `Host file 'xxx' not available` (mkifs) | Binary/lib not in working dir | Confirm file was copied to CWD; check filename spelling |
| `Malformed attribute` (mkifs) | Buildfile syntax error | Check bracket attribute syntax `[key=val]` |

---

## Known Limitations

- **x86_64 only**: buildfile and QEMU command are hardcoded for x86_64.
  AArch64 requires a separate buildfile (`[virtual=aarch64le]`) and `qemu-system-aarch64`.
- **No interactive programs**: capture mode uses a timeout + force-kill pattern.
  Interactive or long-running programs need manual QEMU invocation (`run-qemu.bat`).
- **No network**: minimal IFS excludes `io-sock` and NIC drivers. Programs cannot use sockets.
- **Read-only filesystem**: IFS is a read-only memory filesystem. `/tmp` maps to `/dev/shmem`
  (RAM-backed, writable but lost on reboot). No persistent storage.
- **Single binary per run**: each IFS build targets one binary. Multi-program workflows
  require manual buildfile extension.
- **devc-ser8250 may fail**: the serial driver sometimes fails to start due to `libsecpol.so.1`
  search path issues. This does **not** affect program output because the kernel-level serial
  channel (`startup-x86 -D8250`) is already active. The `Unable to start "/dev/ser1"` message
  can be safely ignored.

---

## Troubleshooting Quick Reference

| Symptom | Cause | Fix |
|---------|-------|-----|
| `Host file 'xxx' not available` | Binary/library not copied to working dir | Verify copy step; check filename case and spelling |
| `ldd:FATAL: Could not load library` | Missing NEEDED dependency | Re-run `objdump -p`, add all NEEDED libs to buildfile |
| QEMU hangs at SeaBIOS, no output | multiboot header missing or IFS corrupt | Confirm `[virtual=x86_64,multiboot]`; rebuild IFS |
| `Unable to start "/dev/ser1"` | devc-ser8250 init failure | Harmless — kernel serial still works; ignore |
| QEMU still running after 30s timeout | Target binary blocked or infinite loop | Increase timeout; check program for deadlocks; kill manually |
| `qemu directory not found` | Project root resolution failed | Ensure execution inside the git repo; set `$projectRoot` manually |
| `mkifs: command not found` | QNX_HOST not in PATH | Verify QNX SDP at `%USERPROFILE%\qnx800` or set `QNX_BASE` |
| `qemu-system-x86_64 not found` | QEMU not installed | `winget install --id SoftwareFreedomConservancy.QEMU` |
