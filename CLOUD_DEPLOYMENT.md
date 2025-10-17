# 云服务器部署修复说明

## 问题诊断

您遇到的问题是：**在云服务器上可以打开界面，但发送消息没有执行下去**

根本原因有两个：

### 1. 前端使用了硬编码的 localhost
原代码中，前端页面使用 `localhost` 来访问 Streamlit 应用的 iframe：
```javascript
iframe.src = `http://localhost:${port}`;
```

在云服务器环境下，浏览器会尝试访问**客户端本地**的端口，而不是服务器的端口，导致无法加载。

### 2. Streamlit 只监听 127.0.0.1
原配置中，Streamlit 应用启动时没有指定 `--server.address`，默认只监听 `127.0.0.1`，这会导致外部无法访问。

## 已修复内容

### 1. 前端修复 (templates/index.html)
- ✓ 将所有 `localhost` 改为使用 `window.location.hostname`
- ✓ 自动使用访问时的服务器地址，支持云服务器部署

### 2. 后端修复 (app.py)
- ✓ 添加 `--server.address 0.0.0.0` 参数
- ✓ 允许 Streamlit 应用监听所有网络接口

### 3. 新增工具脚本
- ✓ `start_service.sh` - 一键启动服务
- ✓ `stop_service.sh` - 一键停止服务
- ✓ `diagnose.sh` - 诊断服务状态

## 使用方法

### 启动服务

```bash
# 方法1: 使用启动脚本（推荐）
./start_service.sh

# 方法2: 直接运行
python app.py
```

### 停止服务

```bash
./stop_service.sh
```

### 检查服务状态

```bash
./diagnose.sh
```

### 查看日志

```bash
# 查看Flask主服务日志
tail -f logs/flask_main.log

# 查看各个引擎日志
tail -f logs/insight.log
tail -f logs/media.log
tail -f logs/query.log
tail -f logs/forum.log
tail -f logs/report.log
```

## 访问服务

1. **主界面**: `http://YOUR_SERVER_IP:5000`
2. **Insight Engine**: `http://YOUR_SERVER_IP:8501`
3. **Media Engine**: `http://YOUR_SERVER_IP:8502`
4. **Query Engine**: `http://YOUR_SERVER_IP:8503`

将 `YOUR_SERVER_IP` 替换为您的服务器IP地址。

## 防火墙配置

确保以下端口已在防火墙中开放：

```bash
# 如果使用 ufw
sudo ufw allow 5000/tcp
sudo ufw allow 8501/tcp
sudo ufw allow 8502/tcp
sudo ufw allow 8503/tcp

# 如果使用 firewall-cmd
sudo firewall-cmd --zone=public --add-port=5000/tcp --permanent
sudo firewall-cmd --zone=public --add-port=8501/tcp --permanent
sudo firewall-cmd --zone=public --add-port=8502/tcp --permanent
sudo firewall-cmd --zone=public --add-port=8503/tcp --permanent
sudo firewall-cmd --reload

# 云服务器安全组
# 在云服务商控制台添加入站规则，开放端口 5000, 8501-8503
```

## 常见问题

### Q1: 启动后仍无法访问
**检查清单**:
1. 防火墙是否开放端口？
2. 云服务器安全组是否配置？
3. 服务是否真的在运行？运行 `./diagnose.sh` 检查
4. 等待足够时间（Streamlit应用启动需要10-15秒）

### Q2: 发送消息没有反应
**可能原因**:
1. Streamlit 应用未启动完成 - 等待10-15秒
2. 浏览器控制台有错误 - 按F12查看Console
3. 端口被防火墙阻止

### Q3: 页面显示但iframe加载失败
**解决方法**:
1. 检查浏览器控制台（F12）的错误信息
2. 确认端口 8501-8503 可以从外部访问
3. 尝试直接访问 `http://YOUR_SERVER_IP:8501`

## Docker 部署注意事项

如果使用Docker部署，确保：

1. **端口映射正确**:
```bash
docker run -p 5000:5000 -p 8501:8501 -p 8502:8502 -p 8503:8503 ...
```

2. **网络模式**:
```yaml
# docker-compose.yml
services:
  app:
    network_mode: "host"  # 或者正确配置端口映射
```

## 验证部署成功

部署成功的标志：
- ✓ 访问主界面显示正常
- ✓ 可以切换不同的Engine页面
- ✓ 发送消息后，Streamlit应用有响应
- ✓ 控制台显示日志输出
- ✓ Forum Engine 显示对话内容

## 技术支持

如果问题仍未解决，请提供：
1. `./diagnose.sh` 的输出
2. `logs/flask_main.log` 的最后50行
3. 浏览器控制台的错误信息
4. 服务器操作系统和网络环境
