# Shell 脚本调试技巧

调试是开发过程中的重要环节。本文档介绍各种Shell脚本调试技巧和工具。

## 1. 基本调试选项

### 1.1 bash -x (跟踪执行)

显示每一行命令的执行：

```bash
# 方法1：命令行运行
bash -x script.sh

# 方法2：在脚本中启用
#!/bin/bash
set -x
# 你的代码
set +x  # 关闭跟踪
```

输出示例：
```
+ echo 'Hello World'
Hello World
+ x=10
+ '[' 10 -gt 5 ']'
+ echo 'x is greater than 5'
x is greater than 5
```

### 1.2 bash -v (显示输入行)

显示读取的每一行：

```bash
bash -v script.sh
```

### 1.3 组合选项

```bash
bash -xv script.sh  # 同时显示输入和执行
```

### 1.4 set 命令选项

```bash
#!/bin/bash

set -e  # 遇到错误立即退出
set -u  # 使用未定义变量时报错
set -o pipefail  # 管道中任何命令失败都返回失败
set -x  # 打印执行的命令

# 组合使用
set -euxo pipefail
```

## 2. 调试输出

### 2.1 echo 调试

```bash
#!/bin/bash

# 简单调试
echo "DEBUG: x = $x"

# 显示变量类型和值
echo "DEBUG: var is ${var:-unset}"

# 显示函数调用
debug_function() {
    echo "DEBUG: Entering function: ${FUNCNAME[0]}"
    echo "DEBUG: Arguments: $*"
    # 函数体
    echo "DEBUG: Exiting function: ${FUNCNAME[0]}"
}
```

### 2.2 调试函数

```bash
# 条件调试函数
DEBUG=${DEBUG:-false}

debug() {
    if [[ $DEBUG == true ]]; then
        echo "[DEBUG] $*" >&2
    fi
}

# 使用
debug "Processing file: $filename"
debug "Current value: x=$x, y=$y"

# 运行时启用调试
# DEBUG=true ./script.sh
```

### 2.3 日志级别

```bash
#!/bin/bash

# 日志级别
LOG_LEVEL=${LOG_LEVEL:-INFO}

log() {
    local level=$1
    shift
    local message="$*"
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')

    # 级别优先级
    declare -A levels=([DEBUG]=0 [INFO]=1 [WARN]=2 [ERROR]=3)
    local current_level=${levels[$LOG_LEVEL]:-1}
    local message_level=${levels[$level]:-1}

    if [[ $message_level -ge $current_level ]]; then
        echo "[$timestamp] [$level] $message" >&2
    fi
}

# 使用
log DEBUG "Debug information"
log INFO "Information message"
log WARN "Warning message"
log ERROR "Error occurred"

# 设置日志级别
# LOG_LEVEL=DEBUG ./script.sh
```

## 3. 断点调试

### 3.1 简单断点

```bash
#!/bin/bash

# 在关键位置插入断点
pause() {
    echo "=== 断点: ${BASH_SOURCE[1]}:${BASH_LINENO[0]} ==="
    echo "当前变量:"
    echo "  x = $x"
    echo "  y = $y"
    read -p "按回车继续..." _
}

x=10
y=20
pause

z=$((x + y))
echo "z = $z"
```

### 3.2 条件断点

```bash
# 只在特定条件下暂停
conditional_break() {
    local condition=$1
    shift
    local message="$*"

    if eval "$condition"; then
        echo "=== 条件断点触发: $message ==="
        echo "条件: $condition"
        read -p "按回车继续..." _
    fi
}

# 使用
counter=0
for i in {1..10}; do
    ((counter++))
    conditional_break "[[ $counter -eq 5 ]]" "Counter reached 5"
done
```

## 4. 变量检查

### 4.1 显示所有变量

```bash
# 显示所有变量
set

# 显示所有函数
declare -F

# 显示特定变量
declare -p variable_name

# 显示数组
declare -p array_name
```

### 4.2 变量跟踪

```bash
#!/bin/bash

# 跟踪变量变化
trace_var() {
    local var_name=$1
    local old_value="${!var_name}"

    trap "
        local new_value=\"\${$var_name}\"
        if [[ \$new_value != $old_value ]]; then
            echo \"[TRACE] $var_name changed: $old_value -> \$new_value\" >&2
            old_value=\$new_value
        fi
    " DEBUG
}

# 使用
x=10
trace_var x
x=20  # 会输出变化
x=30  # 会输出变化
```

## 5. 函数调试

### 5.1 函数调用栈

