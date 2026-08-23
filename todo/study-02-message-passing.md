# 学习目标 02：消息传递（Message Passing）

> QNX 微内核的灵魂，一切上层服务的基础。
> 优先级：P0 必学 | 预计时间：1 周 | 状态：⬜ 未开始
> 前置依赖：[study-01-posix-programming.md](study-01-posix-programming.md)

## 学习目标

理解 QNX 微内核的消息传递机制，掌握同步消息原语、Channel/Connection 模型、Pulse 异步通知，能够独立编写 client/server 程序并在 QEMU 中运行验证。

## 为什么重要

QNX 微内核只做四件事：**线程调度、消息传递、中断、定时器**。文件系统、设备驱动、网络栈全部是用户态进程，通过消息传递通信。不理解消息传递，就无法理解 QNX 的任何子系统。

## 核心概念

### 1. 同步消息传递模型
- `MsgSend()` — 客户端发送，**阻塞等待**回复
- `MsgReceive()` — 服务端接收，**阻塞等待**消息
- `MsgReply()` — 服务端回复，客户端解除阻塞
- 天然的**优先级继承**：高优先级 client 阻塞在低优先级 server 上时，server 临时提升优先级

### 2. Channel / Connection
- `ChannelCreate()` — 服务端创建消息通道
- `ConnectAttach()` — 客户端连接到通道（按 node/pid/chid）
- `name_attach()` / `name_open()` — 按名字注册和发现服务（类似端口号）

### 3. Pulse（非阻塞短消息）
- 服务端用 `MsgDeliverEvent()` 向客户端发送 Pulse
- Pulse 不阻塞发送方，携带 8 字节代码 + 32 位值
- 用于中断通知、事件回调、异步完成通知

### 4. 消息类型
- 普通 IOV 消息（多段缓冲区）
- Pulse（固定 8 字节 + 值）
- 代理信号（Proxy，已废弃，用 Pulse 替代）

## 关键 API 速查

| API | 用途 | 所在头文件 |
|-----|------|-----------|
| `ChannelCreate()` | 创建消息通道 | `<sys/neutrino.h>` |
| `ChannelDestroy()` | 销毁通道 | `<sys/neutrino.h>` |
| `ConnectAttach()` | 连接到通道 | `<sys/neutrino.h>` |
| `ConnectDetach()` | 断开连接 | `<sys/neutrino.h>` |
| `MsgSend()` | 发送消息并等待回复 | `<sys/neutrino.h>` |
| `MsgReceive()` | 接收消息 | `<sys/neutrino.h>` |
| `MsgReply()` | 回复消息 | `<sys/neutrino.h>` |
| `MsgRead()` | 从客户端地址空间读数据 | `<sys/neutrino.h>` |
| `MsgWrite()` | 向客户端地址空间写数据 | `<sys/neutrino.h>` |
| `MsgDeliverEvent()` | 发送 Pulse/事件 | `<sys/neutrino.h>` |
| `name_attach()` | 注册命名服务 | `<sys/dispatch.h>` |
| `name_open()` | 按名字查找服务 | `<sys/dispatch.h>` |
| `name_close()` | 关闭名字连接 | `<sys/dispatch.h>` |

## 练习任务

### 练习 1：最简 client/server（2 天）
- server 创建 Channel，循环 `MsgReceive`
- client `ConnectAttach` 后 `MsgSend` 两个整数
- server 相加后 `MsgReply` 返回结果
- 在 QEMU 中运行：先启动 server（后台），再运行 client

### 练习 2：命名服务发现（1 天）
- server 用 `name_attach("calc", ...)` 注册服务
- client 用 `name_open("calc", ...)` 查找并连接
- 不再硬编码 pid/chid

### 练习 3：多客户端并发（2 天）
- server 用多线程处理消息（每个 client 一个线程或线程池）
- 验证优先级继承：高优先级 client 是否能抢占低优先级 client 的处理
- 用 `pidin threads` 观察线程状态

### 练习 4：Pulse 异步通知（2 天）
- client 发送"长时间任务"请求后不阻塞等待
- server 处理完成后用 `MsgDeliverEvent()` 发 Pulse 通知 client
- client 用 `MsgReceivePulse()` 或在主循环中接收 Pulse

## 官方资源

- **Getting Started — Message Passing 章节**（最重要）
  https://qnx.com/developers/docs/8.0/com.qnx.doc.neutrino.getting_started/topic/about.html
- **System Architecture — 消息传递**
  https://www.qnx.com/developers/docs/8.0/com.qnx.doc.neutrino.sys_arch/
- **Programmer's Guide — IPC**
  https://www.qnx.com/developers/docs/8.0/com.qnx.doc.neutrino.prog/
- **QNX 消息传递 API 参考**
  https://www.qnx.com/developers/docs/8.0/com.qnx.doc.neutrino.lib_ref/

## 验收标准

- [ ] 能口述消息传递的同步模型和优先级继承原理
- [ ] 练习 1-4 全部在 QEMU 中编译运行通过
- [ ] 能用 `pidin` 查看进程/线程/通道信息
- [ ] 理解 `MsgSend` 阻塞期间 client 线程状态（REPLY 阻塞）
- [ ] 能解释 Pulse 与普通消息的区别和适用场景

## 与自动驾驶仿真的关联

- QNX 上的 ROS 2 节点间通信底层就是消息传递/共享内存
- 理解 QNX IPC 有助于分析 ROS 2 在 QNX 上的延迟特性
- 自动驾驶域控制器内各服务（感知/规划/控制）的通信模式与 QNX client/server 模型高度对应

## 学习笔记

<!-- 在此记录学习过程中的疑问、心得、代码片段链接 -->
