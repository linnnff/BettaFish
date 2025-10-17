#!/bin/bash

echo "=========================================="
echo "停止微舆服务"
echo "=========================================="
echo ""

# 停止Flask主进程
echo "正在停止Flask主服务..."
pkill -f "python3.*app.py"

# 停止所有Streamlit进程
echo "正在停止Streamlit应用..."
pkill -f "streamlit run"

# 等待进程完全结束
sleep 2

# 检查是否还有残留进程
if pgrep -f "python3.*app.py\|streamlit" > /dev/null; then
    echo "警告: 发现残留进程，强制终止..."
    pkill -9 -f "python3.*app.py"
    pkill -9 -f "streamlit"
    sleep 1
fi

# 验证停止结果
if ! pgrep -f "python3.*app.py\|streamlit" > /dev/null; then
    echo "✓ 所有服务已停止"
else
    echo "✗ 部分服务可能未完全停止"
    echo "请手动检查: ps aux | grep -E 'app.py|streamlit'"
fi

echo ""
echo "=========================================="
echo "服务已停止"
echo "=========================================="
