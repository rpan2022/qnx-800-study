# 学习目标 08：驱动开发 & BSP

> 从资源管理器到真实硬件驱动，理解 Board Support Package 全貌。
> 优先级：P3 选学 | 预计时间：2 周+ | 状态：⬜ 未开始
> 前置依赖：[study-02-message-passing.md](study-02-message-passing.md)、[study-03-resource-manager.md](study-03-resource-manager.md)

## 学习目标

理解 QNX 设备驱动模型和 BSP（Board Support Package）架构，掌握字符设备驱动、GPIO/I2C/SPI 等总线驱动的开发方法，了解启动流程（startup）和驱动绑定机制，能够基于官方 BSP 为特定硬件编写或修改驱动。

## 为什么重要

驱动开发是 QNX 系统编程的深水区。虽然你日常工作可能不需要从零写驱动，但理解驱动架构有助于：分析传感器数据采集的延迟来源、调试硬件相关问题、评估新硬件平台的适配工作量。BSP 是 QNX 在特定硬件上运行的基础，理解 BSP 有助于理解系统启动流程和硬件抽象层。

## 核心概念

### 1. QNX 驱动模型
- **驱动 = 资源管理器 + 硬件访问**
- 驱动是用户态进程（微内核架构），通过资源管理器框架暴露 `/dev/xxx` 接口
- 硬件访问通过以下方式：
  - **内存映射 I/O（MMIO）**：`mmap64()` 映射物理寄存器到用户态
  - **端口 I/O（x86）**：`in8/out8` 等函数
  - **中断**：`InterruptAttach()` / `InterruptAttachEvent()` 注册中断处理
  - **DMA**：`mmap_phys()` 分配物理连续内存，DMA 传输

### 2. 驱动分类
| 驱动类型 | 示例 | 接口 |
|---------|------|------|
| **字符设备** | 串口、GPIO、I2C、SPI | `/dev/ser1`、`/dev/gpio0` |
| **块设备** | eMMC、SD卡、NAND Flash | `/dev/emmc0`、文件系统挂载 |
| **网络设备** | Ethernet、Wi-Fi | `io-sock` 网络栈 + 驱动 |
| **图形设备** | GPU、Display | Screen Graphics 框架 |
| **输入设备** | 触摸、键盘、鼠标 | `devh` 输入框架 |
| **音频设备** | Codec、AMP | 音频框架 |
| **CAN 总线** | CAN 控制器 | `/dev/can1` |

### 3. 中断处理
- **传统 ISR**：`InterruptAttach()` 注册中断处理函数，在中断上下文中执行（限制多）
- **事件驱动**：`InterruptAttachEvent()` 中断触发时发送事件/Pulse 给线程，线程在用户态处理（推荐）
- **中断优先级**：可设置中断线程优先级，保证实时响应
- **中断共享**：多个设备共享中断线时，驱动需判断是否自己的中断

### 4. BSP 架构
```
BSP 组成：
├── startup/          # 启动代码（硬件初始化、内核加载）
├── kernel/           # 内核配置（可选）
├── drivers/          # 该板级的驱动
│   ├── serial/       # 串口驱动
│   ├── network/      # 网卡驱动
│   ├── i2c/          # I2C 驱动
│   ├── spi/          # SPI 驱动
│   └── gpio/         # GPIO 驱动
├── lib/              # 板级支持库
├── images/           # IFS 镜像构建文件（.build）
└── utils/            # 板级工具
```

### 5. 启动流程（startup）
1. **Boot ROM / Bootloader**：硬件复位后执行，初始化基本硬件（DDR、时钟）
2. **startup**：QNX 启动程序，进一步初始化硬件，构建内核启动参数
3. **procnto**：QNX 微内核 + 进程管理器，接管系统
4. **驱动加载**：IFS 中的驱动进程按顺序启动
5. **应用启动**：用户应用程序启动

### 6. 官方 BSP 支持
- Raspberry Pi 4/5（aarch64le）
- NXP i.MX8 系列（aarch64le）
- AMD Ryzen Embedded（x86_64）
- TI Jacinto 系列（aarch64le）
- Qualcomm 骁龙系列（aarch64le）
- 更多通过 QNX Software Center 安装

