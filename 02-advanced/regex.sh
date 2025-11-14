#!/bin/bash

# ============================================
# Shell正则表达式示例
# ============================================

echo "====== Shell 正则表达式示例 ======"
echo

# 1. 基本模式匹配
echo "1. 基本模式匹配 [[ ]]："
text="Hello World"

if [[ $text == Hello* ]]; then
    echo "'$text' 以Hello开头"
fi

if [[ $text == *World ]]; then
    echo "'$text' 以World结尾"
fi

if [[ $text == *llo* ]]; then
    echo "'$text' 包含llo"
fi
echo

# 2. 正则表达式匹配
echo "2. 正则表达式匹配 [[ =~ ]]："
email="user@example.com"

if [[ $email =~ ^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$ ]]; then
    echo "'$email' 是有效的邮箱地址"
else
    echo "'$email' 不是有效的邮箱地址"
fi
echo

# 3. 捕获组
echo "3. 正则表达式捕获组："
date_string="2025-01-14"

if [[ $date_string =~ ^([0-9]{4})-([0-9]{2})-([0-9]{2})$ ]]; then
    year="${BASH_REMATCH[1]}"
    month="${BASH_REMATCH[2]}"
    day="${BASH_REMATCH[3]}"

    echo "日期: $date_string"
    echo "年: $year"
    echo "月: $month"
    echo "日: $day"
fi
echo

# 4. 验证IP地址
echo "4. IP地址验证："
validate_ip() {
    local ip=$1
    local pattern='^([0-9]{1,3}\.){3}[0-9]{1,3}$'

    if [[ $ip =~ $pattern ]]; then
        # 检查每个部分是否在0-255范围内
        IFS='.' read -ra parts <<< "$ip"
        for part in "${parts[@]}"; do
            if [ "$part" -gt 255 ]; then
                echo "'$ip' 不是有效的IP地址（超出范围）"
                return 1
            fi
        done
        echo "'$ip' 是有效的IP地址"
        return 0
    else
        echo "'$ip' 不是有效的IP地址（格式错误）"
        return 1
    fi
}

validate_ip "192.168.1.1"
validate_ip "256.1.1.1"
validate_ip "192.168.1"
echo

# 5. 验证手机号
echo "5. 手机号验证（中国）："
validate_phone() {
    local phone=$1
    # 中国手机号：1开头，第二位是3-9，总共11位
    if [[ $phone =~ ^1[3-9][0-9]{9}$ ]]; then
        echo "'$phone' 是有效的手机号"
        return 0
    else
        echo "'$phone' 不是有效的手机号"
        return 1
    fi
}

validate_phone "13812345678"
validate_phone "12345678901"
validate_phone "138123456"
echo

# 6. URL验证
echo "6. URL验证："
validate_url() {
    local url=$1
    local pattern='^https?://[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}(/.*)?$'

    if [[ $url =~ $pattern ]]; then
        echo "'$url' 是有效的URL"
        return 0
    else
        echo "'$url' 不是有效的URL"
        return 1
    fi
}

validate_url "https://www.example.com"
validate_url "http://example.com/path/to/page"
validate_url "not-a-url"
echo

