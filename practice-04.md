# 实践课4：Pi Agent 模型调用与运行流程 [LiuZiyu]

## 1. 源码修改

在 `packages/agent/src/agent-loop.ts` 中加了两处日志：

**第 285 行**（工具结果加入上下文后）：
```ts
for (const result of toolResults) {
    currentContext.messages.push(result);
    console.error("[P4] 工具结果已加入上下文");  // 新增
    newMessages.push(result);
}
```

**第 413 行**（模型调用前）：
```ts
console.error("[P4] Agent 即将请求模型");  // 新增
const response = await streamFunction(config.model, llmContext, {
```

## 2. 运行证据

重新编译：`npm run build`（退出码 0）
启动：`node packages/coding-agent/dist/cli.js`

## 3. 两次会话对比

### 会话 A：直接问答

- 输入："请直接用一句话解释什么是 Git 分支。"
- 是否调用工具：否
- [P4] 日志：
```
[P4] Agent 即将请求模型
```
- 模型回复：Git 分支是 Git 仓库中一条独立的开发线，让你在不影响主线的情况下并行开发、试验或修复，之后可再合并回去。
- 结论：**1 轮模型调用**，无工具调用，直接回答。

### 会话 B：读取文件

- 输入："请用 read 工具读取当前目录的 practice4.txt，并告诉我文件中的实验代号。"
- 是否调用工具：是（read practice4.txt）
- [P4] 日志：
```
[P4] Agent 即将请求模型      ← 第1轮：模型决定调用 read
[P4] 工具结果已加入上下文      ← read 完成，结果加入上下文
[P4] Agent 即将请求模型      ← 第2轮：模型根据文件内容回答
```
- 模型回复：文件中的实验代号是：**P4-EXP-731**
- 结论：**2 轮模型调用**，中间有 1 次工具调用。

## 4. 分析

| 对比项 | 会话 A（直接问答） | 会话 B（读取文件） |
|--------|-------------------|-------------------|
| 模型调用轮数 | 1 | 2 |
| 工具调用 | 无 | read×1 |
| 日志顺序 | 即将请求模型 | 即将请求模型 → 工具结果已加入 → 即将请求模型 |

**谁实际读了文件？** Pi 的 `read` 工具（在 `packages/coding-agent` 中定义）实际读取了磁盘文件。

**下一轮模型请求多带了什么？** 第 2 轮模型请求的上下文中多了 read 工具的返回结果（文件内容 "P4-EXP-731"），模型据此回答。

**调用链路简图：**
```
用户输入 → coding-agent(TUI) → agent(Agent.prompt) → ai(streamFunction) → 远程模型
                                          ↓
                                    工具循环(read/edit/write)
                                          ↓
                                    工具结果加入上下文
                                          ↓
                                    再次请求模型 → 回复用户
```
