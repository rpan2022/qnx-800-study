# QNX SDP 8.0 C++20 学习模板

基于 CMake + Ninja 的 QNX 8.0 跨平台交叉编译模板，支持 x86_64（QEMU）和 AArch64（Raspberry Pi）双架构，开箱即用，无硬编码路径。

## 特性

- **C++20** 项目（GCC 12.2.0 后端，原生 `nto{arch}-g++` 编译器）
- **双架构**：x86_64（QEMU 虚拟目标）+ AArch64（Raspberry Pi 4/5）
- **CMake Presets** 自包含环境变量，无需预先 source 任何脚本
- **可移植**：零硬编码用户路径，换机器/换用户直接构建
- **一键批量构建**：`scripts/build.bat` 一次构建全部 4 个 preset
- **VS Code 就绪**：QNX Toolkit + CMake Tools 扩展共存，配置已生成

## 快速开始

### 前置条件

| 组件 | 要求 |
|------|------|
| QNX SDP 8.0 | 安装到 `%USERPROFILE%\qnx800`（默认位置） |
| CMake | 3.20+（VS2022 自带，通过 `.env` 中 `CMAKE_EXE` 指定路径，无需在系统 PATH） |
| Ninja | VS2022 自带（`load-env.bat` 自动追加到 PATH） |
| 许可证 | QNX Everywhere 非商业授权（免费：https://www.qnx.com/getqnx） |

### 构建

```cmd
:: 全部 4 个 preset（双架构 × Debug/Release）
scripts\build.bat

:: 单个 preset
cmake --preset qnx-x86_64-debug
cmake --build --preset qnx-x86_64-debug
```

产物位于 `build/<preset名>/hello`（ELF64 PIE，无 .exe 后缀）。

### 可用 Preset

| Preset | 架构 | 构建类型 | 目标 |
|--------|------|---------|------|
| `qnx-x86_64-debug` | x86_64 | Debug | QEMU 虚拟目标 |
| `qnx-x86_64-release` | x86_64 | Release | QEMU 虚拟目标 |
| `qnx-aarch64le-debug` | AArch64 | Debug | Raspberry Pi 4/5 |
| `qnx-aarch64le-release` | AArch64 | Release | Raspberry Pi 4/5 |

## 项目结构

```
.
├── README.md                 # 本文件（学习模板入口）
├── AGENTS.md                 # AI 助手项目指令（含 SDP 环境、工具链、Target 包清单）
├── .env                      # 本机环境变量（gitignore，不提交）
├── .env-demo                 # 环境变量模板（提交 git）
├── CMakeLists.txt            # 顶层 CMake（全局 C++20 设置 + 模块汇总）
├── CMakePresets.json         # 4 个 preset，自包含环境
├── .gitignore
├── .clang-format            # clang-format 配置（LLVM 基础，C++20，4 空格缩进）
├── .clang-format-ignore     # 批量格式化排除路径
├── cmake/                    # 项目内工具链文件（可移植）
│   ├── qnx800-x86_64.cmake
│   └── qnx800-aarch64le.cmake
├── src/                      # 功能模块（每个子目录 = 一个独立可执行文件）
│   ├── CMakeLists.txt        # 模块汇总（add_subdirectory）
│   └── hello/                # 模块：C++20 consteval 问候演示
│       ├── CMakeLists.txt
│       ├── include/          # 模块头文件（预留）
│       └── src/
│           └── hello.cpp
├── scripts/
│   ├── build.bat             # 一键批量构建 / 清理（自动 load-env）
│   ├── load-env.bat          # 加载 .env（无参=加载到终端；带参=加载后执行命令）
│   ├── run-qemu-auto.ps1     # QEMU x86_64 自动化运行（构建IFS→启动→捕获输出→自动退出）
│   └── format.bat            # clang-format 批量格式化 / 检查
├── todo/                     # 学习路线与任务追踪
│   └── study-00-roadmap.md   # 总路线图（应用场景、阶段路径、进阶方向、Rust、资源）
├── qemu/                     # QEMU 运行时工作目录
├── .vscode/                  # VS Code 配置（QNX Toolkit 生成）
└── docs/
    └── ide_tools.md          # Momentics IDE / VS Code Toolkit / 命令行对比
```

