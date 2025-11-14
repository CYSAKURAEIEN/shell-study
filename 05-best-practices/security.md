# Shell 脚本安全指南

编写安全的Shell脚本对于保护系统和数据至关重要。本文档介绍常见的安全问题和最佳实践。

## 1. 输入验证

### 1.1 永远不要信任用户输入

```bash
# 危险：未验证的输入
read -p "Enter filename: " filename
rm "$filename"

# 安全：验证输入
read -p "Enter filename: " filename

# 验证文件名格式
if [[ ! $filename =~ ^[a-zA-Z0-9._-]+$ ]]; then
    echo "错误: 文件名包含非法字符" >&2
    exit 1
fi

# 验证文件是否存在
if [[ ! -f $filename ]]; then
    echo "错误: 文件不存在" >&2
    exit 1
fi

rm "$filename"
```

### 1.2 验证数字输入

```bash
validate_number() {
    local input=$1

    if [[ ! $input =~ ^[0-9]+$ ]]; then
        echo "错误: 请输入有效的数字" >&2
        return 1
    fi

    # 检查范围
    if [[ $input -lt 1 || $input -gt 100 ]]; then
        echo "错误: 数字必须在 1-100 之间" >&2
        return 1
    fi

    return 0
}

read -p "Enter a number: " num
if validate_number "$num"; then
    echo "Valid number: $num"
fi
```

### 1.3 验证路径

```bash
validate_path() {
    local path=$1

    # 检查路径遍历攻击
    if [[ $path == *".."* ]]; then
        echo "错误: 路径包含非法字符" >&2
        return 1
    fi

    # 检查绝对路径
    if [[ ! $path =~ ^/ ]]; then
        echo "错误: 必须使用绝对路径" >&2
        return 1
    fi

    # 检查路径是否在允许的目录内
    local allowed_dir="/home/user/data"
    if [[ ! $path == $allowed_dir/* ]]; then
        echo "错误: 路径必须在允许的目录内" >&2
        return 1
    fi

    return 0
}
```

## 2. 命令注入防护

### 2.1 避免使用 eval

```bash
# 极度危险
user_input="rm -rf /"
eval "$user_input"  # 永远不要这样做！

# 安全替代方案
# 使用数组和直接执行
command=("ls" "-la")
"${command[@]}"
```

### 2.2 小心使用命令替换

```bash
# 危险
filename=$(cat "$user_input")

# 更安全
if [[ -f $user_input ]]; then
    filename=$(<"$user_input")
fi
```

### 2.3 正确引用变量

```bash
# 危险：未引用变量
cp $source $dest

# 安全：引用变量
cp "$source" "$dest"

# 最安全：验证后再使用
if [[ -f $source ]] && [[ -d $(dirname "$dest") ]]; then
    cp "$source" "$dest"
fi
```

## 3. 文件操作安全

### 3.1 安全的临时文件

```bash
# 不安全
temp_file="/tmp/myapp.$$"
echo "data" > "$temp_file"

# 安全：使用 mktemp
temp_file=$(mktemp)
trap 'rm -f "$temp_file"' EXIT

echo "data" > "$temp_file"
```

### 3.2 安全的文件删除

```bash
# 危险：变量可能为空
rm -rf "$directory"/*

# 安全：检查变量
if [[ -n $directory ]] && [[ -d $directory ]] && [[ $directory != "/" ]]; then
    rm -rf "${directory:?}"/*
fi

# 更安全：使用默认值保护
rm -rf "${directory:?Directory not set}"/*
```

### 3.3 检查符号链接

```bash
# 检查是否为符号链接
if [[ -L $file ]]; then
    echo "警告: $file 是符号链接"
fi

# 只操作真实文件
if [[ -f $file ]] && [[ ! -L $file ]]; then
    cat "$file"
fi
```

## 4. 权限和所有权

### 4.1 设置适当的文件权限

```bash
# 创建敏感文件时设置权限
(
    umask 077  # 只有所有者可读写
    echo "secret data" > secret.txt
)

# 或者显式设置
touch sensitive.conf
chmod 600 sensitive.conf

# 设置目录权限
mkdir private_dir
chmod 700 private_dir
```

### 4.2 避免以 root 运行

```bash
# 检查是否为 root
if [[ $EUID -eq 0 ]]; then
    echo "错误: 请不要以 root 用户运行此脚本" >&2
    exit 1
fi

# 需要特权时提示
if [[ ! -w /etc/config ]]; then
    echo "需要管理员权限，请使用 sudo" >&2
    exit 1
fi
```

