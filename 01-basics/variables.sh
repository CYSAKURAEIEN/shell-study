#!/bin/bash

# ============================================
# Shell变量使用示例
# ============================================

echo "====== Shell 变量示例 ======"
echo

# 1. 定义变量（注意：等号两边不能有空格）
name="Shell学习者"
age=25
version="1.0.0"

echo "1. 基本变量定义："
echo "姓名: $name"
echo "年龄: $age"
echo "版本: ${version}"  # 使用{}可以明确变量边界
echo

# 2. 只读变量
readonly PI=3.14159
echo "2. 只读变量："
echo "圆周率: $PI"
# PI=3.14  # 取消注释会报错，因为只读变量不能修改
echo

# 3. 删除变量
temp="临时变量"
echo "3. 删除变量前："
echo "temp = $temp"
unset temp
echo "删除变量后："
echo "temp = $temp"  # 输出为空
echo

# 4. 变量类型
# 字符串变量
str1='单引号字符串'
str2="双引号字符串"
str3="可以包含变量: $name"
str4='单引号不解析: $name'

echo "4. 字符串变量："
echo "$str1"
echo "$str2"
echo "$str3"
echo "$str4"
echo

# 5. 命令替换
current_date=$(date +%Y-%m-%d)
current_time=`date +%H:%M:%S`  # 旧式写法

echo "5. 命令替换："
echo "当前日期: $current_date"
echo "当前时间: $current_time"
echo

# 6. 系统变量
echo "6. 常用系统变量："
echo "当前用户: $USER"
echo "主目录: $HOME"
echo "当前路径: $PWD"
echo "Shell类型: $SHELL"
echo "进程ID: $$"
echo

# 7. 变量默认值
echo "7. 变量默认值："
echo "未定义变量: ${undefined_var:-默认值}"
echo "空变量: ${empty_var:=赋予默认值}"
echo "empty_var现在的值: $empty_var"
echo

# 8. 变量长度
message="Hello World"
echo "8. 变量操作："
echo "字符串: $message"
echo "字符串长度: ${#message}"
echo

# 9. 环境变量
export MY_VAR="这是一个环境变量"
echo "9. 环境变量："
echo "MY_VAR = $MY_VAR"
echo

echo "====== 变量示例结束 ======"