### 新增模块

每个功能模块独立成一个可执行文件，放在 `src/<模块名>/` 下：

```
src/<module-name>/
├── CMakeLists.txt            # add_executable(<module-name> src/...)
├── include/                  # 模块头文件（可选）
└── src/
    └── main.cpp              # 或其他源文件
```

然后在 `src/CMakeLists.txt` 中加一行 `add_subdirectory(<module-name>)`。所有模块的可执行文件统一输出到 `build/<preset>/` 根目录。

### 代码格式化

项目使用 clang-format 统一 C/C++ 风格（配置见根目录 `.clang-format`：LLVM 基础、C++20、4 空格缩进、100 列宽、指针右对齐）。

```cmd
:: 批量格式化 src/ 下所有源文件
scripts\format.bat

:: 只检查不修改（CI 用，返回非零表示有文件需格式化）
scripts\format.bat check
```

VS Code 安装 C/C++ 扩展后，保存文件即自动格式化（`.vscode/settings.json` 已启用 `formatOnSave`）。clang-format 可通过 LLVM 安装，或直接使用 VS Code 扩展内置版本。

## 文档索引

| 文档 | 内容 | 适合阶段 |
|------|------|---------|
| [AGENTS.md](AGENTS.md) | SDP 安装、环境变量、工具链详解、Target 包清单、CMake 交叉编译配置 | 环境搭建 |
| [docs/ide_tools.md](docs/ide_tools.md) | Momentics IDE / VS Code Toolkit / 命令行三种开发方式对比与配置 | 工具选择 |
| [todo/study-00-roadmap.md](todo/study-00-roadmap.md) | QNX 应用场景、学习路线、进阶方向、Rust 支持调研、官方资源 | 学习规划 |

## 学习路线概览

详细路线见 [todo/study-00-roadmap.md](todo/study-00-roadmap.md)。

| 阶段 | 内容 | 关键产出 |
|------|------|---------|
| W1 | 环境搭建 + QEMU 虚拟目标 | Hello World 编译运行 |
| W2 | 消息传递（QNX 灵魂） | Client/Server IPC 程序 |
| W3 | 官方 Codelabs 实战 | 2-3 个 codelab 完成 |
| W4 | 资源管理器（设备驱动基础） | `/dev/` 下自定义设备 |
| W5 | GPIO / Screen 图形示例 | 硬件交互 demo |
| W6 | ROS 2 / AI 推理集成 | 进阶项目 |
| W7+ | 选方向深入 | 个人项目 |

## 工具链

- **编译器**：原生 GCC 前端 `nto{arch}-gcc/g++`（GCC 12.2.0 后端，支持 C++17/20）
- **调试器**：GDB 14.2
- **binutils**：2.43.0
- **构建系统**：CMake + Ninja

> SDP 8.0 中传统 `qcc/q++` 驱动的 `-lang-c++` 选项已弃用，本模板直接使用原生 GCC 前端，零警告。

## 非默认安装位置

QNX 装在 `%USERPROFILE%\qnx800` 以外时，创建 `CMakeUserPresets.json`（已 gitignore）覆盖 `QNX_BASE`。详见 [AGENTS.md](AGENTS.md#非默认安装位置)。

## 许可证

QNX Everywhere 非商业授权（免费）。详见 https://www.qnx.com/getqnx

## 官方资源

- [QNX SDP 8.0 文档](https://www.qnx.com/developers/docs/8.0/)
- [官方 Codelabs](https://qnx.github.io/codelabs/)
- [QNX GitHub](https://github.com/qnx)
- [开发者博客](https://devblog.qnx.com/)
- [Getting Started（Rob Krken 经典入门）](https://qnx.com/developers/docs/8.0/com.qnx.doc.neutrino.getting_started/topic/about.html)
