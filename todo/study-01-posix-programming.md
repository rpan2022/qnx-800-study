# 学习目标 01：POSIX 系统编程基础

> QNX 是 POSIX 兼容系统，进程/线程/信号/socket 是一切上层开发的基础。
> 优先级：P0 必学（基础前置） | 预计时间：1-2 周 | 状态：⬜ 未开始
> 后续依赖：[study-02-message-passing.md](study-02-message-passing.md) 及所有后续目标

## 学习目标

系统复习 POSIX 系统编程的核心知识，掌握进程管理、线程与同步、信号处理、Socket 网络编程、传统 IPC（管道/共享内存/消息队列），并理解 QNX 对 POSIX 的实现特点以及与 Linux 的关键差异。能够在 QNX 上编写、编译、运行标准 POSIX 程序，并在 QEMU 中验证。

## 为什么重要

QNX Neutrino 是 **POSIX 兼容**的实时操作系统。你现有的 Linux C/C++ 系统编程经验**大部分直接可用**——`fork()`、`pthread_create()`、`socket()`、`sigaction()` 这些 API 在 QNX 上都有。但 QNX 的微内核架构导致一些实现细节和行为与 Linux 不同（如 `fork()` 的实现、线程调度模型、信号与脉冲的关系）。完整复习这部分是理解 QNX 特有机制（消息传递、资源管理器）的前提。

## 核心概念

### 1. 进程管理

#### 1.1 进程生命周期
- **创建**：`fork()`（复制当前进程）、`posix_spawn()`（创建新进程，QNX 推荐，比 fork+exec 更高效）
- **执行**：`execve()` / `execl()` / `execvp()` — 替换进程映像
- **终止**：`exit()` / `_exit()` / `abort()`，返回退出码
- **等待**：`wait()` / `waitpid()` / `waitid()` — 回收子进程，避免僵尸进程

#### 1.2 进程属性
- **PID / PPID / PGID / SID**：进程 ID、父进程 ID、进程组 ID、会话 ID
- **UID / GID / EUID / EGID**：真实/有效用户/组 ID，`setuid()` / `setgid()`
- **进程优先级与调度策略**：`getpriority()` / `setpriority()`、`sched_setscheduler()`
- **资源限制**：`getrlimit()` / `setrlimit()`（CPU 时间、内存、文件描述符数等）
- **环境变量**：`getenv()` / `setenv()` / `unsetenv()` / `environ`

#### 1.3 QNX 进程模型特点
- QNX 的 `fork()` 基于**写时复制（COW）**，但微内核架构下实现与 Linux 不同
- **推荐使用 `posix_spawn()`** 而非 `fork()+exec()`，性能更好且更符合 QNX 设计哲学
- QNX 进程默认是**线程化**的——即使单线程程序也有一个主线程
- 进程管理器 `procnto` 是 QNX 微内核的核心服务之一，负责进程/线程/内存管理
- 用 `pidin` 命令查看进程信息（QNX 特有的强大工具）

#### 1.4 关键命令
```bash
pidin                # 查看所有进程（QNX 特有，类似 ps 但更强）
pidin -F "%a %b %J %p %P %T %N"  # 自定义格式
pidin -p <pid>      # 查看指定进程的线程详情
on -p 10 ./myapp    # 以优先级 10 启动程序（QNX 特有）
```

---

### 2. 线程（pthread）

#### 2.1 线程基础
- **创建**：`pthread_create(pthread_t *, attr, start_routine, arg)`
- **终止**：`pthread_exit()` / `return` / 被取消 `pthread_cancel()`
- **连接**：`pthread_join()` — 等待线程结束并获取返回值
- **分离**：`pthread_detach()` — 线程结束后自动回收资源，不可 join
- **线程 ID**：`pthread_self()`，注意与 LWP（内核线程 ID）的区别

