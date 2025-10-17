#!/bin/bash
# 测试启动脚本

echo "=========================================="
echo "测试微舆服务启动"
echo "=========================================="
echo ""

# 检查Python
echo "1. 检查Python..."
if command -v python3 &> /dev/null; then
    python3 --version
    echo "✓ Python3可用"
else
    echo "✗ Python3不可用"
    exit 1
fi
echo ""

# 检查依赖
echo "2. 检查依赖包..."
python3 -c "import flask, flask_socketio" 2>/dev/null && echo "✓ 依赖包正常" || echo "✗ 依赖包缺失"
echo ""

# 检查端口
echo "3. 检查端口占用..."
for port in 7012 8501 8502 8503; do
    if lsof -i :$port > /dev/null 2>&1; then
        echo "  端口 $port: 已被占用"
    else
        echo "  端口 $port: 可用"
    fi
done
echo ""

echo "=========================================="
echo "测试完成！"
echo ""
echo "如果一切正常，请运行:"
echo "  python3 app.py"
echo ""
echo "或使用启动脚本:"
echo "  ./start_service.sh"
echo "=========================================="
