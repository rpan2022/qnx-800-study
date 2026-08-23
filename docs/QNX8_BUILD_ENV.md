# QNX SDP 8.0 开发环境备忘

> 供后续 Agent 会话快速了解 QNX 8.0 编译环境状态。
> 最后更新：2026-08-23（C++20 升级 + 原生 GCC 前端替换 qcc/q++ 驱动，消除 `-lang-c++` 弃用警告）

## 1. 安装概览

| 组件 | 路径 | 版本/状态 |
|------|------|-----------|
| QNX SDP 8.0 | `%QNX_BASE%`（默认 `%USERPROFILE%\qnx800`） | 8.0.0，已安装 |
| QNX Software Center | `C:\QNX\QNX Software Center` | 2025-01 构建 |
| QNX Momentics IDE | `C:\QNX\qnxmomenticside` | 基于 Eclipse，启动器 `qde.exe` |
| 许可证 | `%USERPROFILE%\.qnx\license\` | QNX Everywhere 非商业许可证，已激活 |
| QSC 配置 | `%USERPROFILE%\.qnx\qconfig\com.qnx.qnx800_1.xml` | 安装名 `qnx800` |

> CMake Presets 自包含 QNX 环境（基于 `%USERPROFILE%\qnx800` 默认路径），无需预先设置环境变量。直接调用编译器时需 source SDP 自带的 `qnxsdp-env.bat`。

## 2. 环境变量（关键）

CMake Presets 已内置 QNX 环境变量（基于 `%USERPROFILE%\qnx800`），运行 `cmake --preset` 时自动生效，**无需手动设置**。

直接调用编译器或其他 QNX 工具（不走 CMake）时，使用 SDP 自带脚本：

```cmd
%QNX_BASE%\qnxsdp-env.bat
```

该脚本设置以下变量：

| 变量 | 值 |
|------|-----|
| `QNX_BASE` | SDP 根目录（自动检测或参数指定） |
| `QNX_TARGET` | `%QNX_BASE%\target\qnx` |
| `QNX_HOST` | `%QNX_BASE%\host\win64\x86_64` |
| `QNX_CONFIGURATION_EXCLUSIVE` | `%USERPROFILE%\.qnx` |
| `QNX_CONFIGURATION` | `%USERPROFILE%\.qnx` |
| `MAKEFLAGS` | `-I%QNX_TARGET%\usr\include` |
| `PYTHONDONTWRITEBYTECODE` | `1` |

PATH 追加（仅当前终端）：
- `%QNX_HOST%\usr\bin`
- `%QNX_BASE%\host\common\bin`

也可直接使用 SDP 自带脚本：
```cmd
%QNX_BASE%\qnxsdp-env.bat
```

## 3. 工具链

- **编译器**：原生 GCC 前端 `nto{arch}-gcc`（C）/ `nto{arch}-g++`（C++），GCC 12.2.0 后端，支持 C++17/20
- **传统驱动**：`qcc`/`q++`（仍可用，但 SDP 8.0 中 `-lang-c++` 已弃用，会产生警告；本模板使用原生 GCC 前端）
- **调试器**：GDB 14.2
- **binutils**：2.43.0
- **make**：GNU Make（`make.exe`）

### 支持的编译目标

| 原生编译器前缀 | 目标架构 | 用途 |
|---------------|---------|------|
| `ntox86_64-gcc/g++` | x86_64 | QEMU x86_64 虚拟目标（默认） |
| `ntoaarch64-gcc/g++` | AArch64 小端 | Raspberry Pi 4/5、ARM 开发板 |

工具链完整前缀：
- x86_64：`ntox86_64-gcc`、`ntox86_64-g++`、`x86_64-pc-nto-qnx8.0.0-*`
- AArch64：`ntoaarch64-gcc`、`ntoaarch64-g++`、`aarch64-unknown-nto-qnx8.0.0-*`

### 编译示例

```cmd
:: 先设置环境（直接用编译器时才需要，CMake preset 不需要）
%QNX_BASE%\qnxsdp-env.bat

:: 编译 x86_64 目标（QEMU 用）
ntox86_64-gcc hello.c -o hello_x86_64

:: 编译 AArch64 目标（Raspberry Pi 用）
ntoaarch64-gcc hello.c -o hello_aarch64

