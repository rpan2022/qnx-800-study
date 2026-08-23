# QNX 8.0 研究方向与应用场景

> 入门学习路线、官方资源、进阶方向与 Rust 支持调研。
> 创建日期：2026-08-23，后续逐步细化。

## 1. QNX 8.0 应用场景

QNX 是基于微内核架构的实时操作系统（RTOS），由 BlackBerry QNX 开发，40+ 年历史。2024 年底通过 QNX Everywhere 计划向个人非商业用户免费开放 SDP 8.0。

| 领域 | 典型应用 | 关键需求 |
|------|---------|---------|
| 汽车 | 数字座舱（IVI）、ADAS、自动驾驶域控制器、仪表 | ISO 26262 ASIL-D 功能安全、确定性实时 |
| 工业自动化 | PLC、机器控制器、机器人控制器 | IEC 61508 SIL 认证、高可靠性 |
| 医疗设备 | 呼吸机、医疗影像设备、手术机器人 | IEC 62304 Class C、故障隔离 |
| 轨道交通 | 列车控制系统 | 极高可用性 |
| 航空航天/国防 | 飞控、航电系统 | 硬实时、容错 |
| 边缘 AI | 实时 AI 推理 + 控制融合（i.MX9 + QNX 8 + ITTIA DB） | AI 管线不干扰控制系统、确定性执行 |

**QNX Hypervisor 8.0** 也已免费开放：单芯片上同时运行 QNX（安全关键）+ Linux/Android（信息娱乐），互不干扰。

### 与自动驾驶仿真工作的关联
QNX 是车载域控制器事实标准 OS（BMW 等车企座舱/ADAS 域控大量使用）。学习 QNX 有助于理解目标硬件上软件的真实运行环境。

## 2. 入门学习路径

### 阶段 0：环境搭建（已完成 Windows 部分）
- [x] Windows 主机安装 SDP 8.0（详见 `QNX8_BUILD_ENV.md`）
- [ ] WSL2 配置 linux host 工具链
- [ ] 创建 QEMU 虚拟目标（无需硬件）
- [ ] （可选）Raspberry Pi 4/5 BSP 刷写

### 阶段 1：Hello World & 基础概念（1 周）
**必读官方文档：**
- Getting Started with the QNX OS — Rob Krten 经典入门书，对话风格
  https://qnx.com/developers/docs/8.0/com.qnx.doc.neutrino.getting_started/topic/about.html
- System Architecture
  https://www.qnx.com/developers/docs/8.0/com.qnx.doc.neutrino.sys_arch/
- Programmer's Guide
  https://www.qnx.com/developers/docs/8.0/com.qnx.doc.neutrino.prog/

**关键概念：**
- Host vs Target 模型
- POSIX 兼容性（Linux C/C++ 经验直接可用）
- 进程、线程、调度策略

### 阶段 2：消息传递（1-2 周）— QNX 灵魂
QNX 最核心概念，官方文档称"最重要的章节"：
- 微内核：内核只提供线程调度、消息传递、中断、定时器；文件系统/驱动/网络栈全在用户态
- 消息传递原语：`MsgSend()` / `MsgReceive()` / `MsgReply()` — 同步、拷贝、天然优先级继承
- Channel / Connection 模型
- Pulse（非阻塞短消息）
- 优先级继承（解决优先级反转）

**练习：** 写 client/server 程序，client 发消息 → server 处理 → 回复。

### 阶段 3：资源管理器（2-3 周）
QNX "一切皆文件"——设备驱动即资源管理器，通过路径名（如 `/dev/ser1`）暴露服务，客户端用标准 `open/read/write` 访问。
- 官方文档：Writing a Resource Manager
  https://www.qnx.com/developers/docs/8.0/com.qnx.doc.neutrino.resmgr/
- 包含单线程、多线程完整骨架代码
- 这是 QNX 驱动开发的基础

## 3. 官方示例与动手资源