#### 2.2 线程属性（pthread_attr_t）
- **分离状态**：`PTHREAD_CREATE_JOINABLE`（默认）/ `PTHREAD_CREATE_DETACHED`
- **栈大小**：`pthread_attr_setstacksize()` — QNX 默认栈较小，实时程序建议显式设置
- **栈地址**：`pthread_attr_setstackaddr()` — 自定义栈位置（如共享内存）
- **调度策略与优先级**：`pthread_attr_setschedpolicy()` / `pthread_attr_setschedparam()`
- **继承调度**：`PTHREAD_INHERIT_SCHED` / `PTHREAD_EXPLICIT_SCHED`
- **竞争范围**：`PTHREAD_SCOPE_SYSTEM`（QNX 默认，所有线程全局竞争 CPU）/ `PTHREAD_SCOPE_PROCESS`

#### 2.3 QNX 线程调度
- **调度策略**：
  - `SCHED_OTHER`（分时，默认）— 非实时，动态优先级
  - `SCHED_FIFO`（先入先出）— 实时，同优先级按 FIFO，高优先级抢占
  - `SCHED_RR`（轮转）— 实时，同优先级时间片轮转
- **优先级范围**：QNX 实时优先级 0-63（0 最低，63 最高），`SCHED_OTHER` 使用 0
- **优先级继承**：QNX 原生支持，通过 mutex 的 `PTHREAD_PRIO_INHERIT` 协议
- **CPU 亲和性**：`pthread_setaffinity_np()` — 绑定线程到特定 CPU 核心（SMP）

#### 2.4 线程特定数据（TSD）
- `pthread_key_create()` / `pthread_setspecific()` / `pthread_getspecific()`
- 用于每个线程独立的数据（如 errno、线程上下文）
- C++11 的 `thread_local` 是更现代的替代

---

### 3. 同步原语

#### 3.1 互斥锁（Mutex）
- `pthread_mutex_init()` / `pthread_mutex_destroy()`
- `pthread_mutex_lock()` / `pthread_mutex_trylock()` / `pthread_mutex_unlock()`
- **属性**：
  - 类型：`PTHREAD_MUTEX_NORMAL` / `PTHREAD_MUTEX_ERRORCHECK` / `PTHREAD_MUTEX_RECURSIVE`
  - 协议：`PTHREAD_PRIO_NONE` / `PTHREAD_PRIO_INHERIT`（优先级继承，推荐）/ `PTHREAD_PRIO_PROTECT`
  - 鲁棒性：`PTHREAD_MUTEX_STALLED` / `PTHREAD_MUTEX_ROBUST`（持有者死亡后可恢复）

#### 3.2 条件变量（Condition Variable）
- `pthread_cond_init()` / `pthread_cond_destroy()`
- `pthread_cond_wait()` / `pthread_cond_timedwait()` — 必须配合 mutex 使用
- `pthread_cond_signal()` / `pthread_cond_broadcast()`
- **经典模式**：生产者-消费者队列
- **注意**：`pthread_cond_wait()` 可能虚假唤醒，必须在循环中检查条件

#### 3.3 信号量（Semaphore）
- **命名信号量**：`sem_open()` / `sem_close()` / `sem_unlink()` — 进程间共享
- **无名信号量**：`sem_init()` / `sem_destroy()` — 进程内或共享内存中
- `sem_wait()` / `sem_trywait()` / `sem_timedwait()` / `sem_post()`
- 二值信号量可当互斥锁用，计数信号量用于资源池

#### 3.4 读写锁（RWLock）
- `pthread_rwlock_init()` / `pthread_rwlock_destroy()`
- `pthread_rwlock_rdlock()` / `pthread_rwlock_wrlock()` / `pthread_rwlock_unlock()`
- 适用于读多写少的场景（如配置数据、缓存）

#### 3.5 自旋锁（Spinlock）
- `pthread_spin_init()` / `pthread_spin_lock()` / `pthread_spin_unlock()`
- 忙等待，不阻塞线程，适用于持有时间极短的场景
- **实时系统中慎用**：可能浪费 CPU 周期

