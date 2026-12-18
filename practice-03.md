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

## 任务五：本地编译

```bash
npm run build
```

- 结果：成功，退出码 0
- 构建产物：`packages/coding-agent/dist/cli.js`（169 bytes 入口）+ `dist/bundle/`（84 files, 9.4 MiB）
- 版本验证：`node packages/coding-agent/dist/cli.js --version` → `1.5.2`

## 任务六：启动本地源码版本并完成会话

启动命令：
```bash
node packages/coding-agent/dist/cli.js --tui-mode regular
```

会话测试：
- 用非交互模式 `-p` 让 Pi 成功 read + edit `demo.txt`（"old value" → "new value"）
- 确认模型回复正常

## 遇到的困难及解决

| 困难 | 解决 |
|------|------|
| `git clone` 反复 Connection reset by peer | 改用浏览器下载 ZIP 解压 |
| 沙箱网络限制导致 HTTP/2 错误 | `git config --global http.version HTTP/1.1` |
| npm install 安全警告 | 不执行 `npm audit fix --force`，保持锁文件版本 |

## 结论

本地源码开发环境搭建完成。源码在 `pi-hunnu-2026/`，依赖在 `node_modules/`，构建执行了 11 个子包的 tsc 编译，运行版本为 Pi 1.5.2。
