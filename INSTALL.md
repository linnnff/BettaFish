# 完整安装和启动指南

## 🔴 您当前遇到的问题

**症状**: 运行服务后不报错也没日志

**根本原因**:
1. ❌ Python命令错误：系统使用 `python3` 而不是 `python`
2. ❌ 依赖包未安装：Flask等核心包缺失

## ✅ 完整解决方案

### 步骤1: 安装依赖包

```bash
# 升级pip
python3 -m pip install --upgrade pip

# 安装所有依赖
python3 -m pip install -r requirements.txt

# 如果下载速度慢，使用国内镜像
python3 -m pip install -r requirements.txt -i https://pypi.tuna.tsinghua.edu.cn/simple
```

**预计安装时间**: 3-5分钟

### 步骤2: 验证安装

```bash
# 运行验证脚本
python3 << 'EOF'
try:
    import flask
    import flask_socketio
    import streamlit
    import openai
    import requests
    print("✓ 所有核心依赖包安装成功！")
except ImportError as e:
    print(f"✗ 缺少依赖包: {e}")
EOF
```

### 步骤3: 启动服务

#### 方法A: 使用启动脚本（推荐）
```bash
./start_service.sh
```

#### 方法B: 直接启动
```bash
# 前台运行（可以看到实时日志）
python3 app.py

# 后台运行
nohup python3 app.py > logs/flask_main.log 2>&1 &

# 查看日志
tail -f logs/flask_main.log
```

### 步骤4: 验证服务

```bash
# 等待10-15秒让服务完全启动
sleep 15

# 检查进程
ps aux | grep python3.*app.py

# 检查端口
curl http://localhost:7012
```

## 📋 完整安装清单

### 1. 系统要求

```bash
# 检查操作系统
uname -a

# 检查Python版本（需要3.8+）
python3 --version

# 检查磁盘空间（至少需要5GB）
df -h .

# 检查内存（建议4GB+）
free -h
```

### 2. 依赖包列表

核心包：
- ✓ Flask (Web框架)
- ✓ Flask-SocketIO (实时通信)
- ✓ Streamlit (应用界面)
- ✓ OpenAI (LLM接口)
- ✓ Requests (HTTP请求)

完整列表见 `requirements.txt`

### 3. 端口需求

确保以下端口可用：
- 7012 - Flask主服务
- 8501 - Insight Engine
- 8502 - Media Engine  
- 8503 - Query Engine

### 4. 防火墙配置

```bash
# Ubuntu/Debian
sudo ufw allow 7012/tcp
sudo ufw allow 8501/tcp
sudo ufw allow 8502/tcp
sudo ufw allow 8503/tcp

# CentOS/RHEL
sudo firewall-cmd --add-port=7012/tcp --permanent
sudo firewall-cmd --add-port=8501/tcp --permanent
sudo firewall-cmd --add-port=8502/tcp --permanent
sudo firewall-cmd --add-port=8503/tcp --permanent
sudo firewall-cmd --reload
```

## 🚀 一键安装脚本

```bash
cat > install_and_start.sh << 'EOF'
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
python3 -m pip install -r requirements.txt -i https://pypi.tuna.tsinghua.edu.cn/simple -q
if [ $? -eq 0 ]; then
    echo "✓ 依赖包安装成功"
else
    echo "✗ 依赖包安装失败，请检查错误信息"
    exit 1
fi
echo ""

# 4. 创建日志目录
echo "步骤 4/5: 创建日志目录..."
mkdir -p logs
echo "✓ 日志目录已创建"
echo ""

# 5. 启动服务
echo "步骤 5/5: 启动服务..."
chmod +x start_service.sh stop_service.sh diagnose.sh
./start_service.sh

echo ""
echo "=========================================="
echo "安装完成！"
echo "=========================================="
echo ""
echo "访问地址: http://YOUR_SERVER_IP:7012"
echo "查看日志: tail -f logs/flask_main.log"
echo "停止服务: ./stop_service.sh"
echo ""
EOF

chmod +x install_and_start.sh
./install_and_start.sh
```

