#!/bin/bash

# ============================================
# 练习3: 文件统计工具 - 参考答案
# ============================================

# 颜色定义
BLUE='\033[0;34m'
GREEN='\033[0;32m'
NC='\033[0m'

# 默认目录
DIR="${1:-.}"

# 检查目录是否存在
if [ ! -d "$DIR" ]; then
    echo "错误: 目录不存在: $DIR"
    exit 1
fi

echo -e "${BLUE}========== 目录统计 ==========${NC}"
echo "目录路径: $DIR"
echo "扫描时间: $(date '+%Y-%m-%d %H:%M:%S')"
echo

# 统计文件和目录数量
echo "文件统计:"
file_count=$(find "$DIR" -type f | wc -l)
dir_count=$(find "$DIR" -type d | wc -l)
total_count=$((file_count + dir_count))

echo "  普通文件: $file_count"
echo "  目录: $dir_count"
echo "  总计: $total_count"
echo

# 按文件类型统计
echo "文件类型分布:"
declare -A ext_count

while IFS= read -r file; do
    ext="${file##*.}"
    if [ "$ext" = "$file" ]; then
        ext="无扩展名"
    else
        ext=".$ext"
    fi
    ((ext_count[$ext]++))
done < <(find "$DIR" -type f)

# 显示前5个最多的类型
for ext in "${!ext_count[@]}"; do
    echo "$ext ${ext_count[$ext]}"
done | sort -k2 -rn | head -5 | while read ext count; do
    echo "  $ext: $count"
done

# 其他类型总和
total_shown=$(for ext in "${!ext_count[@]}"; do
    echo "${ext_count[$ext]}"
done | sort -rn | head -5 | paste -sd+ | bc)

if [ $file_count -gt $total_shown ]; then
    other_count=$((file_count - total_shown))
    echo "  其他: $other_count"
fi
echo

# 大小信息
echo "大小信息:"

# 查找最大文件
largest_file=$(find "$DIR" -type f -exec ls -lh {} \; 2>/dev/null | \
    awk '{print $5, $9}' | sort -hr | head -1)

if [ -n "$largest_file" ]; then
    echo "  最大文件: $largest_file"
fi

# 总占用空间
total_size=$(du -sh "$DIR" 2>/dev/null | cut -f1)
echo "  总占用空间: $total_size"

# 平均文件大小
if [ $file_count -gt 0 ]; then
    total_bytes=$(du -sb "$DIR" 2>/dev/null | cut -f1)
    avg_bytes=$((total_bytes / file_count))

    # 转换为可读格式
    if [ $avg_bytes -lt 1024 ]; then
        avg_size="${avg_bytes}B"
    elif [ $avg_bytes -lt 1048576 ]; then
        avg_size="$((avg_bytes / 1024))K"
    else
        avg_size="$((avg_bytes / 1048576))M"
    fi

    echo "  平均文件大小: $avg_size"
fi
echo

# 扩展：最近修改的文件
echo "最近修改的文件 (Top 5):"
find "$DIR" -type f -printf '%T@ %p\n' 2>/dev/null | \
    sort -rn | head -5 | while read timestamp file; do
    mod_time=$(date -d "@${timestamp%.*}" '+%Y-%m-%d %H:%M:%S' 2>/dev/null)
    echo "  [$mod_time] $file"
done
echo

echo -e "${BLUE}==============================${NC}"
