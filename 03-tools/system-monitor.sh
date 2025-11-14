#!/bin/bash

# ============================================
# 系统监控工具
# ============================================

set -e

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m'

# 配置
REFRESH_INTERVAL=5
ALERT_CPU_THRESHOLD=80
ALERT_MEM_THRESHOLD=80
ALERT_DISK_THRESHOLD=80
LOG_FILE="/tmp/system_monitor.log"

# 显示帮助
show_help() {
    cat << EOF
系统监控工具

用法: $0 [选项]

选项:
    -h, --help              显示帮助信息
    -i, --interval SEC      刷新间隔（秒，默认: 5）
    -c, --cpu-alert NUM     CPU使用率告警阈值（默认: 80%）
    -m, --mem-alert NUM     内存使用率告警阈值（默认: 80%）
    -d, --disk-alert NUM    磁盘使用率告警阈值（默认: 80%）
    -l, --log FILE          日志文件路径
    -o, --once              只运行一次
    --cpu                   只监控CPU
    --mem                   只监控内存
    --disk                  只监控磁盘
    --network               只监控网络
    --process               只监控进程

示例:
    $0                      # 开始监控（每5秒刷新）
    $0 -i 10                # 每10秒刷新
    $0 --cpu --mem          # 只监控CPU和内存
    $0 -o                   # 运行一次并退出

EOF
    exit 0
}

# 日志函数
log_message() {
    local message="$@"
    echo "[$(date '+%Y-%m-%d %H:%M:%S')] $message" >> "$LOG_FILE"
}

# 获取CPU使用率
get_cpu_usage() {
    # 使用top命令获取CPU使用率
    local cpu_idle=$(top -bn1 | grep "Cpu(s)" | awk '{print $8}' | cut -d'%' -f1)
    if [ -z "$cpu_idle" ]; then
        # 备用方法
        cpu_idle=$(top -bn2 -d1 | grep "Cpu(s)" | tail -1 | awk '{print $8}' | cut -d'%' -f1)
    fi

    if [ -n "$cpu_idle" ]; then
        echo "scale=2; 100 - $cpu_idle" | bc 2>/dev/null || echo "0"
    else
        echo "0"
    fi
}

# 获取内存使用率
get_memory_usage() {
    free | grep Mem | awk '{printf "%.2f", ($3/$2) * 100}'
}

# 获取磁盘使用率
get_disk_usage() {
    df -h / | tail -1 | awk '{print $5}' | sed 's/%//'
}

# 显示CPU信息
show_cpu_info() {
    echo -e "${CYAN}========== CPU 信息 ==========${NC}"

    local cpu_usage=$(get_cpu_usage)
    local cpu_cores=$(nproc)
    local load_avg=$(uptime | awk -F'load average:' '{print $2}')

    printf "CPU核心数: %d\n" "$cpu_cores"
    printf "负载平均:%s\n" "$load_avg"

    # CPU使用率颜色显示
    if (( $(echo "$cpu_usage > $ALERT_CPU_THRESHOLD" | bc -l) )); then
        printf "CPU使用率: ${RED}%.2f%%${NC} (告警)\n" "$cpu_usage"
        log_message "WARNING: CPU usage high: ${cpu_usage}%"
    else
        printf "CPU使用率: ${GREEN}%.2f%%${NC}\n" "$cpu_usage"
    fi

    # 显示进度条
    show_progress_bar "$cpu_usage" 100 "CPU"

    # Top 5 CPU进程
    echo
    echo "Top 5 CPU消耗进程:"
    ps aux --sort=-%cpu | head -6 | tail -5 | awk '{printf "  %-8s %6s%%  %s\n", $2, $3, $11}'

    echo
}