#### 3.6 屏障（Barrier）
- `pthread_barrier_init()` / `pthread_barrier_wait()` / `pthread_barrier_destroy()`
- 多个线程在屏障点等待，直到所有线程都到达后同时继续
- 适用于并行计算的阶段同步

#### 3.7 QNX 特有的同步机制
- **Pulse（脉冲）**：QNX 原生的非阻塞短消息，可用于线程/进程间事件通知（见 study-02）
- **Event（事件）**：`SIGEV_*` 类型，可配置为信号、脉冲、线程创建等
- **InterruptAttachEvent()**：中断触发时发送事件，而非传统 ISR

---

### 4. 信号（Signal）

#### 4.1 信号基础
- **信号是软件中断**，用于通知进程发生了异步事件
- **标准信号**（1-31）：不可靠，不排队，同类型信号可能丢失
- **实时信号**（SIGRTMIN 到 SIGRTMAX）：可靠，排队，保证顺序，可携带数据
- **常见信号**：
  | 信号 | 值 | 用途 | 默认行为 |
  |------|-----|------|---------|
  | SIGHUP | 1 | 终端挂起 | 终止 |
  | SIGINT | 2 | Ctrl+C | 终止 |
  | SIGQUIT | 3 | Ctrl+\ | 终止+core dump |
  | SIGKILL | 9 | 强制杀死（不可捕获/忽略） | 终止 |
  | SIGSEGV | 11 | 段错误（内存访问违规） | 终止+core dump |
  | SIGPIPE | 13 | 管道断裂 | 终止 |
  | SIGALRM | 14 | 闹钟定时器 | 终止 |
  | SIGTERM | 15 | 终止请求（可捕获/优雅退出） | 终止 |
  | SIGCHLD | 17 | 子进程状态改变 | 忽略 |
  | SIGUSR1/2 | 10/12 | 用户自定义 | 终止 |

#### 4.2 信号处理
- **signal()** — 简单但不可靠（历史遗留，不推荐）
- **sigaction()** — 推荐，可靠，可设置信号处理函数、信号掩码、标志
  ```c
  struct sigaction sa;
  sa.sa_handler = handler;       // 或 sa.sa_sigaction（带额外信息）
  sigemptyset(&sa.sa_mask);      // 处理期间阻塞的信号
  sa.sa_flags = SA_SIGINFO;      // 使用 sa_sigaction，携带 siginfo_t
  sigaction(SIGINT, &sa, NULL);
  ```
- **信号掩码**：`sigprocmask()` — 阻塞/解除阻塞特定信号
- **等待信号**：`pause()` / `sigsuspend()` / `sigwait()` / `sigwaitinfo()` / `sigtimedwait()`
- **发送信号**：`kill()`（按 PID）/ `pthread_kill()`（按线程）/ `sigqueue()`（带数据的实时信号）/ `raise()`（给自己发）

#### 4.3 信号处理函数的安全约束
- **异步信号安全函数**：信号处理函数中只能调用可重入函数（如 `write()`、`_exit()`、`sigaction()`）
- **禁止调用**：`printf()`、`malloc()`、`free()` 等非可重入函数
- **推荐模式**：信号处理函数只设置一个 `volatile sig_atomic_t` 标志，主循环检查标志后处理

#### 4.4 QNX 信号特点
- QNX 的信号实现与 POSIX 一致，但有**更高效的替代方案**
- **Pulse（脉冲）** 是 QNX 推荐的线程/进程间事件通知方式，比信号更轻量、更可靠
- **Event（`SIGEV_*`）** 可以配置为信号、脉冲、线程创建、未读信号计数等多种通知方式
- QNX 中定时器（`timer_create()`）、中断（`InterruptAttachEvent()`）、IO 完成都可以用 Event 通知
- **实时信号在 QNX 上完全支持**，且与消息传递机制集成良好

---

### 5. Socket 网络编程

