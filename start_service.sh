#!/bin/bash

echo "=========================================="
echo "启动微舆服务"
echo "=========================================="
echo ""

# 检查是否已有服务在运行
if pgrep -f "python3.*app.py" > /dev/null; then
    echo "警告: 检测到服务已在运行"
    echo "如需重启，请先运行: ./stop_service.sh"
    exit 1
fi

# 创建日志目录
mkdir -p logs

# 启动服务
echo "正在启动Flask主服务..."
nohup python3 app.py > logs/flask_main.log 2>&1 &

echo "等待服务启动..."
sleep 5

# 检查服务状态
if pgrep -f "python3.*app.py" > /dev/null; then
    echo "✓ Flask主服务已启动"
    
    # 等待Streamlit应用启动
    echo "等待Streamlit应用启动..."
    sleep 10
    
    # 检查端口
    echo ""
    echo "检查服务端口..."
    for port in 5000 8501 8502 8503; do
        if curl -s -o /dev/null --connect-timeout 2 http://localhost:$port; then
            echo "  端口 $port: ✓ 正常"
        else
            echo "  端口 $port: ✗ 未响应（可能还在启动中）"
        fi
    done
    
    echo ""
    echo "=========================================="
    echo "服务启动完成！"
    echo "=========================================="
    echo ""
    echo "访问地址: http://YOUR_SERVER_IP:5000"
    echo "查看日志: tail -f logs/flask_main.log"
    echo "停止服务: ./stop_service.sh"
    echo ""
else
    echo "✗ 服务启动失败"
    echo "请查看日志: tail -f logs/flask_main.log"
    exit 1
fi