:: C++ 编译（C++20，consteval 演示）
ntox86_64-g++ -std=c++20 src/hello/src/hello.cpp -o hello_cpp
```

## 4. Target 目录结构

```
%QNX_BASE%\target\qnx\
├── aarch64le\     # ARM64 目标头文件和库
├── x86_64\        # x86_64 目标头文件和库
├── etc\           # 目标系统配置
├── sbin\          # 系统二进制
└── usr\           # 用户空间库、头文件、工具
```

Host 工具同时包含 win64 和 linux 版本（linux 版本供 WSL2 使用）：
```
%QNX_BASE%\host\
├── win64\x86_64\  # Windows 主机工具
├── linux\x86_64\  # Linux 主机工具（WSL2 用）
└── common\bin\    # 跨平台通用工具
```

## 5. 已安装 Target 包清单

### 核心系统
- 微内核核心（microkernel.core）、kdumper、libslog2、slogger2
- 进程管理、slm（system launch monitor）、shutdown
- libc、libm、C++ 标准库（18.0.0）、libregex、libxml2

### 网络
- io-sock 网络栈（QNX 8.0 唯一网络栈）
- OpenSSH、tcpdump、iperf2/3、curl、NFS client、NTP、mdnsresponder
- 网卡驱动：virtio（QEMU）、genet（Pi 4）、cgem、dwceqos、ffec、USB 网络
- PHY 驱动：多种（brgphy、adinphy 等）

### 文件系统
- extfs、dosfs、qnx6fs、squashfs、udffs、cndfs、flash3
- 压缩：zstd、lz4、lzma、bzip2、libz、lzo2
- 镜像工具：mkifs、mkxfs、mkqfs、mkqnx6fsimg、mkshadow、dumpifs、dumpefs

### 图形与多媒体
- Screen Graphics 框架（screen.base）
- 视频采集（video_capture）、Kalman 触摸滤波
- 设备输入（devh）、键盘驱动

### 安全
- OpenSSL 3.0、qcrypto 框架、PKCS#11、cryptodev
- secpol 安全策略、PAM 认证、随机数生成器、TCG

### 硬件与连接
- CAN 总线（connectivity.can）
- I2C、SPI BSP 驱动
- DMA、DVFS、Flash 驱动
- PCI 子系统（含 x86 硬件支持）
- 字符设备、串口（devc、io_char）

### 开源包（OSR）
- toybox 0.8.11（命令行工具）
- bsdtar 3.8.1、less、libffi
- sqlite3、Python 3.13（host linux 版）

## 6. CMake 交叉编译

项目使用 CMake Presets + Ninja，工具链文件位于项目内 `cmake/` 目录：

```cmd
:: 列出 preset
cmake --list-presets

:: 配置 + 构建（preset 自包含环境，无需预先设置）
cmake --preset qnx-x86_64-debug
cmake --build --preset qnx-x86_64-debug
```

或一键构建：
```cmd
scripts\build.bat              :: 全部 4 个 preset
scripts\build.bat qnx-x86_64-debug
```

工具链文件 `cmake/qnx800-{x86_64,aarch64le}.cmake` 具备三级路径解析：环境变量 → QNX_BASE 推导 → `~/qnx800` 默认回退，并在 CMake 进程中导出 QNX_HOST/QNX_TARGET 供原生编译器使用。

## 7. 验证状态

2026-08-23 已通过实际编译验证（C++20 + 原生 GCC 前端）：

```cpp
// hello.cpp
#include <iostream>
#include <string_view>

consteval std::string_view make_greeting() {
    return "Hello QNX SDP 8.0 (C++20)";
}

int main() {
    constexpr auto greeting = make_greeting();
    std::cout << greeting << '\n';
    return 0;
}
```

- `ntox86_64-g++ -std=c++20 src/hello/src/hello.cpp -o hello` — 成功，ELF x86-64 PIE，零警告
- `ntoaarch64-g++ -std=c++20 src/hello/src/hello.cpp -o hello` — 成功，ELF AArch64 PIE，零警告
- CMake preset 交叉编译 — x86_64 + aarch64le 均生成 ELF64 PIE（Debug/Release 共 4 个 preset）

## 8. 待办 / 注意事项

### 已完成
- [x] QNX Toolkit for VS Code 已安装（`qnx.qnx-vscode` v1.1.0），并生成 `.vscode/` 项目配置
- [x] CMake 3.31.6 + Ninja 1.12.1（VS2022 Community 自带）已加入用户 PATH
- [x] 项目内 CMake 工具链文件：`cmake/qnx800-{x86_64,aarch64le}.cmake`（可移植，无硬编码）
- [x] `CMakePresets.json`（4 个 preset：双架构 × Debug/Release），自包含环境（基于 `$penv{USERPROFILE}` + `$penv{ProgramFiles}`）
- [x] 一键构建脚本 `scripts/build.bat`
- [x] `.gitignore` 配置
- [x] CMake 交叉编译已实测通过（x86_64 + aarch64le，均生成 ELF64 PIE）
- [x] 项目从 C11 迁移到 C++20（`hello.c` → `hello.cpp`，`CMAKE_CXX_STANDARD 20`，consteval 演示）
- [x] 工具链从 `qcc/q++` 驱动切换为原生 `nto{arch}-gcc/g++` 前端，消除 `-lang-c++` 弃用警告

### 待办
- [ ] 尚未创建 QEMU 虚拟目标（`mkqnximage --type=qemu`）
- [ ] 尚未在 WSL2 中配置 linux host 工具链
- [ ] 尚未安装 Raspberry Pi BSP（如有硬件需求）

## 9. 有用链接

- QNX Everywhere 免费 License：https://www.qnx.com/getqnx
- QNX SDP 8.0 官方文档：https://www.qnx.com/developers/docs/8.0/
- Getting Started 指南：https://qnx.com/developers/docs/8.0/com.qnx.doc.neutrino.getting_started/topic/about.html
- 官方 Codelabs：https://qnx.github.io/codelabs/
- QNX GitHub：https://github.com/qnx
- QNX 开发者博客：https://devblog.qnx.com/
- WSL2 使用指南：https://devblog.qnx.com/using-qnx-with-wsl2/
- 社区：Discord（QNX Everywhere）、Reddit r/qnx