### 4.3 降低权限

```bash
# 如果必须以 root 启动，尽快降权
if [[ $EUID -eq 0 ]]; then
    # 执行需要 root 的操作
    mkdir /var/myapp
    chown user:user /var/myapp

    # 切换到普通用户
    exec su -c "$0 $*" user
fi
```

## 5. 密码和密钥管理

### 5.1 不要在代码中硬编码密码

```bash
# 危险
PASSWORD="admin123"
mysql -u root -p"$PASSWORD"

# 安全：从环境变量读取
if [[ -z $DB_PASSWORD ]]; then
    echo "错误: 请设置 DB_PASSWORD 环境变量" >&2
    exit 1
fi
mysql -u root -p"$DB_PASSWORD"

# 或从配置文件读取（文件权限 600）
if [[ -f ~/.myapp/credentials ]]; then
    source ~/.myapp/credentials
fi
```

### 5.2 安全地提示输入密码

```bash
# 隐藏密码输入
read -s -p "Enter password: " password
echo  # 换行

# 验证密码不为空
if [[ -z $password ]]; then
    echo "错误: 密码不能为空" >&2
    exit 1
fi
```

### 5.3 不要记录敏感信息

```bash
# 危险
echo "User $username logged in with password $password" >> app.log

# 安全
echo "User $username logged in at $(date)" >> app.log
```

## 6. 网络安全

### 6.1 验证 URL

```bash
validate_url() {
    local url=$1

    # 检查 URL 格式
    if [[ ! $url =~ ^https?://[a-zA-Z0-9.-]+\.[a-zA-Z]{2,} ]]; then
        echo "错误: 无效的 URL" >&2
        return 1
    fi

    # 仅允许 HTTPS（生产环境）
    if [[ ! $url =~ ^https:// ]]; then
        echo "警告: 建议使用 HTTPS" >&2
    fi

    return 0
}
```

### 6.2 安全地下载文件

```bash
# 使用安全选项下载
download_file() {
    local url=$1
    local dest=$2

    # 验证 URL
    validate_url "$url" || return 1

    # 使用超时和重试限制
    if command -v curl &> /dev/null; then
        curl -fsSL \
            --max-time 30 \
            --retry 3 \
            --output "$dest" \
            "$url"
    elif command -v wget &> /dev/null; then
        wget -q \
            --timeout=30 \
            --tries=3 \
            -O "$dest" \
            "$url"
    else
        echo "错误: 需要 curl 或 wget" >&2
        return 1
    fi
}
```

## 7. 环境变量安全

### 7.1 清理环境

```bash
# 清理 PATH
export PATH="/usr/local/bin:/usr/bin:/bin"

# 清理危险的环境变量
unset IFS
unset LD_PRELOAD
unset LD_LIBRARY_PATH

# 设置安全的 IFS
IFS=$' \t\n'
```

### 7.2 不要导出敏感数据

```bash
# 危险：导出密码
export DB_PASSWORD="secret"
./some_script.sh  # 子进程可以看到密码

# 安全：只在当前脚本使用
DB_PASSWORD="secret"
# 不使用 export
```

## 8. 日志安全

### 8.1 安全的日志记录

```bash
LOG_FILE="/var/log/myapp/app.log"

# 确保日志目录存在且权限正确
mkdir -p "$(dirname "$LOG_FILE")"
chmod 750 "$(dirname "$LOG_FILE")"

# 记录日志（不包含敏感信息）
log_message() {
    local level=$1
    shift
    local message="$*"

    # 过滤敏感信息
    message=$(echo "$message" | sed 's/password=[^ ]*/password=****/g')

    echo "[$(date '+%Y-%m-%d %H:%M:%S')] [$level] $message" >> "$LOG_FILE"
}
```

### 8.2 日志轮转

```bash
# 限制日志文件大小
MAX_LOG_SIZE=$((10 * 1024 * 1024))  # 10MB

check_log_size() {
    if [[ -f $LOG_FILE ]]; then
        local size=$(stat -f%z "$LOG_FILE" 2>/dev/null || stat -c%s "$LOG_FILE")

        if [[ $size -gt $MAX_LOG_SIZE ]]; then
            mv "$LOG_FILE" "${LOG_FILE}.old"
            touch "$LOG_FILE"
            chmod 640 "$LOG_FILE"
        fi
    fi
}
```

## 9. 加密

### 9.1 加密敏感文件

