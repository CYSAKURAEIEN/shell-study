#!/bin/bash

# ============================================
# Shell数组操作示例
# ============================================

echo "====== Shell 数组操作示例 ======"
echo

# 1. 数组定义
echo "1. 数组定义："

# 方法1: 直接定义
fruits=("apple" "banana" "orange" "grape")

# 方法2: 分别赋值
numbers[0]=10
numbers[1]=20
numbers[2]=30

# 方法3: 使用declare
declare -a colors=("red" "green" "blue")

echo "水果数组: ${fruits[@]}"
echo "数字数组: ${numbers[@]}"
echo "颜色数组: ${colors[@]}"
echo

# 2. 访问数组元素
echo "2. 访问数组元素："
echo "第一个水果: ${fruits[0]}"
echo "第二个水果: ${fruits[1]}"
echo "最后一个水果: ${fruits[-1]}"
echo

# 3. 数组长度
echo "3. 获取数组长度："
echo "水果数组长度: ${#fruits[@]}"
echo "数字数组长度: ${#numbers[@]}"
echo

# 4. 遍历数组
echo "4. 遍历数组元素："
echo "方法1 - 使用 @ :"
for fruit in "${fruits[@]}"; do
    echo "  - $fruit"
done

echo "方法2 - 使用索引:"
for i in "${!fruits[@]}"; do
    echo "  索引 $i: ${fruits[$i]}"
done
echo

# 5. 数组切片
echo "5. 数组切片："
animals=("dog" "cat" "bird" "fish" "rabbit" "tiger")
echo "完整数组: ${animals[@]}"
echo "从索引2开始，取3个元素: ${animals[@]:2:3}"
echo "从索引1到末尾: ${animals[@]:1}"
echo

# 6. 添加元素
echo "6. 添加数组元素："
langs=("Python" "Java")
echo "原数组: ${langs[@]}"

# 方法1: 直接赋值
langs[2]="C++"
echo "添加后: ${langs[@]}"

# 方法2: 使用+=
langs+=("Go" "Rust")
echo "再次添加: ${langs[@]}"
echo

# 7. 删除元素
echo "7. 删除数组元素："
items=("item1" "item2" "item3" "item4" "item5")
echo "原数组: ${items[@]}"

unset items[2]
echo "删除索引2后: ${items[@]}"
echo "数组长度: ${#items[@]}"
echo "所有索引: ${!items[@]}"
echo

# 8. 数组拼接
echo "8. 数组拼接："
arr1=("a" "b" "c")
arr2=("d" "e" "f")
combined=("${arr1[@]}" "${arr2[@]}")
echo "数组1: ${arr1[@]}"
echo "数组2: ${arr2[@]}"
echo "合并后: ${combined[@]}"
echo

# 9. 数组复制
echo "9. 数组复制："
original=("one" "two" "three")
copy=("${original[@]}")
echo "原数组: ${original[@]}"
echo "复制数组: ${copy[@]}"

# 修改复制的数组不影响原数组
copy[0]="modified"
echo "修改复制后:"
echo "  原数组: ${original[@]}"
echo "  复制数组: ${copy[@]}"
echo

# 10. 数组排序
echo "10. 数组排序："
unsorted=(5 2 8 1 9 3)
echo "原数组: ${unsorted[@]}"

# 使用readarray和sort
IFS=$'\n' sorted=($(sort -n <<<"${unsorted[*]}"))
echo "升序排序: ${sorted[@]}"

IFS=$'\n' sorted_desc=($(sort -nr <<<"${unsorted[*]}"))
echo "降序排序: ${sorted_desc[@]}"
echo

# 11. 字符串数组排序
echo "11. 字符串数组排序："
names=("Charlie" "Alice" "Bob" "David")
echo "原数组: ${names[@]}"

IFS=$'\n' sorted_names=($(sort <<<"${names[*]}"))
echo "排序后: ${sorted_names[@]}"
echo

# 12. 数组去重
echo "12. 数组去重："
duplicates=(1 2 2 3 3 3 4 5 5)
echo "原数组: ${duplicates[@]}"

