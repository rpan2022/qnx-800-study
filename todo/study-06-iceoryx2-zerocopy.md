# 学习目标 06：iceoryx2 零拷贝 IPC

> 大消息、高吞吐、低延迟的进程间通信——ROS 2 下一代传输层。
> 优先级：P2 中 | 预计时间：1 周 | 状态：⬜ 未开始
> 前置依赖：[study-02-message-passing.md](study-02-message-passing.md)、[study-05-ros2-on-qnx.md](study-05-ros2-on-qnx.md)

## 学习目标

理解零拷贝共享内存 IPC 的原理，掌握 iceoryx2 的基本使用（publisher/subscriber、service 发现、loan 机制），在 QNX 上编译运行 iceoryx2 示例，对比 QNX 消息传递与 iceoryx2 共享内存的适用场景和性能差异。

## 为什么重要

自动驾驶系统中，摄像头图像、激光雷达点云等大消息（MB 级）的进程间传输是性能瓶颈。传统消息传递需要内核拷贝，而 iceoryx2 通过共享内存实现**真正的零拷贝**——publisher 直接在共享内存中写入数据，subscriber 拿到指针即可读取，无需拷贝。iceoryx2 已官方支持 QNX，也是 ROS 2 的下一代传输层候选。

## 核心概念

### 1. 零拷贝 IPC 原理
- 传统 IPC（QNX MsgSend、socket、pipe）：数据从用户态 → 内核 → 用户态，至少两次拷贝
- 共享内存 IPC：进程映射同一块物理内存，publisher 写、subscriber 读，**零拷贝**
- 同步机制：信号量（semaphore）或事件通知（QNX Pulse）告知数据就绪

### 2. iceoryx2 架构
- **RouDi（Runtime & Discovery）**：中心化服务发现和共享内存管理守护进程
- **Publisher**：发布数据，从共享内存池 loan 一块内存，写入后 publish
- **Subscriber**：订阅数据，接收 loan 的内存块，读取后 release
- **Service**：pub/sub 通信的逻辑端点，通过 service 名称发现

### 3. Loan 机制（核心）
```
Publisher:
  1. loan() → 从共享内存池获取一块可写内存（指针）
  2. 直接在指针指向的内存中写入数据
  3. send() → 发布，subscriber 收到通知

Subscriber:
  1. receive() → 获取数据引用（指向共享内存的指针）
  2. 直接读取指针指向的数据
  3. release() → 释放内存块回池
```
- 全程没有数据拷贝，只有指针传递
- 内存池在 RouDi 启动时预分配，避免运行时动态分配

### 4. QNX 上的 iceoryx2
- 官方支持：`aarch64-unknown-qnx` 和 `x86_64-pc-qnx`
- 使用 QNX 的共享内存（`shm_open` + `mmap`）
- 同步使用 QNX 信号量或事件
- Rust 实现（iceoryx2 是 Rust 重写版本），需要 Ferrocene 工具链或 QNX Rust 支持

### 5. 与 QNX 消息传递的对比

| 维度 | QNX 消息传递 | iceoryx2 共享内存 |
|------|------------|------------------|
| 拷贝次数 | 1-2 次内核拷贝 | 0 次（零拷贝） |
| 适用消息大小 | 小消息（< 64KB） | 大消息（KB ~ MB） |
| 延迟 | 极低（微秒级） | 低（大消息时优势明显） |
| 吞吐量 | 有限（拷贝开销） | 极高（带宽只受内存总线限制） |
| 同步 | 天然同步（MsgSend 阻塞） | 异步（pub/sub） |
| 服务发现 | name_attach / name_open | RouDi 中心化 |
| 复杂度 | 低（API 简单） | 中（需要 RouDi、loan 机制） |
| 适用场景 | 控制命令、RPC、状态查询 | 传感器数据、图像、点云 |

## 关键 API 速查（Rust）

```rust
// 创建 service
pub const MY_SERVICE: Service = service("MyService")
    .version(1)
    .under("MyNode");

// Publisher
let publisher = Publisher::new(&MY_SERVICE)
    .max_loans(5)
    .create()?;

let mut sample = publisher.loan()?;  // 获取共享内存指针
*sample = MyData { ... };             // 直接写入
publisher.send(sample)?;              // 发布

// Subscriber
let subscriber = Subscriber::new(&MY_SERVICE)
    .buffer_size(5)
    .create()?;

while let Some(sample) = subscriber.receive()? {  // 获取引用
    process(&sample);                               // 直接读取
    // sample drop 时自动 release
}
```

## 练习任务

### 练习 1：编译运行 iceoryx2 官方示例（2 天）
- 按照官方 QNX setup 文档配置环境
- 编译 iceoryx2 的 C++ 或 Rust 示例（pub/sub）
- 在 QEMU 中启动 RouDi，运行 publisher 和 subscriber
- 验证数据传输

### 练习 2：自定义数据类型传输（2 天）
- 定义一个包含图像数据的结构体（如 640x480 RGB，约 900KB）
- 实现 publisher 循环发布模拟图像数据
- subscriber 接收并验证数据完整性（校验和）
- 测量发布-接收延迟

### 练习 3：性能对比测试（2 天）
- 实现同样的 ping-pong 测试，分别用：
  - QNX 消息传递（MsgSend/MsgReply）
  - iceoryx2 共享内存
- 测试不同消息大小：64B / 1KB / 64KB / 1MB / 10MB
- 记录延迟（平均值、P50、P99）和吞吐量
- 绘制对比图表，分析交叉点（多大消息时共享内存开始优于消息传递）

### 练习 4：与 ROS 2 集成（1 天，可选）
- 了解 ROS 2 的 iceoryx2 传输层（rmw_iceoryx2）
- 如果环境允许，尝试在 QNX 上用 iceoryx2 作为 ROS 2 RMW 实现
- 对比 DDS vs iceoryx2 的 ROS 2 消息延迟

## 官方资源

- **iceoryx2 官方仓库**
  https://github.com/eclipse-iceoryx/iceoryx2
- **iceoryx2 QNX 开发环境设置**
  https://github.com/eclipse-iceoryx/iceoryx2/blob/main/doc/development-setup/qnx.md
- **iceoryx2 文档**
  https://eclipse-iceoryx.github.io/iceoryx2/
- **Ferrocene（QNX Rust 工具链）**
  https://ferrocene.dev/
- **ROS 2 iceoryx2 RMW**
  https://github.com/ros2/rmw_iceoryx2

## 验收标准

- [ ] 能在 QEMU 中运行 iceoryx2 的 pub/sub 示例
- [ ] 理解 loan 机制和零拷贝原理
- [ ] 能量化对比 QNX 消息传递与 iceoryx2 在不同消息大小下的性能
- [ ] 能解释两种 IPC 方式的适用场景和取舍
- [ ] 理解 RouDi 的作用和共享内存池管理

## 与自动驾驶仿真的关联

- 传感器数据（图像、点云）是自动驾驶中最大的 IPC 负载
- iceoryx2 零拷贝可以显著降低大消息传输的 CPU 开销和延迟
- ROS 2 正在引入 iceoryx2 作为共享内存传输层，这是未来趋势
- 在仿真中，大消息传输效率直接影响仿真实时性和可扩展性
- 对比仿真环境（通常 Linux + DDS）与真实目标（QNX + iceoryx2）的通信差异，是仿真可信度验证的重要部分

## 学习笔记

<!-- 在此记录学习过程中的疑问、心得、性能测试数据 -->
