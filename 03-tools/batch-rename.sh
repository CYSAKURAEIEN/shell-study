#!/bin/bash

# ============================================
# 批量文件重命名工具
# ============================================

set -e

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

# 显示帮助
show_help() {
    cat << EOF
批量文件重命名工具

用法: $0 [选项] <模式>

重命名模式:
    -p, --prefix PREFIX       添加前缀
    -s, --suffix SUFFIX       添加后缀
    -r, --replace OLD NEW     替换文本
    -l, --lowercase           转换为小写
    -u, --uppercase           转换为大写
    -n, --number START        添加编号（从START开始）
    -e, --extension EXT       更改扩展名

选项:
    -d, --directory DIR       指定目录（默认: 当前目录）
    -f, --filter PATTERN      文件过滤模式（如 "*.txt"）
    -R, --recursive           递归处理子目录
    --dry-run                 预览模式（不实际重命名）
    --backup                  重命名前备份
    -v, --verbose             详细输出
    -h, --help                显示帮助信息

示例:
    $0 -p "new_" -f "*.txt"                    # 所有.txt文件添加前缀
    $0 -r "old" "new" -f "*.log"               # 替换文件名中的文本
    $0 -n 1 -f "*.jpg"                         # 给图片添加编号
    $0 -l -f "*"                               # 所有文件名转小写
    $0 -e "md" -f "*.txt"                      # 将.txt改为.md
    $0 --dry-run -p "test_" -f "*.sh"          # 预览重命名结果

EOF
    exit 0
}

# 日志函数
log_info() {
    if [ "$VERBOSE" = true ]; then
        echo -e "${GREEN}[INFO]${NC} $@"
    fi
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $@"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $@"
}

# 添加前缀
add_prefix() {
    local filename=$1
    local prefix=$2
    local basename=$(basename "$filename")
    local dirname=$(dirname "$filename")

    echo "$dirname/${prefix}${basename}"
}

# 添加后缀（在扩展名之前）
add_suffix() {
    local filename=$1
    local suffix=$2
    local basename=$(basename "$filename")
    local dirname=$(dirname "$filename")
    local name="${basename%.*}"
    local ext="${basename##*.}"

    if [ "$name" = "$basename" ]; then
        # 没有扩展名
        echo "$dirname/${name}${suffix}"
    else
        echo "$dirname/${name}${suffix}.${ext}"
    fi
}

# 替换文本
replace_text() {
    local filename=$1
    local old_text=$2
    local new_text=$3
    local basename=$(basename "$filename")
    local dirname=$(dirname "$filename")

    local new_basename="${basename//$old_text/$new_text}"
    echo "$dirname/$new_basename"
}

# 转换大小写
convert_case() {
    local filename=$1
    local mode=$2  # upper 或 lower
    local basename=$(basename "$filename")
    local dirname=$(dirname "$filename")

    if [ "$mode" = "upper" ]; then
        echo "$dirname/${basename^^}"
    else
        echo "$dirname/${basename,,}"
    fi
}

# 添加编号
add_number() {
    local filename=$1
    local number=$2
    local basename=$(basename "$filename")
    local dirname=$(dirname "$filename")
    local name="${basename%.*}"
    local ext="${basename##*.}"

    local padded_number=$(printf "%03d" "$number")

    if [ "$name" = "$basename" ]; then
        echo "$dirname/${padded_number}_${basename}"
    else
        echo "$dirname/${padded_number}_${name}.${ext}"
    fi
}

# 更改扩展名
change_extension() {
    local filename=$1
    local new_ext=$2
    local basename=$(basename "$filename")
    local dirname=$(dirname "$filename")
    local name="${basename%.*}"

    echo "$dirname/${name}.${new_ext}"
}

# 备份文件
backup_file() {
    local filename=$1
    local backup="${filename}.bak.$(date +%Y%m%d_%H%M%S)"

    cp "$filename" "$backup"
    log_info "备份创建: $backup"
}

