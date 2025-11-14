#!/bin/bash

# ============================================
# 日志分析工具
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
日志分析工具

用法: $0 [选项] <日志文件>

选项:
    -h, --help              显示帮助信息
    -l, --level LEVEL       过滤日志级别 (INFO|WARN|ERROR|DEBUG)
    -s, --start TIME        开始时间 (格式: YYYY-MM-DD HH:MM:SS)
    -e, --end TIME          结束时间 (格式: YYYY-MM-DD HH:MM:SS)
    -k, --keyword WORD      搜索关键词
    -t, --top N             显示Top N统计 (默认: 10)
    -o, --output FILE       输出到文件
    --summary               显示摘要统计
    --errors-only           仅显示错误
    --json                  JSON格式输出

示例:
    $0 /var/log/app.log
    $0 -l ERROR /var/log/app.log
    $0 -k "database" --summary /var/log/app.log
    $0 -s "2025-01-14 10:00:00" -e "2025-01-14 12:00:00" /var/log/app.log

EOF
    exit 0
}

# 统计日志级别
analyze_levels() {
    local logfile=$1
    echo -e "${BLUE}========== 日志级别统计 ==========${NC}"

    echo "级别分布:"
    for level in ERROR WARN INFO DEBUG; do
        local count=$(grep -c "\[$level\]" "$logfile" 2>/dev/null || echo 0)
        local color=$NC
        case $level in
            ERROR) color=$RED ;;
            WARN) color=$YELLOW ;;
            INFO) color=$GREEN ;;
        esac
        printf "  ${color}%-8s${NC}: %6d\n" "$level" "$count"
    done
    echo
}

# 统计时间分布
analyze_timeline() {
    local logfile=$1
    local top_n=${2:-10}

    echo -e "${BLUE}========== 时间分布统计 ==========${NC}"

    echo "按小时统计 (Top $top_n):"
    grep -oP '^\d{4}-\d{2}-\d{2} \d{2}' "$logfile" 2>/dev/null | sort | uniq -c | sort -rn | head -n "$top_n" | while read count hour; do
        printf "  %s: %6d 条\n" "$hour" "$count"
    done
    echo
}

# 错误分析
analyze_errors() {
    local logfile=$1
    local top_n=${2:-10}

    echo -e "${BLUE}========== 错误分析 ==========${NC}"

    local error_count=$(grep -c "\[ERROR\]" "$logfile" 2>/dev/null || echo 0)
    echo "总错误数: $error_count"

    if [ $error_count -gt 0 ]; then
        echo
        echo "错误消息分类 (Top $top_n):"
        grep "\[ERROR\]" "$logfile" | sed 's/.*\[ERROR\] //' | sort | uniq -c | sort -rn | head -n "$top_n" | while read count msg; do
            printf "  %4d: %s\n" "$count" "$msg"
        done
    fi
    echo
}

# 关键词搜索
search_keyword() {
    local logfile=$1
    local keyword=$2
    local output_file=$3

    echo -e "${BLUE}========== 关键词搜索: '$keyword' ==========${NC}"

    local matches=$(grep -i "$keyword" "$logfile" 2>/dev/null)
    local count=$(echo "$matches" | grep -c . || echo 0)

    echo "找到 $count 条匹配记录"

    if [ $count -gt 0 ]; then
        echo
        if [ -n "$output_file" ]; then
            echo "$matches" > "$output_file"
            echo "结果已保存到: $output_file"
        else
            echo "$matches" | head -20
            if [ $count -gt 20 ]; then
                echo "... (显示前20条，共$count条)"
            fi
        fi
    fi
    echo
}

# 时间范围过滤
filter_by_time() {
    local logfile=$1
    local start_time=$2
    local end_time=$3

    echo -e "${BLUE}========== 时间范围过滤 ==========${NC}"
    echo "开始时间: $start_time"
    echo "结束时间: $end_time"
    echo

    awk -v start="$start_time" -v end="$end_time" '
    {
        if (match($0, /^[0-9]{4}-[0-9]{2}-[0-9]{2} [0-9]{2}:[0-9]{2}:[0-9]{2}/)) {
            timestamp = substr($0, RSTART, RLENGTH)
            if (timestamp >= start && timestamp <= end) {
                print $0
            }
        }
    }
    ' "$logfile"
}