## 关键 API 速查

| API | 用途 |
|-----|------|
| `mmap64()` | 映射物理内存（MMIO 寄存器）到用户态 |
| `munmap()` | 解除映射 |
| `InterruptAttach()` | 注册传统 ISR |
| `InterruptAttachEvent()` | 注册事件驱动中断 |
| `InterruptDetach()` | 注销中断 |
| `InterruptMask()` / `InterruptUnmask()` | 屏蔽/使能中断 |
| `mmap_phys()` | 分配物理连续内存（DMA 用） |
| `mmap_phys_free()` | 释放物理连续内存 |
| `in8()` / `out8()` | x86 端口 I/O |
| `thread_pool_create()` | 创建线程池（驱动多线程处理） |
| `resmgr_attach()` | 注册设备路径（资源管理器框架） |

## 练习任务

### 练习 1：GPIO 驱动（3 天）
- 如果有 Raspberry Pi 硬件：编写 GPIO 字符设备驱动
- 注册 `/dev/gpio0`，支持 `read()`（读取电平）、`write()`（设置电平）、`devctl()`（设置方向）
- 如果没有硬件：在 QEMU 中模拟，或阅读官方 GPIO 驱动源码理解结构
- 用 `echo 1 > /dev/gpio0` 控制 LED 闪烁

### 练习 2：I2C 传感器读取（3 天）
- 基于官方 I2C 驱动框架，编写 I2C 传感器读取程序
- 读取温度/加速度传感器数据
- 理解 I2C 总线驱动与设备驱动的分离架构
- 如果没有硬件，用 QEMU 的 I2C 模拟或阅读源码

### 练习 3：中断驱动的按键输入（3 天）
- 编写一个按键驱动，使用 `InterruptAttachEvent()`
- 按键按下时触发中断，线程读取按键状态，通过资源管理器接口上报
- 用 `cat /dev/key0` 实时查看按键事件
- 测量中断响应时间（用学习目标 03 的 trace 工具）

### 练习 4：BSP 源码阅读（3 天）
- 从 QNX Software Center 安装 Raspberry Pi 4 BSP 源码
- 阅读 startup 代码，理解硬件初始化流程
- 阅读串口驱动和网卡驱动，理解驱动结构
- 画出 BSP 的目录结构和启动流程图

## 官方资源

- **QNX BSP 开发指南**
  https://www.qnx.com/developers/docs/8.0/com.qnx.doc.bsp/
- **QNX 驱动开发指南**
  https://www.qnx.com/developers/docs/8.0/com.qnx.doc.neutrino.driver/
- **Writing a Resource Manager**（驱动基础）
  https://www.qnx.com/developers/docs/8.0/com.qnx.doc.neutrino.resmgr/
- **QNX 硬件支持的 BSP 列表**
  https://www.qnx.com/developers/products/bsp.html
- **QNX Raspberry Pi 指南**
  https://devblog.qnx.com/set-up-a-headless-qnx-raspberry-pi/
- **QNX Workshop（交通灯 + GPIO）**
  https://github.com/qnx/Workshop

## 验收标准

- [ ] 能口述 QNX 驱动模型（资源管理器 + 硬件访问）
- [ ] 理解 MMIO、中断、DMA 的用户态访问方式
- [ ] 能编写简单的字符设备驱动（GPIO 或类似）
- [ ] 理解 BSP 的组成和启动流程
- [ ] 能阅读官方驱动源码并理解其结构
- [ ] 理解事件驱动中断与传统 ISR 的区别

## 与自动驾驶仿真的关联

- 传感器驱动（摄像头、激光雷达、CAN、IMU）是自动驾驶数据采集的源头
- 理解驱动架构有助于分析传感器数据的延迟和抖动来源
- 新硬件平台的适配工作量评估需要理解 BSP 和驱动模型
- 仿真环境中模拟传感器接口时，需要理解真实驱动的行为和时序
- CAN 总线驱动是车辆通信的基础，理解其有助于仿真中的车辆总线建模

## 学习笔记

<!-- 在此记录学习过程中的疑问、心得、驱动代码分析 -->
