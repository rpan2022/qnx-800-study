# 学习目标 07：QNX Hypervisor 虚拟化

> 单芯片上同时运行 QNX（安全关键）+ Linux/Android（信息娱乐），互不干扰。
> 优先级：P2 中 | 预计时间：1-2 周 | 状态：⬜ 未开始
> 前置依赖：[study-02-message-passing.md](study-02-message-passing.md)

## 学习目标

理解 QNX Hypervisor 8.0 的架构和核心概念，掌握虚拟机（VM）配置、vdev 虚拟设备、VM 间通信机制，能够在 QEMU 或支持的硬件上启动 QNX Hypervisor 并运行多个 Guest OS，理解安全分区和故障隔离原理。

## 为什么重要

现代汽车域控制器（尤其是座舱域控和中央计算平台）普遍采用**一芯多屏/多系统**架构：一颗 SoC 上同时运行 QNX（仪表/ADAS，安全关键）和 Android/Linux（IVI 信息娱乐）。QNX Hypervisor 是实现这种架构的核心技术。作为自动驾驶仿真工程师，理解 Hypervisor 有助于理解目标硬件的软件架构和资源隔离机制。

## 核心概念

### 1. Hypervisor 类型
- **Type 1（裸金属）**：直接运行在硬件上，QNX Hypervisor 属于此类
- **Type 2（宿主型）**：运行在通用 OS 之上（如 VMware、VirtualBox）
- QNX Hypervisor 基于 QNX 微内核，兼具实时性和虚拟化能力

### 2. 核心组件
| 组件 | 作用 |
|------|------|
| **qvm**（QNX Virtual Machine） | Hypervisor 主进程，管理 VM 生命周期 |
| **vdev**（Virtual Device） | 虚拟设备，模拟硬件接口给 Guest OS |
| **qvm-config** | VM 配置文件（`.qvmconf`），定义 vCPU、内存、设备 |
| **Guest OS** | 运行在 VM 中的操作系统（QNX、Linux、Android、RTOS） |
| **Host** | 运行 Hypervisor 的底层 QNX 系统 |

### 3. vdev 虚拟设备类型
- **中断控制器 vdev**：GIC（ARM）、IOAPIC（x86）
- **定时器 vdev**：ARM generic timer、x86 HPET/PIT
- **串口 vdev**：`pl011`（ARM）、`8250`（x86），映射到 Host 串口或文件
- **网络 vdev**：`virtio-net`，虚拟网卡，通过 Host 网络栈通信
- **块设备 vdev**：`virtio-blk`，虚拟磁盘，映射到 Host 文件或分区
- **GPU vdev**：GPU 虚拟化（共享/直通）
- **自定义 vdev**：用户可编写 vdev 实现特定虚拟设备

### 4. VM 间通信机制
- **virtio 网络**：标准虚拟网卡，TCP/IP 通信
- **共享内存 vdev**：在 VM 间映射共享内存区域，低延迟大带宽
- **vdev 消息**：Hypervisor 提供的 VM 间消息传递
- **物理设备直通**：将 PCIe 设备直接分配给特定 VM（性能最高）

### 5. 安全分区与故障隔离
- **CPU 分区**：vCPU 绑定到物理 CPU 核心，VM 间不共享核心
- **内存隔离**：每个 VM 有独立的物理内存区域，硬件级隔离（MMU/SMMU）
- **设备隔离**：设备分配给特定 VM，其他 VM 无法访问
- **故障隔离**：一个 Guest OS 崩溃不影响其他 Guest OS 和 Hypervisor
- **安全关键域 vs 信息娱乐域**：QNX 跑安全关键应用，Linux/Android 跑 IVI，互不干扰

### 6. 实时性保证
- Hypervisor 本身基于 QNX 微内核，具备实时调度能力
- vCPU 可以设置调度优先级和时间片
- 安全关键 VM 的 vCPU 可以独占物理核心，避免被其他 VM 干扰
- 中断可以直接路由到特定 VM（中断直通），降低延迟

