#!/bin/bash

# ============================================
# Shell进程管理示例
# ============================================

echo "====== Shell 进程管理示例 ======"
echo

# 1. 查看当前进程信息
echo "1. 当前Shell进程信息："
echo "进程ID (PID): $$"
echo "父进程ID (PPID): $PPID"
echo "Shell类型: $SHELL"
echo

# 2. 后台运行进程
echo "2. 后台运行进程："
sleep 3 &
bg_pid=$!
echo "后台进程PID: $bg_pid"
echo "等待后台进程完成..."
wait $bg_pid
echo "后台进程已完成"
echo

# 3. 进程列表
echo "3. 当前用户的进程（前5个）："
ps aux | grep "^$USER" | head -5
echo

# 4. 查找特定进程
echo "4. 查找bash进程："
pgrep -l bash | head -5
echo

# 5. 进程树
echo "5. 当前Shell的进程树："
pstree -p $$ 2>/dev/null || ps -f
echo

# 6. 杀死进程
echo "6. 进程终止示例："
# 启动一个测试进程
sleep 100 &
test_pid=$!
echo "启动测试进程: $test_pid"

# 检查进程是否存在
if ps -p $test_pid > /dev/null; then
    echo "进程 $test_pid 正在运行"
fi

# 终止进程
kill $test_pid
sleep 1

# 再次检查
if ! ps -p $test_pid > /dev/null 2>&1; then
    echo "进程 $test_pid 已终止"
fi
echo

# 7. 多个后台任务
echo "7. 管理多个后台任务："
pids=()

# 启动3个后台任务
for i in {1..3}; do
    (
        echo "任务 $i 开始"
        sleep $((i * 2))
        echo "任务 $i 完成"
    ) &
    pids+=($!)
    echo "启动任务 $i, PID: ${pids[-1]}"
done

echo "等待所有任务完成..."
for pid in "${pids[@]}"; do
    wait $pid
done
echo "所有任务已完成"
echo

# 8. 超时控制
echo "8. 进程超时控制："
timeout_run() {
    local timeout=$1
    shift
    local command="$@"

    echo "执行命令（超时${timeout}秒）: $command"

    # 在后台执行命令
    $command &
    local pid=$!

    # 等待指定时间
    local count=0
    while [ $count -lt $timeout ]; do
        if ! ps -p $pid > /dev/null 2>&1; then
            wait $pid
            echo "命令正常完成"
            return 0
        fi
        sleep 1
        ((count++))
    done

    # 超时，杀死进程
    echo "超时，终止进程"
    kill $pid 2>/dev/null
    return 1
}

timeout_run 2 sleep 1
timeout_run 2 sleep 5
echo

# 9. 进程监控
echo "9. 进程监控示例："
monitor_process() {
    local process_name=$1
    local count=$(pgrep -c "$process_name")

    echo "进程 '$process_name' 的实例数: $count"

    if [ $count -gt 0 ]; then
        echo "详细信息:"
        pgrep -l "$process_name" | head -3
    fi
}

monitor_process "bash"
echo

# 10. CPU和内存使用
echo "10. 进程资源使用（Top 5）："
ps aux --sort=-%cpu | head -6 | awk 'NR==1 || NR<=6 {printf "%-8s %-8s %-8s %s\n", $2, $3, $4, $11}'
echo

# 11. 信号处理
echo "11. 信号捕获示例："

# 创建临时脚本演示信号处理
cat > /tmp/signal_test.sh << 'EOF'
#!/bin/bash

cleanup() {
    echo "捕获到信号，清理资源..."
    exit 0
}

trap cleanup SIGINT SIGTERM

echo "进程运行中，PID: $$"
echo "按Ctrl+C测试信号捕获"

for i in {1..5}; do
    echo "循环 $i/5"
    sleep 1
done

echo "正常结束"
EOF

chmod +x /tmp/signal_test.sh

# 在后台运行并立即发送信号
/tmp/signal_test.sh &
signal_pid=$!
sleep 2
kill -SIGTERM $signal_pid 2>/dev/null
wait $signal_pid 2>/dev/null

rm -f /tmp/signal_test.sh
echo

# 12. 并行执行
echo "12. 并行执行任务："
parallel_tasks() {
    local tasks=("$@")
    local pids=()

    for task in "${tasks[@]}"; do
        (
            eval "$task"
        ) &
        pids+=($!)
    done

    for pid in "${pids[@]}"; do
        wait $pid
    done

    echo "所有并行任务完成"
}

tasks=(
    "echo '任务A执行中...' && sleep 1 && echo '任务A完成'"
    "echo '任务B执行中...' && sleep 1 && echo '任务B完成'"
    "echo '任务C执行中...' && sleep 1 && echo '任务C完成'"
)

