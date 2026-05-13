# Bauhinia（紫荆花）

基于 Flutter 的 Android 本地 AI Agent，支持多轮工具调用、三层记忆系统、Skill 编排与 Shizuku 系统级操作。

## 特性

- **多轮对话** — 完整的 AI 对话引擎，支持流式输出、思考过程展示、上下文管理
- **工具系统** — 20 个内置工具：文件读写、网页抓取、文档处理（docx/pdf）、压缩解压、JSON/CSV 解析等
- **Skill 编排** — 22 个内置 Skill，覆盖 Android 系统操作（设备信息、应用管理、Shell、截屏、输入模拟等），支持自动进化
- **三层记忆** — L1 临时 / L2 长期 / L3 强制约束，支持语义搜索
- **Shizuku 集成** — 通过 Shizuku 获取系统级权限，执行高危操作前需用户确认
- **多模型适配** — 支持 OpenAI / Anthropic / DeepSeek 等多厂商 API 格式统一
- **离线优先** — 核心逻辑全 Dart 内置，不依赖外部服务，即装即用

## 技术栈

| 类别 | 技术 |
|------|------|
| 框架 | Flutter 3.2+ / Dart |
| 状态管理 | flutter_riverpod |
| 路由 | go_router |
| 数据库 | Drift + SQLite |
| 安全存储 | flutter_secure_storage |
| 系统桥接 | Shizuku API |
| UI 主题 | Persona 5 暗黑红黑色系 |

## 项目结构

```
├── lib/
│   ├── main.dart                 # 应用入口
│   ├── app.dart                  # MaterialApp.router 根组件
│   ├── common/theme/             # Persona 暗黑主题
│   ├── database/                 # Drift ORM 数据库定义
│   ├── models/                   # 数据模型
│   ├── repositories/             # 数据访问层
│   ├── router/                   # GoRouter 路由表
│   ├── features/                 # 功能页面
│   │   ├── chat/                 # 主对话页
│   │   ├── agent/                # Agent 管理
│   │   ├── memory/               # 记忆管理
│   │   ├── skill/                # Skill 管理
│   │   ├── workflow/             # Workflow 管理
│   │   ├── shizuku/              # Shizuku 集成测试
│   │   └── settings/             # 设置（渠道管理 + 日志）
│   └── services/
│       ├── local/                # 核心服务
│       │   ├── chat_runtime      # 对话运行时
│       │   ├── skill_service     # Skill 执行引擎
│       │   ├── memory_service    # 记忆 CRUD + 搜索
│       │   ├── model_adapter     # 多厂商 API 适配
│       │   ├── model_router      # 模型路由选择
│       │   ├── tool_registry     # 工具注册表
│       │   ├── prompt_builder    # Prompt 构建
│       │   ├── log_service       # 应用日志
│       │   └── ...
│       └── shizuku/              # Shizuku Dart Bridge
├── android/                      # Android 原生层
├── ios/                          # iOS 配置
├── windows/                      # Windows 桌面配置
└── test/                         # 测试
```

## 快速开始

### 环境要求

- Flutter SDK >= 3.2.0
- Android SDK + NDK
- Shizuku App（可选，用于系统级操作）

### 运行

```bash
cd app/app
flutter pub get
flutter run
```

### 构建 APK

```bash
flutter build apk --release
```

## 核心设计

### 对话流程

```
用户输入 → Agent 配置加载 → L3 强制约束注入
→ L2 记忆搜索 → Skill 用途表加载 → System Prompt 构建
→ AI API 调用 → 工具调用执行 → 结果反馈 → 循环迭代
→ task_complete 或达到最大轮数 → 结束
```

### 消息序列

```
system: System Prompt（行为规则 + 工具规则 + 安全规则）
user:   [L3 AGENTS约束 + AI自我身份]  ← 每轮强制注入
assistant: 已确认收到长期约束...
user:   [相关 L2 记忆]
user:   [可用 Skill 用途表]
user:   <历史消息>
user:   <当前用户输入>
```

### 记忆层级

| 层级 | 名称 | 生命周期 | 用途 |
|------|------|----------|------|
| L1 | 临时记忆 | 当前会话 | 暂存分析中间结果 |
| L2 | 长期记忆 | 永久 | 用户偏好、知识沉淀 |
| L3 | 深层约束 | 永久 | AGENTS 约束、AI 自我身份 |

### Skill 风险等级

| 等级 | 说明 | 示例 | 需确认 |
|------|------|------|--------|
| low | 只读查询 | 获取设备信息、网络状态 | 否 |
| medium | 有限写入 | 开关 WiFi、设置系统设置 | 否 |
| high | 高风险写入 | 卸载应用、清除数据、截屏 | 是 |
| critical | 危险操作 | Shell 命令执行 | 是 |

## 数据库

使用 Drift (SQLite) ORM，共 11 张表：agents / model_channels / model_catalog / memory_entries / skills / skill_usage / skill_versions / workflows / model_call_logs / execution_logs / sessions

## License

MIT
