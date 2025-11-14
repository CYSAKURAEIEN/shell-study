#!/bin/bash

# ============================================
# 文件和目录备份工具
# ============================================

set -e  # 遇到错误立即退出

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# 配置
BACKUP_DIR="${BACKUP_DIR:-$HOME/backups}"
TIMESTAMP=$(date +%Y%m%d_%H%M%S)
LOG_FILE="$BACKUP_DIR/backup_$TIMESTAMP.log"

# 日志函数
log() {
    local level=$1
    shift
    local message="$@"
    local timestamp=$(date '+%Y-%m-%d %H:%M:%S')
    echo "[$timestamp] [$level] $message" | tee -a "$LOG_FILE"
}

log_info() {
    echo -e "${GREEN}[INFO]${NC} $@"
    log "INFO" "$@"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $@"
    log "WARN" "$@"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $@"
    log "ERROR" "$@"
}

# 显示帮助
show_help() {
    cat << EOF
文件备份工具

用法: $0 [选项] <源路径>

选项:
    -h, --help          显示帮助信息
    -d, --dest DIR      指定备份目录（默认: $BACKUP_DIR）
    -c, --compress      压缩备份文件
    -i, --incremental   增量备份（仅备份修改的文件）
    -r, --retain NUM    保留最近NUM个备份（默认: 保留所有）
    -e, --exclude PAT   排除匹配模式的文件
    -v, --verbose       详细输出

示例:
    $0 /path/to/source
    $0 -c -d /backup/dir /path/to/source
    $0 -i -r 5 /path/to/source
    $0 -e "*.log" -e "*.tmp" /path/to/source

EOF
    exit 0
}

