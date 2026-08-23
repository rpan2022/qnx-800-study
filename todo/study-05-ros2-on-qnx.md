# 学习目标 05：ROS 2 on QNX

> 将 ROS 2 节点迁移到 QNX 目标，理解实时 OS 上的 ROS 2 行为。
> 优先级：P1 高 | 预计时间：2 周 | 状态：⬜ 未开始
> 前置依赖：[study-02-message-passing.md](study-02-message-passing.md)

## 学习目标

在 QNX 8.0 目标上运行 ROS 2 节点，理解 ROS 2 在 QNX 上的构建、部署、通信机制，能够将一个简单的 ROS 2 包交叉编译到 QNX 并在 QEMU 中运行，对比 QNX 与 Linux 上 ROS 2 的行为差异。

## 为什么重要

你已经有深厚的 ROS 2 经验，而 QNX 是车载域控制器事实标准 OS。将两者结合——在 QNX 上运行 ROS 2 节点——是自动驾驶软件栈从仿真到量产部署的关键一步。理解 ROS 2 在实时 OS 上的调度、通信、延迟特性，对你的工作有直接价值。

## 核心概念

### 1. ROS 2 on QNX 现状
- QNX 官方支持 ROS 2 Humble/Iron/Jazzy 移植
- 官方示例：`qnx/Baby-Robot-Arm-with-Gamepad-Control`（ROS 2 + QNX 8.0 控制 6-DOF 机械臂，Pi 4/5）
- 构建方式：colcon 交叉编译，使用 QNX SDP 工具链
- 中间件：默认 Fast DDS，也可使用 Cyclone DDS、iceoryx2

### 2. 交叉编译要点
- ROS 2 依赖大量第三方库（需提前移植到 QNX）
- 使用 QNX SDP 的 `nto{arch}-gcc/g++` 作为 C/C++ 编译器
- CMake 工具链文件指向 QNX target sysroot
- Python 工具（colcon、ros2 CLI）在 host 端运行，生成 target 二进制

### 3. QNX 上 ROS 2 的通信机制
- **DDS over UDP**：标准 ROS 2 通信方式，QNX 的 `io-sock` 网络栈支持
- **共享内存传输**：iceoryx2 零拷贝 IPC（见学习目标 05），适用于同机节点间大消息
- **QNX 消息传递**：ROS 2 不直接使用，但底层调度和同步依赖 QNX 内核

### 4. 实时性考虑
- ROS 2 节点在 QNX 上可以设置实时调度策略（FIFO/RR）
- 内存锁定（`mlockall`）避免缺页中断导致的抖动
- DDS 线程的优先级配置对端到端延迟至关重要
- QNX 的优先级继承机制可以减少优先级反转

### 5. 部署方式
- 交叉编译后将 install 目录复制到 QNX target
- 设置 `LD_LIBRARY_PATH` 指向 QNX 上的 ROS 2 库
- 运行 `ros2 run` / `ros2 launch`（需要 Python 3 on QNX target）
- 或直接运行编译好的节点二进制（最小化部署）

## 关键步骤

### 环境准备
1. 确认 QNX SDP 8.0 已安装，target 包包含必要依赖
2. 在 host（Windows/WSL2/Linux）安装 ROS 2 开发环境
3. 获取 QNX ROS 2 移植层（官方或社区）

### 构建流程
```bash
# 1. source QNX 环境
source $QNX_BASE/qnxsdp-env.sh

# 2. source ROS 2 host 环境
source /opt/ros/humble/setup.bash

# 3. 创建工作空间
mkdir -p ~/ros2_qnx_ws/src
cd ~/ros2_qnx_ws

# 4. 拉取示例包
git clone https://github.com/qnx/Baby-Robot-Arm-with-Gamepad-Control.git src/

# 5. 交叉编译（使用 QNX toolchain）
colcon build --cmake-args -DCMAKE_TOOLCHAIN_FILE=<qnx_toolchain.cmake>
```

### 部署到 QEMU
```bash
# 将 install 目录复制到 QNX target（通过 scp 或打包进 IFS）
scp -r install/ root@qnx_target:/opt/ros2_qnx

# 在 QNX target 上运行
ssh root@qnx_target
export LD_LIBRARY_PATH=/opt/ros2_qnx/lib:$LD_LIBRARY_PATH
/opt/ros2_qnx/lib/<package>/<node_executable>
```

## 练习任务

### 练习 1：运行官方 Baby Robot Arm 示例（3 天）
- 克隆 `qnx/Baby-Robot-Arm-with-Gamepad-Control`
- 阅读文档，理解 ROS 2 节点架构
- 交叉编译到 QNX x86_64 目标
- 在 QEMU 中运行 talker/listener 节点（不需要真实机械臂）
- 用 `ros2 topic list` / `ros2 topic echo` 验证通信

### 练习 2：迁移自定义 ROS 2 包（3 天）
- 创建一个简单的 ROS 2 C++ 包（publisher + subscriber，传递自定义消息）
- 在 Linux 上先验证功能
- 交叉编译到 QNX x86_64
- 在 QEMU 中运行，验证话题通信

### 练习 3：QNX vs Linux 性能对比（3 天）
- 同一个 ROS 2 ping-pong 节点，分别在 Linux 和 QNX 上运行
- 测量端到端消息延迟（不同消息大小：1KB / 64KB / 1MB）
- 测量 CPU 占用
- 用 QNX `tracer` 分析 QNX 端的调度和消息行为
- 总结差异和原因

### 练习 4：实时调度配置（1 天）
- 将 ROS 2 节点线程设置为 QNX FIFO 实时优先级
- 使用 `mlockall` 锁定内存
- 对比实时调度 vs 分时调度的延迟抖动
- 用 `pidin` 验证线程优先级和调度策略

## 官方资源

- **QNX Baby Robot Arm 示例**
  https://github.com/qnx/Baby-Robot-Arm-with-Gamepad-Control
- **QNX ROS 2 相关文档**
  https://www.qnx.com/developers/docs/8.0/
- **ROS 2 官方文档**
  https://docs.ros.org/
- **iceoryx2 QNX 支持**
  https://github.com/eclipse-iceoryx/iceoryx2/blob/main/doc/development-setup/qnx.md
- **QNX 开发者博客 — ROS 2 相关文章**
  https://devblog.qnx.com/

## 验收标准

- [ ] 能在 QEMU 中运行至少一个 ROS 2 节点并发布/订阅话题
- [ ] 理解 ROS 2 交叉编译到 QNX 的流程和关键配置
- [ ] 能量化对比 QNX 与 Linux 上 ROS 2 的消息延迟
- [ ] 能配置 ROS 2 节点的实时调度策略并验证效果
- [ ] 理解 QNX 上 ROS 2 通信的底层机制（DDS/共享内存）

## 与自动驾驶仿真的关联

- 这是从仿真环境到真实目标硬件部署的直接桥梁
- ROS 2 是自动驾驶仿真（Autoware、Carla ROS 2 Bridge）的标准中间件
- 在 QNX 上验证 ROS 2 节点的实时性，是量产部署前的关键步骤
- 理解 QNX 上 ROS 2 的性能特征，有助于在仿真中更准确地建模目标硬件行为

## 学习笔记

<!-- 在此记录学习过程中的疑问、心得、构建配置、性能数据 -->
