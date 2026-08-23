# AGENTS.md

QNX SDP 8.0 C++20 hello-world 项目，用于验证跨平台 QNX 8.0 C++ 交叉编译环境。
项目已做可移植化处理：无硬编码用户路径，CMake Presets 自包含环境（基于 `%USERPROFILE%`），VS Code 开箱即用。

## 快速构建

### CMake Presets（VS Code / 命令行通用）

Preset 已内置 QNX 环境变量和 Ninja 路径（基于 `%USERPROFILE%` 自动解析），**无需预先 source 任何脚本**：

```cmd
cmake --preset qnx-x86_64-debug      :: QEMU x86_64, Debug
cmake --build --preset qnx-x86_64-debug

cmake --preset qnx-aarch64le-debug   :: Raspberry Pi AArch64, Debug
cmake --build --preset qnx-aarch64le-debug
```

VS Code CMake Tools 扩展：直接在状态栏选择 preset，点 Build 即可。

### 一键批量构建

```cmd
scripts\build.bat                       :: 构建全部 4 个 preset
scripts\build.bat qnx-x86_64-debug      :: 构建指定 preset
scripts\build.bat clean                 :: 清理 build/
```

可用 preset：`qnx-x86_64-debug` / `qnx-x86_64-release` / `qnx-aarch64le-debug` / `qnx-aarch64le-release`。

产物输出到 `build/<preset名>/hello`（ELF64 PIE，无 .exe 后缀）。

## 环境变量（Preset 自包含）

CMake Presets 自动设置以下变量（基于 `%USERPROFILE%\qnx800` 默认安装位置）：

| 变量 | 值 |
|------|-----|
| `QNX_BASE` | `%USERPROFILE%\qnx800` |
| `QNX_HOST` | `%USERPROFILE%\qnx800\host\win64\x86_64` |
| `QNX_TARGET` | `%USERPROFILE%\qnx800\target\qnx` |
| `PATH` | 追加 QNX 工具链 + VS2022 Ninja（Community/Pro/Enterprise/BuildTools 全版本自动检测） |

工具链文件 `cmake/qnx800-*.cmake` 具备三级解析：环境变量 → `QNX_BASE` 推导 → `~/qnx800` 默认回退，并在 CMake 进程中导出 `QNX_HOST`/`QNX_TARGET` 供原生编译器使用。

## 非默认安装位置

QNX 装在 `%USERPROFILE%\qnx800` 以外的路径时，创建 `CMakeUserPresets.json`（已 gitignore）：

```json
{
  "version": 6,
  "configurePresets": [{
    "name": "qnx-x86_64-debug",
    "inherits": "qnx-x86_64-debug",
    "environment": { "QNX_BASE": "D:\\custom\\qnx800" }
  }],
  "buildPresets": [{
    "name": "qnx-x86_64-debug",
    "configurePreset": "qnx-x86_64-debug",
    "environment": { "QNX_BASE": "D:\\custom\\qnx800" }
  }]
}
```

## 关键路径

| 项 | 路径 |
|----|------|
| CMake 工具链文件（项目内） | `cmake/qnx800-{x86_64,aarch64le}.cmake` |
| QNX SDP 8.0 | 默认 `%USERPROFILE%\qnx800`（可通过 CMakeUserPresets.json 覆盖） |
| CMake / Ninja | Preset 自动检测 VS2022 各版本路径，追加到 PATH |
| 一键构建脚本 | `scripts/build.bat` |

工具链版本：原生 GCC 前端 `nto{arch}-gcc/g++`（GCC 12.2.0 后端，支持 C++17/20）。SDP 8.0 中 `qcc/q++` 驱动的 `-lang-c++` 已弃用，故直接使用原生编译器。GDB 14.2，binutils 2.43.0。许可证为 QNX Everywhere 非商业授权。

## 项目结构