# 使用关联数组去重
declare -A seen
unique=()
for item in "${duplicates[@]}"; do
    if [ -z "${seen[$item]}" ]; then
        unique+=("$item")
        seen[$item]=1
    fi
done
echo "去重后: ${unique[@]}"
echo

# 13. 关联数组（字典）
echo "13. 关联数组（类似字典）："
declare -A user
user[name]="Alice"
user[age]=25
user[city]="Beijing"

echo "姓名: ${user[name]}"
echo "年龄: ${user[age]}"
echo "城市: ${user[city]}"

echo "所有键: ${!user[@]}"
echo "所有值: ${user[@]}"
echo

# 14. 遍历关联数组
echo "14. 遍历关联数组："
declare -A config
config[host]="localhost"
config[port]=8080
config[debug]="true"

for key in "${!config[@]}"; do
    echo "  $key = ${config[$key]}"
done
echo

# 15. 检查元素是否存在
echo "15. 检查数组元素："
search_array=("apple" "banana" "orange")
search_item="banana"

found=false
for item in "${search_array[@]}"; do
    if [ "$item" = "$search_item" ]; then
        found=true
        break
    fi
done

if [ "$found" = true ]; then
    echo "'$search_item' 在数组中"
else
    echo "'$search_item' 不在数组中"
fi
echo

# 16. 数组作为函数参数
echo "16. 数组作为函数参数："

print_array() {
    local arr=("$@")
    echo "  数组内容:"
    for item in "${arr[@]}"; do
        echo "    - $item"
    done
    echo "  数组长度: ${#arr[@]}"
}

my_array=("element1" "element2" "element3")
print_array "${my_array[@]}"
echo

# 17. 数组反转
echo "17. 数组反转："
forward=(1 2 3 4 5)
echo "原数组: ${forward[@]}"

# 反转数组
reverse=()
for ((i=${#forward[@]}-1; i>=0; i--)); do
    reverse+=("${forward[$i]}")
done
echo "反转后: ${reverse[@]}"
echo

# 18. 数组过滤
echo "18. 数组过滤（筛选偶数）："
all_nums=(1 2 3 4 5 6 7 8 9 10)
even_nums=()

for num in "${all_nums[@]}"; do
    if [ $((num % 2)) -eq 0 ]; then
        even_nums+=("$num")
    fi
done

echo "原数组: ${all_nums[@]}"
echo "偶数: ${even_nums[@]}"
echo

# 19. 数组映射（转换）
echo "19. 数组映射（每个元素乘以2）:"
original_nums=(1 2 3 4 5)
doubled=()

for num in "${original_nums[@]}"; do
    doubled+=($((num * 2)))
done

echo "原数组: ${original_nums[@]}"
echo "翻倍后: ${doubled[@]}"
echo

# 20. 实用示例：CSV解析
echo "20. 实用示例 - 解析CSV数据："

csv_data="Name,Age,City
Alice,25,Beijing
Bob,30,Shanghai
Charlie,28,Guangzhou"

echo "CSV数据:"
echo "$csv_data"
echo
echo "解析结果:"

# 跳过标题行
tail -n +2 <<< "$csv_data" | while IFS=',' read -r name age city; do
    echo "  姓名: $name, 年龄: $age, 城市: $city"
done
echo

# 21. 数组统计
echo "21. 数组统计："
data=(10 20 15 30 25 20 15)
echo "数据: ${data[@]}"

# 求和
sum=0
for num in "${data[@]}"; do
    sum=$((sum + num))
done
echo "总和: $sum"

# 平均值
avg=$((sum / ${#data[@]}))
echo "平均值: $avg"

# 最大值
max=${data[0]}
for num in "${data[@]}"; do
    [ $num -gt $max ] && max=$num
done
echo "最大值: $max"

# 最小值
min=${data[0]}
for num in "${data[@]}"; do
    [ $num -lt $min ] && min=$num
done
echo "最小值: $min"
echo

echo "====== 数组操作示例结束 ======"
