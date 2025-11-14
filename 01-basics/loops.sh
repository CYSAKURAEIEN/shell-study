#!/bin/bash

# ============================================
# Shell循环语句示例
# ============================================

echo "====== Shell 循环语句示例 ======"
echo

# 1. for 循环 - 列表形式
echo "1. for 循环 - 遍历列表："
for item in apple banana orange grape; do
    echo "  水果: $item"
done
echo

# 2. for 循环 - 范围形式
echo "2. for 循环 - 数字范围："
for i in {1..5}; do
    echo "  计数: $i"
done
echo

# 3. for 循环 - C语言风格
echo "3. for 循环 - C风格："
for ((i=1; i<=5; i++)); do
    echo "  数字: $i"
done
echo

# 4. for 循环 - 遍历数组
echo "4. for 循环 - 遍历数组："
colors=("红色" "绿色" "蓝色" "黄色")
for color in "${colors[@]}"; do
    echo "  颜色: $color"
done
echo

# 5. for 循环 - 遍历文件
echo "5. for 循环 - 遍历当前目录的.sh文件："
for file in *.sh; do
    if [ -f "$file" ]; then
        echo "  文件: $file"
    fi
done
echo

# 6. while 循环
echo "6. while 循环："
count=1
while [ $count -le 5 ]; do
    echo "  while计数: $count"
    ((count++))
done
echo

# 7. while 读取文件
echo "7. while 循环 - 读取文件内容："
# 创建临时文件
temp_file="/tmp/loop_test.txt"
cat > "$temp_file" << EOF
第一行
第二行
第三行
EOF

line_num=1
while IFS= read -r line; do
    echo "  行 $line_num: $line"
    ((line_num++))
done < "$temp_file"

# 清理临时文件
rm -f "$temp_file"
echo

# 8. until 循环
echo "8. until 循环（执行直到条件为真）："
num=1
until [ $num -gt 5 ]; do
    echo "  until计数: $num"
    ((num++))
done
echo

# 9. break 语句
echo "9. break 语句（跳出循环）："
for i in {1..10}; do
    if [ $i -eq 6 ]; then
        echo "  遇到 6，跳出循环"
        break
    fi
    echo "  数字: $i"
done
echo

# 10. continue 语句
echo "10. continue 语句（跳过当前迭代）："
for i in {1..5}; do
    if [ $i -eq 3 ]; then
        echo "  跳过数字 3"
        continue
    fi
    echo "  数字: $i"
done
echo

# 11. 嵌套循环
echo "11. 嵌套循环（乘法表示例）："
for i in {1..3}; do
    for j in {1..3}; do
        result=$((i * j))
        echo -n "  $i × $j = $result  "
    done
    echo
done
echo

# 12. 无限循环（使用break退出）
echo "12. 无限循环示例："
counter=0
while true; do
    echo "  无限循环计数: $counter"
    ((counter++))
    if [ $counter -ge 3 ]; then
        echo "  达到3次，退出无限循环"
        break
    fi
done
echo

# 13. select 循环（创建菜单）
echo "13. select 循环（菜单选择）："
echo "请选择你喜欢的编程语言："
options=("Python" "Java" "Shell" "C++" "退出")
select opt in "${options[@]}"; do
    case $opt in
        "Python"|"Java"|"Shell"|"C++")
            echo "  你选择了: $opt"
            break
            ;;
        "退出")
            echo "  退出选择"
            break
            ;;
        *)
            echo "  无效选择，请重试"
            ;;
    esac
done
echo

# 14. 循环中的命令组合
echo "14. 循环处理命令输出："
for process in $(ps aux | head -5 | tail -4 | awk '{print $11}'); do
    echo "  进程命令: $process"
done
echo

# 15. 实用示例：批量重命名
echo "15. 实用示例 - 批量创建文件："
# 创建临时目录
temp_dir="/tmp/loop_demo"
mkdir -p "$temp_dir"

# 批量创建文件
for i in {1..5}; do
    filename="$temp_dir/file_$i.txt"
    echo "这是文件 $i 的内容" > "$filename"
    echo "  创建: $filename"
done

echo "  列出创建的文件："
ls -lh "$temp_dir"

# 清理
rm -rf "$temp_dir"
echo

echo "====== 循环语句示例结束 ======"
