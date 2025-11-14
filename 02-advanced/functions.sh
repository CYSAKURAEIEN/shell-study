#!/bin/bash

# ============================================
# Shell函数示例
# ============================================

echo "====== Shell 函数示例 ======"
echo

# 1. 基本函数定义
echo "1. 基本函数定义："

greet() {
    echo "Hello, World!"
}

greet
echo

# 2. 带参数的函数
echo "2. 带参数的函数："

greet_user() {
    echo "Hello, $1!"
}

greet_user "Alice"
greet_user "Bob"
echo

# 3. 多个参数
echo "3. 多个参数的函数："

add() {
    local result=$(($1 + $2))
    echo "result"
}

sum=$(add 10 20)
echo "10 + 20 = $sum"
echo

# 4. 函数返回值
echo "4. 函数返回值："

is_even() {
    if [ $(($1 % 2)) -eq 0 ]; then
        return 0  # 成功（真）
    else
        return 1  # 失败（假）
    fi
}

if is_even 10; then
    echo "10 是偶数"
fi

if ! is_even 7; then
    echo "7 是奇数"
fi
echo

# 5. 局部变量和全局变量
echo "5. 局部变量和全局变量："

global_var="我是全局变量"

test_scope() {
    local local_var="我是局部变量"
    global_var="全局变量被修改了"

    echo "  函数内 - 局部变量: $local_var"
    echo "  函数内 - 全局变量: $global_var"
}

echo "函数调用前 - 全局变量: $global_var"
test_scope
echo "函数调用后 - 全局变量: $global_var"
echo "函数调用后 - 局部变量: $local_var (应该为空)"
echo

# 6. 函数中的$@和$*
echo "6. 函数中使用所有参数："

print_all() {
    echo "  参数个数: $#"
    echo "  所有参数: $@"

    local count=1
    for arg in "$@"; do
        echo "    参数$count: $arg"
        ((count++))
    done
}

print_all apple banana orange
echo

# 7. 函数递归
echo "7. 递归函数（计算阶乘）："

factorial() {
    if [ $1 -le 1 ]; then
        echo 1
    else
        local prev=$(factorial $(($1 - 1)))
        echo $(($1 * prev))
    fi
}

echo "5的阶乘: $(factorial 5)"
echo

# 8. 函数中的数组
echo "8. 函数处理数组："

print_array() {
    local arr=("$@")
    echo "  数组长度: ${#arr[@]}"
    for item in "${arr[@]}"; do
        echo "    - $item"
    done
}

fruits=("apple" "banana" "orange")
print_array "${fruits[@]}"
echo

# 9. 函数返回数组
echo "9. 函数返回数组："

create_array() {
    local result=("元素1" "元素2" "元素3")
    echo "${result[@]}"
}

my_array=($(create_array))
echo "返回的数组:"
for item in "${my_array[@]}"; do
    echo "  - $item"
done
echo

# 10. 错误处理
echo "10. 函数中的错误处理："

safe_divide() {
    if [ $2 -eq 0 ]; then
        echo "错误: 除数不能为0" >&2
        return 1
    fi

    echo $(($1 / $2))
    return 0
}

if result=$(safe_divide 10 2); then
    echo "10 / 2 = $result"
fi

if ! safe_divide 10 0; then
    echo "除法操作失败"
fi
echo

# 11. 函数库模式
echo "11. 函数库模式："

# 数学函数库
math_max() {
    [ $1 -gt $2 ] && echo $1 || echo $2
}

math_min() {
    [ $1 -lt $2 ] && echo $1 || echo $2
}

math_abs() {
    [ $1 -lt 0 ] && echo $((-$1)) || echo $1
}

echo "max(10, 20) = $(math_max 10 20)"
echo "min(10, 20) = $(math_min 10 20)"
echo "abs(-15) = $(math_abs -15)"
echo

# 12. 函数重载（模拟）
echo "12. 根据参数数量执行不同操作："

process() {
    case $# in
        0)
            echo "  没有参数"
            ;;
        1)
            echo "  单个参数: $1"
            ;;
        2)
            echo "  两个参数: $1 和 $2"
            ;;
        *)
            echo "  多个参数: $@"
            ;;
    esac
}

process
process "one"
process "one" "two"
process "one" "two" "three"
echo

# 13. 回调函数
echo "13. 回调函数模式："

process_items() {
    local callback=$1
    shift
    local items=("$@")

    for item in "${items[@]}"; do
        $callback "$item"
    done
}

uppercase() {
    echo "  ${1^^}"
}

lowercase() {
    echo "  ${1,,}"
}

echo "转大写:"
process_items uppercase "hello" "world"

echo "转小写:"
process_items lowercase "HELLO" "WORLD"
echo

# 14. 函数帮助文档
echo "14. 带帮助文档的函数："

backup_file() {
    # 用法: backup_file <source_file> [destination]
    # 功能: 备份文件到指定位置或默认位置
    # 参数:
    #   source_file - 要备份的源文件
    #   destination - 备份目标位置（可选）

    if [ $# -lt 1 ]; then
        echo "用法: backup_file <source_file> [destination]" >&2
        return 1
    fi

    local source=$1
    local dest=${2:-"${source}.bak"}

    if [ ! -f "$source" ]; then
        echo "错误: 源文件不存在: $source" >&2
        return 1
    fi

    cp "$source" "$dest"
    echo "已备份: $source -> $dest"
}

# 创建测试文件
echo "测试内容" > /tmp/test.txt
backup_file /tmp/test.txt
backup_file /tmp/test.txt /tmp/test_backup.txt
rm -f /tmp/test.txt /tmp/test.txt.bak /tmp/test_backup.txt
echo

# 15. 实用函数集合
echo "15. 实用函数集合："

# 日志函数
log() {
    local level=$1
    shift
    local message="$@"
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] [$level] $message"
}

# 确认函数
confirm() {
    read -p "$1 (y/n): " response
    case $response in
        [Yy]* ) return 0;;
        * ) return 1;;
    esac
}

# 重试函数
retry() {
    local max_attempts=$1
    shift
    local command="$@"
    local attempt=1

    while [ $attempt -le $max_attempts ]; do
        echo "  尝试 $attempt/$max_attempts: $command"
        if eval "$command"; then
            return 0
        fi
        ((attempt++))
        sleep 1
    done

    return 1
}

log "INFO" "这是一条信息日志"
log "ERROR" "这是一条错误日志"

echo "演示重试函数:"
retry 3 "[ $RANDOM -gt 20000 ]"
echo

echo "====== 函数示例结束 ======"