# 级别过滤
filter_by_level() {
    local logfile=$1
    local level=$2

    echo -e "${BLUE}========== 级别过滤: $level ==========${NC}"

    local matches=$(grep "\[$level\]" "$logfile" 2>/dev/null)
    local count=$(echo "$matches" | grep -c . || echo 0)

    echo "找到 $count 条 $level 级别日志"
    echo

    if [ $count -gt 0 ]; then
        echo "$matches" | head -50
        if [ $count -gt 50 ]; then
            echo "... (显示前50条，共$count条)"
        fi
    fi
}

# IP地址统计
analyze_ips() {
    local logfile=$1
    local top_n=${2:-10}

    echo -e "${BLUE}========== IP地址统计 ==========${NC}"

    # 提取IP地址
    local ips=$(grep -oE '\b([0-9]{1,3}\.){3}[0-9]{1,3}\b' "$logfile" 2>/dev/null)

    if [ -n "$ips" ]; then
        echo "Top $top_n IP地址:"
        echo "$ips" | sort | uniq -c | sort -rn | head -n "$top_n" | while read count ip; do
            printf "  %-15s: %6d 次\n" "$ip" "$count"
        done
    else
        echo "未找到IP地址"
    fi
    echo
}

# 生成摘要报告
generate_summary() {
    local logfile=$1
    local top_n=${2:-10}

    echo -e "${GREEN}========================================${NC}"
    echo -e "${GREEN}        日志分析摘要报告${NC}"
    echo -e "${GREEN}========================================${NC}"
    echo

    echo "文件信息:"
    echo "  文件路径: $logfile"
    echo "  文件大小: $(du -h "$logfile" | cut -f1)"
    echo "  总行数: $(wc -l < "$logfile")"
    echo

    # 时间范围
    local first_time=$(grep -oP '^\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2}' "$logfile" 2>/dev/null | head -1)
    local last_time=$(grep -oP '^\d{4}-\d{2}-\d{2} \d{2}:\d{2}:\d{2}' "$logfile" 2>/dev/null | tail -1)

    if [ -n "$first_time" ] && [ -n "$last_time" ]; then
        echo "时间范围:"
        echo "  开始: $first_time"
        echo "  结束: $last_time"
        echo
    fi

    # 各项统计
    analyze_levels "$logfile"
    analyze_errors "$logfile" "$top_n"
    analyze_timeline "$logfile" "$top_n"
    analyze_ips "$logfile" "$top_n"
}

# JSON格式输出
output_json() {
    local logfile=$1

    local total_lines=$(wc -l < "$logfile")
    local error_count=$(grep -c "\[ERROR\]" "$logfile" 2>/dev/null || echo 0)
    local warn_count=$(grep -c "\[WARN\]" "$logfile" 2>/dev/null || echo 0)
    local info_count=$(grep -c "\[INFO\]" "$logfile" 2>/dev/null || echo 0)

    cat << EOF
{
  "file": "$logfile",
  "total_lines": $total_lines,
  "statistics": {
    "ERROR": $error_count,
    "WARN": $warn_count,
    "INFO": $info_count
  }
}
EOF
}

