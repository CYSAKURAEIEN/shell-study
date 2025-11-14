#!/bin/bash

# ============================================
# Shell条件判断示例
# ============================================

echo "====== Shell 条件判断示例 ======"
echo

# 1. if 基本语法
echo "1. if 基本语法："
num=10

if [ $num -gt 5 ]; then
    echo "$num 大于 5"
fi
echo

# 2. if-else 语句
echo "2. if-else 语句："
score=85

if [ $score -ge 60 ]; then
    echo "成绩: $score - 及格"
else
    echo "成绩: $score - 不及格"
fi
echo

# 3. if-elif-else 语句
echo "3. if-elif-else 语句："
grade=75

if [ $grade -ge 90 ]; then
    echo "等级: A (优秀)"
elif [ $grade -ge 80 ]; then
    echo "等级: B (良好)"
elif [ $grade -ge 70 ]; then
    echo "等级: C (中等)"
elif [ $grade -ge 60 ]; then
    echo "等级: D (及格)"
else
    echo "等级: F (不及格)"
fi
echo

# 4. 数值比较
echo "4. 数值比较运算符："
a=10
b=20

[ $a -eq $b ] && echo "$a 等于 $b" || echo "$a 不等于 $b"
[ $a -ne $b ] && echo "$a 不等于 $b" || echo "$a 等于 $b"
[ $a -lt $b ] && echo "$a 小于 $b" || echo "$a 大于等于 $b"
[ $a -le $b ] && echo "$a 小于等于 $b" || echo "$a 大于 $b"
[ $a -gt $b ] && echo "$a 大于 $b" || echo "$a 小于等于 $b"
[ $a -ge $b ] && echo "$a 大于等于 $b" || echo "$a 小于 $b"
echo

# 5. 字符串比较
echo "5. 字符串比较："
str1="hello"
str2="world"
str3=""

[ "$str1" = "$str2" ] && echo "str1 等于 str2" || echo "str1 不等于 str2"
[ "$str1" != "$str2" ] && echo "str1 不等于 str2" || echo "str1 等于 str2"
[ -z "$str3" ] && echo "str3 是空字符串" || echo "str3 不是空字符串"
[ -n "$str1" ] && echo "str1 不是空字符串" || echo "str1 是空字符串"
echo

# 6. 文件测试
echo "6. 文件测试运算符："
test_file="/tmp/test_file.txt"
test_dir="/tmp"

# 创建测试文件
touch "$test_file"

if [ -e "$test_file" ]; then
    echo "$test_file 存在"
fi

if [ -f "$test_file" ]; then
    echo "$test_file 是普通文件"
fi

if [ -d "$test_dir" ]; then
    echo "$test_dir 是目录"
fi

if [ -r "$test_file" ]; then
    echo "$test_file 可读"
fi

if [ -w "$test_file" ]; then
    echo "$test_file 可写"
fi

if [ -x "$0" ]; then
    echo "当前脚本可执行"
fi

# 清理测试文件
rm -f "$test_file"
echo

# 7. 逻辑运算
echo "7. 逻辑运算："
age=25
income=5000

if [ $age -ge 18 ] && [ $income -ge 3000 ]; then
    echo "符合贷款条件（年龄>=18 且 收入>=3000）"
fi

if [ $age -lt 18 ] || [ $income -lt 1000 ]; then
    echo "需要监护人（年龄<18 或 收入<1000）"
else
    echo "无需监护人"
fi
echo

# 8. case 语句
echo "8. case 语句示例："
fruit="apple"

case $fruit in
    "apple")
        echo "这是苹果"
        ;;
    "banana")
        echo "这是香蕉"
        ;;
    "orange")
        echo "这是橙子"
        ;;
    *)
        echo "未知水果"
        ;;
esac
echo

# 9. case 高级用法（模式匹配）
echo "9. case 模式匹配："
read -p "请输入一个字符: " char

case $char in
    [a-z])
        echo "小写字母"
        ;;
    [A-Z])
        echo "大写字母"
        ;;
    [0-9])
        echo "数字"
        ;;
    *)
        echo "特殊字符"
        ;;
esac
echo

# 10. 双括号和双方括号
echo "10. 现代测试语法："
x=10

# 双圆括号 - 用于算术运算
if (( x > 5 && x < 15 )); then
    echo "使用 (()) : x 在 5 到 15 之间"
fi

# 双方括号 - 增强的测试命令
name="Alice"
if [[ $name == A* ]]; then
    echo "使用 [[]] : name 以 A 开头"
fi
echo

echo "====== 条件判断示例结束 ======"
