#!/bin/bash

echo "=========================================="
echo "微舆服务诊断工具"
echo "=========================================="
echo ""

echo "1. 检查进程运行状态..."
echo "----------------------------------------"
ps aux | grep -E 'python.*app.py|streamlit' | grep -v grep || echo "没有发现运行中的进程"
echo ""

echo "2. 检查端口监听状态..."
echo "----------------------------------------"
if command -v netstat &> /dev/null; then
    netstat -tuln | grep -E ':(8501|8502|8503|5000)' || echo "没有发现监听的端口"
elif command -v ss &> /dev/null; then
    ss -tuln | grep -E ':(8501|8502|8503|5000)' || echo "没有发现监听的端口"
else
    echo "无法检查端口状态（netstat和ss命令都不可用）"
fi
echo ""

echo "3. 检查服务器IP地址..."
echo "----------------------------------------"
hostname -I 2>/dev/null || ip addr show | grep "inet " | grep -v "127.0.0.1"
echo ""

echo "4. 测试本地端口连接..."
echo "----------------------------------------"
for port in 5000 8501 8502 8503; do
    if curl -s -o /dev/null -w "%{http_code}" --connect-timeout 2 http://localhost:$port > /dev/null 2>&1; then
        echo "端口 $port: ✓ 可访问"
    else
        echo "端口 $port: ✗ 无法访问"
    fi
done
echo ""

echo "5. 检查日志文件..."
echo "----------------------------------------"
if [ -d "logs" ]; then
    echo "日志目录存在"
    ls -lh logs/*.log 2>/dev/null || echo "没有找到日志文件"
else
    echo "日志目录不存在"
fi
echo ""

echo "=========================================="
echo "诊断完成"
echo "=========================================="
