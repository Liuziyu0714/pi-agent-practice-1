# 实践课5：Pi Agent 工具调用与会话恢复 [LiuZiyu]

## A. 单轮交互与工具调用

### 实验过程

在工作目录创建 `handoff.txt`，写入：
```
待办：补充 README 的启动说明
启动命令：npm run demo -- --profile river-731
```

启动本地构建的 Pi，在新会话输入：
> 请用 read 工具读取当前目录的 handoff.txt，原样告诉我待办和启动命令。

### 图 1：单轮工具调用的代码级时序图

```
用户          交互与会话层(interactive-mode.ts)    Agent执行层(agent.ts)    模型请求层(ai/)     read工具
 │                    │                              │                     │               │
 │── 输入消息 ────────>│                              │                     │               │
 │                    │── onSubmit() ────────────────>│                     │               │
 │                    │                              │── Agent.prompt() ──>│               │
 │                    │                              │                     │── 请求模型 ───>│
 │                    │                              │                     │<── 响应 ──────│
 │                    │                              │<── 模型返回toolCall─│               │
 │                    │                              │                     │               │
 │                    │                              │── 执行 read ─────────────────────────>│
 │                    │                              │<── 文件内容 ──────────────────────────│
 │                    │                              │                     │               │
 │                    │                              │── 工具结果加入上下文                    │
 │                    │                              │── 再次请求模型 ──────>│               │
 │                    │                              │                     │── 请求模型 ───>│
 │                    │                              │                     │<── 响应 ──────│
 │                    │<── message_end ──────────────│<── 最终回复 ────────│               │
 │<── 显示回复 ────────│                              │                     │               │
```

关键路径：
- 输入入口：`interactive-mode.ts` 的编辑器 `onSubmit`
- 启动循环：`agent.ts` 的 `Agent.prompt()`
- 模型请求层：`ai/` 包的 streamFunction，适配器与远端模型之间的请求/响应
- 文件系统调用：`read` 工具在 coding-agent 中定义，按缓冲区读取
- 显示回复：回到 `interactive-mode.ts`，处理 `message_update` / `message_end`

## B. 恢复上次会话，继续写 README

### 图 2：恢复旧会话和新建会话的对照图

```
A阶段结束：Pi 已读到启动命令 river-731
 │
 ├── 左边：恢复旧会话 (-c)
 │   │
 │   ├── 退出 Pi
 │   ├── node cli.js -c 重启
 │   ├── Pi 打开 A阶段保存的会话文件
 │   ├── Pi 从文件恢复历史消息
 │   ├── 用户输入："请起草 README 的启动说明"
 │   └── Pi 把恢复的历史 + 这次提问一起发给模型
 │       → 模型从历史中找到 river-731，直接回答
 │
 └── 右边：新建会话 (/new)
     │
     ├── Pi 创建空聊天历史的新会话
     ├── 用户输入完全相同的提问
     └── Pi 只用这次提问请求模型
         → 新会话历史中没有 river-731
         → 模型回答"缺少命令"或重新读文件
```

## C. 子模块功能与依赖关系分析

### 各子模块功能

| 子包 | 名称 | 功能 |
|------|------|------|
| `coding-agent` | pi-coding-agent | CLI 入口，提供 read/bash/edit/write 工具和会话管理 |
| `agent` | pi-agent-core | 通用 Agent 循环：状态管理、工具调用循环、附件支持 |
| `ai` | pi-ai | 统一 LLM API：模型发现、provider 配置、流式请求 |
| `tui` | pi-tui | 终端 UI 库：差分渲染、文本界面 |
| `codemode` | pi-codemode | 沙箱 JavaScript 执行环境 |
| `mcp` | pi-mcp | Model Context Protocol 客户端 |
| `schema` | pi-schema | JSON Schema 验证 |
| `telemetry` | pi-telemetry | 遥测数据契约 |
| `chord` | chord | 跨进程对象运行时 |
| `durable` | pi-durable | 持久化会话/任务运行时 |
| `env` | pi-env | 远程执行环境（SSH daemon） |
| `evals` | pi-evals | 评估工具 |

### 依赖关系图

```
coding-agent (CLI 入口)
 ├── agent-core (Agent 循环)
 │    ├── ai (LLM 请求)
 │    │    ├── schema (JSON Schema)
 │    │    └── telemetry (遥测)
 │    └── schema
 ├── tui (终端界面)
 ├── codemode (沙箱执行)
 ├── mcp (MCP 客户端)
 └── ai (LLM 请求)
```

### 关键依赖链

**用户输入 → 模型回复的核心链路：**
```
coding-agent (interactive-mode.ts)
  → agent-core (agent.ts: Agent.prompt)
    → ai (streamFunction)
      → 远端模型 (DeepSeek/Anthropic/OpenAI)
```

**工具调用循环：**
```
agent-core 收到模型返回的 toolCall
  → coding-agent 执行 read/edit/write
  → 结果加入上下文
  → agent-core 再次请求 ai
  → ai 再次请求模型
```

### 分层架构

| 层级 | 模块 | 职责 |
|------|------|------|
| 入口层 | coding-agent | CLI 命令、TUI 交互、工具定义 |
| 核心层 | agent-core | Agent 循环、状态管理、工具调度 |
| 模型层 | ai | LLM 统一接口、provider 适配、流式 |
| 基础设施 | schema, telemetry, tui, mcp | 验证、遥测、界面、协议 |
| 扩展层 | codemode, chord, durable, env | 沙箱、运行时、持久化、远程环境 |

## 结论

- 恢复旧会话时，Pi 从会话文件加载完整历史，模型能看到之前读到的文件内容
- 新建会话时，聊天历史为空，模型没有之前的上下文
- 这解释了为什么 `-c` 续接会话能"记住"之前的信息