```bash
#!/bin/bash

# 显示调用栈
show_call_stack() {
    echo "=== Call Stack ===" >&2
    local frame=0
    while caller $frame; do
        ((frame++))
    done | while read line func file; do
        echo "  at $func ($file:$line)" >&2
    done
}

# 在错误处理中使用
error_handler() {
    echo "错误发生在:" >&2
    show_call_stack
    exit 1
}

trap error_handler ERR
```

### 5.2 函数执行计时

```bash
# 测量函数执行时间
time_function() {
    local func_name=$1
    shift
    local args="$@"

    local start_time=$(date +%s.%N)

    # 执行函数
    $func_name "$@"

    local end_time=$(date +%s.%N)
    local duration=$(echo "$end_time - $start_time" | bc)

    echo "[TIMING] $func_name: ${duration}s" >&2
}

# 使用
slow_function() {
    sleep 1
    echo "Function complete"
}

time_function slow_function
```

## 6. 错误处理

### 6.1 trap ERR

```bash
#!/bin/bash

set -e

error_handler() {
    local line_number=$1
    local command="$2"

    echo "错误发生在第 $line_number 行" >&2
    echo "失败的命令: $command" >&2
    exit 1
}

trap 'error_handler ${LINENO} "$BASH_COMMAND"' ERR

# 测试
false  # 会触发错误处理
```

### 6.2 详细错误信息

```bash
#!/bin/bash

# 保存错误上下文
save_error_context() {
    local error_code=$?
    local line_number=${BASH_LINENO[0]}
    local function_name=${FUNCNAME[1]}

    cat > /tmp/error_context.txt << EOF
错误代码: $error_code
行号: $line_number
函数: $function_name
命令: $BASH_COMMAND
时间: $(date)
用户: $USER
主机: $(hostname)
工作目录: $PWD
EOF

    cat /tmp/error_context.txt >&2
}

trap save_error_context ERR
```

## 7. 管道调试

### 7.1 检查管道状态

```bash
#!/bin/bash

set -o pipefail

# 获取管道中每个命令的退出状态
pipe_status_check() {
    command1 | command2 | command3
    local pipe_status=("${PIPESTATUS[@]}")

    echo "管道状态:"
    for i in "${!pipe_status[@]}"; do
        echo "  命令 $((i+1)): ${pipe_status[$i]}"
    done
}
```

### 7.2 管道中间结果

```bash
# 查看管道中间数据
cat file.txt | tee /tmp/pipe_debug.txt | grep pattern

# 或使用函数
debug_pipe() {
    tee >(cat >&2)
}

cat file.txt | debug_pipe | grep pattern
```

## 8. 调试工具

### 8.1 bashdb (Bash 调试器)

```bash
# 安装 bashdb
sudo apt install bashdb  # Ubuntu/Debian

# 使用
bashdb script.sh

# bashdb 命令:
# s - 单步执行
# n - 下一行
# c - 继续执行
# p var - 打印变量
# l - 显示代码
# b 行号 - 设置断点
# q - 退出
```

### 8.2 shellcheck (静态分析)

```bash
# 安装
sudo apt install shellcheck

# 使用
shellcheck script.sh

# 常见问题检查
# SC2086: 未引用的变量
# SC2006: 使用旧式命令替换
# SC2046: 未引用的命令替换
# SC2181: 检查退出码应使用 if command
```

### 8.3 自定义调试脚本

```bash
#!/bin/bash
# debug-wrapper.sh

# 调试包装器
DEBUG_LOG="/tmp/debug_$$.log"

exec 1> >(tee -a "$DEBUG_LOG")
exec 2>&1

echo "=== 调试会话开始: $(date) ==="
echo "脚本: $1"
echo "参数: ${@:2}"
echo "================================"
echo

# 启用调试模式运行脚本
bash -x "$@"

echo
echo "=== 调试会话结束: $(date) ==="
echo "日志保存在: $DEBUG_LOG"
```

## 9. 性能分析

### 9.1 执行时间分析

```bash
#!/bin/bash

# 分析脚本各部分执行时间
PS4='+ $(date "+%s.%N") ${BASH_SOURCE}:${LINENO}: ${FUNCNAME[0]:+${FUNCNAME[0]}(): }'
set -x

# 你的代码
sleep 1
echo "test"
sleep 0.5

set +x

# 分析输出
# + 1642168800.123456789 script.sh:8: sleep 1
```

### 9.2 资源使用监控

```bash
# 监控内存和CPU使用
monitor_resources() {
    local pid=$1
    local interval=${2:-1}

    while kill -0 $pid 2>/dev/null; do
        ps -p $pid -o %cpu,%mem,vsz,rss | tail -1 | \
            awk '{print "[MONITOR]", "CPU:", $1"%", "MEM:", $2"%", "VSZ:", $3, "RSS:", $4}'
        sleep $interval
    done
}

# 在后台运行监控
your_command &
command_pid=$!
monitor_resources $command_pid &
monitor_pid=$!

wait $command_pid
kill $monitor_pid 2>/dev/null
```