### GitHub 官方组织：https://github.com/qnx

| 仓库 | 内容 | 适合阶段 |
|------|------|---------|
| qnx/codelabs | 15 个官方交互式教程（在线：https://qnx.github.io/codelabs/） | 入门→进阶 |
| qnx/Workshop | 交通灯 Workshop（C + Python），含幻灯片 PDF，Raspberry Pi GPIO | 入门 |
| qnx/Raspberry-Pi-Hardware-Component-Samples | Pi 上 GPIO 传感器示例（C/Python） | 入门 |
| qnx/qnx-posix-publish-subscribe | QNX Signal Framework（发布-订阅） | 进阶 |
| qnx/Baby-Robot-Arm-with-Gamepad-Control | ROS 2 + QNX 8.0 控制 6-DOF 机械臂（Pi 4/5） | 进阶 |
| qnx-ports | 大量开源软件移植到 QNX | 参考 |

### 官方 Codelabs 精选

**Beginner：**
- 获取免费非商业 License
- QEMU/WSL2 上运行 Quick Start Target Image（QSTI）
- Godot 跑 Pong 游戏
- Raspberry Pi 5 多摄像头配置
- QNX Developer Desktop 上使用 Claude Code

**Intermediate：**
- apk 包管理器交叉编译 C/GTK4 应用
- 移植 Alpine Linux 包到 QNX 8.0
- 构建 Epiphany 浏览器
- llama.cpp + Vulkan GPU 加速跑 LLM 推理
- 构建游戏 Maelstrom

**Advanced：**
- MediaPipe 摄像头示例（native QNX API）

### 社区资源
- Discord：QNX Everywhere 官方社区
- Reddit：https://reddit.com/r/qnx
- 开发者博客：https://devblog.qnx.com/（含 "QNX From The Board Up" 内核初始化系列）
- YouTube：https://www.youtube.com/qnxcam

## 4. 进阶专业方向

### 4.1 驱动开发 & BSP
- Board Support Package：启动流程（startup）、初始化、驱动绑定
- 官方 BSP 支持 Pi 4/5、i.MX8 系列、AMD Ryzen Embedded 等
- 资源管理器框架深入：iofunc 层、多线程、异步消息

### 4.2 QNX Hypervisor
- 单 SoC 上 QNX + Linux/Android 并发
- VM 间通信（vdev、共享内存）
- 安全分区：安全关键域与信息娱乐域隔离

### 4.3 图形 & 多媒体
- Screen Graphics 窗口/图形框架
- Vulkan / OpenGL ES 3D 渲染（vkcube 验证）
- 摄像头框架（libcamapi）、视频采集
- GTK4、Qt 等 UI 框架集成

### 4.4 功能安全 & 认证
- QNX OS for Safety：ISO 26262 ASIL-D / IEC 61508 SIL4 / IEC 62304 Class C 预认证
- 安全手册、安全案例
- 汽车/医疗商业产品核心门槛

### 4.5 实时性能分析
- System Profiler、Application Profiler、Memory Analysis 工具
- 调度延迟、中断响应时间测量
- 与仿真工作的关联：真实目标上的时序确定性

### 4.6 ROS 2 on QNX
- ROS 2 Humble/Iron 在 QNX 上的移植
- Baby Robot Arm 示例：ROS 2 节点在 QNX 8.0 运行
- iceoryx2（零拷贝 IPC）已支持 QNX
  https://github.com/eclipse-iceoryx/iceoryx2/blob/main/doc/development-setup/qnx.md

### 4.7 边缘 AI
- llama.cpp + Vulkan 在 QNX 上跑 LLM
- MediaPipe 集成
- AI 推理 + 实时控制融合架构

## 5. Rust 在 QNX 8.0

### 当前状态
Rust QNX 支持由 Elektrobit Automotive 和 QNX 联合实现，通过 Ferrocene（Ferrous Systems 安全认证 Rust 工具链）提供。

