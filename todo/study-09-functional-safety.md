# 学习目标 09：功能安全 & 认证

> ISO 26262 ASIL-D、IEC 61508 SIL4、IEC 62304 Class C——QNX 的核心竞争力。
> 优先级：P3 选学 | 预计时间：持续 | 状态：⬜ 未开始
> 前置依赖：无（概念性学习，可与其他方向并行）

## 学习目标

理解功能安全（Functional Safety）的基本概念和 QNX 在功能安全领域的定位，掌握 ISO 26262 汽车功能安全标准的核心要素（ASIL 等级、安全生命周期、安全案例），了解 QNX OS for Safety 的预认证机制和安全手册使用方法，能够在项目中识别功能安全需求并理解 QNX 如何满足这些需求。

## 为什么重要

QNX 在汽车、医疗、工业、轨道交通领域的核心竞争力就是**功能安全预认证**。QNX OS for Safety 已通过 ISO 26262 ASIL-D（汽车最高等级）、IEC 61508 SIL4（工业最高等级）、IEC 62304 Class C（医疗最高等级）预认证。作为自动驾驶仿真工程师，理解功能安全有助于：理解量产软件的开发流程、识别仿真验证的安全需求、与功能安全团队有效沟通。

## 核心概念

### 1. 什么是功能安全
- **功能安全**：系统功能失效不会导致不可接受的风险（人身伤害、财产损失）
- **核心思想**：通过系统化的流程和技术手段，**避免、检测、控制**系统性故障和随机硬件故障
- **不是**：系统不失效（不可能），而是**失效后安全**（fail-safe / fail-operational）

### 2. ISO 26262 汽车功能安全标准
- 适用范围：汽车电子电气系统（量产乘用车）
- **ASIL 等级**（Automotive Safety Integrity Level）：
  | ASIL | 风险程度 | 典型应用 | 开发严格度 |
  |------|---------|---------|-----------|
  | QM | 无安全要求 | 信息娱乐、空调 | 普通质量管理 |
  | A | 低 | 车身控制（灯光、雨刷） | 较低 |
  | B | 中 | 仪表盘、后视镜 | 中等 |
  | C | 高 | 制动辅助、泊车辅助 | 较高 |
  | D | 最高 | 制动、转向、ADAS/自动驾驶 | 最高 |

- **安全生命周期**：概念 → 系统开发 → 硬件开发 → 软件开发 → 生产 → 运营 → 报废
- **HARA**（Hazard Analysis and Risk Assessment）：危害分析与风险评估
- **安全目标**（Safety Goal）：从 HARA 得出的顶层安全需求
- **功能安全概念**（Functional Safety Concept）：安全目标的功能级分解
- **技术安全概念**（Technical Safety Concept）：技术实现方案
- **安全案例**（Safety Case）：证明系统满足安全要求的完整证据链

### 3. QNX OS for Safety
- **预认证**：QNX OS for Safety 已通过第三方认证（TÜV Rheinland / TÜV NORD）
- **认证范围**：
  - ISO 26262 ASIL-D（汽车）
  - IEC 61508 SIL4（工业）
  - IEC 62304 Class C（医疗）
- **安全手册**（Safety Manual）：定义了如何使用 QNX OS for Safety 才能保持认证有效性
- **认证包**：包含安全手册、FMEDA（失效模式影响与诊断分析）、认证证书、测试报告等

### 4. QNX 满足功能安全的技术机制
| 机制 | 作用 | 安全相关 |
|------|------|---------|
| **微内核架构** | 驱动/文件系统/网络栈在用户态，崩溃不影响内核 | 故障隔离 |
| **内存保护** | MMU 硬件级进程隔离，防止越界访问 | 防止级联失效 |
| **优先级继承** | 防止优先级反转导致的高优先级任务阻塞 | 实时性保证 |
| **看门狗** | 进程级/系统级看门狗，检测挂起并恢复 | 故障检测与恢复 |
| **健康监控** | 进程管理器监控进程状态，异常重启 | 故障恢复 |
| **确定性调度** | 可预测的线程调度，保证最坏执行时间（WCET） | 实时性保证 |
| **安全策略**（secpol） | 强制访问控制（MAC），限制进程权限 | 防止未授权访问 |
| **分区** | CPU/内存/设备分区，安全域与非安全域隔离 | 故障隔离 |

### 5. 功能安全开发流程要点
- **需求可追溯**：每个安全需求都有唯一 ID，从安全目标到代码到测试全程可追溯
- **双向可追溯矩阵**（Traceability Matrix）：需求 ↔ 设计 ↔ 代码 ↔ 测试
- **编码规范**：MISRA C/C++、AUTOSAR C++14 等
- **静态分析**：强制使用静态分析工具（Coverity、Polyspace、Klocwork）
- **代码审查**：结构化的同行评审流程
- **测试覆盖**：语句覆盖、分支覆盖、MC/DC 覆盖（ASIL-D 要求）
- **工具认证**：开发工具本身需要经过认证（TCL：Tool Confidence Level）
- **配置管理**：严格的版本控制和变更管理
- **缺陷管理**：每个缺陷都需要分析安全影响