# 显示内存信息
show_memory_info() {
    echo -e "${CYAN}========== 内存信息 ==========${NC}"

    local mem_total=$(free -h | grep Mem | awk '{print $2}')
    local mem_used=$(free -h | grep Mem | awk '{print $3}')
    local mem_free=$(free -h | grep Mem | awk '{print $4}')
    local mem_usage=$(get_memory_usage)

    printf "总内存: %s\n" "$mem_total"
    printf "已使用: %s\n" "$mem_used"
    printf "空闲: %s\n" "$mem_free"

    # 内存使用率颜色显示
    if (( $(echo "$mem_usage > $ALERT_MEM_THRESHOLD" | bc -l) )); then
        printf "使用率: ${RED}%.2f%%${NC} (告警)\n" "$mem_usage"
        log_message "WARNING: Memory usage high: ${mem_usage}%"
    else
        printf "使用率: ${GREEN}%.2f%%${NC}\n" "$mem_usage"
    fi

    # 显示进度条
    show_progress_bar "$mem_usage" 100 "MEM"

    # Swap信息
    local swap_total=$(free -h | grep Swap | awk '{print $2}')
    local swap_used=$(free -h | grep Swap | awk '{print $3}')

    echo
    printf "Swap总量: %s\n" "$swap_total"
    printf "Swap使用: %s\n" "$swap_used"

    # Top 5 内存进程
    echo
    echo "Top 5 内存消耗进程:"
    ps aux --sort=-%mem | head -6 | tail -5 | awk '{printf "  %-8s %6s%%  %s\n", $2, $4, $11}'

    echo
}

# 显示磁盘信息
show_disk_info() {
    echo -e "${CYAN}========== 磁盘信息 ==========${NC}"

    # 所有挂载点
    df -h | grep -E '^/dev/' | while read line; do
        local device=$(echo "$line" | awk '{print $1}')
        local size=$(echo "$line" | awk '{print $2}')
        local used=$(echo "$line" | awk '{print $3}')
        local avail=$(echo "$line" | awk '{print $4}')
        local usage=$(echo "$line" | awk '{print $5}' | sed 's/%//')
        local mount=$(echo "$line" | awk '{print $6}')

        printf "挂载点: %s\n" "$mount"
        printf "  设备: %s\n" "$device"
        printf "  总量: %s  已用: %s  可用: %s\n" "$size" "$used" "$avail"

        if [ "$usage" -gt "$ALERT_DISK_THRESHOLD" ]; then
            printf "  使用率: ${RED}%d%%${NC} (告警)\n" "$usage"
            log_message "WARNING: Disk usage high on $mount: ${usage}%"
        else
            printf "  使用率: ${GREEN}%d%%${NC}\n" "$usage"
        fi

        show_progress_bar "$usage" 100 "DISK"
        echo
    done
}

# 显示网络信息
show_network_info() {
    echo -e "${CYAN}========== 网络信息 ==========${NC}"

    # 网络接口
    echo "网络接口:"
    ip -br addr | grep -v "lo" | while read line; do
        echo "  $line"
    done

    echo
    echo "网络连接统计:"
    ss -s 2>/dev/null || netstat -s 2>/dev/null | head -10

    echo
    echo "活跃连接 (Top 10):"
    ss -tunapl 2>/dev/null | grep ESTAB | head -10 || netstat -tunap 2>/dev/null | grep ESTABLISHED | head -10

    echo
}

# 显示进程信息
show_process_info() {
    echo -e "${CYAN}========== 进程信息 ==========${NC}"

    local total_processes=$(ps aux | wc -l)
    local running_processes=$(ps aux | grep -c " R ")
    local sleeping_processes=$(ps aux | grep -c " S ")
    local zombie_processes=$(ps aux | grep -c " Z ")

    printf "总进程数: %d\n" "$total_processes"
    printf "运行中: %d\n" "$running_processes"
    printf "睡眠: %d\n" "$sleeping_processes"

    if [ "$zombie_processes" -gt 0 ]; then
        printf "僵尸进程: ${RED}%d${NC} (需要关注)\n" "$zombie_processes"
        log_message "WARNING: Zombie processes detected: $zombie_processes"
    else
        printf "僵尸进程: ${GREEN}%d${NC}\n" "$zombie_processes"
    fi

    echo
    echo "用户登录会话:"
    who | awk '{print "  " $1 " from " $5 " at " $3 " " $4}'

    echo
}

# 显示系统信息
show_system_info() {
    echo -e "${CYAN}========== 系统信息 ==========${NC}"

    printf "主机名: %s\n" "$(hostname)"
    printf "操作系统: %s\n" "$(uname -s)"
    printf "内核版本: %s\n" "$(uname -r)"
    printf "架构: %s\n" "$(uname -m)"
    printf "运行时间: %s\n" "$(uptime -p 2>/dev/null || uptime | awk -F'up ' '{print $2}' | awk -F',' '{print $1}')"

    echo
}

