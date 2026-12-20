# 实践课2：组织建仓与源码分析 [LiuZiyu]

## 一、源码获取

### 1. 小组组织仓库

- 小组组织：https://github.com/astudytissue
- 小组仓库：https://github.com/astudytissue/pi-hunnu-2026
- 该仓库由组长从课程仓库 `hunnuOpenSourceSoftware2026/pi-hunnu-2026` fork 到本小组组织。

### 2. 本人 clone 信息

实际 clone 地址（文本形式）：
```
https://github.com/astudytissue/pi-hunnu-2026.git
```

本地仓库信息：
```
$ git remote -v
origin  https://github.com/astudytissue/pi-hunnu-2026.git (fetch)
origin  https://github.com/astudytissue/pi-hunnu-2026.git (push)

$ git branch --show-current
main

$ git rev-parse HEAD
（基线提交号，见 practice-06 基线信息）

$ git status --short
（工作区干净）
```

- 当前目录：`~/Documents/pi Agent实践/pi-hunnu-2026`
- origin 指向小组组织内的仓库 ✅
- 当前分支：`main` ✅

### 3. 源码目录

仓库根目录包含：
```
pi-hunnu-2026/
├── packages/          # 11 个子包
│   ├── telemetry/
│   ├── schema/
│   ├── chord/
│   ├── tui/
│   ├── codemode/
│   ├── mcp/
│   ├── ai/
│   ├── durable/
│   ├── env/
│   ├── agent/
│   └── coding-agent/
├── scripts/
├── package.json
├── package-lock.json
└── tsconfig.json
```

## 二、模块分析

### 任务三：子模块功能与依赖关系表

| 子文件夹 | 代码主要实现什么功能 | 本模块 build 执行什么、生成什么 | 直接依赖哪些内部模块 | 依据文件或代码位置 |
|----------|-------------------|-------------------------------|-------------------|------------------|
| `telemetry` | 遥测数据契约和类型化 schema 工具，记录 Pi 的运行指标 | `tsc -p tsconfig.build.json` → 编译为 JS | 无 | `packages/telemetry/package.json` |
| `schema` | JSON Schema 验证（draft 2020-12 和 7），编译为纯闭包不使用 eval | `tsc -p tsconfig.build.json` → 编译为 JS | 无 | `packages/schema/package.json` |
| `chord` | 跨进程对象运行时：契约、文档、存储、链接、插件热重载、HTTP、worker | `tsc -p tsconfig.build.json` → 编译为 JS | `pi-schema`, `pi-telemetry` | `packages/chord/package.json` |
| `tui` | 终端 UI 库：差分渲染高效文本界面 | `tsc -p tsconfig.build.json` → 编译为 JS | 无 | `packages/tui/package.json` |
| `codemode` | 沙箱 JavaScript 执行环境，唯一能力是调用注入的工具 | `tsc -p tsconfig.build.json` → 编译为 JS | 无 | `packages/codemode/package.json` |
| `mcp` | Model Context Protocol 独立客户端，供 Pi 和其他应用使用 | `tsc -p tsconfig.build.json` → 编译为 JS | 无 | `packages/mcp/package.json` |
| `ai` | 统一 LLM API：模型发现、provider 配置、流式请求 | `npm run generate-models && npm run build:offline` → 生成模型目录 + 编译 | `pi-schema`, `pi-telemetry` | `packages/ai/package.json` |
| `durable` | 持久化会话、任务和文档运行时 | `tsc -p tsconfig.build.json` → 编译为 JS | `chord`, `pi-ai`, `pi-codemode`, `pi-schema`, `pi-telemetry` | `packages/durable/package.json` |
| `env` | 远程执行环境：SSH daemon 和 ExecutionEnv 客户端 | `tsc -p tsconfig.build.json` → 编译为 JS | `chord`, `pi-durable` | `packages/env/package.json` |
| `agent` | 通用 Agent 循环：状态管理、工具调用循环、附件支持 | `tsc -p tsconfig.build.json` → 编译为 JS | `pi-ai`, `pi-schema` | `packages/agent/package.json` |
| `coding-agent` | CLI 入口：read/bash/edit/write 工具、会话管理、TUI 交互 | `npm run build:unbundled`（tsc 编译）+ `build-coding-agent-bundle.mjs`（打包 84 文件 9.4 MiB） | `pi-agent-core`, `pi-ai`, `pi-codemode`, `pi-mcp`, `pi-tui` | `packages/coding-agent/package.json` |

### 依赖关系图（Mermaid，使用方 → 被依赖方）

```mermaid
graph TD
    coding-agent --> agent-core
    coding-agent --> ai
    coding-agent --> codemode
    coding-agent --> mcp
    coding-agent --> tui
    agent-core --> ai
    agent-core --> schema
    ai --> schema
    ai --> telemetry
    chord --> schema
    chord --> telemetry
    durable --> chord
    durable --> ai
    durable --> codemode
    durable --> schema
    durable --> telemetry
    env --> chord
    env --> durable
```