## 关键配置示例

```qvmconf
# /etc/qvm/my_vm.qvmconf
# 虚拟机配置示例

vmm  my_vm                    # VM 名称
ram  0x80000000               # 2GB 内存
vcpu 2                         # 2 个 vCPU

# 加载 Guest OS 内核
loader /vm/guest/qnx-ifs.bin

# 虚拟设备
vdev 8250 com1 /dev/ser1      # 串口映射到 Host 串口
vdev virtio-net mac=00:11:22:33:44:55 if=vio0  # 虚拟网卡
vdev virtio-blk /vm/guest/disk.img              # 虚拟磁盘

# 共享内存（与另一个 VM 通信）
vdev shmem region=vm_comm size=0x100000
```

启动 VM：
```bash
qvm -c /etc/qvm/my_vm.qvmconf
```

## 练习任务

### 练习 1：理解 Hypervisor 架构（2 天）
- 阅读 QNX Hypervisor 官方文档
- 理解 Type 1 Hypervisor 与 QNX 微内核的关系
- 理解 vdev 框架和 VM 配置文件格式
- 画出一个典型座舱域控的 Hypervisor 架构图（QNX 仪表 + Android IVI + QNX ADAS）

### 练习 2：在 QEMU 中体验 Hypervisor（3 天）
- 检查 QEMU 是否支持嵌套虚拟化（用于运行 Hypervisor）
- 尝试在 QEMU x86_64 中启动 QNX Hypervisor
- 创建一个简单的 VM 配置，运行一个 QNX Guest
- 如果 QEMU 嵌套虚拟化不可行，在文档中记录硬件需求和替代方案

### 练习 3：VM 间通信实验（3 天）
- 配置两个 VM（QNX Guest A + QNX Guest B）
- 方式 1：virtio 网络，用 ping/iperf 测试通信
- 方式 2：共享内存 vdev，编写简单的共享内存读写程序
- 测量两种方式的延迟和吞吐量，对比分析

### 练习 4：故障隔离验证（1 天）
- 启动两个 VM
- 在一个 VM 中触发崩溃（如访问空指针、死循环占满 CPU）
- 观察另一个 VM 是否正常运行
- 用 `pidin` 在 Host 上观察 qvm 进程状态

## 官方资源

- **QNX Hypervisor 8.0 官方文档**
  https://www.qnx.com/developers/docs/8.0/com.qnx.doc.hypervisor/
- **QNX Hypervisor 产品页**
  https://blackberry.qnx.com/en/products/hypervisor
- **QNX Virtual Machine（qvm）文档**
  https://www.qnx.com/developers/docs/8.0/com.qnx.doc.hypervisor/topic/qvm.html
- **vdev 开发指南**
  https://www.qnx.com/developers/docs/8.0/com.qnx.doc.hypervisor/topic/vdev.html
- **QNX Everywhere（含 Hypervisor 免费授权）**
  https://www.qnx.com/getqnx

## 验收标准

- [ ] 能口述 QNX Hypervisor 的 Type 1 架构和核心组件
- [ ] 理解 vdev 框架和常见虚拟设备类型
- [ ] 能编写基本的 VM 配置文件（.qvmconf）
- [ ] 理解 VM 间通信的几种方式及其取舍
- [ ] 理解安全分区和故障隔离的原理
- [ ] 能画出典型汽车域控制器的 Hypervisor 架构图

## 与自动驾驶仿真的关联

- 现代自动驾驶域控制器普遍采用 Hypervisor 架构（QNX + Linux/Android）
- 理解 Hypervisor 有助于理解仿真目标硬件的真实软件架构
- VM 间通信延迟是端到端系统延迟的重要组成部分
- 安全分区机制是功能安全的基础——ADAS 域与 IVI 域必须隔离
- 仿真环境可以用容器/VM 模拟 Hypervisor 的分区架构，但需要注意与真实硬件的差异

## 学习笔记

<!-- 在此记录学习过程中的疑问、心得、架构图、配置文件 -->
