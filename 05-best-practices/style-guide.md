# Shell 脚本编码规范

本文档提供Shell脚本编写的最佳实践和编码规范。

## 1. 基本规范

### 1.1 Shebang

始终在脚本开头指定解释器：

```bash
#!/bin/bash
```

对于需要跨平台的脚本，使用：

```bash
#!/usr/bin/env bash
```

### 1.2 文件命名

- 使用小写字母和连字符
- 扩展名使用 `.sh`
- 示例：`backup-database.sh`, `system-monitor.sh`

### 1.3 文件编码

- 使用 UTF-8 编码
- 使用 Unix 风格的换行符（LF）

## 2. 代码格式

### 2.1 缩进

- 使用 4 个空格缩进（不使用 Tab）
- 保持一致的缩进风格

```bash
if [ condition ]; then
    echo "good indentation"
    if [ another_condition ]; then
        echo "nested indentation"
    fi
fi
```

### 2.2 行长度

- 每行不超过 80-100 个字符
- 长命令使用反斜杠换行

```bash
long_command \
    --option1 value1 \
    --option2 value2 \
    --option3 value3
```

### 2.3 空行

- 函数之间空一行
- 逻辑块之间空一行
- 文件末尾保留一个空行

```bash
function1() {
    # code
}

function2() {
    # code
}
```

## 3. 命名约定

### 3.1 变量命名

- 局部变量：小写字母，下划线分隔
- 全局变量：大写字母，下划线分隔
- 只读变量：大写字母，下划线分隔

```bash
# 局部变量
local user_name="Alice"
local file_count=10

# 全局变量
BACKUP_DIR="/backup"
MAX_RETRIES=3

# 只读变量（常量）
readonly PI=3.14159
readonly APP_VERSION="1.0.0"
```

### 3.2 函数命名

- 使用小写字母和下划线
- 使用动词开头，描述功能
- 清晰表达函数用途

```bash
# 好的命名
backup_database() { }
validate_input() { }
send_notification() { }

# 不好的命名
db() { }
check() { }
process() { }
```

### 3.3 常量命名

```bash
readonly MAX_CONNECTIONS=100
readonly DEFAULT_TIMEOUT=30
readonly CONFIG_FILE="/etc/app/config.ini"
```

## 4. 注释

### 4.1 文件头注释

```bash
#!/bin/bash

# ============================================
# 脚本名称: backup-database.sh
# 功能描述: 自动备份MySQL数据库
# 作者: Your Name
# 创建日期: 2025-01-14
# 版本: 1.0.0
# ============================================
```

### 4.2 函数注释

```bash
# 备份指定的数据库
# 参数:
#   $1 - 数据库名称
#   $2 - 备份目录（可选）
# 返回:
#   0 - 成功
#   1 - 失败
backup_database() {
    local db_name=$1
    local backup_dir=${2:-/backup}
    # ...
}
```

### 4.3 行内注释

```bash
# 检查备份目录是否存在
if [ ! -d "$backup_dir" ]; then
    mkdir -p "$backup_dir"  # 创建备份目录
fi
```

### 4.4 TODO 注释

```bash
# TODO: 添加邮件通知功能
# FIXME: 修复并发访问问题
# XXX: 这是临时解决方案
```

## 5. 变量使用

### 5.1 变量引用

- 始终使用双引号引用变量
- 使用 `${var}` 明确变量边界

```bash
# 好的做法
echo "Hello, $name"
echo "File: ${filename}.txt"

# 避免
echo Hello, $name
echo File: $filename.txt
```

### 5.2 局部变量

在函数中使用 `local` 声明局部变量：

```bash
my_function() {
    local temp_var="value"
    local result=""
    # ...
}
```

### 5.3 默认值

```bash
# 使用默认值
config_file=${CONFIG_FILE:-"/etc/default.conf"}
port=${PORT:-8080}
```

## 6. 条件判断

### 6.1 使用 [[ ]] 而不是 [ ]

```bash
# 推荐
if [[ $var == "value" ]]; then
    echo "match"
fi

# 不推荐
if [ $var == "value" ]; then
    echo "match"
fi
```

### 6.2 测试命令的返回值

```bash
# 推荐
if command; then
    echo "success"
fi

# 或者
if ! command; then
    echo "failed"
fi
```

### 6.3 检查变量是否为空

```bash
if [[ -z $var ]]; then
    echo "variable is empty"
fi

if [[ -n $var ]]; then
    echo "variable is not empty"
fi
```

## 7. 函数

### 7.1 函数定义

```bash
# 推荐的函数定义方式
function_name() {
    local param1=$1
    local param2=$2

    # 函数体
}

# 也可以使用（但不推荐）
function function_name {
    # 函数体
}
```

### 7.2 返回值

```bash
# 使用 return 返回状态码（0-255）
validate_input() {
    if [[ -z $1 ]]; then
        return 1
    fi
    return 0
}

# 使用 echo 返回字符串
get_username() {
    echo "admin"
}

# 使用方式
if validate_input "$input"; then
    username=$(get_username)
fi
```

