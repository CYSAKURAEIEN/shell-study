#!/bin/bash

# ============================================
# Shell文件操作示例
# ============================================

echo "====== Shell 文件操作示例 ======"
echo

# 创建临时目录用于测试
TEST_DIR="/tmp/shell_file_test_$$"
mkdir -p "$TEST_DIR"
cd "$TEST_DIR" || exit 1

echo "测试目录: $TEST_DIR"
echo

# 1. 创建文件
echo "1. 创建文件："

# 方法1: touch
touch file1.txt
echo "创建空文件: file1.txt"

# 方法2: echo重定向
echo "Hello World" > file2.txt
echo "创建并写入: file2.txt"

# 方法3: cat with heredoc
cat > file3.txt << 'EOF'
这是第一行
这是第二行
这是第三行
EOF
echo "使用heredoc创建: file3.txt"
echo

# 2. 读取文件
echo "2. 读取文件内容："

echo "方法1 - 使用cat:"
cat file2.txt

echo "方法2 - 使用while read:"
while IFS= read -r line; do
    echo "  $line"
done < file3.txt

echo "方法3 - 读取到变量:"
content=$(<file2.txt)
echo "  $content"
echo

# 3. 追加内容
echo "3. 追加文件内容："
echo "新增一行" >> file2.txt
echo "追加后的file2.txt:"
cat file2.txt
echo

# 4. 复制文件
echo "4. 复制文件："
cp file2.txt file2_copy.txt
echo "复制 file2.txt -> file2_copy.txt"
ls -lh file2*
echo

# 5. 移动/重命名文件
echo "5. 移动和重命名文件："
mv file2_copy.txt file2_renamed.txt
echo "重命名 file2_copy.txt -> file2_renamed.txt"
ls -lh file2*
echo

# 6. 删除文件
echo "6. 删除文件："
rm file2_renamed.txt
echo "删除 file2_renamed.txt"
echo "剩余文件:"
ls -lh
echo

# 7. 文件测试
echo "7. 文件测试操作符："
test_file="file1.txt"

[ -e "$test_file" ] && echo "$test_file 存在"
[ -f "$test_file" ] && echo "$test_file 是普通文件"
[ -r "$test_file" ] && echo "$test_file 可读"
[ -w "$test_file" ] && echo "$test_file 可写"
[ -x "$test_file" ] && echo "$test_file 可执行" || echo "$test_file 不可执行"
[ -s "$test_file" ] && echo "$test_file 非空" || echo "$test_file 为空"
echo

# 8. 文件权限
echo "8. 文件权限操作："
echo "内容" > perm_test.txt

echo "原始权限:"
ls -l perm_test.txt

chmod 644 perm_test.txt
echo "修改为644后:"
ls -l perm_test.txt

chmod +x perm_test.txt
echo "添加执行权限后:"
ls -l perm_test.txt
echo

# 9. 文件所有权
echo "9. 文件所有权:"
ls -l file1.txt | awk '{print "所有者: "$3", 组: "$4}'
echo

# 10. 创建目录
echo "10. 创建目录："
mkdir dir1
mkdir -p dir2/subdir1/subdir2
echo "创建的目录结构:"
tree . 2>/dev/null || find . -type d
echo

# 11. 遍历目录
echo "11. 遍历目录文件："
for file in *; do
    if [ -f "$file" ]; then
        echo "  文件: $file"
    elif [ -d "$file" ]; then
        echo "  目录: $file/"
    fi
done
echo

# 12. 递归查找文件
echo "12. 查找特定文件："
# 创建一些测试文件
touch dir1/test.txt
touch dir2/test.log

echo "查找所有.txt文件:"
find . -name "*.txt" -type f

echo "查找所有.log文件:"
find . -name "*.log" -type f
echo

# 13. 文件大小
echo "13. 获取文件大小："
echo "这是一个测试文件，包含一些内容用于测试文件大小" > size_test.txt

size=$(stat -f%z size_test.txt 2>/dev/null || stat -c%s size_test.txt 2>/dev/null)
echo "文件大小: $size 字节"

# 使用du命令
du -h size_test.txt
echo

# 14. 文件时间戳
echo "14. 文件时间戳:"
stat file1.txt 2>/dev/null || stat file1.txt
echo

# 15. 比较文件
echo "15. 比较文件:"
echo "内容A" > compare1.txt
echo "内容B" > compare2.txt
echo "内容A" > compare3.txt

