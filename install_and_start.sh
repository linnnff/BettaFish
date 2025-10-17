#!/bin/bash

echo "=========================================="
echo "微舆服务 - 一键安装部署"
echo "=========================================="
echo ""

# 1. 检查Python
echo "步骤 1/5: 检查Python环境..."
if ! command -v python3 &> /dev/null; then
    echo "✗ Python3未安装，请先安装Python3"
    exit 1
fi
python3 --version
echo ""

# 2. 升级pip
echo "步骤 2/5: 升级pip..."
python3 -m pip install --upgrade pip -q
echo "✓ pip已升级"
echo ""

# 3. 安装依赖
echo "步骤 3/5: 安装依赖包（可能需要3-5分钟）..."
echo "使用清华大学镜像源加速下载..."
python3 -m pip install -r requirements.txt -i https://pypi.tuna.tsinghua.edu.cn/simple
if [ $? -eq 0 ]; then
    echo "✓ 依赖包安装成功"
else
    echo "✗ 依赖包安装失败，尝试使用默认源重新安装..."
    python3 -m pip install -r requirements.txt
    if [ $? -ne 0 ]; then
        echo "✗ 依赖包安装失败，请检查网络连接或手动安装"
        exit 1
    fi
fi
echo ""

# 4. 创建日志目录
echo "步骤 4/5: 创建日志目录..."
mkdir -p logs
echo "✓ 日志目录已创建"
echo ""

# 5. 设置脚本权限
echo "步骤 5/5: 设置脚本权限..."
chmod +x start_service.sh stop_service.sh diagnose.sh test_startup.sh
echo "✓ 脚本权限已设置"
echo ""

echo "=========================================="
echo "安装完成！"
echo "=========================================="
echo ""
echo "现在可以启动服务了："
echo ""
echo "  ./start_service.sh"
echo ""
echo "或者手动启动："
echo ""
echo "  python3 app.py"
echo ""
echo "访问地址: http://YOUR_SERVER_IP:7012"
echo "查看日志: tail -f logs/flask_main.log"
echo "停止服务: ./stop_service.sh"
echo ""
echo "=========================================="
echo ""

# 询问是否立即启动
read -p "是否现在启动服务? (y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo ""
    echo "正在启动服务..."
    ./start_service.sh
fi
