# 实践课1：Pi Agent 安装与基础使用 [LiuZiyu]

## 任务一：本地安装并启动 Pi

- 安装方式：npm 全局安装（macOS）
- 安装命令：`npm install -g @earendil-works/pi-coding-agent`
- Pi 版本：**1.7.0**
- 工作目录：`~/Documents/pi Agent实践/pi-test`

![S1-S2 启动与第一次会话](screenshots/S1-S2-%E5%90%AF%E5%8A%A8%E4%B8%8E%E7%AC%AC%E4%B8%80%E6%AC%A1%E4%BC%9A%E8%AF%9D.png)

*图1：Pi v1.7.0 启动成功，显示版本号、工作目录、快捷键提示*

## 任务二：配置模型并完成第一次会话

- 配置方式：API Key（DeepSeek）
- 环境变量：`DEEPSEEK_API_KEY` 写入 `~/.zshrc`
- 第一次会话：输入"你好，请介绍一下你自己"，模型正常回复

![S1-S2 启动与第一次会话](screenshots/S1-S2-%E5%90%AF%E5%8A%A8%E4%B8%8E%E7%AC%AC%E4%B8%80%E6%AC%A1%E4%BC%9A%E8%AF%9D.png)

*图2：第一次会话——提问"你好，请介绍一下你自己"+ 模型回复 + 底部显示 deepseek 模型名*

## 任务三：切换模型与思考级别

- 切换前模型：`deepseek-flash`
- 切换后模型：`deepseek-v4-pro`
- 思考级别切换：`low` → `high`
- 切换后验证：发送"请用一句话解释持续集成"，模型正常回复

![S3a 模型选择器与持续集成](screenshots/S3a-%E6%A8%A1%E5%9E%8B%E9%80%89%E6%8B%A9%E5%99%A8%E4%B8%8E%E6%8C%81%E7%BB%AD%E9%9B%86%E6%88%90.png)

*图3：/model 打开模型选择器（deepseek-v4-pro / deepseek-flash），切换后发送"持续集成"问题验证*

![S3b 思考级别 high](screenshots/S3b-%E6%80%9D%E8%80%83%E7%BA%A7%E5%88%ABhigh.png)

*图4：/thinking 切换思考级别到 high，底部状态栏显示 deepseek-v4-pro · high*

## 任务四：@ 引用代码文件 + 图片粘贴

### A. @ 引用代码文件

- 文件：`pi-test/hello.py`（add 函数，运行输出 5）
- 输入：`@hello.py 请解释这个文件的功能，说明运行后输出什么。只解释，不修改文件。`
- 结果：模型正确解释 add 函数并输出 5

![S4 hello.py 文件引用](screenshots/S4-hello-py-reference.png)

*图5：@hello.py 高亮引用，模型解释 add(2,3)=5*

### B. 粘贴小图片

- 图片：200×200 深蓝正方形 + 白色数字 7（`square7.png`）
- 输入：`@square7.png 请描述图片中的颜色、形状和数字。`
- 结果：模型识别出深蓝色背景、正方形、数字 7

![S5 图片识别](screenshots/S5-%E5%9B%BE%E7%89%87%E8%AF%86%E5%88%AB.png)

*图6：图片识别——深蓝色正方形背景，中央白色粗体数字 7*

## 任务五：安装并使用插件

- 插件名称：`pi-web-access`
- 安装命令：`pi install npm:pi-web-access -l --approve`（项目级安装）
- 安装位置：`pi-test/.pi/settings.json`
- 重启 Pi 后启动画面显示 `[Extensions] pi-web-access:dist`
- 功能验证：输入"请获取 https://example.com 的页面标题"，模型返回 "Example Domain"

![S6a Extensions 加载](screenshots/S6a-Extensions%E5%8A%A0%E8%BD%BD.png)

*图7：启动画面 [Extensions] 区域显示 pi-web-access:dist 已加载*

![S6b 插件功能 ExampleDomain](screenshots/S6b-%E6%8F%92%E4%BB%B6%E5%8A%9F%E8%83%BD-ExampleDomain.png)

*图8：插件功能验证——获取 https://example.com 页面标题，返回 "Example Domain"*

## 任务六（选做）：PPT Skill

未完成选做项。

## 作业提交

- 个人仓库：https://github.com/Liuziyu0714/pi-agent-practice-1
- 课程 Issue：https://github.com/hunnuOpenSourceSoftware2026/assignments/issues/751