#### 5.1 QNX 网络栈
- QNX 8.0 使用 **io-sock** 作为唯一网络栈（替代旧的 io-pkt）
- io-sock 是用户态进程，基于 NetBSD 网络栈移植
- 支持 TCP/IP、UDP、ICMP、IPv4/IPv6、多播、VLAN 等
- 网卡驱动也是用户态进程（如 virtio 驱动 for QEMU）

#### 5.2 Socket API
- **创建**：`socket(int domain, int type, int protocol)`
  - domain：`AF_INET`（IPv4）/ `AF_INET6`（IPv6）/ `AF_UNIX`（本地域 socket）
  - type：`SOCK_STREAM`（TCP）/ `SOCK_DGRAM`（UDP）/ `SOCK_RAW`（原始）
- **绑定**：`bind()` — 服务器绑定地址和端口
- **监听**：`listen()` — TCP 服务器进入监听状态
- **接受**：`accept()` — 接受客户端连接，返回新 socket
- **连接**：`connect()` — 客户端连接服务器
- **发送/接收**：
  - TCP：`send()` / `recv()` / `write()` / `read()`
  - UDP：`sendto()` / `recvfrom()`
  - 分散/聚集：`sendmsg()` / `recvmsg()`
- **关闭**：`close()` / `shutdown()`（可选择关闭读/写/双向）

#### 5.3 地址结构
- `struct sockaddr_in`（IPv4）/ `struct sockaddr_in6`（IPv6）
- `struct sockaddr_storage` — 通用大容器，可容纳任何地址类型
- 字节序转换：`htons()` / `htonl()` / `ntohs()` / `ntohl()`
- 地址转换：`inet_pton()` / `inet_ntop()`（推荐，支持 IPv4/IPv6）
- 域名解析：`getaddrinfo()` / `freeaddrinfo()`（推荐，协议无关）/ `getnameinfo()`

#### 5.4 高级特性
- **非阻塞 I/O**：`fcntl(fd, F_SETFL, O_NONBLOCK)`
- **I/O 多路复用**：`select()` / `pselect()` / `poll()` / `ppoll()`
- **epoll**：QNX **不支持** epoll（Linux 特有），QNX 用 `select()`/`poll()` 或原生事件机制
- **SO_REUSEADDR** / **SO_REUSEPORT**：地址/端口复用
- **TCP_NODELAY**：禁用 Nagle 算法（低延迟场景）
- **SO_SNDBUF** / **SO_RCVBUF**：发送/接收缓冲区大小
- **Unix Domain Socket**（`AF_UNIX`）：本地进程间通信，比 TCP 快，支持 SCM 传递文件描述符和凭证

#### 5.5 QNX 网络相关命令
```bash
ifconfig              # 查看/配置网络接口
ping <host>           # 测试连通性
netstat -an           # 查看网络连接和监听端口
sockstat              # QNX 特有，查看 socket 使用情况
tcpdump -i vio0       # 抓包（QNX 已安装）
iperf3 -s / -c        # 网络性能测试
```

---

### 6. 传统 IPC（进程间通信）

> 注意：QNX 有自己的原生消息传递（见 study-02），但传统 POSIX IPC 也完全支持。

#### 6.1 管道（Pipe）
- **匿名管道**：`pipe()` — 父子进程间通信，半双工
- **命名管道（FIFO）**：`mkfifo()` — 无亲缘关系进程间通信，文件系统中有路径
- 基于字节流，无消息边界

#### 6.2 共享内存（Shared Memory）
- **POSIX 共享内存**：`shm_open()` + `ftruncate()` + `mmap()`
- **System V 共享内存**：`shmget()` + `shmat()`（QNX 也支持，但推荐 POSIX）
- 最快的 IPC 方式（零拷贝），但需要同步机制（互斥锁/信号量）
- QNX 上共享内存是物理内存的映射，微内核管理页表
- **iceoryx2**（见 study-06）是基于共享内存的高级 IPC 框架

