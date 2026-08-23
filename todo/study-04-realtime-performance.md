# 学习目标 04：实时性能分析 & System Profiler

> 测量调度延迟、中断响应、CPU 占用，用数据说话。
> 优先级：P1 高 | 预计时间：1 周 | 状态：⬜ 未开始
> 前置依赖：[study-02-message-passing.md](study-02-message-passing.md)

## 学习目标

掌握 QNX 实时性能分析工具链，能够使用 `tracer` 捕获内核事件 trace，在 VS Code QNX Toolkit 或 Momentics System Profiler 中分析调度延迟、中断响应时间、CPU 占用率，定位实时性瓶颈。

## 为什么重要

QNX 的核心价值是**确定性实时**。作为自动驾驶仿真工程师，你需要理解目标硬件上软件的真实时序行为——调度延迟、中断抖动、消息传递开销。System Profiler 能在内核级别捕获每一次线程切换、中断、消息传递，是分析实时性能的终极工具。

## 核心概念

### 1. 内核事件 trace 机制
- QNX 微内核在内核关键路径插入 tracepoint
- `tracer` 控制 trace 捕获（开始/停止/过滤/环形缓冲区）
- 事件类型：线程创建/销毁、调度切换、消息传递、中断进入/退出、定时器、系统调用

### 2. 关键性能指标
| 指标 | 含义 | 测量方法 |
|------|------|---------|
| 调度延迟（Scheduling Latency） | 线程就绪到实际运行的时间 | trace 中 READY → RUNNING 间隔 |
| 中断响应时间（ISR Latency） | 中断触发到 ISR 执行的时间 | trace 中 INT → RUNNING(ISR) 间隔 |
| 中断处理时长 | ISR 执行耗时 | trace 中 ISR RUNNING 持续时间 |
| 消息传递延迟 | MsgSend 到 MsgReceive 的时间 | trace 中消息事件对 |
| CPU 占用率 | 各线程/进程 CPU 时间占比 | trace 统计 RUNNING 状态时长 |
| 优先级反转 | 高优先级线程被低优先级阻塞 | trace 中优先级继承事件 |

### 3. 工具链
- **tracer**（命令行）：控制 trace 捕获，输出 `.kev` 文件
- **traceprinter**（命令行）：文本格式打印 trace 事件
- **QNX System Profiler**（VS Code / Momentics）：图形化 timeline 视图
- **pidin**（命令行）：实时查看进程/线程/调度状态
- **hogs**（命令行）：实时 CPU 占用监控
- **slog2info**（命令行）：系统日志

### 4. Trace 事件分类
- `_NTO_TRACE_THREAD` — 线程生命周期、调度
- `_NTO_TRACE_INT` — 中断
- `_NTO_TRACE_MSG` — 消息传递
- `_NTO_TRACE_SYNC` — 同步原语（mutex/condvar/sem）
- `_NTO_TRACE_TIMER` — 定时器
- `_NTO_TRACE_SYS` — 系统调用
- `_NTO_TRACE_USER` — 用户自定义事件

## 关键命令速查

```bash
# 启动 trace 捕获（环形缓冲区模式，5 秒后自动停止）
tracer -n -f /tmp/trace.kev -S 5

# 捕获所有事件类
tracer -n -f /tmp/trace.kev -S 5 -e all

# 只捕获线程调度和中断事件
tracer -n -f /tmp/trace.kev -S 5 -e thread,int

# 文本格式查看 trace
traceprinter -f /tmp/trace.kev | less

# 实时 CPU 占用（每 2 秒刷新）
hogs -i 2

# 查看所有线程状态（含优先级、调度策略、CPU）
pidin -F "%a %b %J %p %P %T %N"

# 查看系统日志
slog2info -w
```

## 练习任务

### 练习 1：抓取并解读基础 trace（2 天）
- 编写一个周期性线程（`clock_gettime` + `nanosleep`，1ms 周期）
- 运行期间用 `tracer` 抓取 5 秒 trace
- 用 `traceprinter` 文本查看，识别线程调度事件
- 在 VS Code QNX Toolkit 中打开 trace，查看 timeline

### 练习 2：测量调度延迟（2 天）
- 创建高优先级（FIFO 优先级 255）周期性线程
- 用 `clock_gettime(CLOCK_MONOTONIC)` 测量每次唤醒的实际时间
- 计算抖动（jitter = 实际周期 - 理论周期）
- 同时用 `tracer` 抓取，对比 trace 中 READY→RUNNING 延迟与用户态测量值

### 练习 3：分析消息传递延迟（2 天）
- 基于学习目标 01 的 client/server
- 在 client 端测量 `MsgSend` 往返延迟（ping-pong）
- 用 `tracer` 抓取消息事件，分析延迟分布
- 对比不同消息大小（8B / 1KB / 64KB）的延迟差异

### 练习 4：CPU 占用分析与优先级反转观察（1 天）
- 运行多个不同优先级的 CPU 密集型线程
- 用 `hogs` 实时观察 CPU 占用分布
- 构造一个优先级反转场景（低优先级持锁，高优先级等待），用 trace 观察优先级继承是否生效

## 官方资源

- **System Analysis Toolkit (SAT) 指南**
  https://www.qnx.com/developers/docs/8.0/com.qnx.doc.neutrino.sat/
- **QNX System Profiler 用户指南**
  https://www.qnx.com/developers/docs/8.0/com.qnx.doc.qnxtoolkit.user_guide/
- **tracer 命令参考**
  https://www.qnx.com/developers/docs/8.0/com.qnx.doc.neutrino.utilities/topic/t/tracer.html
- **traceprinter 命令参考**
  https://www.qnx.com/developers/docs/8.0/com.qnx.doc.neutrino.utilities/topic/t/traceprinter.html
- **Analyzing System Performance**（开发者博客系列）
  https://devblog.qnx.com/

## 验收标准

- [ ] 能用 `tracer` 抓取指定事件类的 trace 并保存
- [ ] 能在 VS Code QNX Toolkit 中打开 trace 并查看 timeline
- [ ] 能用 `traceprinter` 文本输出识别调度、中断、消息事件
- [ ] 能量化测量调度延迟和抖动，并解释来源
- [ ] 能用 `hogs` 和 `pidin` 实时监控系统状态
- [ ] 理解 trace 中优先级继承事件的含义

## 与自动驾驶仿真的关联

- 仿真环境中测量的端到端延迟需要在真实目标硬件上验证
- QNX trace 可以分析 ROS 2 节点的调度行为和消息传递延迟
- 自动驾驶系统的功能安全验证需要确定性的时序数据，trace 是核心证据来源
- 对比仿真时序与真实硬件时序，是仿真可信度验证的关键环节

## 学习笔记

<!-- 在此记录学习过程中的疑问、心得、测量数据 -->
