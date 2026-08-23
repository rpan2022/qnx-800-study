# 学习目标 10：课后参考资源汇总

> QNX 8.0 学习相关的书籍、课程、文档、代码示例、社区、视频等资源大全。
> 优先级：参考索引 | 预计时间：持续查阅 | 状态：⬜ 未开始
> 最后更新：2026-08-23

## 一、官方免费在线课程（强烈推荐）

QNX 官方于 2025 年初推出免费在线学习平台，2026 年 3 月扩展至 **14 门自定进度模块**，内容与原付费讲师授课课程一致，已有超过 12,000 名学习者注册。

**入口：** QNX 官网 → Training → Online Learning（需免费注册 QNX 账户）

| 课程模块 | 时长 | 前置要求 | 对应学习目标 |
|---------|------|---------|------------|
| QNX Neutrino RTOS Architecture | 3h | 无 | 01 消息传递 |
| QNX Neutrino RTOS Programming Basics | 2.5h | 无 | 01 消息传递 |
| Threads and Synchronization | 3.5h | 无 | 01/03 |
| POSIX Interprocess Communication in QNX | 2h | Architecture | 01 消息传递 |
| Comparing QNX IPC Methods | 0.5h | Architecture | 01/05 |
| Timers, Clocks, and Timeouts | 3h | IPC（推荐） | 03 实时性能 |
| Introduction to Resource Managers | — | IPC | 02 资源管理器 |
| Writing a Character Driver | 1h | Resource Managers | 07 驱动开发 |
| Writing Drivers for the QNX OS | — | — | 07 驱动开发 |
| Migrating from QNX 7 to QNX 8 | — | — | 通用 |
| QNX Hypervisor Overview | — | — | 06 Hypervisor |
| QNX OS Security | — | — | 08 功能安全 |
| High Availability in QNX | — | — | 08 功能安全 |
| Serial I/O in QNX | — | — | 07 驱动开发 |
| Debugging Memory Problems in QNX | — | — | 03 实时性能 |
| Developing Safety-Critical Software (Basics) | — | — | 08 功能安全 |
| Adaptive Partitioning Scheduler (APS) | 2h | Architecture + Boot Image | 06/08 |
| QNX Toolkit for VS Code | — | 无 | 通用工具 |

> 注：课程列表持续更新，以官网实际为准。部分课程可能需要 QNX Everywhere 免费许可证。

---

## 二、书籍

### 2.1 经典入门（核心概念通用）

**《Getting Started with QNX Neutrino: A Guide for Realtime Programmers》**
- 作者：Rob Krten（QNX 传奇工程师）
- 特点：对话风格，深入浅出，QNX 入门圣经
- 版本：官方文档站有 6.x 在线版，核心概念（消息传递、资源管理器、调度）对 8.0 完全适用
- 在线阅读：https://qnx.com/developers/docs/8.0/com.qnx.doc.neutrino.getting_started/topic/about.html
- 对应学习目标：01、02

### 2.2 针对 QNX 8.0 的新书

**《Introduction to the QNX RTOS with Raspberry Pi》**
- 平台：Raspberry Pi 4
- 面向：有 Python 和 C 编程基础的读者
- 特点：示例简洁，硬件实操导向，针对 QNX 8.0
- 获取方式：QNX 官方渠道（部分章节在线）
- 对应学习目标：01、02、07
- link: https://elahav.gitlab.io/qnx-rpi-book/

### 2.3 参考手册（按需查阅）

| 书名 | 用途 | 在线地址 |
|------|------|---------|
| System Architecture | 微内核架构原理 | https://www.qnx.com/developers/docs/8.0/com.qnx.doc.neutrino.sys_arch/ |
| Programmer's Guide | 编程指南（中断、线程、IPC） | https://www.qnx.com/developers/docs/8.0/com.qnx.doc.neutrino.prog/ |
| Writing a Resource Manager | 资源管理器开发（含完整骨架代码） | https://www.qnx.com/developers/docs/8.0/com.qnx.doc.neutrino.resmgr/ |
| Library Reference | API 参考手册 | https://www.qnx.com/developers/docs/8.0/com.qnx.doc.neutrino.lib_ref/ |
| Utilities Reference | 命令行工具参考 | https://www.qnx.com/developers/docs/8.0/com.qnx.doc.neutrino.utilities/ |
| QNX Hypervisor 文档 | Hypervisor 配置与 vdev 开发 | https://www.qnx.com/developers/docs/8.0/com.qnx.doc.hypervisor/ |
| BSP 开发指南 | Board Support Package | https://www.qnx.com/developers/docs/8.0/com.qnx.doc.bsp/ |
| QNX OS for Safety | 功能安全手册 | https://www.qnx.com/developers/docs/8.0/com.qnx.doc.neutrino.safety/ |
| System Analysis Toolkit (SAT) | 性能分析与 trace | https://www.qnx.com/developers/docs/8.0/com.qnx.doc.neutrino.sat/ |
| QNX Toolkit 用户指南 | VS Code 扩展使用 | https://qnx.com/developers/docs/8.0/com.qnx.doc.qnxtoolkit.user_guide/ |