# 创建演示日志文件
create_demo_log() {
    cat << 'EOF'
2025-01-14 10:00:00 [INFO] Application started
2025-01-14 10:00:01 [INFO] Loading configuration from /etc/app/config.ini
2025-01-14 10:00:02 [INFO] Database connection pool initialized
2025-01-14 10:05:23 [ERROR] Database connection failed: timeout after 30s
2025-01-14 10:05:24 [WARN] Retrying database connection (attempt 1/3)
2025-01-14 10:05:54 [ERROR] Database connection failed: timeout after 30s
2025-01-14 10:05:55 [WARN] Retrying database connection (attempt 2/3)
2025-01-14 10:06:25 [INFO] Database connection established
2025-01-14 10:06:45 [WARN] High memory usage detected: 85%
2025-01-14 10:10:12 [ERROR] Authentication failed for user admin from 192.168.1.100
2025-01-14 10:10:13 [WARN] Possible brute force attack from 192.168.1.100
2025-01-14 10:15:00 [INFO] Request processed successfully (200 OK)
2025-01-14 10:15:01 [INFO] User login: alice from 192.168.1.50
2025-01-14 10:20:30 [ERROR] File not found: /var/data/report.pdf
2025-01-14 10:25:45 [INFO] Scheduled task completed: daily_backup
2025-01-14 10:30:00 [DEBUG] Cache hit rate: 92.5%
2025-01-14 10:35:15 [ERROR] API timeout: external service not responding
2025-01-14 10:40:00 [INFO] Health check passed
2025-01-14 10:45:30 [WARN] Disk usage above 80%: /dev/sda1
2025-01-14 10:50:00 [INFO] Application shutdown initiated
EOF
}

# 主函数
main() {
    local LOGFILE=""
    local LEVEL=""
    local START_TIME=""
    local END_TIME=""
    local KEYWORD=""
    local TOP_N=10
    local OUTPUT_FILE=""
    local SHOW_SUMMARY=false
    local ERRORS_ONLY=false
    local JSON_OUTPUT=false

    # 解析参数
    while [[ $# -gt 0 ]]; do
        case $1 in
            -h|--help)
                show_help
                ;;
            -l|--level)
                LEVEL="$2"
                shift 2
                ;;
            -s|--start)
                START_TIME="$2"
                shift 2
                ;;
            -e|--end)
                END_TIME="$2"
                shift 2
                ;;
            -k|--keyword)
                KEYWORD="$2"
                shift 2
                ;;
            -t|--top)
                TOP_N="$2"
                shift 2
                ;;
            -o|--output)
                OUTPUT_FILE="$2"
                shift 2
                ;;
            --summary)
                SHOW_SUMMARY=true
                shift
                ;;
            --errors-only)
                ERRORS_ONLY=true
                shift
                ;;
            --json)
                JSON_OUTPUT=true
                shift
                ;;
            --demo)
                echo "创建演示日志文件: demo.log"
                create_demo_log > demo.log
                echo "演示日志已创建，可以使用以下命令测试:"
                echo "  $0 --summary demo.log"
                echo "  $0 -l ERROR demo.log"
                echo "  $0 -k database demo.log"
                exit 0
                ;;
            -*)
                echo "错误: 未知选项 $1"
                show_help
                ;;
            *)
                LOGFILE="$1"
                shift
                ;;
        esac
    done

    # 检查日志文件
    if [ -z "$LOGFILE" ]; then
        echo "错误: 请指定日志文件"
        echo "提示: 使用 --demo 选项创建演示日志文件"
        show_help
    fi

    if [ ! -f "$LOGFILE" ]; then
        echo "错误: 文件不存在: $LOGFILE"
        exit 1
    fi

    # 执行分析
    if [ "$JSON_OUTPUT" = true ]; then
        output_json "$LOGFILE"
    elif [ "$SHOW_SUMMARY" = true ]; then
        generate_summary "$LOGFILE" "$TOP_N"
    elif [ "$ERRORS_ONLY" = true ]; then
        analyze_errors "$LOGFILE" "$TOP_N"
    elif [ -n "$KEYWORD" ]; then
        search_keyword "$LOGFILE" "$KEYWORD" "$OUTPUT_FILE"
    elif [ -n "$LEVEL" ]; then
        filter_by_level "$LOGFILE" "$LEVEL"
    elif [ -n "$START_TIME" ] && [ -n "$END_TIME" ]; then
        filter_by_time "$LOGFILE" "$START_TIME" "$END_TIME"
    else
        # 默认显示摘要
        generate_summary "$LOGFILE" "$TOP_N"
    fi
}

# 运行主函数
main "$@"