#### 6.3 消息队列（Message Queue）
- **POSIX 消息队列**：`mq_open()` / `mq_send()` / `mq_receive()` / `mq_close()` / `mq_unlink()`
- 有消息边界、优先级、通知机制（`mq_notify()`）
- **System V 消息队列**：`msgget()` / `msgsnd()` / `msgrcv()`
- QNX 原生消息传递（study-02）比 POSIX 消息队列更高效、更灵活

#### 6.4 IPC 方式对比

| IPC 方式 | 有无边界 | 双向 | 进程间 | 同步 | 速度 | QNX 推荐度 |
|---------|---------|------|--------|------|------|----------|
| 管道 | 无（字节流） | 半双工 | 有亲缘 | 内置 | 中 | 一般 |
| FIFO | 无（字节流） | 半双工 | 任意 | 内置 | 中 | 一般 |
| Unix Socket | 有（数据报）/无（流） | 全双工 | 任意 | 内置 | 较快 | 推荐 |
| 共享内存 | 自定义 | 任意 | 任意 | 需自建 | 最快 | 大消息推荐 |
| 消息队列 | 有 | 单向 | 任意 | 内置 | 中 | 一般 |
| QNX 消息传递 | 有 | 双向 | 任意 | 内置同步 | 极快 | **强烈推荐** |

---

## QNX 与 Linux POSIX 的关键差异

| 方面 | Linux | QNX | 影响 |
|------|-------|-----|------|
| 内核架构 | 宏内核 | 微内核 | 驱动/文件系统/网络栈在用户态 |
| fork() | 传统 COW fork | COW，但推荐 posix_spawn() | 性能和设计哲学差异 |
| 线程调度 | 多种调度类 | FIFO/RR/OTHER，优先级 0-63 | 实时性更强，优先级继承原生 |
| 网络栈 | 内核态 | 用户态（io-sock） | 网络延迟特性不同 |
| epoll | 支持 | 不支持 | 用 select/poll 或 QNX 原生事件 |
| 信号 | POSIX 标准 | POSIX 标准 + Pulse/Event 替代 | Pulse 更轻量可靠 |
| 进程间通信 | pipe/socket/shm/msgqueue | 全部支持 + 原生消息传递 | 原生消息传递是核心 |
| 设备访问 | 系统调用 | 消息传递到资源管理器 | open/read/write 底层是消息 |
| 默认栈大小 | 较大（8MB） | 较小 | 线程建议显式设置栈大小 |
| 实时性 | 软实时（PREEMPT_RT 补丁） | 硬实时（原生） | 调度延迟和确定性不同 |

---

## 关键 API 速查

### 进程
| API | 用途 |
|-----|------|
| `fork()` | 创建子进程 |
| `posix_spawn()` | 创建并执行新进程（QNX 推荐） |
| `execve()` / `execl()` / `execvp()` | 替换进程映像 |
| `exit()` / `_exit()` | 终止进程 |
| `wait()` / `waitpid()` / `waitid()` | 等待子进程 |
| `getpid()` / `getppid()` | 获取进程/父进程 ID |
| `setuid()` / `setgid()` | 设置用户/组 ID |
| `getrlimit()` / `setrlimit()` | 资源限制 |
| `nice()` / `setpriority()` | 调整优先级 |

### 线程
| API | 用途 |
|-----|------|
| `pthread_create()` | 创建线程 |
| `pthread_exit()` | 终止线程 |
| `pthread_join()` | 等待线程结束 |
| `pthread_detach()` | 分离线程 |
| `pthread_self()` | 获取当前线程 ID |
| `pthread_attr_init()` / `pthread_attr_setstacksize()` | 线程属性 |
| `pthread_setschedparam()` / `pthread_getschedparam()` | 线程调度参数 |
| `pthread_setaffinity_np()` | CPU 亲和性 |
| `pthread_key_create()` / `pthread_getspecific()` | 线程特定数据 |