## 🔍 故障排查

### 问题1: pip安装超时

```bash
# 使用国内镜像源
python3 -m pip install -r requirements.txt \
  -i https://pypi.tuna.tsinghua.edu.cn/simple \
  --default-timeout=100
```

### 问题2: 权限不足

```bash
# 使用用户目录安装
python3 -m pip install --user -r requirements.txt
```

### 问题3: 部分包安装失败

```bash
# 逐个安装核心包
python3 -m pip install flask flask-socketio streamlit openai requests
```

### 问题4: 端口被占用

```bash
# 查找占用进程
lsof -i :7012
# 终止进程
kill -9 PID

# 或修改端口（在app.py中）
```

### 问题5: 内存不足

```bash
# 检查内存
free -h

# 如果内存不足，考虑：
# 1. 增加swap空间
# 2. 关闭不必要的服务
# 3. 升级服务器配置
```

## 📊 服务监控

### 实时监控命令

```bash
# 监控进程
watch -n 2 'ps aux | grep -E "python3.*app.py|streamlit"'

# 监控端口
watch -n 2 'ss -tuln | grep -E "(7012|8501|8502|8503)"'

# 监控日志
tail -f logs/flask_main.log logs/insight.log logs/media.log logs/query.log
```

### 性能监控

```bash
# 查看系统负载
top

# 查看网络连接
netstat -antp

# 查看磁盘I/O
iostat -x 1
```

## 🎯 启动后测试

### 1. 基础连接测试

```bash
# 测试主服务
curl http://localhost:7012

# 测试Streamlit应用
curl http://localhost:8501
curl http://localhost:8502
curl http://localhost:8503
```

### 2. 功能测试

1. 打开浏览器访问 `http://YOUR_SERVER_IP:7012`
2. 应该看到"微舆"主界面
3. 在搜索框输入测试内容，如"测试"
4. 点击"开始"按钮
5. 观察右侧控制台是否有日志输出
6. 等待10-15秒观察响应

### 3. 日志检查

```bash
# 检查主服务日志
tail -20 logs/flask_main.log

# 检查各引擎日志
tail -20 logs/insight.log
tail -20 logs/media.log
tail -20 logs/query.log
tail -20 logs/forum.log
```

## 💡 优化建议

### 1. 使用虚拟环境（推荐）

```bash
# 创建虚拟环境
python3 -m venv venv

# 激活虚拟环境
source venv/bin/activate

# 安装依赖
pip install -r requirements.txt

# 运行服务
python app.py
```

### 2. 配置环境变量

```bash
# 创建 .env 文件
cat > .env << 'EOF'
FLASK_ENV=production
PYTHONUNBUFFERED=1
STREAMLIT_SERVER_HEADLESS=true
EOF

# 加载环境变量
source .env
```

### 3. 使用进程管理器

```bash
# 安装supervisor
sudo apt install supervisor

# 配置supervisor
sudo tee /etc/supervisor/conf.d/weiyu.conf << 'EOF'
[program:weiyu]
command=/usr/bin/python3 /workspace/app.py
directory=/workspace
user=ubuntu
autostart=true
autorestart=true
stderr_logfile=/workspace/logs/error.log
stdout_logfile=/workspace/logs/output.log
EOF

# 重启supervisor
sudo supervisorctl reread
sudo supervisorctl update
sudo supervisorctl start weiyu
```

## 📞 获取支持

如果按照以上步骤仍无法解决问题，请提供：

1. 系统信息
```bash
uname -a > debug_info.txt
python3 --version >> debug_info.txt
```

2. 安装日志
```bash
python3 -m pip list >> debug_info.txt
```

3. 错误日志
```bash
cat logs/flask_main.log >> debug_info.txt
```

4. 诊断输出
```bash
./diagnose.sh >> debug_info.txt
```

然后将 `debug_info.txt` 文件发送给技术支持。
