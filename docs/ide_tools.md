# QNX 8.0 IDE 与开发工具

> QNX SDP 8.0 提供三种开发方式：Momentics IDE（Eclipse）、QNX Toolkit for VS Code、命令行。
> 最后更新：2026-08-23（C++20 + 原生 GCC 前端，命令行示例更新）

## 1. QNX Momentics IDE（已安装）

### 基本信息

| 项目 | 值 |
|------|-----|
| 版本 | 8.0.3.202602121122 |
| 安装路径 | `C:\QNX\qnxmomenticside` |
| 启动器 | `C:\QNX\qnxmomenticside\qde.exe` |
| 基础平台 | Eclipse Platform 4.35.0（2025-02） |
| 内置 JRE | OpenJDK 21.0.10（`features/com.qnx.tools.jre.win32.x86_64_21.0.10`） |
| 默认工作区 | `%USERPROFILE%\ide-8.0.3-workspace` |
| 内存配置 | -Xms256m / -Xmx4g，G1GC |
| 配置文件 | `qde.ini` |

### 已安装功能模块

| 模块 | 版本 | 用途 |
|------|------|------|
| QNX IDE 核心 | 8.0.3.202602121122 | QNX 项目管理、目标管理、调试集成 |
| QNX IDE 用户指南 | 8.0.0.20260209 | 内置文档 |
| Eclipse CDT | 12.0.0 | C/C++ 开发工具 |
| CDT CMake | 12.0.0 | CMake 构建支持 |
| CDT GNU Build/Debug | 12.0.0 | Makefile 构建 + GDB 调试 |
| CDT GDB JTAG | 12.0.0 | JTAG 硬件调试支持 |
| CDT Memory View | 12.0.0 | 内存查看器 |
| Eclipse Launchbar | 12.0.0 | 构建/运行/调试启动栏 |
| EGit / JGit | 7.2.0 | Git 集成（含 GPG 签名支持） |
| TM Terminal | 12.0.0 | 内置终端（SSH / Serial / Telnet / Local） |
| Eclipse Remote | 12.0.0 | 远程目标连接 |
| Eclipse OCL | 3.22.0 | 模型工具 |
| ECF | 1.7.0 | 通信框架（p2 传输用） |

### 启动方式
- 双击 `C:\QNX\qnxmomenticside\qde.exe`
- 或从开始菜单搜索 "QNX Momentics"
- 首次启动会要求选择工作区（默认 `~/ide-8.0.3-workspace`）

### 注意事项
- 工作区目前只有 `.metadata`，尚未创建任何项目
- Momentics 是传统 Eclipse 方案，功能最全但界面较重
- 适合：大型项目、需要 System Profiler 图形化分析、JTAG 硬件调试

## 2. QNX Toolkit for Visual Studio Code（已安装）

### 概述
QNX 官方推出的 VS Code 扩展，在 VS Code Marketplace 免费提供。将 QNX SDP 集成到 VS Code 中，提供编辑、编译、运行、调试、性能分析的完整工作流。官方文档已将其作为主要示例 IDE。

- 用户指南：https://qnx.com/developers/docs/8.0/com.qnx.doc.qnxtoolkit.user_guide/
- 快速入门：https://qnx.com/developers/docs/8.0/com.qnx.doc.qnxtoolkit.user_guide/topic/quickstart_guide.html
- 免费培训课程：https://devblog.qnx.com/new-qnx-training-qnx-toolkit-for-vs-code/

### 核心功能

**目标管理（Target Navigator）**
- 创建和管理 QNX 目标连接（QEMU / 硬件 / 远程）
- 支持多目标切换

**项目管理**
- 创建新 QNX 项目（模板生成）
- 从 QNX 示例项目生成工程
- 生成 `.vscode` 配置（tasks、launch、intellisense）
- 支持 Makefile 和 CMake 构建系统

**构建与运行**
- 一键构建活动项目
- 编辑器内 Build and Run Current File 按钮
- Launch configurations 集成

**调试**
- 基于 GDB 的调试器集成
- 自动生成 QNX Launch Configurations
- 远程目标调试

**系统监控（Target Monitoring）**
- System Dashboard（系统仪表盘）
- Process Table（进程表）
- Process Info（进程详情）
- 可配置轮询间隔（默认 5 秒）

**性能分析**
- QNX System Information
- QNX System Profiler（内核 trace 捕获与分析）
- Trace Server（默认端口 8042，可自动启动）
- 支持用户自定义事件定义文件

**许可证管理**
- 在 VS Code 内激活/检出 SDP 许可证

**QNX 终端**
- 一键打开已设置好 QNX 环境变量的本地终端

### 命令面板命令（Ctrl+Shift+P）

| 命令 | 说明 |
|------|------|
| QNX: Open QNX Toolkit Walkthrough | 打开配置引导 |
| QNX: Reset the SDP Environment | 重置 SDP 环境变量 |
| QNX: Open QNX Local Terminal | 打开 QNX 终端 |
| QNX: Create New Project... | 创建新项目 |
| QNX: Generate QNX Example Projects... | 从示例生成项目 |
| QNX: Generate Project Template... | 生成项目模板（含构建文件） |
| QNX: Generate .vscode Files... | 生成 VS Code 配置 |
| QNX: Build Active Project | 构建活动项目 |
| QNX: Generate QNX Launch Configurations | 生成调试配置 |
| QNX: Open a Target Monitoring View | 打开目标监控视图 |
| QNX: Activate QNX Toolkit License | 激活许可证 |
| QNX: Checkout QNX Toolkit License | 检出许可证 |