parallel_tasks "${tasks[@]}"
echo

# 13. 进程优先级
echo "13. 进程优先级（nice值）："
# 启动一个低优先级进程
nice -n 10 sleep 2 &
low_priority=$!

echo "低优先级进程 PID: $low_priority"
ps -o pid,ni,comm -p $low_priority
wait $low_priority
echo

# 14. 作业控制
echo "14. 作业控制："
echo "启动后台作业..."
sleep 10 &
echo "当前作业列表:"
jobs

# 获取作业ID并终止
job_num=$(jobs | head -1 | grep -oP '\[\d+\]' | tr -d '[]')
if [ -n "$job_num" ]; then
    kill %$job_num 2>/dev/null
    sleep 1
    echo "作业已终止"
fi
echo

# 15. 子进程通信
echo "15. 父子进程通信（管道）："
(
    echo "子进程发送: Hello from child"
    echo "子进程发送: Message 2"
) | while read -r line; do
    echo "父进程接收: $line"
done
echo

# 16. 进程同步
echo "16. 进程同步（使用文件锁）："
lockfile="/tmp/process_lock_$$"

acquire_lock() {
    local timeout=5
    local count=0

    while [ $count -lt $timeout ]; do
        if mkdir "$lockfile" 2>/dev/null; then
            return 0
        fi
        sleep 1
        ((count++))
    done

    return 1
}

release_lock() {
    rmdir "$lockfile" 2>/dev/null
}

echo "尝试获取锁..."
if acquire_lock; then
    echo "获取锁成功"
    echo "执行临界区操作..."
    sleep 1
    release_lock
    echo "释放锁"
else
    echo "获取锁失败"
fi
echo

# 17. 守护进程示例
echo "17. 简单守护进程示例："
create_daemon() {
    local logfile="/tmp/daemon_$$.log"

    # 创建守护进程脚本
    cat > /tmp/daemon_script.sh << EOF
#!/bin/bash
logfile="$logfile"
echo "守护进程启动，PID: \$\$" >> "\$logfile"

for i in {1..3}; do
    echo "\$(date): 心跳 \$i" >> "\$logfile"
    sleep 1
done

echo "守护进程结束" >> "\$logfile"
EOF

    chmod +x /tmp/daemon_script.sh

    # 后台运行
    nohup /tmp/daemon_script.sh > /dev/null 2>&1 &
    local daemon_pid=$!

    echo "守护进程已启动，PID: $daemon_pid"
    echo "日志文件: $logfile"

    # 等待完成
    wait $daemon_pid 2>/dev/null

    echo "日志内容:"
    cat "$logfile"

    # 清理
    rm -f /tmp/daemon_script.sh "$logfile"
}

create_daemon
echo

# 18. 进程间通信（命名管道）
echo "18. 进程间通信（FIFO）："
fifo="/tmp/myfifo_$$"
mkfifo "$fifo"

# 写入进程
(
    for i in {1..3}; do
        echo "消息 $i" > "$fifo"
        sleep 1
    done
) &
writer_pid=$!

# 读取进程
(
    while read -r line; do
        echo "接收到: $line"
    done < "$fifo"
) &
reader_pid=$!

# 等待完成
wait $writer_pid
sleep 1
kill $reader_pid 2>/dev/null
rm -f "$fifo"
echo

# 19. 资源限制
echo "19. 进程资源限制："
echo "当前资源限制:"
ulimit -a | head -5
echo

# 20. 实用示例：进程看门狗
echo "20. 实用示例 - 进程看门狗："
watchdog() {
    local process_name=$1
    local max_restarts=3
    local restart_count=0

    echo "启动看门狗，监控进程: $process_name"

    # 创建测试进程脚本
    cat > /tmp/watched_process.sh << 'EOF'
#!/bin/bash
echo "进程启动，PID: $$"
sleep 2
echo "进程正常退出"
EOF
    chmod +x /tmp/watched_process.sh

    while [ $restart_count -lt $max_restarts ]; do
        echo "启动进程（第 $((restart_count + 1)) 次）"

        /tmp/watched_process.sh &
        local pid=$!

        wait $pid
        local exit_code=$?

        echo "进程退出，退出码: $exit_code"

        ((restart_count++))

        if [ $restart_count -lt $max_restarts ]; then
            echo "等待重启..."
            sleep 1
        fi
    done

    echo "达到最大重启次数，看门狗退出"
    rm -f /tmp/watched_process.sh
}

watchdog "test_process"
echo

echo "====== 进程管理示例结束 ======"
