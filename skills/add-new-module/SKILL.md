---
name: add-new-module
description: 为 QNX SDP 8.0 C++20 项目添加新的功能模块（可执行文件），并通过 clang-format 格式检查和 CMake 交叉编译构建验证代码质量。适用于用户要求新增一个类似 src/hello 的独立可执行模块、添加 demo/示例程序、实现某个学习阶段的练习代码、或在现有模块中新增源文件后需要验证构建与格式的场景。覆盖模块脚手架生成、src/CMakeLists.txt 注册、clang-format 合规检查、x86_64/aarch64 双架构构建验证、ELF 产物校验全流程。
---

# Add New Module

为 QNX SDP 8.0 C++20 项目添加新的功能模块（独立可执行文件），并强制执行格式检查和构建验证。

## Scope

**Does:**
- 创建符合项目规范的模块目录结构（`src/<name>/{CMakeLists.txt,src/,include/}`）
- 在 `src/CMakeLists.txt` 中注册新模块
- 运行 clang-format 检查/修复代码格式
- 运行 CMake preset 构建（x86_64-debug 为最低验证，必要时扩展到全部 4 个 preset）
- 验证产物为 QNX ELF64 PIE 可执行文件

**Does not:**
- 编写模块的业务逻辑（由调用方/用户提供或另行生成）
- 配置 QNX SDP 安装或 CMake 工具链（假设环境已就绪）
- QEMU 运行验证（使用 `run-qemu-simulation` skill）

## Module Convention

每个模块是一个独立的可执行目标，目录结构：

```
src/<module-name>/
├── CMakeLists.txt      # add_executable(<name> src/main.cpp include/<name>.h)
├── include/
│   └── <name>.h        # 模块头文件（声明，include guard <NAME>_H）
└── src/
    └── main.cpp        # 主源文件（#include "<name>.h"，含 main()）
```

头文件与源文件分离：函数声明在 `include/<name>.h`，实现在 `src/main.cpp`。脚手架自动从 `src/hello` 复制并重命名。

所有模块产物通过顶层 `CMAKE_RUNTIME_OUTPUT_DIRECTORY` 统一输出到 `build/<preset>/` 根目录，可执行文件名即模块名（无 `.exe` 后缀）。模块的实际模板即 `src/hello/`，查看它即可了解完整结构。

## Execution Flow

### Step 1: Scaffold Module

运行脚手架脚本，以 `src/hello` 为模板复制生成新模块：

```cmd
skills\add-new-module\scripts\add-module.bat <module-name>
```

脚本自动：
1. 复制 `src/hello/` 目录结构到 `src/<module-name>/`
2. 重命名 `hello.cpp` → `main.cpp`，`hello.h` → `<module-name>.h`
3. 通过 `rename-template.ps1` 替换：CMakeLists.txt 目标名/注释/源文件路径/头文件路径、main.cpp greeting 字符串和 `#include`、头文件 include guard（`HELLO_H` → `<MODULE_NAME>_H`）
4. 在 `src/CMakeLists.txt` 中追加 `add_subdirectory(<module-name>)`

模板复用 `src/hello` 的完整结构（CMakeLists.txt + include/ + src/），避免重复维护模板代码。修改 `src/hello` 即更新所有未来新模块的起始模板。

如果用户已手动创建文件，跳过此步，直接进入 Step 2 前确认 `src/CMakeLists.txt` 已注册。

### Step 2: Implement / Review Source

写入或审查模块源码。要求：
- C++20，使用 `nto{arch}-g++` 支持的特性（GCC 12.2.0 后端）
- 包含 `<iostream>` 等标准库时注意 QNX target 头文件路径
- 模块名与目录名、可执行目标名、头文件名（`<name>.h`）一致
- 函数声明放 `include/<name>.h`，实现放 `src/main.cpp`，通过 `#include "<name>.h"` 引用
- 头文件使用 `#pragma once` + `#ifndef <NAME>_H` 双重保护

### Step 3: Enforce Format

```cmd
:: 自动修复格式
scripts\format.bat

:: 或仅检查（CI 模式，非零退出码 = 不合规）
scripts\format.bat check
```

格式规则由根目录 `.clang-format` 定义（LLVM 基础，4 空格缩进，100 列宽，指针右对齐）。**构建验证前必须通过 format check。**

### Step 4: Build Verification

最低要求：x86_64-debug preset 构建成功。

```cmd
cmake --preset qnx-x86_64-debug
cmake --build --preset qnx-x86_64-debug
```

或使用一键脚本：

```cmd
scripts\build.bat qnx-x86_64-debug
```

完整验证（双架构 × Debug/Release）：

```cmd
scripts\build.bat
```

也可使用本 skill 的验证脚本一次性完成格式检查 + 构建：

```cmd
skills\add-new-module\scripts\verify-module.bat <module-name>
```

### Step 5: Validate Artifact

构建成功后确认产物：

```
build/x86_64-debug/<module-name>    # ELF64 PIE, x86-64
build/aarch64le-debug/<module-name> # ELF64 PIE, AArch64
```

用 QNX readelf 验证：

```cmd
%QNX_HOST%\usr\bin\ntox86_64-readelf.exe -h build\x86_64-debug\<module-name>
```

预期：`Class: ELF64`，`Type: DYN (Position-Independent Executable file)`，`Machine: Advanced Micro Devices X86-64`（或 AArch64）。

## Quality Gate Checklist

模块交付前必须全部通过：

- [ ] `src/CMakeLists.txt` 已注册 `add_subdirectory(<module-name>)`
- [ ] 模块目录含 `CMakeLists.txt` + `src/main.cpp` + `include/<name>.h`
- [ ] 头文件 include guard 为 `<NAME>_H`，源文件 `#include "<name>.h"`
- [ ] `scripts\format.bat check` 退出码 0（覆盖 .cpp 和 .h）
- [ ] `cmake --build --preset qnx-x86_64-debug` 成功，零错误零警告
- [ ] 产物 `build/x86_64-debug/<module-name>` 存在且为 ELF64 PIE
- [ ] （如涉及 AArch64）`qnx-aarch64le-debug` 同样通过

## Path Conventions

无硬编码用户路径。项目根目录通过 git top-level 或 CWD 解析。脚本位于 `skills/add-new-module/scripts/`，执行时 CWD 应为项目根目录。

## References

- `src/hello/` — 活模板，脚手架复制的起点
- 根目录 `AGENTS.md` — 项目整体规范、模块规范、格式化说明