# 显示进度条
show_progress_bar() {
    local current=$1
    local total=$2
    local label=$3
    local width=50

    local percentage=$(echo "scale=0; ($current * 100) / $total" | bc)
    local filled=$(echo "scale=0; ($width * $current) / $total" | bc)
    local empty=$((width - filled))

    # 根据百分比选择颜色
    local color=$GREEN
    if [ "$percentage" -ge 80 ]; then
        color=$RED
    elif [ "$percentage" -ge 60 ]; then
        color=$YELLOW
    fi

    printf "  [%-5s] ${color}" "$label"
    printf "%${filled}s" | tr ' ' '█'
    printf "%${empty}s" | tr ' ' '░'
    printf "${NC} %3d%%\n" "$percentage"
}

# 完整监控面板
show_dashboard() {
    clear

    echo -e "${GREEN}╔════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${GREEN}║          系统监控面板 - $(date '+%Y-%m-%d %H:%M:%S')          ║${NC}"
    echo -e "${GREEN}╚════════════════════════════════════════════════════════════╝${NC}"
    echo

    if [ "$MONITOR_CPU" = true ] || [ "$MONITOR_ALL" = true ]; then
        show_cpu_info
    fi

    if [ "$MONITOR_MEM" = true ] || [ "$MONITOR_ALL" = true ]; then
        show_memory_info
    fi

    if [ "$MONITOR_DISK" = true ] || [ "$MONITOR_ALL" = true ]; then
        show_disk_info
    fi

    if [ "$MONITOR_NETWORK" = true ]; then
        show_network_info
    fi

    if [ "$MONITOR_PROCESS" = true ]; then
        show_process_info
    fi

    if [ "$RUN_ONCE" = false ]; then
        echo -e "${YELLOW}按 Ctrl+C 退出监控${NC}"
        echo "下次刷新: ${REFRESH_INTERVAL}秒"
    fi
}

# 主函数
main() {
    local RUN_ONCE=false
    local MONITOR_ALL=true
    local MONITOR_CPU=false
    local MONITOR_MEM=false
    local MONITOR_DISK=false
    local MONITOR_NETWORK=false
    local MONITOR_PROCESS=false

    # 解析参数
    while [[ $# -gt 0 ]]; do
        case $1 in
            -h|--help)
                show_help
                ;;
            -i|--interval)
                REFRESH_INTERVAL="$2"
                shift 2
                ;;
            -c|--cpu-alert)
                ALERT_CPU_THRESHOLD="$2"
                shift 2
                ;;
            -m|--mem-alert)
                ALERT_MEM_THRESHOLD="$2"
                shift 2
                ;;
            -d|--disk-alert)
                ALERT_DISK_THRESHOLD="$2"
                shift 2
                ;;
            -l|--log)
                LOG_FILE="$2"
                shift 2
                ;;
            -o|--once)
                RUN_ONCE=true
                shift
                ;;
            --cpu)
                MONITOR_CPU=true
                MONITOR_ALL=false
                shift
                ;;
            --mem)
                MONITOR_MEM=true
                MONITOR_ALL=false
                shift
                ;;
            --disk)
                MONITOR_DISK=true
                MONITOR_ALL=false
                shift
                ;;
            --network)
                MONITOR_NETWORK=true
                MONITOR_ALL=false
                shift
                ;;
            --process)
                MONITOR_PROCESS=true
                MONITOR_ALL=false
                shift
                ;;
            *)
                echo "错误: 未知选项 $1"
                show_help
                ;;
        esac
    done

    # 创建日志文件
    touch "$LOG_FILE"
    log_message "System monitor started"

    # 显示系统信息
    show_system_info

    # 运行监控
    if [ "$RUN_ONCE" = true ]; then
        show_dashboard
    else
        while true; do
            show_dashboard
            sleep "$REFRESH_INTERVAL"
        done
    fi
}

# 信号处理
cleanup() {
    echo
    echo "监控已停止"
    log_message "System monitor stopped"
    exit 0
}

trap cleanup SIGINT SIGTERM

# 运行主函数
main "$@"