**层级划分依据**：
- **入口层**：`coding-agent`（CLI 命令、TUI 交互）——直接面向用户
- **核心层**：`agent-core`（Agent 循环、工具调度）——业务逻辑中枢
- **模型层**：`ai`（LLM 统一接口、流式请求）——对接远程模型
- **基础设施层**：`schema`, `telemetry`, `tui`, `mcp`（验证、遥测、界面、协议）——被多方依赖
- **扩展层**：`chord`, `durable`, `env`, `codemode`（运行时、持久化、远程环境、沙箱）——可选高级能力

图中只展示有依据的直接依赖（来自各 package.json dependencies），不含开发依赖（devDependencies）。

### 我重点分析的模块

本人重点分析 `coding-agent` 和 `agent`（agent-core）两个模块：
- `coding-agent`：CLI 入口，定义了 read/bash/edit/write 工具，是用户交互的直接入口
- `agent`：通用 Agent 循环，是模型调用和工具调用的核心调度器

## 三、三个问题的回答

### 问题 1：根目录与子模块中的 `npm run build` 分别读取什么配置、执行什么工作？

**根目录** `package.json` 的 `build` 脚本：
```json
"build": "npm run build -ws --if-present"
```
- 读取的配置：根目录 `package.json` 的 `workspaces` 字段（列出全部 11 个子包）
- 执行的工作：用 `--if-present` 遍历每个 workspace，调用子包的 `build` 脚本，按 workspaces 拓扑顺序依次执行

**子模块** 各自的 `build` 脚本：
- 绝大多数子包：`tsc -p tsconfig.build.json`
  - 读取的配置：该子包目录下的 `tsconfig.build.json`（继承根 `tsconfig.json`，声明输出目录 `dist/`）
  - 执行的工作：TypeScript 编译，把 `src/*.ts` 编译为 `dist/*.js`
- `ai` 子包：`npm run generate-models && npm run build:offline`
  - 多一步：先用脚本生成模型目录 JSON，再编译
- `coding-agent` 子包：`npm run build:unbundled && node ../../scripts/build-coding-agent-bundle.mjs`
  - 多一步：先 tsc 编译，再用 esbuild bundle 打包成单文件 `dist/bundle.js`（84 文件，9.4 MiB）

### 问题 2：构建顺序和模块依赖有什么关系？相邻构建的模块是否一定互相依赖？

**构建顺序**（npm workspaces 拓扑排序决定）：
```
telemetry → schema → chord → tui → codemode → mcp → ai → durable → env → agent → coding-agent
```

**关系**：npm workspaces 按依赖图拓扑排序，被依赖的模块先构建。所以排在前面的模块（如 `telemetry`、`schema`）是基础模块，后面的模块依赖它们。

**相邻构建的模块不一定互相依赖**：
- 例如 `tui` 和 `codemode` 相邻，但两者都不依赖对方（tui 依赖无内部模块，codemode 也无内部依赖）
- 它们相邻只是因为拓扑排序时两者都没有未构建的依赖，可以并行
- 真正有依赖关系的是：`ai` 排在 `schema` 之后（依赖 schema），`coding-agent` 排在最后（依赖 agent-core、ai、codemode、mcp、tui）

### 问题 3：选择一条涉及至少三个模块的依赖路径，说明这些模块如何分工。

**依赖路径**：`coding-agent → agent-core → ai → schema`

**分工说明**：
1. **coding-agent**（入口层）：接收用户在 TUI 输入的消息，组装工具列表（read/bash/edit/write），调用 `agent-core` 的 `Agent.prompt()`
2. **agent-core**（核心层）：维护对话上下文 `currentContext.messages`，执行 Agent 循环——把上下文交给模型，拿到工具调用请求后执行工具，把工具结果 push 回上下文，再次请求模型
3. **ai**（模型层）：提供统一的 `streamFunction(model, context, options)` 接口，屏蔽不同 provider（DeepSeek/OpenAI/Anthropic）的差异，负责流式请求和响应解析
4. **schema**（基础设施层）：为 ai 层提供 JSON Schema 验证，确保模型请求和响应的结构符合契约，不使用 eval，编译为纯闭包

这条路径覆盖了从用户输入 → 交互入口 → Agent 调度 → 模型请求 → 结构验证的完整链路，是 Pi 最核心的调用路径。

## 作业提交

- 个人仓库报告：https://github.com/Liuziyu0714/pi-agent-practice-1/blob/main/practice-02.md
- 小组代码仓库：https://github.com/astudytissue/pi-hunnu-2026
- 课程 Issue：https://github.com/hunnuOpenSourceSoftware2026/assignments/issues/82