### 6. 仿真在功能安全中的角色
- **MiL**（Model-in-the-Loop）：模型级仿真，验证算法逻辑
- **SiL**（Software-in-the-Loop）：软件在环，验证编译后的代码
- **PiL**（Processor-in-the-Loop）：处理器在环，验证目标处理器上的行为
- **HiL**（Hardware-in-the-Loop）：硬件在环，验证真实 ECU
- **仿真验证**是功能安全证据链的重要组成部分
- **仿真可信度**本身需要验证（Validation of Simulation）

## 关键概念速查

| 术语 | 全称 | 含义 |
|------|------|------|
| ASIL | Automotive Safety Integrity Level | 汽车安全完整性等级（A-D，QM） |
| SIL | Safety Integrity Level | 安全完整性等级（工业，1-4） |
| HARA | Hazard Analysis and Risk Assessment | 危害分析与风险评估 |
| FMEDA | Failure Modes, Effects and Diagnostic Analysis | 失效模式影响与诊断分析 |
| WCET | Worst-Case Execution Time | 最坏执行时间 |
| MC/DC | Modified Condition/Decision Coverage | 修正条件/判定覆盖 |
| MiL/SiL/PiL/HiL | Model/Software/Processor/Hardware-in-the-Loop | 在环仿真 |
| TCL | Tool Confidence Level | 工具置信等级 |
| FTTR | Freedom From Interference | 免于干扰（安全分区核心要求） |

## 学习任务

### 任务 1：功能安全基础概念（2 天）
- 阅读 ISO 26262 概览文档（非付费摘要）
- 理解 ASIL 等级划分和 HARA 方法
- 理解安全生命周期各阶段的核心活动
- 画一张 ASIL 等级与典型汽车应用的对应图

### 任务 2：QNX 功能安全机制（2 天）
- 阅读 QNX OS for Safety 产品页和安全手册摘要
- 理解微内核架构如何支持故障隔离
- 理解优先级继承、看门狗、健康监控的安全作用
- 列出 QNX 支持功能安全的 10 个关键技术机制

### 任务 3：安全案例与证据链（2 天）
- 理解安全案例（Safety Case）的结构和内容
- 理解需求可追溯性和双向追溯矩阵
- 了解功能安全项目的文档要求
- 尝试为一个简单功能（如 LED 控制）编写简化的安全需求和追溯矩阵

### 任务 4：仿真与功能安全（持续）
- 理解 MiL/SiL/PiL/HiL 在功能安全 V 模型中的位置
- 思考你当前的自动驾驶仿真工作如何与功能安全流程对接
- 了解仿真可信度验证（Validation of Simulation）的基本方法
- 记录在工作中遇到的功能安全相关问题和解决方案

## 官方资源

- **QNX OS for Safety 产品页**
  https://blackberry.qnx.com/en/products/qt-safe
- **QNX 功能安全文档**
  https://www.qnx.com/developers/docs/8.0/com.qnx.doc.neutrino.safety/
- **QNX 安全手册**（需登录 QNX 账户下载）
  https://www.qnx.com/developers/articles/
- **ISO 26262 标准概览**（ISO 官网）
  https://www.iso.org/standard/68383.html
- **功能安全入门文章**（QNX 开发者博客）
  https://devblog.qnx.com/
- **AUTOSAR 功能安全**
  https://www.autosar.org/

## 验收标准

- [ ] 能口述功能安全的核心思想和 ISO 26262 的 ASIL 等级
- [ ] 理解 HARA 方法和安全目标的推导过程
- [ ] 能列出 QNX 支持功能安全的至少 5 个关键技术机制
- [ ] 理解安全案例和需求可追溯性的要求
- [ ] 理解仿真在功能安全 V 模型中的位置和作用
- [ ] 能在项目讨论中识别功能安全相关需求

## 与自动驾驶仿真的关联

- 自动驾驶系统（L2+）通常要求 ASIL-B 到 ASIL-D，L3+ 要求更高
- 仿真验证是自动驾驶功能安全证据链的核心环节
- 理解功能安全流程有助于在仿真中设计正确的测试用例和覆盖指标
- QNX 的功能安全预认证是其在自动驾驶域控制器中占据主导地位的关键原因
- 仿真环境本身的可信度需要经过验证，才能作为功能安全证据
- 理解 FTTR（免于干扰）要求有助于设计多域融合仿真的隔离机制

## 学习笔记

<!-- 在此记录学习过程中的疑问、心得、功能安全相关资料 -->