# 检查依赖
check_dependencies() {
    local deps=("tar" "rsync")
    local missing=()

    for cmd in "${deps[@]}"; do
        if ! command -v "$cmd" &> /dev/null; then
            missing+=("$cmd")
        fi
    done

    if [ ${#missing[@]} -gt 0 ]; then
        log_error "缺少必要的命令: ${missing[*]}"
        log_error "请安装后重试"
        exit 1
    fi
}

# 创建备份目录
create_backup_dir() {
    if [ ! -d "$BACKUP_DIR" ]; then
        log_info "创建备份目录: $BACKUP_DIR"
        mkdir -p "$BACKUP_DIR"
    fi
}

# 压缩备份
compress_backup() {
    local source=$1
    local dest=$2
    local basename=$(basename "$source")
    local archive="$dest/${basename}_$TIMESTAMP.tar.gz"

    log_info "压缩备份: $source -> $archive"

    local exclude_args=""
    for pattern in "${EXCLUDE_PATTERNS[@]}"; do
        exclude_args="$exclude_args --exclude=$pattern"
    done

    if tar -czf "$archive" $exclude_args -C "$(dirname "$source")" "$(basename "$source")" 2>&1 | tee -a "$LOG_FILE"; then
        local size=$(du -h "$archive" | cut -f1)
        log_info "备份完成，大小: $size"
        echo "$archive"
        return 0
    else
        log_error "压缩备份失败"
        return 1
    fi
}

# 常规备份
regular_backup() {
    local source=$1
    local dest=$2
    local basename=$(basename "$source")
    local backup_path="$dest/${basename}_$TIMESTAMP"

    log_info "复制备份: $source -> $backup_path"

    local exclude_args=""
    for pattern in "${EXCLUDE_PATTERNS[@]}"; do
        exclude_args="$exclude_args --exclude=$pattern"
    done

    if rsync -av $exclude_args "$source" "$backup_path" 2>&1 | tee -a "$LOG_FILE"; then
        local size=$(du -sh "$backup_path" | cut -f1)
        log_info "备份完成，大小: $size"
        echo "$backup_path"
        return 0
    else
        log_error "备份失败"
        return 1
    fi
}

# 增量备份
incremental_backup() {
    local source=$1
    local dest=$2
    local basename=$(basename "$source")
    local link_dest=""

    # 查找最新的备份作为参考
    local latest_backup=$(ls -dt "$dest/${basename}_"* 2>/dev/null | head -1)

    if [ -n "$latest_backup" ]; then
        link_dest="--link-dest=$latest_backup"
        log_info "基于上次备份: $latest_backup"
    fi

    local backup_path="$dest/${basename}_$TIMESTAMP"
    log_info "增量备份: $source -> $backup_path"

    local exclude_args=""
    for pattern in "${EXCLUDE_PATTERNS[@]}"; do
        exclude_args="$exclude_args --exclude=$pattern"
    done

    if rsync -av $link_dest $exclude_args "$source" "$backup_path" 2>&1 | tee -a "$LOG_FILE"; then
        local size=$(du -sh "$backup_path" | cut -f1)
        log_info "增量备份完成，大小: $size"
        echo "$backup_path"
        return 0
    else
        log_error "增量备份失败"
        return 1
    fi
}

# 清理旧备份
cleanup_old_backups() {
    local dest=$1
    local retain=$2
    local basename=$3

    log_info "清理旧备份，保留最近 $retain 个"

    local backups=($(ls -dt "$dest/${basename}_"* 2>/dev/null))
    local total=${#backups[@]}

    if [ $total -le $retain ]; then
        log_info "当前备份数 ($total) <= 保留数 ($retain)，无需清理"
        return
    fi

    local to_delete=$((total - retain))
    log_info "找到 $total 个备份，将删除最旧的 $to_delete 个"

    for ((i=retain; i<total; i++)); do
        local old_backup="${backups[$i]}"
        log_warn "删除旧备份: $old_backup"
        rm -rf "$old_backup"
    done

    log_info "清理完成"
}

# 验证备份
verify_backup() {
    local source=$1
    local backup=$2

    log_info "验证备份完整性..."

    if [ -d "$backup" ]; then
        local source_count=$(find "$source" -type f | wc -l)
        local backup_count=$(find "$backup" -type f | wc -l)

        if [ "$source_count" -eq "$backup_count" ]; then
            log_info "验证通过：文件数量匹配 ($source_count)"
            return 0
        else
            log_warn "验证警告：文件数量不匹配 (源:$source_count, 备份:$backup_count)"
            return 1
        fi
    elif [ -f "$backup" ]; then
        if tar -tzf "$backup" > /dev/null 2>&1; then
            log_info "验证通过：压缩包完整"
            return 0
        else
            log_error "验证失败：压缩包损坏"
            return 1
        fi
    fi
}

# 主函数
main() {
    # 默认选项
    local COMPRESS=false
    local INCREMENTAL=false
    local RETAIN=0
    local VERBOSE=false
    EXCLUDE_PATTERNS=()

    # 解析参数
    while [[ $# -gt 0 ]]; do
        case $1 in
            -h|--help)
                show_help
                ;;
            -d|--dest)
                BACKUP_DIR="$2"
                shift 2
                ;;
            -c|--compress)
                COMPRESS=true
                shift
                ;;
            -i|--incremental)
                INCREMENTAL=true
                shift
                ;;
            -r|--retain)
                RETAIN="$2"
                shift 2
                ;;
            -e|--exclude)
                EXCLUDE_PATTERNS+=("$2")
                shift 2
                ;;
            -v|--verbose)
                VERBOSE=true
                shift
                ;;
            -*)
                log_error "未知选项: $1"
                show_help
                ;;
            *)
                SOURCE_PATH="$1"
                shift
                ;;
        esac
    done

    # 检查源路径
    if [ -z "$SOURCE_PATH" ]; then
        log_error "请指定源路径"
        show_help
    fi

    if [ ! -e "$SOURCE_PATH" ]; then
        log_error "源路径不存在: $SOURCE_PATH"
        exit 1
    fi

    # 检查依赖
    check_dependencies

    # 创建备份目录
    create_backup_dir

    # 开始备份
    log_info "========== 备份开始 =========="
    log_info "源路径: $SOURCE_PATH"
    log_info "备份目录: $BACKUP_DIR"
    log_info "时间戳: $TIMESTAMP"

    if [ ${#EXCLUDE_PATTERNS[@]} -gt 0 ]; then
        log_info "排除模式: ${EXCLUDE_PATTERNS[*]}"
    fi

    local backup_result=""

    # 执行备份
    if [ "$COMPRESS" = true ]; then
        backup_result=$(compress_backup "$SOURCE_PATH" "$BACKUP_DIR")
    elif [ "$INCREMENTAL" = true ]; then
        backup_result=$(incremental_backup "$SOURCE_PATH" "$BACKUP_DIR")
    else
        backup_result=$(regular_backup "$SOURCE_PATH" "$BACKUP_DIR")
    fi

    # 验证备份
    if [ -n "$backup_result" ]; then
        verify_backup "$SOURCE_PATH" "$backup_result"
    fi

    # 清理旧备份
    if [ $RETAIN -gt 0 ]; then
        cleanup_old_backups "$BACKUP_DIR" "$RETAIN" "$(basename "$SOURCE_PATH")"
    fi

    log_info "========== 备份完成 =========="
    log_info "日志文件: $LOG_FILE"
}

# 运行主函数
main "$@"