| Target | QNX 版本 | 架构 | std | no_std |
|--------|---------|------|-----|--------|
| `aarch64-unknown-qnx` | SDP 8.0+ | AArch64 | 进行中 | 可用 |
| `x86_64-pc-qnx` | SDP 8.0+ | x86_64 | 进行中 | 可用 |
| `aarch64-unknown-nto-qnx710` | SDP 7.1 | AArch64 | 完整 | 可用 |
| `x86_64-pc-nto-qnx710` | SDP 7.1 | x86_64 | 完整 | 可用 |

- QNX 8.0 的 `target_os` = `"qnx"`（7.x 是 `"nto"`）
- QNX 8.0 std 完整支持仍在进行中，`no_std`（core + alloc）已可用
- 需 Ferrocene nightly 或自行编译 std
- 编译时需 QNX SDP 环境已 source（QNX 工具链在 PATH 中用于链接）
- 参考：https://public-docs.ferrocene.dev/main/rustc/platform-support/nto-qnx.html

### Rust 能做什么
1. **应用层开发**：Rust 写 QNX 用户态应用，内存安全保证
2. **消息传递**：ferrocene/qnx-message-passing 官方示例库，封装 `name_attach` / `MsgSend`
   https://github.com/ferrocene/qnx-message-passing
3. **安全关键系统**：Ferrocene 通过 ISO 26262 ASIL-D / IEC 61508 SIL4 / IEC 62304 Class C 认证
4. **no_std 嵌入式**：QNX 上 `#![no_std]` Rust，资源受限场景
5. **开源生态**：QNX 官方 fork 了 foxglove/mcap（Rust 机器人数据序列化格式）

### 现实评估
- 适合学习、实验、预研
- QNX 7.1 std 支持更成熟
- 生产级功能安全项目可关注 Ferrocene 商业支持
- 主流 QNX 开发仍是 C/C++，Rust 是增量补充

## 6. 推荐学习路线图

| 周次 | 任务 | 产出 |
|------|------|------|
| W1 | WSL2 安装 SDP 8.0 + QEMU 虚拟目标跑通 | Hello World 编译运行 |
| W2 | 读 Getting Started 前 3 章，写 client/server 消息传递 | 简单 IPC 程序 |
| W3 | 官方 Codelabs（QSTI on QEMU、交叉编译） | 2-3 个 codelab 完成 |
| W4 | 学习资源管理器，写简单设备驱动 | `/dev/` 下自定义设备 |
| W5 | Workshop 交通灯（有 Pi）或 Screen 图形示例 | GPIO/图形 demo |
| W6 | ROS 2 mechanical arm 示例或 llama.cpp | 进阶集成 demo |
| W7+ | 选方向深入：Hypervisor / 安全认证 / Rust / 性能分析 | 个人项目 |

## 7. 关键链接汇总

- QNX Everywhere 免费 License：https://www.qnx.com/getqnx
- QNX SDP 8.0 文档首页：https://www.qnx.com/developers/docs/8.0/
- QNX Everywhere 产品页：https://blackberry.qnx.com/en/products/qnx-everywhere
- 官方 Codelabs：https://qnx.github.io/codelabs/
- QNX GitHub：https://github.com/qnx
- QNX Ports：https://github.com/qnx-ports
- 开发者博客：https://devblog.qnx.com/
- WSL2 指南：https://devblog.qnx.com/using-qnx-with-wsl2/
- Raspberry Pi Headless 指南：https://devblog.qnx.com/set-up-a-headless-qnx-raspberry-pi/
- Ferrocene：https://ferrocene.dev/
- Ferrocene QNX 平台支持：https://public-docs.ferrocene.dev/main/rustc/platform-support/nto-qnx.html
- Rust QNX 消息传递示例：https://github.com/ferrocene/qnx-message-passing
- 社区：Discord（QNX Everywhere）、Reddit r/qnx