### 同步
| API | 用途 |
|-----|------|
| `pthread_mutex_init/lock/unlock/destroy` | 互斥锁 |
| `pthread_cond_init/wait/signal/broadcast/destroy` | 条件变量 |
| `sem_init/wait/post/destroy` | 无名信号量 |
| `sem_open/wait/post/close/unlink` | 命名信号量 |
| `pthread_rwlock_init/rdlock/wrlock/unlock/destroy` | 读写锁 |
| `pthread_spin_init/lock/unlock/destroy` | 自旋锁 |
| `pthread_barrier_init/wait/destroy` | 屏障 |

### 信号
| API | 用途 |
|-----|------|
| `sigaction()` | 设置信号处理（推荐） |
| `signal()` | 设置信号处理（简单，不推荐） |
| `sigprocmask()` | 设置信号掩码 |
| `sigpending()` | 获取未决信号 |
| `sigsuspend()` / `sigwait()` / `sigwaitinfo()` | 等待信号 |
| `kill()` / `pthread_kill()` / `sigqueue()` | 发送信号 |
| `raise()` | 给自己发信号 |
| `alarm()` / `ualarm()` | 闹钟定时器 |

### Socket
| API | 用途 |
|-----|------|
| `socket()` | 创建 socket |
| `bind()` | 绑定地址 |
| `listen()` | 监听连接 |
| `accept()` | 接受连接 |
| `connect()` | 发起连接 |
| `send()` / `recv()` / `sendto()` / `recvfrom()` | 发送/接收数据 |
| `close()` / `shutdown()` | 关闭 |
| `select()` / `pselect()` / `poll()` / `ppoll()` | I/O 多路复用 |
| `getsockopt()` / `setsockopt()` | socket 选项 |
| `getaddrinfo()` / `freeaddrinfo()` / `getnameinfo()` | 地址解析 |
| `inet_pton()` / `inet_ntop()` | 地址转换 |

### 传统 IPC
| API | 用途 |
|-----|------|
| `pipe()` | 创建匿名管道 |
| `mkfifo()` | 创建命名管道 |
| `shm_open()` / `shm_unlink()` | POSIX 共享内存 |
| `mmap()` / `munmap()` | 内存映射 |
| `mq_open()` / `mq_send()` / `mq_receive()` | POSIX 消息队列 |

---

## 练习任务

### 练习 1：进程管理（2 天）
- 编写程序：父进程 `fork()` 子进程，子进程执行 `ls -la`（`execlp`），父进程 `waitpid` 回收
- 改用 `posix_spawn()` 实现同样功能，对比代码复杂度
- 用 `pidin` 观察父子进程的 PID、状态、优先级
- 实现一个简单的 `system()` 函数替代品

### 练习 2：线程与同步（3 天）
- 编写多线程程序：4 个线程并行计算数组求和，最后汇总
- 实现生产者-消费者队列（mutex + condvar），2 个生产者、3 个消费者
- 对比 `SCHED_FIFO` 和 `SCHED_RR` 调度策略下的线程执行顺序
- 用 `pidin -p <pid>` 观察线程状态、优先级、调度策略
- 测试优先级继承：构造优先级反转场景，验证 `PTHREAD_PRIO_INHERIT` 效果

### 练习 3：信号处理（2 天）
- 编写程序捕获 `SIGINT`（Ctrl+C），设置优雅退出标志，主循环检查后清理退出
- 用 `sigaction()` + `SA_SIGINFO` 处理 `SIGUSR1`，打印发送者 PID 和附带数据
- 用 `sigqueue()` 发送实时信号并携带整数数据
- 实现一个信号驱动的定时器（`SIGALRM` + `alarm()`）
- 测试信号处理函数中调用非安全函数（如 `printf`）的后果