if diff -q compare1.txt compare2.txt > /dev/null; then
    echo "compare1.txt 和 compare2.txt 相同"
else
    echo "compare1.txt 和 compare2.txt 不同"
fi

if diff -q compare1.txt compare3.txt > /dev/null; then
    echo "compare1.txt 和 compare3.txt 相同"
else
    echo "compare1.txt 和 compare3.txt 不同"
fi
echo

# 16. 文件内容搜索
echo "16. 在文件中搜索内容:"
cat > search_test.txt << 'EOF'
apple
banana
cherry
apple pie
orange
EOF

echo "搜索包含'apple'的行:"
grep "apple" search_test.txt

echo "搜索以'ban'开头的行:"
grep "^ban" search_test.txt
echo

# 17. 文件行数、字数统计
echo "17. 文件统计信息:"
wc search_test.txt
echo "行数: $(wc -l < search_test.txt)"
echo "单词数: $(wc -w < search_test.txt)"
echo "字符数: $(wc -c < search_test.txt)"
echo

# 18. 读取文件特定行
echo "18. 读取特定行:"
cat > lines_test.txt << 'EOF'
第1行
第2行
第3行
第4行
第5行
EOF

echo "第3行内容:"
sed -n '3p' lines_test.txt

echo "第2-4行:"
sed -n '2,4p' lines_test.txt
echo

# 19. 文件内容替换
echo "19. 替换文件内容:"
cat > replace_test.txt << 'EOF'
Hello World
Hello Shell
Hello Linux
EOF

echo "原始内容:"
cat replace_test.txt

sed 's/Hello/Hi/' replace_test.txt > replace_test_new.txt
echo "替换后内容:"
cat replace_test_new.txt
echo

# 20. 临时文件
echo "20. 创建临时文件:"
temp_file=$(mktemp)
echo "临时文件: $temp_file"
echo "临时内容" > "$temp_file"
cat "$temp_file"
rm "$temp_file"
echo "临时文件已删除"
echo

# 21. 文件锁
echo "21. 文件锁示例:"
lockfile="test.lock"

{
    flock -n 200 || { echo "无法获取锁"; exit 1; }
    echo "获取到文件锁"
    echo "执行临界区操作..."
    sleep 1
    echo "释放文件锁"
} 200>"$lockfile"

rm -f "$lockfile"
echo

# 22. 批量重命名
echo "22. 批量重命名示例:"
# 创建测试文件
for i in {1..3}; do
    touch "old_name_$i.txt"
done

echo "重命名前:"
ls old_name_*.txt

# 批量重命名
for file in old_name_*.txt; do
    new_name="${file/old_name/new_name}"
    mv "$file" "$new_name"
done

echo "重命名后:"
ls new_name_*.txt
echo

# 23. 文件备份
echo "23. 文件备份:"
backup_file="important.txt"
echo "重要数据" > "$backup_file"

# 带时间戳的备份
backup_name="${backup_file}.$(date +%Y%m%d_%H%M%S).bak"
cp "$backup_file" "$backup_name"
echo "备份创建: $backup_name"
ls -lh "$backup_file"*
echo

# 24. 文件归档
echo "24. 文件归档（tar）:"
mkdir archive_test
touch archive_test/file{1..3}.txt

tar -czf archive.tar.gz archive_test/
echo "创建归档: archive.tar.gz"
ls -lh archive.tar.gz

# 解压到新目录
mkdir extracted
tar -xzf archive.tar.gz -C extracted/
echo "解压内容:"
ls -R extracted/
echo

# 25. 监控文件变化
echo "25. 监控文件修改时间:"
monitor_file="monitor.txt"
echo "初始内容" > "$monitor_file"

initial_time=$(stat -f%m "$monitor_file" 2>/dev/null || stat -c%Y "$monitor_file")
echo "初始修改时间: $initial_time"

sleep 2
echo "新内容" >> "$monitor_file"

current_time=$(stat -f%m "$monitor_file" 2>/dev/null || stat -c%Y "$monitor_file")
echo "当前修改时间: $current_time"

if [ "$current_time" != "$initial_time" ]; then
    echo "文件已被修改"
fi
echo

# 清理测试目录
cd /
rm -rf "$TEST_DIR"
echo "====== 文件操作示例结束 ======"
echo "测试目录已清理: $TEST_DIR"
