#!/bin/bash

# ============================================
# Shell参数处理示例
# ============================================

echo "====== Shell 参数处理示例 ======"
echo

# 1. 基本参数
echo "1. 基本位置参数："
echo "脚本名称: $0"
echo "第一个参数: $1"
echo "第二个参数: $2"
echo "第三个参数: $3"
echo

# 2. 特殊变量
echo "2. 特殊参数变量："
echo "所有参数(分开): $@"
echo "所有参数(整体): $*"
echo "参数个数: $#"
echo "上个命令退出状态: $?"
echo "当前Shell进程ID: $$"
echo

# 3. 遍历所有参数
echo "3. 遍历所有参数："
if [ $# -eq 0 ]; then
    echo "没有传入参数"
    echo "用法: $0 参数1 参数2 ..."
else
    echo "传入了 $# 个参数："
    for param in "$@"; do
        echo "  - $param"
    done
fi
echo

# 4. shift命令
echo "4. shift命令（移位参数）："
echo "原始参数: $@"
if [ $# -gt 0 ]; then
    echo "第一个参数: $1"
    shift
    echo "shift后第一个参数: $1"
    echo "shift后所有参数: $@"
fi
echo

# 5. 参数默认值
echo "5. 参数默认值："
name=${1:-"默认用户"}
port=${2:-8080}
echo "用户名: $name"
echo "端口: $port"
echo

# 6. 命令行选项解析（简单版）
echo "6. 简单选项解析："
echo "示例: $0 -u username -p password"
echo

# 7. getopts 选项解析
echo "7. 使用getopts解析选项："

# 重置getopts（因为我们可能在脚本中多次使用）
OPTIND=1

username=""
password=""
verbose=false

# 创建一个函数来演示getopts
parse_options() {
    while getopts "u:p:v" opt; do
        case $opt in
            u)
                username="$OPTARG"
                ;;
            p)
                password="$OPTARG"
                ;;
            v)
                verbose=true
                ;;
            \?)
                echo "无效选项: -$OPTARG" >&2
                return 1
                ;;
            :)
                echo "选项 -$OPTARG 需要参数" >&2
                return 1
                ;;
        esac
    done
}

# 如果有参数就解析
if [ $# -gt 0 ]; then
    parse_options "$@"

    echo "解析结果:"
    [ -n "$username" ] && echo "  用户名: $username"
    [ -n "$password" ] && echo "  密码: $password"
    [ "$verbose" = true ] && echo "  详细模式: 开启"
fi
echo

# 8. 参数验证
echo "8. 参数验证示例："

validate_number() {
    if [[ $1 =~ ^[0-9]+$ ]]; then
        echo "  '$1' 是有效数字"
        return 0
    else
        echo "  '$1' 不是有效数字"
        return 1
    fi
}

validate_email() {
    if [[ $1 =~ ^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$ ]]; then
        echo "  '$1' 是有效邮箱"
        return 0
    else
        echo "  '$1' 不是有效邮箱"
        return 1
    fi
}

validate_number "123"
validate_number "abc"
validate_email "user@example.com"
validate_email "invalid-email"
echo

# 9. 读取用户输入
echo "9. 读取用户输入："
read -p "请输入你的名字: " input_name
echo "你好, $input_name!"
echo

# 10. 读取密码（隐藏输入）
echo "10. 读取密码（不回显）："
read -s -p "请输入密码: " input_password
echo
echo "密码已接收（长度: ${#input_password}）"
echo

# 11. 带超时的输入
echo "11. 带超时的输入："
if read -t 5 -p "5秒内输入内容（否则超时）: " timed_input; then
    echo "你输入了: $timed_input"
else
    echo
    echo "输入超时"
fi
echo

# 12. 读取单个字符
echo "12. 读取单个字符："
read -n 1 -p "按任意键继续..." any_key
echo
echo "你按了: $any_key"
echo

# 13. 是/否确认
echo "13. 确认提示："
read -p "是否继续? (y/n): " confirm
case $confirm in
    [Yy]* )
        echo "继续执行..."
        ;;
    [Nn]* )
        echo "取消执行"
        ;;
    * )
        echo "无效输入"
        ;;
esac
echo

# 14. 参数数组
echo "14. 参数数组操作："
args=("$@")
echo "参数数组长度: ${#args[@]}"
if [ ${#args[@]} -gt 0 ]; then
    echo "第一个参数: ${args[0]}"
    echo "最后一个参数: ${args[-1]}"
fi
echo

# 15. 实用示例：完整的参数解析
echo "15. 完整示例 - 带帮助的脚本："

show_help() {
    cat << EOF
用法: $0 [选项] [参数]

选项:
    -h, --help      显示帮助信息
    -u, --user      指定用户名
    -p, --port      指定端口号（默认: 8080）
    -v, --verbose   详细输出模式

示例:
    $0 -u admin -p 3000 -v
    $0 --user admin --port 3000 --verbose

EOF
}

# 如果传入了 -h 或 --help，显示帮助
for arg in "$@"; do
    if [ "$arg" = "-h" ] || [ "$arg" = "--help" ]; then
        show_help
        break
    fi
done
echo

# 16. 环境变量作为参数
echo "16. 环境变量作为配置："
APP_PORT=${APP_PORT:-8080}
APP_HOST=${APP_HOST:-localhost}
echo "主机: $APP_HOST"
echo "端口: $APP_PORT"
echo "提示: 可通过环境变量设置，如 APP_PORT=3000 $0"
echo

echo "====== 参数处理示例结束 ======"
echo
echo "尝试运行："
echo "  $0 参数1 参数2 参数3"
echo "  $0 -u admin -p secret -v"