# 执行重命名
perform_rename() {
    local old_name=$1
    local new_name=$2

    if [ "$old_name" = "$new_name" ]; then
        log_warn "名称未改变，跳过: $old_name"
        return 1
    fi

    if [ -e "$new_name" ]; then
        log_error "目标文件已存在: $new_name"
        return 1
    fi

    if [ "$DRY_RUN" = true ]; then
        echo -e "${BLUE}[预览]${NC} $old_name -> $new_name"
        return 0
    fi

    if [ "$BACKUP" = true ]; then
        backup_file "$old_name"
    fi

    mv "$old_name" "$new_name"
    echo -e "${GREEN}[成功]${NC} $old_name -> $new_name"

    return 0
}

# 处理文件
process_file() {
    local file=$1
    local new_name="$file"

    # 应用前缀
    if [ -n "$PREFIX" ]; then
        new_name=$(add_prefix "$new_name" "$PREFIX")
    fi

    # 应用后缀
    if [ -n "$SUFFIX" ]; then
        new_name=$(add_suffix "$new_name" "$SUFFIX")
    fi

    # 替换文本
    if [ -n "$REPLACE_OLD" ] && [ -n "$REPLACE_NEW" ]; then
        new_name=$(replace_text "$new_name" "$REPLACE_OLD" "$REPLACE_NEW")
    fi

    # 转换大小写
    if [ "$TO_LOWERCASE" = true ]; then
        new_name=$(convert_case "$new_name" "lower")
    elif [ "$TO_UPPERCASE" = true ]; then
        new_name=$(convert_case "$new_name" "upper")
    fi

    # 添加编号
    if [ "$ADD_NUMBER" = true ]; then
        new_name=$(add_number "$new_name" "$CURRENT_NUMBER")
        ((CURRENT_NUMBER++))
    fi

    # 更改扩展名
    if [ -n "$NEW_EXTENSION" ]; then
        new_name=$(change_extension "$new_name" "$NEW_EXTENSION")
    fi

    # 执行重命名
    if perform_rename "$file" "$new_name"; then
        ((RENAMED_COUNT++))
    else
        ((SKIPPED_COUNT++))
    fi
}

# 查找文件
find_files() {
    local dir=$1
    local pattern=$2

    if [ "$RECURSIVE" = true ]; then
        if [ -n "$pattern" ]; then
            find "$dir" -type f -name "$pattern"
        else
            find "$dir" -type f
        fi
    else
        if [ -n "$pattern" ]; then
            find "$dir" -maxdepth 1 -type f -name "$pattern"
        else
            find "$dir" -maxdepth 1 -type f
        fi
    fi
}

