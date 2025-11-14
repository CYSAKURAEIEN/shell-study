#!/bin/bash

# ============================================
# 练习1: Hello World增强版 - 参考答案
# ============================================

# 颜色定义
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m'

# 获取当前小时
current_hour=$(date +%H)

# 确定问候语
if [ $current_hour -ge 5 ] && [ $current_hour -lt 12 ]; then
    greeting="早上好"
    message="祝你有美好的一天！"
    color=$YELLOW
elif [ $current_hour -ge 12 ] && [ $current_hour -lt 18 ]; then
    greeting="下午好"
    message="希望你工作顺利！"
    color=$BLUE
else
    greeting="晚上好"
    message="祝你有个愉快的夜晚！"
    color=$GREEN
fi

# 获取用户名
if [ -n "$1" ]; then
    username=$1
else
    read -p "请输入你的名字: " username
fi

# 获取当前时间
current_time=$(date '+%Y-%m-%d %H:%M:%S')

# 输出问候
echo -e "${color}${greeting}，${username}！${NC}"
echo "当前时间：$current_time"
echo "$message"

# 扩展：显示额外信息
echo
echo "系统信息："
echo "  主机名: $(hostname)"
echo "  用户: $USER"
echo "  Shell: $SHELL"