## 10. 常见问题调试

### 10.1 空格和特殊字符

```bash
# 显示隐藏字符
cat -A file.txt

# 检查行尾
od -c file.txt

# 转换行尾
dos2unix file.txt
```

### 10.2 变量扩展问题

```bash
# 调试变量扩展
set -v

var="hello world"
echo $var      # 可能出问题
echo "$var"    # 安全
echo "${var}"  # 最安全
```

### 10.3 权限问题

```bash
# 检查权限
ls -la script.sh

# 检查是否可执行
if [[ -x script.sh ]]; then
    echo "可执行"
else
    echo "不可执行"
fi

# 调试权限问题
bash -x -c '
    echo "当前用户: $USER"
    echo "用户ID: $UID"
    echo "组ID: $GROUPS"
    ls -la "$1"
    [[ -r $1 ]] && echo "可读" || echo "不可读"
    [[ -w $1 ]] && echo "可写" || echo "不可写"
    [[ -x $1 ]] && echo "可执行" || echo "不可执行"
' _ "$file"
```

## 11. 交互式调试

### 11.1 REPL (读取-求值-输出循环)

```bash
#!/bin/bash

# 简单的交互式调试环境
debug_repl() {
    echo "=== 调试 REPL ==="
    echo "输入命令或 'exit' 退出"

    while true; do
        read -p "debug> " cmd

        case $cmd in
            exit|quit)
                break
                ;;
            vars)
                set | grep "^[a-zA-Z]"
                ;;
            funcs)
                declare -F
                ;;
            *)
                eval "$cmd"
                ;;
        esac
    done
}

# 在脚本中启动 REPL
# debug_repl
```

## 12. 调试技巧总结

### 12.1 快速调试检查清单

```bash
# 1. 添加调试输出
echo "DEBUG: var=$var"

# 2. 检查退出码
echo "Last exit code: $?"

# 3. 显示行号
echo "Line: ${LINENO}"

# 4. 显示函数名
echo "Function: ${FUNCNAME[0]}"

# 5. 显示脚本名
echo "Script: ${BASH_SOURCE[0]}"

# 6. 显示所有参数
echo "Args: $@"

# 7. 检查变量是否设置
echo "var is ${var:-not set}"

# 8. 显示数组内容
echo "Array: ${array[@]}"

# 9. 显示数组长度
echo "Array length: ${#array[@]}"

# 10. 显示命令输出
echo "Output: $(command)"
```

### 12.2 调试模板

```bash
#!/bin/bash

# ============================================
# 调试友好的脚本模板
# ============================================

# 启用严格模式
set -euo pipefail

# 调试选项
DEBUG=${DEBUG:-false}
VERBOSE=${VERBOSE:-false}

# 颜色
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m'

# 调试函数
debug() {
    [[ $DEBUG == true ]] && echo -e "${YELLOW}[DEBUG]${NC} $*" >&2
}

# 详细输出
verbose() {
    [[ $VERBOSE == true ]] && echo "$*" >&2
}

# 错误处理
error_handler() {
    echo -e "${RED}错误发生在:${NC}" >&2
    echo "  文件: ${BASH_SOURCE[1]}" >&2
    echo "  行号: ${BASH_LINENO[0]}" >&2
    echo "  函数: ${FUNCNAME[1]}" >&2
    echo "  命令: $BASH_COMMAND" >&2
}

trap error_handler ERR

# 主函数
main() {
    debug "Script started"
    debug "Arguments: $@"

    # 你的代码

    debug "Script completed"
}

# 运行
main "$@"
```

## 13. 在线调试资源

- [ShellCheck Online](https://www.shellcheck.net/) - 在线语法检查
- [Explain Shell](https://explainshell.com/) - 命令解释
- [Bash Hackers Wiki](https://wiki.bash-hackers.org/) - Bash 文档

## 14. 调试最佳实践

1. **早期和频繁调试**: 不要等到问题堆积
2. **使用版本控制**: 便于回退和比较
3. **编写测试**: 自动化测试可以快速发现问题
4. **代码审查**: 让他人检查你的代码
5. **使用 shellcheck**: 自动发现常见错误
6. **保持简单**: 复杂的代码难以调试
7. **记录日志**: 生产环境的调试依赖日志
8. **渐进式开发**: 小步前进，及时测试

记住：**好的调试技巧可以节省大量时间！**
