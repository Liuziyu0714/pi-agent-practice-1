# 实践课3：Pi Agent 源码安装与编译 [LiuZiyu]

## 任务一：实验准备

### S1 环境版本

| 工具 | 版本 |
|------|------|
| Node.js | v24.21.0 |
| npm | 11.19.0 |
| Git | git version 2.39.5 (Apple Git-154) |

项目要求 `engines.node >= 22.19.0`，Node 24 满足。

## 任务二：下载源码

- 仓库：`https://github.com/astudytissue/pi-hunnu-2026`（第 6 组 fork）
- 分支：`feat/session-files-zhoujiahao`
- 本地路径：`/Users/liuziyu/Documents/pi Agent实践/pi-hunnu-2026`
- 下载方式：因网络反复被重置（RPC failed; curl 56），改用浏览器下载 ZIP 解压

## 任务三：阅读配置

- `package.json` engines.node: `>=22.19.0`
- `scripts.build`: 依次构建 telemetry → schema → chord → tui → codemode → mcp → ai → durable → env → agent → coding-agent 共 11 个子包
- 使用 npm workspaces 管理多包

## 任务四：安装依赖

```bash
npm install --ignore-scripts
```

- 结果：成功，8 vulnerabilities (1 moderate, 5 high, 2 critical)
- `--ignore-scripts` 跳过 postinstall/prepare，不影响后续 build

![npm install 成功](screenshots/p03/02-npm-install.png)

## 任务五：本地编译

```bash
npm run build
```

- 结果：成功，退出码 0
- 构建产物：`packages/coding-agent/dist/cli.js`（169 bytes 入口）+ `dist/bundle/`（84 files, 9.4 MiB）
- 版本验证：`node packages/coding-agent/dist/cli.js --version` → `1.5.2`

![npm run build 成功](screenshots/p03/03-npm-build.png)

![版本号 1.5.2](screenshots/p03/04-version-1.5.2.png)

## 任务六：启动本地源码版本并完成会话

启动命令：
```bash
node packages/coding-agent/dist/cli.js --tui-mode regular
```

会话测试：
- 用非交互模式 `-p` 让 Pi 成功 read + edit `demo.txt`（"old value" → "new value"）
- 确认模型回复正常

## 实验过程中的问题与解决方案

### 问题一：git clone 反复失败（Connection reset by peer）

**1. 遇到的问题**

执行 `git clone https://github.com/astudytissue/pi-hunnu-2026.git` 时，反复出现：
```
error: RPC failed; curl 56 Recv failure: Connection reset by peer
fatal: early EOF
fatal: fetch-pack: invalid index-pack output
```
多次重试均失败，仓库无法完整下载。

![git clone 卡住](screenshots/p03/01-git-clone-error.png)

**2. 问题原因**

GitHub 服务器在国内网络环境下连接不稳定，HTTP/2 协议在长连接传输大仓库时容易被中间网络设备重置。仓库包含完整源码和历史提交，数据量较大。

**3. 解决方法**

尝试了三种方案逐步排查：
- 方案 A：`git config --global http.version HTTP/1.1` 强制使用 HTTP/1.1 → 仍然失败
- 方案 B：`git clone --depth 1` 浅克隆减少数据量 → 仍然失败
- 方案 C：浏览器打开 GitHub 仓库页面 → 绿色 Code 按钮 → Download ZIP → curl 直接下载 → 解压 ✅ 成功

**4. 验证结果**

解压后执行 `ls .pi/extensions/session-files.ts` 确认源码完整。

---

### 问题二：Pi 启动时卡在下载工具（fd / ripgrep）

**1. 遇到的问题**

执行 `pi` 启动后，终端显示正在下载 fd 和 ripgrep 工具，进度条长时间不动，以为程序卡死。

**2. 问题原因**

观察底部状态栏发现显示的是 `0/1.0M`——这不是下载进度条，而是 Pi TUI 的 **上下文窗口用量**（已用/总容量）。实际上 fd/rg 已经下载完成，Pi 已进入就绪状态。

**3. 解决方法**

- 按 `Ctrl+O` 查看启动帮助页，确认扩展和资源已加载
- 直接在输入区输入消息，模型正常回复
- 下次启动前手动 `export PATH` 加入已下载的工具路径，避免重复下载

**4. 验证结果**

输入"你好"后模型正常回复，底部状态栏显示模型名和思考级别，确认 Pi 已就绪。

---

### 问题三：环境变量在新终端不生效（No models available）

**1. 遇到的问题**

配置完 DeepSeek API Key 后，新开终端执行 `pi`，出现 "No models available" 警告，Pi 找不到模型。

**2. 问题原因**

`DEEPSEEK_API_KEY` 只在当前 shell 会话中 export 过，没有写入 `~/.zshrc`，新终端启动时不加载。

**3. 解决方法**

```bash
echo 'export DEEPSEEK_API_KEY="sk-..."' >> ~/.zshrc
source ~/.zshrc
pi --list-models   # 验证模型列表出现
```

![环境变量已写入 ~/.zshrc](screenshots/p03/05-env-config.png)

**4. 验证结果**

`pi --list-models` 输出 `deepseek-flash` 和 `deepseek-v4-pro`，启动 Pi 后底部状态栏正常显示模型名。

![Pi 正常启动](screenshots/p03/06-pi-running.png)

---

### 问题四：@hello.py 引用失败（no such file）

**1. 遇到的问题**

在 Pi 中输入 `@hello.py` 后，模型回复"找不到 hello.py"，@引用未生效。

**2. 问题原因**

`hello.py` 文件在 `pi-test/` 子目录下，但启动 Pi 时的工作目录是 `/Users/liuziyu`（主目录），不是 `pi-test/`。Pi 的 @引用只扫描当前工作目录下的文件。

**3. 解决方法**

```bash
# 关键：先 cd 到正确目录再启动 pi
cd ~/Documents/"pi Agent实践"/pi-test
pi
```

注意路径中 `pi Agent实践` 中间没有空格，用引号包裹避免 shell 解析错误。

**4. 验证结果**

重新在 `pi-test/` 目录启动 Pi，输入 `@hello.py` 后文件名高亮，模型正确解释了 add 函数并输出 5。

---

## 任务七：子模块功能与依赖关系分析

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

### 模块层级与依赖关系图（Mermaid）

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
- **入口层**：`coding-agent`（CLI 命令、TUI 交互）
- **核心层**：`agent-core`（Agent 循环、工具调度）
- **模型层**：`ai`（LLM 统一接口、流式请求）
- **基础设施层**：`schema`, `telemetry`, `tui`, `mcp`（验证、遥测、界面、协议）
- **扩展层**：`chord`, `durable`, `env`, `codemode`（运行时、持久化、远程环境、沙箱）

### 构建顺序

根目录 `npm run build` 依次执行：
```
telemetry → schema → chord → tui → codemode → mcp → ai → durable → env → agent → coding-agent
```

每个子包内部只执行 `tsc -p tsconfig.build.json`（TypeScript 编译），`coding-agent` 额外执行 bundle 打包。

## 结论

本地源码开发环境搭建完成。源码在 `pi-hunnu-2026/`，依赖在 `node_modules/`，构建执行了 11 个子包的 tsc 编译，运行版本为 Pi 1.5.2。
