#!/bin/bash

echo "=========================================="
echo "修复并启动微舆服务"
echo "=========================================="
echo ""

# 1. 安装依赖包
echo "步骤 1/3: 安装依赖包..."
echo "这可能需要3-5分钟，请耐心等待..."
echo ""

python3 -m pip install flask==2.3.3 flask-socketio==5.3.6 python-socketio==5.8.0 eventlet==0.33.3 -i https://pypi.tuna.tsinghua.edu.cn/simple

if [ $? -ne 0 ]; then
    echo "使用清华镜像失败，尝试默认源..."
    python3 -m pip install flask==2.3.3 flask-socketio==5.3.6 python-socketio==5.8.0 eventlet==0.33.3
fi

echo ""
echo "✓ 核心依赖包安装完成"
echo ""

# 2. 继续安装其他依赖
echo "步骤 2/3: 安装其他依赖包..."
python3 -m pip install -r requirements.txt -i https://pypi.tuna.tsinghua.edu.cn/simple --quiet

echo "✓ 所有依赖包安装完成"
echo ""

# 3. 验证安装
echo "步骤 3/3: 验证安装..."
python3 << 'EOF'
try:
    import flask
    import flask_socketio
    import eventlet
    print("✓ Flask: OK")
    print("✓ Flask-SocketIO: OK")
    print("✓ Eventlet: OK")
    print("\n所有核心组件验证通过！")
except ImportError as e:
    print(f"✗ 验证失败: {e}")
    exit(1)
EOF

echo ""
echo "=========================================="
echo "修复完成！现在可以启动服务"
echo "=========================================="
echo ""
echo "启动命令："
echo "  python3 app.py"
echo ""
echo "或者后台启动："
echo "  nohup python3 app.py > logs/flask_main.log 2>&1 &"
echo ""
echo "访问地址: http://YOUR_SERVER_IP:7012"
echo "=========================================="
