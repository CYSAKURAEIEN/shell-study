#!/bin/bash

# ============================================
# Shell字符串操作示例
# ============================================

echo "====== Shell 字符串操作示例 ======"
echo

# 1. 字符串定义
echo "1. 字符串定义方式："
str1='单引号字符串'
str2="双引号字符串"
str3="包含变量的字符串: $USER"
str4='单引号不解析变量: $USER'

echo "单引号: $str1"
echo "双引号: $str2"
echo "双引号+变量: $str3"
echo "单引号+变量: $str4"
echo

# 2. 字符串拼接
echo "2. 字符串拼接："
first_name="张"
last_name="三"
full_name="$first_name$last_name"
echo "拼接结果: $full_name"

# 直接拼接
greeting="Hello, "$USER"!"
echo "$greeting"
echo

# 3. 获取字符串长度
echo "3. 字符串长度："
text="Hello World"
echo "字符串: $text"
echo "长度: ${#text}"
echo

# 4. 提取子字符串
echo "4. 提取子字符串："
string="Hello World, Welcome to Shell"
echo "原字符串: $string"
echo "从位置7开始提取5个字符: ${string:7:5}"
echo "从位置0开始提取5个字符: ${string:0:5}"
echo "从位置7到末尾: ${string:7}"
echo

# 5. 字符串截取（从左边）
echo "5. 字符串截取 - 从左边："
filename="archive.tar.gz"
echo "文件名: $filename"
echo "删除第一个.及其左边: ${filename#*.}"
echo "删除最后一个.及其左边: ${filename##*.}"
echo

# 6. 字符串截取（从右边）
echo "6. 字符串截取 - 从右边："
filepath="/home/user/documents/file.txt"
echo "路径: $filepath"
echo "删除第一个/及其右边: ${filepath%/*}"
echo "删除最后一个/及其右边: ${filepath%%/*}"
echo "获取文件名: ${filepath##*/}"
echo

# 7. 字符串替换
echo "7. 字符串替换："
text="I love Python, Python is great"
echo "原字符串: $text"
echo "替换第一个Python: ${text/Python/Shell}"
echo "替换所有Python: ${text//Python/Shell}"
echo

# 8. 字符串删除
echo "8. 字符串删除："
sentence="Hello World World"
echo "原字符串: $sentence"
echo "删除第一个World: ${sentence/World/}"
echo "删除所有World: ${sentence//World/}"
echo

# 9. 大小写转换
echo "9. 大小写转换："
mixed="Hello World"
echo "原字符串: $mixed"
echo "转大写(全部): ${mixed^^}"
echo "转小写(全部): ${mixed,,}"
echo "首字母大写: ${mixed^}"
echo "首字母小写: ${mixed,}"
echo

# 10. 字符串比较
echo "10. 字符串比较："
str_a="apple"
str_b="banana"

if [ "$str_a" = "$str_b" ]; then
    echo "$str_a 等于 $str_b"
else
    echo "$str_a 不等于 $str_b"
fi

if [ "$str_a" \< "$str_b" ]; then
    echo "$str_a 字典序小于 $str_b"
fi
echo

# 11. 检查字符串是否包含子串
echo "11. 检查子串："
main_str="Hello World"
sub_str="World"

if [[ $main_str == *"$sub_str"* ]]; then
    echo "'$main_str' 包含 '$sub_str'"
else
    echo "'$main_str' 不包含 '$sub_str'"
fi
echo

# 12. 字符串分割
echo "12. 字符串分割："
data="apple,banana,orange,grape"
echo "原字符串: $data"
echo "分割结果:"

IFS=',' read -ra fruits <<< "$data"
for fruit in "${fruits[@]}"; do
    echo "  - $fruit"
done
echo

# 13. 字符串去除空格
echo "13. 去除空格："
spaced="   Hello World   "
echo "原字符串: '$spaced'"
# 去除首尾空格
trimmed=$(echo "$spaced" | xargs)
echo "去除后: '$trimmed'"
echo

# 14. 字符串反转
echo "14. 字符串反转："
original="Hello"
reversed=$(echo "$original" | rev)
echo "原字符串: $original"
echo "反转后: $reversed"
echo

# 15. 检查字符串是否为空
echo "15. 检查空字符串："
empty=""
non_empty="Hello"

[ -z "$empty" ] && echo "empty 是空字符串" || echo "empty 不是空字符串"
[ -n "$non_empty" ] && echo "non_empty 不是空字符串" || echo "non_empty 是空字符串"
echo

# 16. 字符串重复
echo "16. 字符串重复："
char="-"
repeated=$(printf '%*s' 30 | tr ' ' "$char")
echo "重复30次: $repeated"
echo

# 17. 字符串格式化输出
echo "17. 格式化输出："
name="Alice"
age=25
printf "姓名: %-10s 年龄: %d\n" "$name" "$age"
printf "格式化数字: %05d\n" 42
printf "浮点数: %.2f\n" 3.14159
echo

# 18. 实用示例：解析配置
echo "18. 实用示例 - 解析键值对："
config="username=admin password=secret123 port=8080"
echo "配置字符串: $config"

for pair in $config; do
    key="${pair%=*}"
    value="${pair#*=}"
    echo "  $key -> $value"
done
echo

echo "====== 字符串操作示例结束 ======"
