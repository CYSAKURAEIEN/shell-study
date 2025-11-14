#!/bin/bash

# ============================================
# 练习2: 简单计算器 - 参考答案
# ============================================

# 检查参数数量
if [ $# -ne 3 ]; then
    echo "用法: $0 <数字1> <运算符> <数字2>"
    echo "支持的运算符: + - * /"
    echo "示例: $0 10 + 5"
    exit 1
fi

# 获取参数
num1=$1
operator=$2
num2=$3

# 验证数字
is_number() {
    [[ $1 =~ ^-?[0-9]+\.?[0-9]*$ ]]
}

if ! is_number "$num1" || ! is_number "$num2"; then
    echo "错误: 请输入有效的数字"
    exit 1
fi

# 执行计算
calculate() {
    local n1=$1
    local op=$2
    local n2=$3
    local result

    case $op in
        '+')
            result=$(echo "scale=2; $n1 + $n2" | bc)
            ;;
        '-')
            result=$(echo "scale=2; $n1 - $n2" | bc)
            ;;
        '*'|'x'|'×')
            result=$(echo "scale=2; $n1 * $n2" | bc)
            ;;
        '/')
            if [ "$n2" = "0" ] || [ "$n2" = "0.0" ]; then
                echo "错误: 除数不能为0"
                exit 1
            fi
            result=$(echo "scale=2; $n1 / $n2" | bc)
            ;;
        '%')
            result=$(echo "$n1 % $n2" | bc)
            ;;
        '^')
            result=$(echo "scale=2; $n1 ^ $n2" | bc)
            ;;
        *)
            echo "错误: 不支持的运算符 '$op'"
            echo "支持的运算符: + - * / % ^"
            exit 1
            ;;
    esac

    echo "$result"
}

# 执行计算并显示结果
result=$(calculate "$num1" "$operator" "$num2")

# 格式化输出
if [[ $operator == '*' ]]; then
    display_op='*'
else
    display_op=$operator
fi

echo "$num1 $display_op $num2 = $result"

# 扩展：提供计算历史
echo "$num1 $display_op $num2 = $result" >> ~/.calculator_history
