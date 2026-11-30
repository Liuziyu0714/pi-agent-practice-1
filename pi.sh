#!/bin/zsh
# Pi Agent 启动脚本 - 解决沙箱目录权限问题
export PI_CODING_AGENT_DIR="$(cd "$(dirname "$0")" && pwd)/.pi-agent"
exec pi "$@"
