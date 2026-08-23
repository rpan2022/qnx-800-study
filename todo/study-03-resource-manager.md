# 学习目标 03：资源管理器（Resource Manager）

> QNX "一切皆文件"的实现机制，设备驱动开发的基础。
> 优先级：P0 必学 | 预计时间：1-2 周 | 状态：⬜ 未开始
> 前置依赖：[study-02-message-passing.md](study-02-message-passing.md)

## 学习目标

理解 QNX 资源管理器框架，掌握 iofunc 层的使用，能够编写单线程/多线程资源管理器，注册自定义路径名（如 `/dev/mydevice`），响应 `open/read/write/ioctl` 等标准 POSIX 文件操作。

## 为什么重要

在 QNX 中，**设备驱动就是资源管理器**——一个注册了路径名的消息传递服务器。客户端用标准 `open()/read()/write()` 访问，底层全部转换成 `_IO_OPEN`、`_IO_READ`、`_IO_WRITE` 等消息。掌握资源管理器是理解 QNX 驱动架构、文件系统实现的关键。

## 核心概念

### 1. 资源管理器 = 消息传递服务器 + 路径名注册
- 调用 `resmgr_attach()` 注册路径名（如 `/dev/ser1`）
- 进程管理器（procnto）维护路径名数据库
- 客户端 `open("/dev/ser1")` → procnto 查找 → 自动 `ConnectAttach` 到资源管理器

### 2. 两层架构
- **dispatch 层**：事件循环、消息接收、消息类型分发
- **iofunc 层**：POSIX 属性（权限、所有者、时间戳）、open/close/read/write 默认实现

### 3. 消息类型（_IO_*）
| 消息 | 触发的客户端调用 | 默认处理函数 |
|------|----------------|------------|
| `_IO_OPEN` | `open()` | `iofunc_open_default()` |
| `_IO_CLOSE` | `close()` | `iofunc_close_dup_default()` |
| `_IO_READ` | `read()` | `iofunc_read_default()` |
| `_IO_WRITE` | `write()` | `iofunc_write_default()` |
| `_IO_STAT` | `fstat()`/`stat()` | `iofunc_stat_default()` |
| `_IO_CHMOD` | `chmod()`/`fchmod()` | `iofunc_chmod_default()` |
| `_IO_LSEEK` | `lseek()` | `iofunc_lseek_default()` |
| `_IO_DEVCTL` | `devctl()` | 需自定义 |

### 4. 单线程 vs 多线程
- **单线程**：`resmgr_block()` + `resmgr_handler()`，简单但串行处理
- **多线程**：线程池模式，`resmgr_msgread()`/`resmgr_msgwrite()` 跨线程读写客户端数据
- **iofunc_attr_lock()**：保护共享属性结构

### 5. OCB（Open Control Block）
- 每次 `open()` 创建一个 OCB，关联到 iofunc_attr
- `close()` 时销毁 OCB
- 可扩展 OCB 保存 per-fd 状态（如读写偏移、设备模式）

## 关键 API 速查

| API | 用途 |
|-----|------|
| `dispatch_create()` | 创建 dispatch 上下文 |
| `resmgr_attach()` | 注册路径名和消息处理函数表 |
| `iofunc_attr_init()` | 初始化 iofunc 属性 |
| `iofunc_funcs_init()` | 初始化默认处理函数表 |
| `resmgr_block()` | 等待消息（单线程） |
| `resmgr_handler()` | 处理消息（单线程） |
| `dispatch_block()` | 等待消息（dispatch 层） |
| `dispatch_handler()` | 处理消息（dispatch 层） |
| `resmgr_msgread()` | 从客户端读数据 |
| `resmgr_msgwrite()` | 向客户端写数据 |
| `resmgr_msg_again()` | 重新投递消息（多线程） |
| `iofunc_read_default()` | 默认 read 处理 |
| `iofunc_write_default()` | 默认 write 处理 |
| `iofunc_open_default()` | 默认 open 处理 |
| `iofunc_close_ocb_default()` | 默认 close 处理 |
| `iofunc_attr_lock()` / `iofunc_attr_unlock()` | 属性锁 |

## 练习任务

### 练习 1：最小 /dev/hello（2 天）
- 注册 `/dev/hello`
- `cat /dev/hello` 返回固定字符串 "Hello from QNX Resource Manager!\n"
- `echo "test" > /dev/hello` 接收写入并用 `slog2info` 打印
- 验证：`ls -la /dev/hello` 能看到设备节点

### 练习 2：可读写缓冲区设备（2 天）
- 实现一个类似 `/dev/mem` 的环形缓冲区
- `write()` 写入数据，`read()` 读出数据
- 扩展 OCB 保存 per-fd 读写偏移
- 支持多进程同时打开读写

### 练习 3：多线程资源管理器（2 天）
- 用线程池模式重写练习 2
- 验证并发读写不丢失数据
- 用 `iofunc_attr_lock()` 保护共享缓冲区

### 练习 4：自定义 devctl 命令（1 天）
- 实现 `_IO_DEVCTL` 处理
- 定义自定义命令（如 `MY_CMD_RESET`、`MY_CMD_GET_STATUS`）
- 客户端用 `devctl()` 调用

## 官方资源

- **Writing a Resource Manager**（核心文档，含完整骨架代码）
  https://www.qnx.com/developers/docs/8.0/com.qnx.doc.neutrino.resmgr/
- **Getting Started — Resource Managers 章节**
  https://qnx.com/developers/docs/8.0/com.qnx.doc.neutrino.getting_started/topic/about.html
- **iofunc 库参考**
  https://www.qnx.com/developers/docs/8.0/com.qnx.doc.neutrino.lib_ref/
- **QNX 资源管理器示例代码**（SDP 安装目录下 `target/qnx/usr/src/`）

## 验收标准

- [ ] 能口述资源管理器与消息传递的关系
- [ ] 练习 1-4 全部在 QEMU 中编译运行通过
- [ ] 能用 `ls /dev/` 看到自己注册的设备节点
- [ ] 理解 iofunc 层提供了哪些默认实现
- [ ] 能解释 OCB 的作用和生命周期
- [ ] 理解单线程与多线程资源管理器的取舍

## 与自动驾驶仿真的关联

- 传感器驱动（摄像头、激光雷达、CAN）在 QNX 上都是资源管理器
- 理解资源管理器有助于分析传感器数据采集的延迟和缓冲机制
- 自定义仿真设备可以通过资源管理器暴露给上层应用，实现仿真/真实硬件的统一接口

## 学习笔记

<!-- 在此记录学习过程中的疑问、心得、代码片段链接 -->