# 7. 密码强度验证
echo "7. 密码强度验证："
validate_password() {
    local password=$1

    # 至少8位，包含大小写字母和数字
    if [[ ${#password} -lt 8 ]]; then
        echo "密码太短（至少8位）"
        return 1
    fi

    if [[ ! $password =~ [a-z] ]]; then
        echo "密码必须包含小写字母"
        return 1
    fi

    if [[ ! $password =~ [A-Z] ]]; then
        echo "密码必须包含大写字母"
        return 1
    fi

    if [[ ! $password =~ [0-9] ]]; then
        echo "密码必须包含数字"
        return 1
    fi

    echo "密码强度良好"
    return 0
}

validate_password "weak"
validate_password "StrongPass123"
echo

# 8. grep 基本用法
echo "8. grep 正则表达式搜索："

# 创建测试文件
cat > /tmp/grep_test.txt << 'EOF'
apple
banana
cherry
Apple Pie
BANANA split
orange juice
grape
EOF

echo "文件内容:"
cat /tmp/grep_test.txt
echo

echo "搜索包含'apple'的行（不区分大小写）:"
grep -i "apple" /tmp/grep_test.txt

echo "搜索以'b'开头的行（不区分大小写）:"
grep -i "^b" /tmp/grep_test.txt

echo "搜索以'e'结尾的行:"
grep "e$" /tmp/grep_test.txt
echo

# 9. sed 正则替换
echo "9. sed 正则表达式替换:"

echo "原始内容:"
cat /tmp/grep_test.txt

echo "将所有小写字母开头的行首字母大写:"
sed 's/^[a-z]/\u&/' /tmp/grep_test.txt

echo "删除所有空格:"
echo "Hello  World   Test" | sed 's/ //g'
echo

# 10. 提取信息
echo "10. 从文本中提取信息:"
log_line="2025-01-14 10:30:45 [ERROR] Connection failed: timeout"

if [[ $log_line =~ ([0-9]{4}-[0-9]{2}-[0-9]{2})\ ([0-9]{2}:[0-9]{2}:[0-9]{2})\ \[([A-Z]+)\]\ (.+) ]]; then
    date="${BASH_REMATCH[1]}"
    time="${BASH_REMATCH[2]}"
    level="${BASH_REMATCH[3]}"
    message="${BASH_REMATCH[4]}"

    echo "日志行: $log_line"
    echo "日期: $date"
    echo "时间: $time"
    echo "级别: $level"
    echo "消息: $message"
fi
echo

# 11. 数字验证
echo "11. 数字格式验证:"

is_integer() {
    [[ $1 =~ ^-?[0-9]+$ ]]
}

is_positive_integer() {
    [[ $1 =~ ^[0-9]+$ ]]
}

is_float() {
    [[ $1 =~ ^-?[0-9]+\.?[0-9]*$ ]]
}

echo "123 是整数? $(is_integer 123 && echo '是' || echo '否')"
echo "-456 是整数? $(is_integer -456 && echo '是' || echo '否')"
echo "12.34 是整数? $(is_integer 12.34 && echo '是' || echo '否')"
echo "123 是正整数? $(is_positive_integer 123 && echo '是' || echo '否')"
echo "-123 是正整数? $(is_positive_integer -123 && echo '是' || echo '否')"
echo "12.34 是浮点数? $(is_float 12.34 && echo '是' || echo '否')"
echo

# 12. 用户名验证
echo "12. 用户名验证:"
validate_username() {
    local username=$1
    # 3-16个字符，只能包含字母、数字、下划线
    if [[ $username =~ ^[a-zA-Z0-9_]{3,16}$ ]]; then
        echo "'$username' 是有效的用户名"
        return 0
    else
        echo "'$username' 不是有效的用户名"
        return 1
    fi
}

validate_username "john_doe"
validate_username "ab"
validate_username "user@name"
echo

# 13. 提取所有邮箱
echo "13. 从文本中提取所有邮箱:"
text="联系我们: admin@example.com 或 support@test.org，也可以发送到 info@company.net"

echo "原文本: $text"
echo "提取的邮箱:"
grep -oE '[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}' <<< "$text"
echo

# 14. 文件名验证
echo "14. 文件名验证:"
validate_filename() {
    local filename=$1
    # 不允许包含特殊字符
    if [[ $filename =~ ^[a-zA-Z0-9._-]+$ ]]; then
        echo "'$filename' 是有效的文件名"
        return 0
    else
        echo "'$filename' 包含非法字符"
        return 1
    fi
}

validate_filename "document.txt"
validate_filename "file-name_123.pdf"
validate_filename "file/name.txt"
echo

# 15. 日期格式验证
echo "15. 日期格式验证:"
validate_date() {
    local date=$1
    # 格式: YYYY-MM-DD
    if [[ $date =~ ^[0-9]{4}-(0[1-9]|1[0-2])-(0[1-9]|[12][0-9]|3[01])$ ]]; then
        echo "'$date' 是有效的日期格式"
        return 0
    else
        echo "'$date' 不是有效的日期格式"
        return 1
    fi
}

validate_date "2025-01-14"
validate_date "2025-13-01"
validate_date "2025-01-32"
echo

# 16. HTML标签提取
echo "16. HTML标签内容提取:"
html="<h1>标题</h1><p>这是段落</p><div>内容</div>"
echo "HTML: $html"

# 提取所有标签内容
echo "提取所有标签内容:"
grep -oP '(?<=>)[^<]+(?=<)' <<< "$html" 2>/dev/null || echo "需要支持Perl正则的grep版本"
echo

# 17. 版本号比较
echo "17. 版本号验证:"
validate_version() {
    local version=$1
    # 格式: x.y.z
    if [[ $version =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]; then
        echo "'$version' 是有效的版本号"
        return 0
    else
        echo "'$version' 不是有效的版本号"
        return 1
    fi
}

validate_version "1.2.3"
validate_version "10.20.30"
validate_version "1.2"
echo

# 18. MAC地址验证
echo "18. MAC地址验证:"
validate_mac() {
    local mac=$1
    if [[ $mac =~ ^([0-9A-Fa-f]{2}:){5}[0-9A-Fa-f]{2}$ ]]; then
        echo "'$mac' 是有效的MAC地址"
        return 0
    else
        echo "'$mac' 不是有效的MAC地址"
        return 1
    fi
}

validate_mac "00:1A:2B:3C:4D:5E"
validate_mac "00-1A-2B-3C-4D-5E"
validate_mac "00:1A:2B:3C:4D"
echo

# 19. 信用卡号格式验证（简单）
echo "19. 信用卡号格式验证:"
validate_credit_card() {
    local card=$1
    # 简单验证：13-19位数字
    local cleaned="${card//[- ]/}" # 移除空格和横杠

    if [[ $cleaned =~ ^[0-9]{13,19}$ ]]; then
        echo "'$card' 格式有效"
        return 0
    else
        echo "'$card' 格式无效"
        return 1
    fi
}

validate_credit_card "1234 5678 9012 3456"
validate_credit_card "1234-5678-9012-3456"
validate_credit_card "123456"
echo

# 20. 实用示例：日志分析
echo "20. 实用示例 - 分析日志文件:"

cat > /tmp/app.log << 'EOF'
2025-01-14 10:00:00 [INFO] Application started
2025-01-14 10:05:23 [ERROR] Database connection failed
2025-01-14 10:06:45 [WARNING] High memory usage: 85%
2025-01-14 10:10:12 [ERROR] Timeout error in module auth
2025-01-14 10:15:00 [INFO] Request processed successfully
EOF

echo "日志文件内容:"
cat /tmp/app.log
echo

echo "只显示ERROR级别的日志:"
grep "\[ERROR\]" /tmp/app.log

echo "统计各级别日志数量:"
echo "INFO: $(grep -c "\[INFO\]" /tmp/app.log)"
echo "ERROR: $(grep -c "\[ERROR\]" /tmp/app.log)"
echo "WARNING: $(grep -c "\[WARNING\]" /tmp/app.log)"

# 清理临时文件
rm -f /tmp/grep_test.txt /tmp/app.log

echo
echo "====== 正则表达式示例结束 ======"
