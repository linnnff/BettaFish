# 快速启动指南

## 🔍 问题诊断

您遇到的问题：**运行后不报错也没日志**

### 根本原因
系统中Python命令是 `python3` 而不是 `python`，导致服务无法启动。

## ✅ 解决方案

### 方法1: 使用修复后的脚本（推荐）

```bash
./start_service.sh
```

### 方法2: 直接启动

```bash
# 使用python3命令
python3 app.py
```

### 方法3: 后台运行

```bash
nohup python3 app.py > logs/flask_main.log 2>&1 &

# 查看日志
tail -f logs/flask_main.log
```

## 📋 启动检查清单

### 1. 检查Python版本
```bash
python3 --version
# 应该显示: Python 3.13.3 或类似版本
```

### 2. 检查必要的包
```bash
python3 -c "import flask; import flask_socketio; print('依赖正常')"
```

### 3. 检查端口占用
```bash
# 检查7012端口（主服务）
lsof -i :7012

# 检查Streamlit端口
lsof -i :8501
lsof -i :8502
lsof -i :8503
```

### 4. 启动服务
```bash
./start_service.sh
```

### 5. 验证启动成功
```bash
# 方法1: 检查进程
ps aux | grep python3.*app.py

# 方法2: 检查端口
curl http://localhost:7012

# 方法3: 查看日志
tail -f logs/flask_main.log
```

## 🎯 常见启动问题

### 问题1: command not found
```
python: command not found
```
**解决**: 使用 `python3` 代替 `python`

### 问题2: 端口被占用
```
Address already in use
```
**解决**: 
```bash
# 找出占用进程
lsof -i :7012
# 终止进程
kill -9 PID
```

### 问题3: 依赖包缺失
```
ModuleNotFoundError: No module named 'xxx'
```
**解决**:
```bash
pip3 install -r requirements.txt
```

### 问题4: 权限不足
```
Permission denied
```
**解决**:
```bash
chmod +x start_service.sh stop_service.sh diagnose.sh
```

## 🔧 启动后的操作

### 1. 访问服务
```
主界面: http://YOUR_SERVER_IP:7012
Insight Engine: http://YOUR_SERVER_IP:8501
Media Engine: http://YOUR_SERVER_IP:8502
Query Engine: http://YOUR_SERVER_IP:8503
```

### 2. 查看实时日志
```bash
# Flask主服务
tail -f logs/flask_main.log

# 各个引擎
tail -f logs/insight.log
tail -f logs/media.log
tail -f logs/query.log
tail -f logs/forum.log
```

### 3. 测试消息发送
1. 打开浏览器访问主界面
2. 在搜索框输入查询内容
3. 点击"开始"按钮
4. 观察右侧控制台是否有日志输出
5. 等待10-15秒让Streamlit应用启动

### 4. 停止服务
```bash
./stop_service.sh
```

## 📊 服务状态监控

### 实时监控脚本
```bash
# 创建监控脚本
cat > monitor.sh << 'EOF'
#!/bin/bash
while true; do
    clear
    echo "========== 服务状态 =========="
    echo "时间: $(date)"
    echo ""
    
    echo "进程状态:"
    ps aux | grep -E 'python3.*app.py|streamlit' | grep -v grep || echo "  无运行进程"
    echo ""
    
    echo "端口状态:"
    for port in 7012 8501 8502 8503; do
        if lsof -i :$port > /dev/null 2>&1; then
            echo "  端口 $port: ✓ 运行中"
        else
            echo "  端口 $port: ✗ 未运行"
        fi
    done
    echo ""
    
    echo "最新日志 (flask_main.log):"
    tail -5 logs/flask_main.log 2>/dev/null || echo "  日志文件不存在"
    
    sleep 5
done
EOF

chmod +x monitor.sh
./monitor.sh
```

## 🚨 紧急故障排除

如果服务完全无法启动：

```bash
# 1. 清理所有进程
./stop_service.sh
pkill -9 -f streamlit

# 2. 清理日志
rm -f logs/*.log

# 3. 检查配置文件
cat config.py | head -20

# 4. 测试最小化启动
python3 -c "from flask import Flask; app = Flask(__name__); print('Flask正常')"

# 5. 重新启动
./start_service.sh
```

## 💡 性能优化建议

### 1. 增加工作进程
编辑 `app.py` 第723行左右：
```python
socketio.run(app, host='0.0.0.0', port=7012, debug=False, workers=4)
```

### 2. 启用日志轮转
```bash
# 安装logrotate配置
sudo tee /etc/logrotate.d/weiyu << EOF
/workspace/logs/*.log {
    daily
    missingok
    rotate 7
    compress
    notifempty
    create 0644 ubuntu ubuntu
}
EOF
```

### 3. 配置systemd服务（生产环境推荐）
```bash
sudo tee /etc/systemd/system/weiyu.service << EOF
[Unit]
Description=WeiYu Public Opinion Analysis Platform
After=network.target

[Service]
Type=simple
User=ubuntu
WorkingDirectory=/workspace
ExecStart=/usr/bin/python3 /workspace/app.py
Restart=always
RestartSec=10

[Install]
WantedBy=multi-user.target
EOF

sudo systemctl daemon-reload
sudo systemctl enable weiyu
sudo systemctl start weiyu
sudo systemctl status weiyu
```

## 📞 获取帮助

如果问题仍未解决，请提供：

1. 运行诊断脚本的输出
```bash
./diagnose.sh > diagnose_output.txt
```

2. 最近的日志
```bash
tail -100 logs/flask_main.log > recent_logs.txt
```

3. 系统信息
```bash
uname -a > system_info.txt
python3 --version >> system_info.txt
```