---

## 三、官方文档总入口

- **QNX SDP 8.0 文档首页（Bookset Roadmap）：**
  https://www.qnx.com/developers/docs/8.0/com.qnx.doc.qnxsdp.nav/topic/bookset.html
- **Quickstart Guide（10 步跑通第一个程序）：**
  https://www.qnx.com/developers/docs/8.0/com.qnx.doc.qnxsdp.quickstart/
- **Release Notes（版本更新、已知问题）：**
  https://www.qnx.com/developers/docs/relnotes8.0/
- **QNX Everywhere 目标镜像文档：**
  https://www.qnx.com/developers/docs/qnxeverywhere/

---

## 四、代码示例与开源项目

### 4.1 官方 GitHub（https://github.com/qnx）

| 仓库 | 内容 | 适合阶段 |
|------|------|---------|
| `qnx/codelabs` | 15 个官方交互式教程源码 | 入门→进阶 |
| `qnx/Workshop` | 交通灯 Workshop（C + Python，含幻灯片 PDF，Raspberry Pi GPIO） | 入门 |
| `qnx/Raspberry-Pi-Hardware-Component-Samples` | Pi 上 GPIO/I2C/SPI 传感器示例（C/Python） | 入门/07 |
| `qnx/qnx-posix-publish-subscribe` | QNX Signal Framework（发布-订阅模式） | 进阶 |
| `qnx/Baby-Robot-Arm-with-Gamepad-Control` | ROS 2 + QNX 8.0 控制 6-DOF 机械臂（Pi 4/5） | 04 ROS 2 |
| `qnx/yocto-manifest` | Yocto 构建 QNX 镜像的 manifest | 进阶 |

### 4.2 QNX Ports（开源软件移植）

**组织地址：** https://github.com/qnx-ports

大量 Linux 开源软件已移植到 QNX，可作为学习移植方法和直接使用的参考：

| 类别 | 已移植项目 |
|------|----------|
| 图形/UI | cairo、pixman、freetype、GTK4、Qt |
| 多媒体 | OpenCV、GStreamer |
| 网络/安全 | OpenSSL 3.5.4、libssh2、curl |
| 工具 | bash、vim、less |
| 其他 | libffi、sqlite3、zstd、lz4 |

> 注：QNX ports 通常需要 Linux host 构建环境。

### 4.3 GitLab 资源

- **QNX Projects on GitLab：** 官方维护的开源项目
- **QNX Sample Apps on GitLab：** 示例应用集合

### 4.4 第三方/社区项目

| 项目 | 说明 | 地址 |
|------|------|------|
| `ferrocene/qnx-message-passing` | Rust 封装 QNX 消息传递 API | https://github.com/ferrocene/qnx-message-passing |
| `eclipse-iceoryx/iceoryx2` | 零拷贝 IPC，已支持 QNX | https://github.com/eclipse-iceoryx/iceoryx2 |
| `srisailasyap/liboqs-qnx` | 后量子密码学库 liboqs 的 QNX 移植 | https://github.com/srisailasyap/liboqs-qnx |

---

## 五、官方 Codelabs（交互式在线教程）

**入口：** https://qnx.github.io/codelabs/

### Beginner（入门）
- 获取免费非商业 License
- QEMU/WSL2 上运行 Quick Start Target Image（QSTI）
- Godot 引擎跑 Pong 游戏
- Raspberry Pi 5 多摄像头配置
- QNX Developer Desktop 上使用 Claude Code

### Intermediate（进阶）
- apk 包管理器交叉编译 C/GTK4 应用
- 移植 Alpine Linux 包到 QNX 8.0
- 构建 Epiphany 浏览器
- llama.cpp + Vulkan GPU 加速跑 LLM 推理
- 构建游戏 Maelstrom

### Advanced（高级）
- MediaPipe 摄像头示例（native QNX API）

---

## 六、视频资源

### 6.1 官方 YouTube
- **频道：** https://www.youtube.com/qnxcam
- 内容：技术讲座、产品演示、教程、会议演讲

### 6.2 官方视频教程
- **Online Video Tutorials / Virtual Campus Technical Seminars：**
  https://www.qnx.com/download/group.html?programid=16980
- **Training Videos（含 Getting Started 系列）：**
  https://support.qnx.com/download/group.html?programid=50672