```
.
├── README.md                 # 学习模板入口（快速开始、文档索引、学习路线）
├── CMakeLists.txt          # 顶层 CMake（全局 C++20 设置 + 模块汇总）
├── CMakePresets.json       # 4 个 preset（双架构 × Debug/Release），自包含环境
├── .gitignore
├── .clang-format            # clang-format 配置（LLVM 基础，C++20，4 空格缩进）
├── .clang-format-ignore     # 批量格式化时排除的路径
├── cmake/                  # 项目内工具链文件（可移植，三级路径解析）
│   ├── qnx800-x86_64.cmake
│   └── qnx800-aarch64le.cmake
├── src/                    # 功能模块（每个子目录 = 一个独立可执行文件）
│   ├── CMakeLists.txt      # 模块汇总（add_subdirectory）
│   └── hello/              # 模块：C++20 consteval 问候演示
│       ├── CMakeLists.txt
│       ├── include/        # 模块头文件（预留）
│       └── src/
│           └── hello.cpp
├── scripts/
│   ├── build.bat           # 一键批量构建 / 清理
│   └── format.bat          # clang-format 批量格式化 / 检查
├── qemu/                   # QEMU 运行时工作目录（生成 IFS 镜像、复制二进制、输出日志）
├── skills/
│   ├── run-qemu-simulation/    # QEMU 仿真 Skill（运行 ELF、捕获串口输出）
│   │   ├── SKILL.md
│   │   ├── scripts/            # build-ifs.bat / run-qemu.bat / qemu-x86_64.build
│   │   └── references/         # qemu-technical-notes.md
│   └── add-new-module/ # 功能模块 Skill（脚手架 + 格式检查 + 构建验证）
│       ├── SKILL.md
│       ├── scripts/            # add-module.bat / verify-module.bat
│       └── references/         # module-templates.md
├── .vscode/                # QNX Toolkit 扩展生成的配置
└── docs/
    ├── QNX8_BUILD_ENV.md   # SDP 安装、环境变量、工具链、Target 包清单
    ├── ide_tools.md        # Momentics IDE / VS Code Toolkit / 命令行对比
    └── research_application.md  # 学习路线、研究方向、Rust 支持调研
```

### 模块规范

每个功能模块是一个独立的可执行目标，放在 `src/<模块名>/` 下，包含自己的 `CMakeLists.txt`、`src/`（源文件）和可选的 `include/`（头文件）。新增模块时在 `src/CMakeLists.txt` 中添加 `add_subdirectory(<模块名>)`。所有模块的可执行文件通过顶层 `CMAKE_RUNTIME_OUTPUT_DIRECTORY` 统一输出到 `build/<preset>/` 根目录。

## 代码格式化

项目使用 **clang-format** 统一 C/C++ 代码风格，配置文件为根目录 `.clang-format`（基于 LLVM，C++20，4 空格缩进，100 列宽，指针右对齐 `Type* var`）。

- **VS Code**：安装 C/C++ 扩展（`ms-vscode.cpptools`），保存文件时自动格式化（`formatOnSave` 已在 `.vscode/settings.json` 启用）。
- **命令行批量格式化**：`scripts\format.bat`（格式化 `src/` 下所有 `.cpp/.h`）。
- **CI 检查模式**：`scripts\format.bat check`（只报告不修改，返回非零退出码表示有文件需格式化）。
- clang-format 不在 PATH 时，脚本会提示安装 LLVM 或使用 VS Code 扩展内置版本。

## 可移植性说明

- 项目内**不包含任何硬编码用户路径**（如 `C:\Users\xxx\`）。
- CMake Presets 通过 `$penv{USERPROFILE}` 和 `$penv{ProgramFiles}` 自动解析路径，换用户/换机器零修改。
- configure preset 和 build preset 均内置环境变量（QNX_BASE/QNX_HOST/QNX_TARGET/PATH），确保 `cmake --build` 阶段编译器也能找到工具链。
- 工具链文件位于项目 `cmake/` 目录，使用 `${sourceDir}` 相对路径引用，不依赖 SDP 安装目录下的 cmake 文件。
- Ninja 路径覆盖 VS2022 全部四个版本（Community/Professional/Enterprise/BuildTools），不存在的路径无害忽略。
- 换机器 / 换用户时：安装 QNX SDP 8.0 到默认位置 → 直接 `cmake --preset` 构建，无需修改任何项目文件。

## 注意事项

- 未使用 `mkqnximage --type=qemu` 创建官方虚拟目标；QEMU 仿真通过手动构建 multiboot IFS + `qemu-system-x86_64 -kernel` 实现，详见 `skills/run-qemu-simulation/`。
- VS Code 中 QNX Toolkit 扩展（`qnx.qnx-vscode` v1.1.0）和 CMake Tools 扩展共存，共用同一套 CMakeLists.txt 和工具链文件。
- `cmake` 需在系统 PATH 中（VS2022 安装时可选添加，或独立安装 CMake）。Preset 内置的 PATH 仅在 cmake 子进程内生效，不影响终端本身。
- `CMakeUserPresets.json` 已加入 .gitignore，用于个人路径覆盖。