## 8. 错误处理

### 8.1 set 选项

```bash
#!/bin/bash

set -e  # 遇到错误立即退出
set -u  # 使用未定义变量时报错
set -o pipefail  # 管道中任何命令失败都返回失败

# 或者组合使用
set -euo pipefail
```

### 8.2 检查命令执行结果

```bash
if ! command; then
    echo "Command failed" >&2
    exit 1
fi

# 或者
command || {
    echo "Command failed" >&2
    exit 1
}
```

### 8.3 trap 信号

```bash
cleanup() {
    echo "Cleaning up..."
    rm -f /tmp/temp_file
}

trap cleanup EXIT
trap 'echo "Interrupted"; exit 130' INT TERM
```

## 9. 输出

### 9.1 标准输出和错误输出

```bash
# 正常信息输出到 stdout
echo "Processing..."

# 错误信息输出到 stderr
echo "Error: File not found" >&2

# 日志函数
log_info() {
    echo "[INFO] $*"
}

log_error() {
    echo "[ERROR] $*" >&2
}
```

### 9.2 颜色输出

```bash
# 定义颜色
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'  # No Color

# 使用颜色
echo -e "${RED}Error${NC}: Something went wrong"
echo -e "${GREEN}Success${NC}: Operation completed"
```

## 10. 性能优化

### 10.1 避免不必要的命令调用

```bash
# 不好
basename=$(basename "$file")
dirname=$(dirname "$file")

# 好
basename="${file##*/}"
dirname="${file%/*}"
```

### 10.2 使用内置命令

```bash
# 不好
count=$(cat file | wc -l)

# 好
count=$(wc -l < file)
```

### 10.3 避免在循环中调用外部命令

```bash
# 不好
for file in *.txt; do
    wc -l "$file"
done

# 好
wc -l *.txt
```

## 11. 可移植性

### 11.1 避免使用 Bash 特定功能

如果需要在不同 Shell 中运行：

```bash
# Bash 特定
if [[ $var =~ pattern ]]; then

# POSIX 兼容
if echo "$var" | grep -q "pattern"; then
```

### 11.2 使用标准命令

- 避免使用特定系统的命令
- 检查命令是否存在

```bash
if command -v git &> /dev/null; then
    git --version
else
    echo "Git is not installed"
fi
```

## 12. 安全性

### 12.1 避免使用 eval

```bash
# 危险
eval "$user_input"

# 安全
"$command" "$arg1" "$arg2"
```

### 12.2 使用完整路径或验证输入

```bash
# 不安全
rm -rf $dir/*

# 更安全
if [[ -d $dir ]] && [[ -n $dir ]] && [[ $dir != "/" ]]; then
    rm -rf "${dir:?}"/*
fi
```

## 13. 模板示例

完整的脚本模板：

```bash
#!/bin/bash

# ============================================
# 脚本名称: example.sh
# 功能描述: 示例脚本模板
# 作者: Your Name
# 版本: 1.0.0
# ============================================

set -euo pipefail

# 颜色定义
readonly RED='\033[0;31m'
readonly GREEN='\033[0;32m'
readonly NC='\033[0m'

# 常量定义
readonly SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
readonly SCRIPT_NAME="$(basename "$0")"

# 日志函数
log_info() {
    echo -e "${GREEN}[INFO]${NC} $*"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $*" >&2
}

# 显示帮助
show_help() {
    cat << EOF
用法: $SCRIPT_NAME [选项]

选项:
    -h, --help      显示帮助信息
    -v, --verbose   详细输出

EOF
    exit 0
}

# 清理函数
cleanup() {
    log_info "清理资源..."
}

# 主函数
main() {
    local verbose=false

    # 参数解析
    while [[ $# -gt 0 ]]; do
        case $1 in
            -h|--help)
                show_help
                ;;
            -v|--verbose)
                verbose=true
                shift
                ;;
            *)
                log_error "未知选项: $1"
                show_help
                ;;
        esac
    done

    # 主要逻辑
    log_info "开始执行..."
}

# 设置陷阱
trap cleanup EXIT

# 运行主函数
main "$@"
```

## 14. 检查清单

在提交脚本前，检查以下项目：

- [ ] 添加了正确的 shebang
- [ ] 代码有适当的注释
- [ ] 使用了有意义的变量和函数名
- [ ] 引用了所有变量
- [ ] 添加了错误处理
- [ ] 包含了帮助信息
- [ ] 验证了用户输入
- [ ] 测试了各种场景
- [ ] 使用了 shellcheck 检查
- [ ] 代码格式一致

## 15. 工具推荐

- **shellcheck**: 静态分析工具，检查常见错误
- **shfmt**: Shell 脚本格式化工具
- **bashate**: Bash 风格检查器

```bash
# 安装 shellcheck
sudo apt install shellcheck  # Ubuntu/Debian
brew install shellcheck      # macOS

# 使用
shellcheck your-script.sh
```
