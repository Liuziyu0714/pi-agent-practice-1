# 实践课1：Pi Agent 安装与基础使用 [LiuZiyu]

## 任务一：本地安装并启动 Pi

- 安装方式：npm 全局安装（macOS）
- 安装命令：`npm install -g @earendil-works/pi-coding-agent`
- Pi 版本：**1.7.0**
- 工作目录：`~/Documents/pi Agent实践/pi-test`

**截图证据**：`screenshots/S1-S2-启动与第一次会话.png`

## 任务二：配置模型并完成第一次会话

- 配置方式：API Key（DeepSeek）
- 环境变量：`DEEPSEEK_API_KEY` 写入 `~/.zshrc`
- 第一次会话：输入"你好，请介绍一下你自己"，模型正常回复

**截图证据**：`screenshots/S1-S2-启动与第一次会话.png`（含提问 + 回复 + 底部模型名）

## 任务三：切换模型与思考级别

- 切换前模型：`deepseek-flash`
- 切换后模型：`deepseek-v4-pro`
- 思考级别切换：`low` → `high`
- 切换后验证：发送"请用一句话解释持续集成"，模型正常回复

**截图证据**：
- `screenshots/S3a-模型选择器与持续集成.png`（模型选择器 + 回复）
- `screenshots/S3b-思考级别high.png`（Thinking level: high + 底部状态栏）

## 任务四：@ 引用代码文件 + 图片粘贴

### A. @ 引用代码文件

- 文件：`pi-test/hello.py`（add 函数，运行输出 5）
- 输入：`@hello.py 请解释这个文件的功能，说明运行后输出什么。只解释，不修改文件。`
- 结果：模型正确解释 add 函数并输出 5

**截图证据**：`screenshots/S4-hello-py-reference.png`

### B. 粘贴小图片

- 图片：200×200 深蓝正方形 + 白色数字 7（`square7.png`）
- 输入：`@square7.png 请描述图片中的颜色、形状和数字。`
- 结果：模型识别出深蓝色背景、正方形、数字 7

**截图证据**：`screenshots/S5-图片识别.png`

## 任务五：安装并使用插件

- 插件名称：`pi-web-access`
- 安装命令：`pi install npm:pi-web-access -l --approve`（项目级安装）
- 安装位置：`pi-test/.pi/settings.json`
- 重启 Pi 后启动画面显示 `[Extensions] pi-web-access:dist`
- 功能验证：输入"请获取 https://example.com 的页面标题"，模型返回 "Example Domain"

**截图证据**：
- `screenshots/S6a-Extensions加载.png`（启动画面 Extensions 区域）
- `screenshots/S6b-插件功能-ExampleDomain.png`（插件功能调用结果）

## 任务六（选做）：PPT Skill

未完成选做项。

## 作业提交

- 个人仓库：https://github.com/Liuziyu0714/pi-agent-practice-1
- 课程 Issue：https://github.com/hunnuOpenSourceSoftware2026/assignments/issues/751
