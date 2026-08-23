# QNX 8.0 学习路线图

> 基于现有 hello-world 模板（交叉编译 + QEMU 运行闭环已通）制定。
> 创建日期：2026-08-23
> 背景：C++20 / Linux 系统编程 / ROS 2 / Adaptive AUTOSAR / 自动驾驶仿真

## 学习目标总览

| 编号 | 文件 | 主题 | 优先级 | 预计时间 | 状态 |
|------|------|------|--------|---------|------|
| 01 | [study-01-posix-programming.md](study-01-posix-programming.md) | POSIX 系统编程基础（进程/线程/信号/socket/IPC） | P0 必学（基础前置） | 1-2 周 | ⬜ 未开始 |
| 02 | [study-02-message-passing.md](study-02-message-passing.md) | 消息传递（QNX 灵魂） | P0 必学 | 1 周 | ⬜ 未开始 |
| 03 | [study-03-resource-manager.md](study-03-resource-manager.md) | 资源管理器（驱动基础） | P0 必学 | 1-2 周 | ⬜ 未开始 |
| 04 | [study-04-realtime-performance.md](study-04-realtime-performance.md) | 实时性能分析 & System Profiler | P1 高 | 1 周 | ⬜ 未开始 |
| 05 | [study-05-ros2-on-qnx.md](study-05-ros2-on-qnx.md) | ROS 2 on QNX | P1 高 | 2 周 | ⬜ 未开始 |
| 06 | [study-06-iceoryx2-zerocopy.md](study-06-iceoryx2-zerocopy.md) | iceoryx2 零拷贝 IPC | P2 中 | 1 周 | ⬜ 未开始 |
| 07 | [study-07-hypervisor.md](study-07-hypervisor.md) | QNX Hypervisor 虚拟化 | P2 中 | 1-2 周 | ⬜ 未开始 |
| 08 | [study-08-driver-bsp.md](study-08-driver-bsp.md) | 驱动开发 & BSP | P3 选学 | 2 周+ | ⬜ 未开始 |
| 09 | [study-09-functional-safety.md](study-09-functional-safety.md) | 功能安全 & 认证 | P3 选学 | 持续 | ⬜ 未开始 |
| 10 | [study-10-resources.md](study-10-resources.md) | 课后参考资源汇总（书籍/课程/文档/代码/社区） | 参考索引 | 持续查阅 | ⬜ 未开始 |

## 依赖关系

```
01 POSIX 系统编程（进程/线程/信号/socket/传统IPC）
    │
    └──> 02 消息传递 ──┬──> 03 资源管理器 ──> 08 驱动开发 & BSP
                       │
                       ├──> 04 实时性能分析
                       │
                       ├──> 05 ROS 2 on QNX ──> 06 iceoryx2 零拷贝
                       │
                       └──> 07 Hypervisor

09 功能安全 ── 横向贯穿所有方向，理解概念即可
10 资源汇总 ── 全程参考查阅
```

## 学习节奏建议

- **第 1 周**：01 POSIX 系统编程复习（进程/线程/同步/信号/socket，重点关注 QNX 与 Linux 差异）
- **第 2 周**：02 消息传递（client/server 示例跑通，QNX 灵魂）
- **第 3-4 周**：03 资源管理器（自定义 `/dev/` 设备）
- **第 5 周**：04 实时性能分析（trace 抓取与解读）
- **第 6-7 周**：05 ROS 2 on QNX（迁移一个 ROS 2 节点）
- **第 8 周**：06 iceoryx2（对比消息传递 vs 共享内存）
- **第 9 周+**：按兴趣选 07 Hypervisor / 08 驱动 / 09 功能安全 深入

## 通用学习方法

1. **每个概念先读官方文档，再写最小示例验证**
2. **所有示例代码放在项目 `examples/` 目录下，用现有 CMake Presets 编译**
3. **在 QEMU 中运行验证，用 `pidin`、`slog2info` 等命令观察系统行为**
4. **完成后在对应 study 文件中勾选验收项，记录心得**
5. **POSIX 部分重点对比 QNX 与 Linux 的实现差异**（如 fork vs posix_spawn、epoll 不可用、Pulse 替代信号等）

## 关键链接

- QNX SDP 8.0 文档首页：https://www.qnx.com/developers/docs/8.0/
- 官方 Codelabs：https://qnx.github.io/codelabs/
- QNX GitHub：https://github.com/qnx
- 开发者博客：https://devblog.qnx.com/
- 社区：Discord（QNX Everywhere）、Reddit r/qnx
