# 实践课6：Pi Agent 已有功能分析与需求设计 [LiuZiyu]

## 基线信息

- 小组仓库：https://github.com/astudytissue/pi-hunnu-2026
- 课程版基线提交号：`df1a6d8c83d5458003103b7a5dc6cb9b3d966fa2`（main 分支，2026-11-14）
- 基线分支：`main`（原版 Pi）
- 功能分支：`feat/session-files-zhoujiahao`
- 课程版 Pi 版本：1.5.2

## 任务一：现状分析

| 用户想完成什么 | 原版如何操作，实际结果 | 哪些需求还无法完成 |
|---------------|----------------------|-------------------|
| 查看当前会话读写了哪些文件 | 原版只有 `/session` 显示消息数、token、费用，无法按文件维度展示工具操作 | 无法快速知道本会话 read/edit/write 了哪些文件 |
| 审计会话中的文件操作历史 | 没有专门命令，只能翻聊天记录 | 缺少按文件聚合的操作统计 |
| 空会话时确认无文件操作 | `/session` 只显示全局统计，不区分文件操作 | 无法判断是否有意外的文件修改 |

## 任务二：需求分析

### 谁在什么场景下需要什么结果

**场景**：开发者在一个会话中进行多轮文件读写后，想快速确认"这个会话到底碰了哪些文件，每个文件被操作了几次"。

**新增功能**：`/session-files` 斜杠命令

- 触发：用户输入 `/session-files`
- 用户看到：按文件路径列出本会话中成功执行的 read/edit/write 次数
- 空会话：显示 "No successful read/edit/write file operations in this session branch."
- 只读：不调用模型、不追加会话记录、不修改磁盘文件

### 初步实现思路

通过 Pi 的扩展接口（`.pi/extensions/session-files.ts`）实现：
- 注册 `session-files` 命令
- 从会话管理器获取当前会话分支
- 遍历会话消息，找出成功的 read/edit/write 工具调用
- 按规范化文件路径汇总并显示

### 验收条件

1. **正常使用**：成功 read + edit `demo.txt` 后，`/session-files` 显示 `demo.txt — read×1, edit×1`
2. **边界情况**：空会话运行 `/session-files`，显示空提示
3. **回归验证**：失败的 read 调用不计入统计；`/session`、`/export` 原有功能正常

## 交付记录

- 需求 Issue：https://github.com/astudytissue/pi-hunnu-2026/issues/2
- 功能 PR：https://github.com/astudytissue/pi-hunnu-2026/pull/1
- 验证记录：https://github.com/astudytissue/pi-hunnu-2026/issues/4