### 6.3 推荐视频主题
- QNX Toolkit for VS Code 入门
- QNX 8.0 新特性与从 7.x 迁移
- QNX Hypervisor 架构概览
- QNX 实时性能分析
- Raspberry Pi 上的 QNX 开发

---

## 七、开发者博客

**官方博客：** https://devblog.qnx.com/

### 必看系列
- **"QNX From The Board Up"** — 内核初始化深度系列（从硬件复位到用户空间）
- **Using QNX with WSL2** — WSL2 开发环境配置指南
- **Set up a headless QNX Raspberry Pi** — Raspberry Pi 无头配置指南
- **New QNX Training** 系列 — 新课程发布公告与内容概览
- **QNX Resources** — 资源汇总文章

### 其他博客
- **QNX 官方博客（产品/行业）：** https://blackberry.qnx.com/en/blogs
- **QNX Software 博客：** https://qnx.software/en/blog

---

## 八、社区

| 平台 | 地址/名称 | 特点 |
|------|----------|------|
| **Discord** | QNX Everywhere 官方社区 | 最活跃，官方人员常驻，实时问答 |
| **Reddit** | https://reddit.com/r/qnx | 英文社区，讨论和求助 |
| **OpenQNX 论坛** | https://forums.openqnx.com/ | 历史悠久，有大量老版本资料和归档 |
| **CSDN** | 搜索 "QNX" | 中文技术文章较多，质量参差不齐 |
| **知乎** | 搜索 "QNX" | 中文概念科普和行业分析 |

---

## 九、第三方课程与大学资料

| 资源 | 说明 | 地址 |
|------|------|------|
| **StudyRaid: QNX Neutrino RTOS Engineering** | 付费在线课程，含实验（Hello World、线程调度、消息传递、IPC、定时器） | https://app.studyraid.com/en/courses/79713 |
| **RIT 大学 QNX Primitives 讲义** | 免费 PDF，QNX 原语与性能工程 | https://www.se.rit.edu/~se463/Lectures/QNXPrimitives.pdf |
| **Quizgecko: Introduction to QNX** | 互动测验式学习（42 题） | https://quizgecko.com/learn/introduction-to-qnx-development-platform-k95s3d |

---

## 十、相关标准与规范（功能安全方向）

| 标准 | 全称 | 应用领域 |
|------|------|---------|
| **ISO 26262** | Road vehicles — Functional safety | 汽车（ASIL A-D） |
| **IEC 61508** | Functional safety of electrical/electronic/programmable electronic safety-related systems | 工业（SIL 1-4） |
| **IEC 62304** | Medical device software — Software life cycle processes | 医疗（Class A/B/C） |
| **ISO 21434** | Road vehicles — Cybersecurity engineering | 汽车信息安全 |
| **AUTOSAR** | Automotive Open System Architecture | 汽车软件架构（Classic/Adaptive） |
| **MISRA C/C++** | Motor Industry Software Reliability Association | 汽车编码规范 |
| **POSIX** | Portable Operating System Interface | QNX 兼容的标准 API |

---

## 十一、获取帮助与支持

1. **官方文档** — 第一手资料，最权威
2. **Discord 社区** — 实时问答，官方工程师可能回复
3. **QNX 开发者博客** — 教程和最佳实践
4. **GitHub Issues** — 官方仓库的 issue 可以提问
5. **QNX Software Center** — 许可证和包管理
6. **myQNX 账户** — 下载 SDP、BSP、文档、访问培训

---

## 十二、资源使用建议

### 入门阶段（第 1-2 周）
1. 先看 **QNX 免费在线课程** 的 "QNX Neutrino RTOS Architecture" 和 "Programming Basics"
2. 配合 **Rob Krten《Getting Started》** 在线版阅读消息传递章节
3. 做 **官方 Codelabs** 的 QEMU/QSTI 入门教程
4. 跑通 **qnx/Workshop** 交通灯示例

### 进阶阶段（第 3-6 周）
1. 深入 **Writing a Resource Manager** 官方文档
2. 学习 **System Analysis Toolkit (SAT)** 做性能分析
3. 尝试 **qnx-ports** 移植一个小工具
4. 看 **QNX From The Board Up** 博客系列理解底层

### 专业方向（第 7 周+）
- **ROS 2 方向**：跑通 Baby Robot Arm，研究 iceoryx2
- **Hypervisor 方向**：官方 Hypervisor 文档 + 在线课程
- **驱动方向**：BSP 开发指南 + Raspberry Pi 硬件示例
- **功能安全方向**：QNX OS for Safety 手册 + ISO 26262 标准

---

## 学习笔记

<!-- 在此记录发现的优质资源、学习心得、资源评价 -->