### 关键设置项

| 设置 | 默认值 | 说明 |
|------|--------|------|
| `qnx.sdpPath` | （需配置） | QNX SDP 安装路径，如 `%USERPROFILE%\qnx800` |
| `qnx.arch` | `x86_64` | 默认目标架构（可选 `aarch64le`） |
| `qnx.config.defaultProjectsRoot` | `~/qnxprojects` | 项目/目标/示例默认根目录 |
| `qnx.targets.list` | `[]` | 已配置目标列表 |
| `qnx.targets.defaultTarget` | （空） | 默认目标 |
| `qnx.sysinfo.pollInterval` | `5` | 系统信息轮询间隔（秒） |
| `qnx.traceServer.port` | `8042` | Trace Server 端口 |
| `qnx.traceServer.startOnActivation` | `false` | 激活时自动启动 Trace Server |
| `qnx.debugShortcut` | `true` | 编辑器内显示 Build and Run 按钮 |
| `qnx.config.autoUpdateCppDefaults` | `true` | 切换 SDP 路径时自动更新 C/C++ 配置 |

### 安装方式
1. 打开 VS Code
2. 进入 Extensions（Ctrl+Shift+X）
3. 搜索 "QNX Toolkit"
4. 安装后点击侧边栏 QNX 图标，运行 Walkthrough 配置
5. 设置 `qnx.sdpPath` 为 QNX SDP 安装路径（默认 `%USERPROFILE%\qnx800`）
6. 选择目标架构（x86_64 用于 QEMU，aarch64le 用于 Raspberry Pi）

### 当前状态
- **已安装**：`qnx.qnx-vscode-1.1.0`（位于 `~/.vscode/extensions`）
- 已复用现有 SDP 8.0 工具链和许可证，无需额外配置
- 已在 hello-world 项目中生成 `.vscode/` 配置（qnx_properties.json、tasks.json、launch.json、c_cpp_properties.json）
- 项目声明双架构支持：`x86_64` + `aarch64le`，构建类型 CMake
- CMake 3.31.6 + Ninja 1.12.1 已通过 VS2022 Community 安装并加入用户 PATH
- 项目内 CMake 工具链文件：
  - `cmake/qnx800-x86_64.cmake`
  - `cmake/qnx800-aarch64le.cmake`
- `CMakePresets.json`（4 个 preset：双架构 × Debug/Release），命令行与 VS Code CMake Tools 均可直接选用
- 交叉编译已实测通过：两个架构均生成正确的 ELF64 PIE 可执行文件

## 3. 命令行工具（已可用）

不依赖任何 IDE，直接使用：

```cmd
:: CMake 构建（preset 自包含环境，无需预先设置）
cmake --preset qnx-x86_64-debug
cmake --build --preset qnx-x86_64-debug

:: 直接调用编译器 / 镜像构建 / 调试时，先 source SDP 环境
%QNX_BASE%\qnxsdp-env.bat

:: 编译（原生 GCC 前端，C++20）
ntox86_64-g++ -std=c++20 src/hello/src/hello.cpp -o hello
ntoaarch64-g++ -std=c++20 src/hello/src/hello.cpp -o hello

:: 镜像构建
mkqnximage --type=qemu --ssh-ident=%USERPROFILE%\.ssh\id_ed25519.pub

:: 调试
ntox86_64-gdb ./hello
```

## 4. 三种方式对比

| 特性 | Momentics IDE | VS Code Toolkit | 命令行 |
|------|--------------|-----------------|--------|
| 安装状态 | 已安装 | 已安装 | 已可用 |
| 基础平台 | Eclipse 4.35 + JRE 21 | VS Code | 终端 |
| 项目模板/向导 | 有 | 有 | 手动 |
| C/C++ 编辑 | CDT | VS Code C/C++ 扩展 | 任意编辑器 |
| 构建系统 | Makefile / CMake | Makefile / CMake | make / cmake |
| 调试器 | GDB（含 JTAG） | GDB | GDB |
| System Profiler | 有 | 有 | traceprinter 等 |
| 目标管理 | 有 | 有 | 手动 SSH/qconn |
| 系统监控 | 有 | 有 | 命令行（pidin 等） |
| Git 集成 | EGit | 内置 | git CLI |
| 终端 | SSH/Serial/Telnet | 集成终端 | 原生 |
| 资源占用 | 较重（4GB heap） | 轻量 | 最轻 |
| 适合场景 | 大型传统项目、硬件调试 | 日常开发、现代工作流 | CI/CD、脚本化 |

## 5. 建议

- **入门阶段**：直接使用已安装的 VS Code QNX Toolkit，与你现有的 VS Code 工作流一致，官方也在主推
- **深度分析**：需要 System Profiler 图形化 trace 分析时用 Momentics
- **构建/CI**：命令行 + CMake Presets（自包含环境）最可靠
- 两者可共存，共用同一个 SDP 8.0 安装和许可证，互不冲突