### 练习 4：Socket 网络编程（3 天）
- 编写 TCP echo 服务器和客户端（支持多客户端，用 `select()` 或 `poll()` 多路复用）
- 编写 UDP 聊天程序（多客户端通过服务器转发消息）
- 用 Unix Domain Socket 实现本地进程间通信，传递文件描述符（`SCM_RIGHTS`）
- 在 QEMU 中运行服务器，宿主机运行客户端，通过 virtio 网络通信
- 用 `tcpdump` 抓包分析 TCP 三次握手和四次挥手
- 用 `netstat` / `sockstat` 查看连接状态

### 练习 5：传统 IPC（2 天）
- 用 POSIX 共享内存 + 信号量实现父子进程间的数据传输
- 用 POSIX 消息队列实现简单的请求-响应模式
- 用命名管道（FIFO）实现两个无亲缘进程的通信
- 对比管道、Unix Socket、共享内存三种方式的延迟和吞吐量（简单 benchmark）

---

## 官方资源

- **QNX Programmer's Guide**（编程指南，含进程/线程/IPC/信号）
  https://www.qnx.com/developers/docs/8.0/com.qnx.doc.neutrino.prog/
- **QNX Library Reference**（API 参考手册）
  https://www.qnx.com/developers/docs/8.0/com.qnx.doc.neutrino.lib_ref/
- **QNX System Architecture**（系统架构，理解微内核下 POSIX 的实现）
  https://www.qnx.com/developers/docs/8.0/com.qnx.doc.neutrino.sys_arch/
- **Getting Started with QNX Neutrino**（Rob Krten，进程/线程/IPC 章节）
  https://qnx.com/developers/docs/8.0/com.qnx.doc.neutrino.getting_started/topic/about.html
- **QNX 免费在线课程 — Threads and Synchronization / POSIX IPC**
  QNX 官网 → Training → Online Learning
- **POSIX 标准**（IEEE Std 1003.1）
  https://pubs.opengroup.org/onlinepubs/9699919799/

### 经典书籍（Linux/POSIX 通用，概念完全适用于 QNX）
- **《UNIX 环境高级编程》（APUE, W. Richard Stevens）** — POSIX 系统编程圣经
- **《UNIX 网络编程》（UNP, W. Richard Stevens）** — Socket 编程权威
- **《Pthreads 编程》（Programming with POSIX Threads, David Butenhof）** — 线程与同步经典
- **《Linux/UNIX 系统编程手册》（Michael Kerrisk）** — 全面且实用

---

## 验收标准

- [ ] 能口述 QNX 进程模型与 Linux 的关键差异（微内核、posix_spawn 推荐）
- [ ] 能编写多线程程序，正确使用 mutex、条件变量、信号量
- [ ] 理解并能配置线程调度策略（FIFO/RR）和优先级
- [ ] 能解释优先级反转和优先级继承的原理
- [ ] 能用 `sigaction()` 正确处理信号，理解异步信号安全约束
- [ ] 能编写 TCP/UDP 客户端服务器程序，理解 I/O 多路复用
- [ ] 知道 QNX 不支持 epoll，替代方案是 select/poll 或原生事件
- [ ] 能使用共享内存、消息队列、管道进行进程间通信
- [ ] 能用 `pidin`、`netstat`、`sockstat` 等 QNX 命令观察系统状态
- [ ] 理解 QNX 原生消息传递与传统 POSIX IPC 的关系和取舍

---

## 与自动驾驶仿真的关联

- 自动驾驶软件栈是典型的多进程/多线程实时系统，POSIX 编程是基础中的基础
- ROS 2 节点底层就是 POSIX 线程 + 同步原语 + 网络通信
- 仿真环境中的多进程协调（仿真器、传感器模型、算法节点）依赖 POSIX IPC
- 理解 QNX 的线程调度和实时性，有助于在仿真中更准确地建模目标硬件的时序行为
- Socket 编程是仿真与外部工具（如可视化、数据记录）通信的基础
- 信号处理是实现仿真节点优雅启停、错误恢复的关键

---

## 学习笔记

<!-- 在此记录学习过程中的疑问、心得、代码片段链接、QNX 与 Linux 差异的发现 -->