# 主函数
main() {
    # 默认值
    local DIRECTORY="."
    local FILTER=""
    PREFIX=""
    SUFFIX=""
    REPLACE_OLD=""
    REPLACE_NEW=""
    TO_LOWERCASE=false
    TO_UPPERCASE=false
    ADD_NUMBER=false
    NUMBER_START=1
    NEW_EXTENSION=""
    RECURSIVE=false
    DRY_RUN=false
    BACKUP=false
    VERBOSE=false

    # 解析参数
    while [[ $# -gt 0 ]]; do
        case $1 in
            -h|--help)
                show_help
                ;;
            -d|--directory)
                DIRECTORY="$2"
                shift 2
                ;;
            -f|--filter)
                FILTER="$2"
                shift 2
                ;;
            -p|--prefix)
                PREFIX="$2"
                shift 2
                ;;
            -s|--suffix)
                SUFFIX="$2"
                shift 2
                ;;
            -r|--replace)
                REPLACE_OLD="$2"
                REPLACE_NEW="$3"
                shift 3
                ;;
            -l|--lowercase)
                TO_LOWERCASE=true
                shift
                ;;
            -u|--uppercase)
                TO_UPPERCASE=true
                shift
                ;;
            -n|--number)
                ADD_NUMBER=true
                NUMBER_START="$2"
                shift 2
                ;;
            -e|--extension)
                NEW_EXTENSION="$2"
                shift 2
                ;;
            -R|--recursive)
                RECURSIVE=true
                shift
                ;;
            --dry-run)
                DRY_RUN=true
                shift
                ;;
            --backup)
                BACKUP=true
                shift
                ;;
            -v|--verbose)
                VERBOSE=true
                shift
                ;;
            *)
                log_error "未知选项: $1"
                show_help
                ;;
        esac
    done

    # 检查目录
    if [ ! -d "$DIRECTORY" ]; then
        log_error "目录不存在: $DIRECTORY"
        exit 1
    fi

    # 检查是否指定了至少一个操作
    if [ -z "$PREFIX" ] && [ -z "$SUFFIX" ] && [ -z "$REPLACE_OLD" ] && \
       [ "$TO_LOWERCASE" = false ] && [ "$TO_UPPERCASE" = false ] && \
       [ "$ADD_NUMBER" = false ] && [ -z "$NEW_EXTENSION" ]; then
        log_error "请至少指定一个重命名操作"
        show_help
    fi

    # 显示配置
    echo -e "${BLUE}========== 批量重命名工具 ==========${NC}"
    echo "目录: $DIRECTORY"
    [ -n "$FILTER" ] && echo "过滤: $FILTER"
    [ -n "$PREFIX" ] && echo "前缀: $PREFIX"
    [ -n "$SUFFIX" ] && echo "后缀: $SUFFIX"
    [ -n "$REPLACE_OLD" ] && echo "替换: $REPLACE_OLD -> $REPLACE_NEW"
    [ "$TO_LOWERCASE" = true ] && echo "操作: 转换为小写"
    [ "$TO_UPPERCASE" = true ] && echo "操作: 转换为大写"
    [ "$ADD_NUMBER" = true ] && echo "编号: 从 $NUMBER_START 开始"
    [ -n "$NEW_EXTENSION" ] && echo "扩展名: .$NEW_EXTENSION"
    [ "$RECURSIVE" = true ] && echo "递归: 是"
    [ "$DRY_RUN" = true ] && echo -e "${YELLOW}模式: 预览（不会实际重命名）${NC}"
    [ "$BACKUP" = true ] && echo "备份: 是"
    echo

    # 查找文件
    log_info "查找文件..."
    mapfile -t files < <(find_files "$DIRECTORY" "$FILTER")

    local total_files=${#files[@]}

    if [ $total_files -eq 0 ]; then
        log_warn "未找到匹配的文件"
        exit 0
    fi

    echo "找到 $total_files 个文件"
    echo

    # 确认
    if [ "$DRY_RUN" = false ]; then
        read -p "确认继续? (y/n): " confirm
        if [[ ! $confirm =~ ^[Yy]$ ]]; then
            echo "操作已取消"
            exit 0
        fi
        echo
    fi

    # 处理文件
    CURRENT_NUMBER=$NUMBER_START
    RENAMED_COUNT=0
    SKIPPED_COUNT=0

    for file in "${files[@]}"; do
        process_file "$file"
    done

    # 显示统计
    echo
    echo -e "${BLUE}========== 完成 ==========${NC}"
    echo "总文件数: $total_files"
    echo -e "${GREEN}已重命名: $RENAMED_COUNT${NC}"
    if [ $SKIPPED_COUNT -gt 0 ]; then
        echo -e "${YELLOW}已跳过: $SKIPPED_COUNT${NC}"
    fi

    if [ "$DRY_RUN" = true ]; then
        echo
        echo -e "${YELLOW}这是预览模式，文件未被实际重命名${NC}"
        echo "移除 --dry-run 选项以执行实际重命名"
    fi
}

# 运行主函数
main "$@"