```bash
# 使用 GPG 加密
encrypt_file() {
    local input=$1
    local output="${input}.gpg"

    gpg --symmetric --cipher-algo AES256 --output "$output" "$input"

    # 安全删除原文件
    shred -vfz -n 10 "$input"
}

# 解密文件
decrypt_file() {
    local input=$1
    local output="${input%.gpg}"

    gpg --decrypt --output "$output" "$input"
}
```

### 9.2 使用安全的哈希

```bash
# 生成文件哈希
generate_hash() {
    local file=$1

    if command -v sha256sum &> /dev/null; then
        sha256sum "$file" | cut -d' ' -f1
    elif command -v shasum &> /dev/null; then
        shasum -a 256 "$file" | cut -d' ' -f1
    else
        echo "错误: 需要 sha256sum 或 shasum" >&2
        return 1
    fi
}

# 验证文件完整性
verify_hash() {
    local file=$1
    local expected_hash=$2

    local actual_hash=$(generate_hash "$file")

    if [[ $actual_hash == $expected_hash ]]; then
        echo "文件验证成功"
        return 0
    else
        echo "警告: 文件哈希不匹配" >&2
        return 1
    fi
}
```

## 10. 竞态条件

### 10.1 安全的文件创建

```bash
# 不安全：TOCTOU (Time Of Check Time Of Use)
if [[ ! -f $file ]]; then
    echo "data" > "$file"  # 竞态条件
fi

# 安全：原子操作
set -o noclobber
if echo "data" > "$file" 2>/dev/null; then
    echo "文件创建成功"
else
    echo "文件已存在" >&2
fi
set +o noclobber
```

### 10.2 使用文件锁

```bash
# 使用 flock 防止并发执行
acquire_lock() {
    local lockfile=$1
    local timeout=${2:-10}

    exec 200>"$lockfile"

    if flock -w "$timeout" 200; then
        echo "获取锁成功"
        return 0
    else
        echo "获取锁失败" >&2
        return 1
    fi
}

release_lock() {
    flock -u 200
    exec 200>&-
}

# 使用示例
LOCKFILE="/var/lock/myapp.lock"

if acquire_lock "$LOCKFILE"; then
    # 临界区代码
    echo "执行独占操作"

    release_lock
fi
```

## 11. 审计和监控

### 11.1 记录重要操作

```bash
audit_log() {
    local action=$1
    local details=$2
    local audit_file="/var/log/myapp/audit.log"

    echo "[$(date '+%Y-%m-%d %H:%M:%S')] [USER:$USER] [ACTION:$action] $details" >> "$audit_file"
}

# 使用
audit_log "FILE_DELETE" "Deleted file: $filename"
audit_log "CONFIG_CHANGE" "Modified configuration: $config_key"
```

### 11.2 检测可疑活动

```bash
check_suspicious_activity() {
    # 检查失败的登录尝试
    local failed_logins=$(grep "Failed password" /var/log/auth.log 2>/dev/null | wc -l)

    if [[ $failed_logins -gt 10 ]]; then
        echo "警告: 检测到多次失败的登录尝试" >&2
        # 发送告警
    fi
}
```

## 12. 安全检查清单

在部署脚本前检查：

- [ ] 验证所有用户输入
- [ ] 正确引用所有变量
- [ ] 避免使用 eval
- [ ] 使用 mktemp 创建临时文件
- [ ] 设置适当的文件权限
- [ ] 不要硬编码密码
- [ ] 清理敏感日志信息
- [ ] 使用 shellcheck 检查安全问题
- [ ] 实现错误处理
- [ ] 限制脚本权限
- [ ] 添加审计日志
- [ ] 测试异常情况

## 13. 安全工具

### 13.1 使用 shellcheck

```bash
shellcheck -x your-script.sh
```

### 13.2 使用 lynis 审计

```bash
# 系统安全审计
sudo lynis audit system
```

## 14. 应急响应

### 14.1 发现安全问题时

```bash
security_incident() {
    local incident_type=$1
    local details=$2

    # 记录事件
    logger -p auth.crit "SECURITY INCIDENT: $incident_type - $details"

    # 发送告警
    echo "SECURITY ALERT: $incident_type" | mail -s "Security Incident" admin@example.com

    # 停止服务（如果需要）
    # systemctl stop myapp
}
```

## 15. 参考资源

- [CIS Shell Scripting Guidelines](https://www.cisecurity.org/)
- [OWASP Command Injection](https://owasp.org/www-community/attacks/Command_Injection)
- [ShellCheck Wiki](https://github.com/koalaman/shellcheck/wiki)
- [Bash Security Best Practices](https://github.com/icy/bash-coding-style)

记住：**安全是一个持续的过程，不是一次性的任务。**
