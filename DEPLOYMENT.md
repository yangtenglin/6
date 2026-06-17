# 酒店模拟经营教学平台 - 部署操作文档

## 目录

1. [项目概述](#1-项目概述)
2. [技术栈说明](#2-技术栈说明)
3. [服务器环境要求](#3-服务器环境要求)
4. [前后端同服务器部署说明](#4-前后端同服务器部署说明)
5. [访问方式说明](#5-访问方式说明)
6. [详细部署步骤](#6-详细部署步骤)
7. [配置文件说明](#7-配置文件说明)
8. [日常维护命令](#8-日常维护命令)
9. [常见问题排查](#9-常见问题排查)

---

## 1. 项目概述

本项目是一个酒店模拟经营教学平台，采用前后端分离架构，支持学生和教师两种角色。学生可以参与酒店经营模拟，教师可以管理班级、创建模拟场景、查看学生成绩等。

### 项目特点
- 前后端分离，独立部署
- 支持多角色权限管理
- JWT 令牌认证
- 实时数据可视化
- 模拟经营引擎

---

## 2. 技术栈说明

### 后端技术栈
| 技术 | 版本 | 说明 |
|------|------|------|
| Python | 3.10+ | 编程语言 |
| Django | 5.0+ | Web 框架 |
| Django REST Framework | 3.14+ | API 框架 |
| SQLite | 3.x | 数据库（可升级为 MySQL/PostgreSQL） |
| Gunicorn | 最新 | WSGI 服务器 |
| djangorestframework-simplejwt | 5.3+ | JWT 认证 |

### 前端技术栈
| 技术 | 版本 | 说明 |
|------|------|------|
| Vue.js | 3.4+ | 前端框架 |
| Vite | 5.0+ | 构建工具 |
| Element Plus | 2.4+ | UI 组件库 |
| Pinia | 2.1+ | 状态管理 |
| Vue Router | 4.2+ | 路由管理 |
| Axios | 1.6+ | HTTP 客户端 |
| ECharts | 5.4+ | 图表库 |

### 服务器软件
| 软件 | 说明 |
|------|------|
| Nginx | 反向代理、静态文件服务 |
| Systemd | 服务管理 |
| Git | 代码版本管理 |

---

## 3. 服务器环境要求

### 最低配置要求
- **操作系统**: Ubuntu 20.04 LTS 或 CentOS 7+（推荐 Ubuntu 22.04 LTS）
- **CPU**: 2 核及以上
- **内存**: 2GB 及以上（推荐 4GB）
- **硬盘**: 20GB 及以上可用空间
- **网络**: 公网 IP，开放 80/443 端口

### 软件环境要求
```bash
# Ubuntu/Debian 系统
sudo apt update
sudo apt install -y python3 python3-pip python3-venv python3-dev
sudo apt install -y nodejs npm
sudo apt install -y nginx git
sudo apt install -y build-essential libssl-dev libffi-dev

# 验证安装
python3 --version  # 应 >= 3.10
node --version     # 应 >= 18.0
npm --version      # 应 >= 9.0
nginx -v           # 应已安装
```

---

## 4. 前后端同服务器部署说明

### 可以部署到同一台服务器吗？

**完全可以！** 本项目支持前后端部署在同一台服务器上，这是推荐的部署方式，具有以下优势：

### 部署架构图

```
                    互联网
                       │
                       ▼
                 ┌───────────┐
                 │   Nginx   │  (监听 80/443 端口)
                 └─────┬─────┘
                       │
          ┌────────────┼────────────┐
          ▼            ▼            ▼
    ┌─────────┐  ┌─────────┐  ┌─────────┐
    │ 静态资源 │  │ API 请求 │  │ 媒体文件 │
    │(前端dist)│  │(Gunicorn)│  │(media/) │
    └─────────┘  └────┬────┘  └─────────┘
                       │
                       ▼
                ┌─────────────┐
                │ Django 后端 │
                │ (端口 8000) │
                └──────┬──────┘
                       │
                       ▼
                ┌─────────────┐
                │ SQLite 数据库│
                └─────────────┘
```

### 部署架构说明

1. **Nginx 作为统一入口**：监听 80/443 端口，处理所有请求
2. **静态资源服务**：Nginx 直接提供前端构建后的静态文件（HTML/CSS/JS）
3. **API 反向代理**：Nginx 将 `/api/*` 请求转发给后端 Gunicorn 服务
4. **媒体文件服务**：Nginx 直接提供用户上传的媒体文件
5. **后端服务**：Django + Gunicorn 运行在本地 8000 端口，不对外暴露

### 同服务器部署的优势

| 优势 | 说明 |
|------|------|
| 成本更低 | 只需一台服务器，节省服务器费用 |
| 部署简单 | 只需管理一台服务器的配置和维护 |
| 性能更好 | 减少跨服务器网络延迟，API 响应更快 |
| 维护方便 | 日志集中管理，故障排查更简单 |
| 安全可控 | 只需配置一台服务器的防火墙和安全策略 |

### 目录结构规划

```
/var/www/hotel-sim/
├── backend/              # 后端代码
│   ├── apps/            # Django 应用
│   ├── hotel_sim/       # 项目配置
│   ├── venv/            # Python 虚拟环境
│   ├── staticfiles/     # 收集的静态文件
│   ├── media/           # 用户上传文件
│   ├── logs/            # 日志目录
│   ├── run/             # 运行时文件
│   ├── db.sqlite3       # 数据库文件
│   ├── .env             # 环境变量
│   ├── manage.py
│   └── requirements.txt
├── frontend/            # 前端代码
│   ├── src/
│   └── dist/           # 构建产物（Nginx 服务目录）
└── deploy/             # 部署配置
    ├── nginx/          # Nginx 配置
    └── systemd/        # Systemd 服务配置
```

---

## 5. 访问方式说明

### 部署完成后的访问地址

| 访问路径 | 说明 |
|----------|------|
| `http://your-domain.com/` | 前端首页，学生登录入口 |
| `http://your-domain.com/teacher-login` | 教师登录入口 |
| `http://your-domain.com/admin-login` | 管理员登录入口 |
| `http://your-domain.com/api/` | API 接口前缀 |
| `http://your-domain.com/admin/` | Django 管理后台 |

### URL 路由说明

Nginx 配置了以下路由规则：

1. **`/`** - 前端页面，由 Nginx 直接提供 `dist/index.html`
2. **`/api/*`** - API 请求，反向代理到 `http://127.0.0.1:8000/api/*`
3. **`/static/*`** - 静态资源，由 Nginx 直接提供
4. **`/media/*`** - 媒体文件，由 Nginx 直接提供
5. **`/admin/*`** - Django 管理后台，反向代理到后端

### 示例访问流程

1. 用户在浏览器输入 `http://your-domain.com/`
2. Nginx 返回前端 `index.html`
3. 浏览器加载 Vue 应用，显示登录页面
4. 用户输入账号密码，点击登录
5. 前端发送 POST 请求到 `/api/auth/login/`
6. Nginx 将请求转发到 `http://127.0.0.1:8000/api/auth/login/`
7. Django 后端验证用户，返回 JWT 令牌
8. 前端存储令牌，跳转到对应角色的首页
9. 后续所有 API 请求都携带令牌进行认证

---

## 6. 详细部署步骤

### 方式一：自动化部署（推荐）

使用项目提供的部署脚本一键完成部署。

#### 步骤 1: 准备服务器

```bash
# 更新系统
sudo apt update && sudo apt upgrade -y

# 安装必要软件
sudo apt install -y python3 python3-pip python3-venv python3-dev
sudo apt install -y nodejs npm nginx git
sudo apt install -y build-essential libssl-dev libffi-dev

# 升级 Node.js 到最新 LTS 版本
sudo npm install -g n
sudo n lts
hash -r

# 验证版本
node --version  # 应 >= 18.0
```

#### 步骤 2: 上传代码

```bash
# 方式 A: 使用 Git（推荐）
cd /var/www
sudo git clone your-git-repo-url hotel-sim
sudo chown -R $USER:$USER hotel-sim

# 方式 B: 本地上传
# scp -r /path/to/project user@server-ip:/var/www/hotel-sim
```

#### 步骤 3: 配置环境变量

```bash
cd /var/www/hotel-sim/backend

# 编辑环境变量配置文件
nano .env
```

修改以下内容：
```env
DJANGO_SECRET_KEY=生成一个随机字符串作为密钥
DJANGO_ALLOWED_HOSTS=your-domain.com,localhost,127.0.0.1
DJANGO_SETTINGS_MODULE=hotel_sim.settings_prod
```

> **生成安全密钥的方法**：
> ```bash
> python3 -c "import secrets; print(secrets.token_urlsafe(50))"
> ```

#### 步骤 4: 配置 Nginx

```bash
cd /var/www/hotel-sim

# 编辑 Nginx 配置，修改域名
nano deploy/nginx/hotel-sim.conf

# 将 server_name 改为你的域名或服务器 IP
# server_name your-domain.com;
```

#### 步骤 5: 执行自动化部署

```bash
cd /var/www/hotel-sim

# 给部署脚本添加执行权限
chmod +x deploy/deploy.sh

# 执行部署（首次部署需要执行完整流程）
./deploy/deploy.sh
```

#### 步骤 6: 创建管理员账号

```bash
cd /var/www/hotel-sim/backend
source venv/bin/activate

# 创建超级管理员
python manage.py createsuperuser --settings=hotel_sim.settings_prod
```

按照提示输入用户名、邮箱、密码。

---

### 方式二：手动部署

适合需要自定义配置的场景。

#### 步骤 1: 后端部署

```bash
# 1. 进入后端目录
cd /var/www/hotel-sim/backend

# 2. 创建虚拟环境
python3 -m venv venv
source venv/bin/activate

# 3. 安装依赖
pip install --upgrade pip
pip install -r requirements.txt
pip install gunicorn

# 4. 创建必要目录
mkdir -p staticfiles media logs run

# 5. 配置环境变量（同方式一步骤 3）
nano .env

# 6. 数据库迁移
python manage.py migrate --settings=hotel_sim.settings_prod

# 7. 收集静态文件
python manage.py collectstatic --noinput --settings=hotel_sim.settings_prod

# 8. 创建超级用户
python manage.py createsuperuser --settings=hotel_sim.settings_prod

# 9. 设置权限
sudo chown -R www-data:www-data /var/www/hotel-sim/backend
```

#### 步骤 2: 前端部署

```bash
# 1. 进入前端目录
cd /var/www/hotel-sim/frontend

# 2. 配置生产环境
nano .env.production

# 3. 安装依赖
npm install

# 4. 构建生产版本
npm run build

# 5. 设置权限
sudo chown -R www-data:www-data /var/www/hotel-sim/frontend/dist
```

#### 步骤 3: 配置 Systemd 服务

```bash
# 1. 复制服务配置
sudo cp /var/www/hotel-sim/deploy/systemd/hotel-sim.service /etc/systemd/system/

# 2. 编辑服务配置（如有需要）
sudo nano /etc/systemd/system/hotel-sim.service

# 3. 重载 Systemd
sudo systemctl daemon-reload

# 4. 启动服务
sudo systemctl start hotel-sim

# 5. 设置开机自启
sudo systemctl enable hotel-sim

# 6. 检查服务状态
sudo systemctl status hotel-sim
```

#### 步骤 4: 配置 Nginx

```bash
# 1. 复制 Nginx 配置
sudo cp /var/www/hotel-sim/deploy/nginx/hotel-sim.conf /etc/nginx/sites-available/

# 2. 编辑配置，修改域名
sudo nano /etc/nginx/sites-available/hotel-sim.conf

# 3. 启用站点
sudo ln -sf /etc/nginx/sites-available/hotel-sim.conf /etc/nginx/sites-enabled/

# 4. 测试配置
sudo nginx -t

# 5. 重启 Nginx
sudo systemctl restart nginx
```

---

## 7. 配置文件说明

### 7.1 后端配置文件

#### `backend/hotel_sim/settings_prod.py`

生产环境配置，包含：

| 配置项 | 说明 |
|--------|------|
| `DEBUG` | 调试模式，生产环境必须设为 `False` |
| `SECRET_KEY` | Django 加密密钥，必须修改为随机字符串 |
| `ALLOWED_HOSTS` | 允许访问的域名列表，从环境变量读取 |
| `STATIC_ROOT` | 静态文件收集目录，Nginx 从此提供静态文件 |
| `MEDIA_ROOT` | 用户上传文件存储目录 |
| `DATABASES` | 数据库配置，默认使用 SQLite |
| `CORS_ALLOW_ALL_ORIGINS` | 允许跨域请求 |
| `SECURE_*` | 安全相关配置 |

#### `backend/.env`

环境变量配置，**不要提交到 Git 仓库**：

```env
# Django 安全密钥（必须修改）
DJANGO_SECRET_KEY=your-very-long-random-secret-key-here

# 允许访问的域名，多个用逗号分隔
DJANGO_ALLOWED_HOSTS=your-domain.com,localhost,127.0.0.1

# 使用生产环境配置
DJANGO_SETTINGS_MODULE=hotel_sim.settings_prod
```

### 7.2 前端配置文件

#### `frontend/.env.production`

生产环境变量配置：

```env
# API 基础路径，Nginx 会将 /api 请求转发到后端
VITE_API_BASE_URL=/api

# 应用标题
VITE_APP_TITLE=酒店模拟经营教学平台
```

### 7.3 Nginx 配置文件

#### `deploy/nginx/hotel-sim.conf`

```nginx
server {
    listen 80;
    server_name your-domain.com;  # 修改为你的域名或 IP

    client_max_body_size 50M;     # 允许上传的最大文件大小

    # 前端页面路由
    location / {
        root /var/www/hotel-sim/dist;
        index index.html;
        try_files $uri $uri/ /index.html;  # Vue Router history 模式支持
    }

    # API 请求反向代理
    location /api/ {
        proxy_pass http://127.0.0.1:8000;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_connect_timeout 300s;
        proxy_read_timeout 300s;
        proxy_send_timeout 300s;
    }

    # 静态文件缓存
    location /static/ {
        alias /var/www/hotel-sim/backend/staticfiles/;
        expires 30d;
        add_header Cache-Control "public, immutable";
    }

    # 媒体文件缓存
    location /media/ {
        alias /var/www/hotel-sim/backend/media/;
        expires 30d;
        add_header Cache-Control "public, immutable";
    }
}
```

### 7.4 Systemd 服务配置

#### `deploy/systemd/hotel-sim.service`

```ini
[Unit]
Description=Hotel Simulation Platform
After=network.target

[Service]
Type=simple
User=www-data
Group=www-data
WorkingDirectory=/var/www/hotel-sim/backend
Environment="DJANGO_SETTINGS_MODULE=hotel_sim.settings_prod"
Environment="PATH=/var/www/hotel-sim/backend/venv/bin"
ExecStart=/var/www/hotel-sim/backend/venv/bin/gunicorn hotel_sim.wsgi:application --bind 127.0.0.1:8000 --workers 3 --timeout 120
Restart=on-failure
RestartSec=10

[Install]
WantedBy=multi-user.target
```

---

## 8. 日常维护命令

### 服务管理

```bash
# 查看服务状态
sudo systemctl status hotel-sim

# 启动服务
sudo systemctl start hotel-sim

# 停止服务
sudo systemctl stop hotel-sim

# 重启服务
sudo systemctl restart hotel-sim

# 查看服务日志（实时）
sudo journalctl -u hotel-sim -f

# 查看最近 100 行日志
sudo journalctl -u hotel-sim -n 100

# 查看 Nginx 错误日志
sudo tail -f /var/log/nginx/error.log

# 查看 Nginx 访问日志
sudo tail -f /var/log/nginx/access.log

# 查看 Django 日志
sudo tail -f /var/www/hotel-sim/backend/logs/django.log
```

### 代码更新部署

```bash
cd /var/www/hotel-sim

# 拉取最新代码
git pull origin main

# 更新后端
cd backend
source venv/bin/activate
pip install -r requirements.txt
python manage.py migrate --settings=hotel_sim.settings_prod
python manage.py collectstatic --noinput --settings=hotel_sim.settings_prod

# 更新前端
cd ../frontend
npm install
npm run build

# 重启服务
sudo systemctl restart hotel-sim
sudo systemctl restart nginx
```

### 数据库操作

```bash
cd /var/www/hotel-sim/backend
source venv/bin/activate

# 创建数据库迁移
python manage.py makemigrations --settings=hotel_sim.settings_prod

# 执行迁移
python manage.py migrate --settings=hotel_sim.settings_prod

# 创建超级用户
python manage.py createsuperuser --settings=hotel_sim.settings_prod

# 修改用户密码
python manage.py changepassword username --settings=hotel_sim.settings_prod

# 数据库备份
cp db.sqlite3 backups/db_$(date +%Y%m%d_%H%M%S).sqlite3

# 数据库恢复
cp backups/db_backup.sqlite3 db.sqlite3
```

### 清理操作

```bash
# 清理过期的 Python 缓存
cd /var/www/hotel-sim/backend
find . -type d -name "__pycache__" -exec rm -rf {} +

# 清理前端旧的构建产物
cd /var/www/hotel-sim/frontend
rm -rf node_modules/.cache
rm -rf dist

# 清理日志（保留最近 7 天）
cd /var/www/hotel-sim/backend/logs
find . -name "*.log" -mtime +7 -delete
```

---

## 9. 常见问题排查

### 问题 1: 502 Bad Gateway

**原因**: 后端服务未启动或异常退出

**排查步骤**:
```bash
# 检查后端服务状态
sudo systemctl status hotel-sim

# 查看后端日志
sudo journalctl -u hotel-sim -n 50

# 检查端口是否监听
netstat -tlnp | grep 8000

# 手动测试后端
curl http://127.0.0.1:8000/api/
```

**解决方法**:
```bash
# 重启服务
sudo systemctl restart hotel-sim

# 如果服务启动失败，检查虚拟环境和依赖
cd /var/www/hotel-sim/backend
source venv/bin/activate
python manage.py check --settings=hotel_sim.settings_prod
```

---

### 问题 2: 404 Not Found

**原因**: Nginx 配置错误或文件不存在

**排查步骤**:
```bash
# 检查 Nginx 配置
sudo nginx -t

# 检查前端构建目录是否存在
ls -la /var/www/hotel-sim/frontend/dist/

# 检查 Nginx 错误日志
sudo tail -f /var/log/nginx/error.log
```

**解决方法**:
```bash
# 重新构建前端
cd /var/www/hotel-sim/frontend
npm run build

# 检查并重启 Nginx
sudo nginx -t
sudo systemctl restart nginx
```

---

### 问题 3: 静态文件加载失败

**原因**: 静态文件未收集或 Nginx 配置错误

**排查步骤**:
```bash
# 检查静态文件目录
ls -la /var/www/hotel-sim/backend/staticfiles/

# 检查 Nginx 配置中的静态文件路径
grep -A 3 "location /static/" /etc/nginx/sites-available/hotel-sim.conf
```

**解决方法**:
```bash
# 重新收集静态文件
cd /var/www/hotel-sim/backend
source venv/bin/activate
python manage.py collectstatic --noinput --settings=hotel_sim.settings_prod

# 设置正确的权限
sudo chown -R www-data:www-data /var/www/hotel-sim/backend/staticfiles
```

---

### 问题 4: 跨域请求被阻止

**原因**: CORS 配置错误

**排查步骤**:
```bash
# 检查后端 settings 中的 CORS 配置
grep -A 5 "CORS" /var/www/hotel-sim/backend/hotel_sim/settings_prod.py
```

**解决方法**:
- 确保 `CORS_ALLOW_ALL_ORIGINS = True`
- 或配置 `CORS_ALLOWED_ORIGINS` 指定允许的域名

---

### 问题 5: 数据库锁错误

**原因**: SQLite 并发写入限制

**排查步骤**:
```bash
# 检查是否有多个进程访问数据库
lsof /var/www/hotel-sim/backend/db.sqlite3
```

**解决方法**:
```bash
# 停止所有访问数据库的进程
sudo systemctl stop hotel-sim

# 等待几秒后重新启动
sleep 5
sudo systemctl start hotel-sim

# 如果问题频繁出现，考虑升级到 MySQL 或 PostgreSQL
```

---

### 问题 6: 上传文件失败

**原因**: 文件大小限制或目录权限问题

**排查步骤**:
```bash
# 检查 Nginx 文件大小限制
grep "client_max_body_size" /etc/nginx/sites-available/hotel-sim.conf

# 检查媒体目录权限
ls -la /var/www/hotel-sim/backend/media/
```

**解决方法**:
```bash
# 调整 Nginx 文件大小限制（已配置为 50M）
sudo nano /etc/nginx/sites-available/hotel-sim.conf
# 修改 client_max_body_size 50M;

# 修复目录权限
sudo chown -R www-data:www-data /var/www/hotel-sim/backend/media
sudo chmod -R 755 /var/www/hotel-sim/backend/media
```

---

### 问题 7: 内存不足

**原因**: 服务器内存不够，导致服务被杀死

**排查步骤**:
```bash
# 查看内存使用情况
free -h

# 查看进程内存占用
top

# 查看系统日志
sudo dmesg | grep -i oom
```

**解决方法**:
1. 增加服务器内存
2. 减少 Gunicorn worker 数量
3. 启用交换分区（临时方案）

---

### 问题 8: 前端页面空白

**原因**: 前端构建失败或路由配置错误

**排查步骤**:
```bash
# 打开浏览器开发者工具，查看 Console 错误

# 检查前端构建是否成功
ls -la /var/www/hotel-sim/frontend/dist/

# 重新构建并查看构建日志
cd /var/www/hotel-sim/frontend
npm run build
```

**解决方法**:
```bash
# 清理缓存并重新构建
cd /var/www/hotel-sim/frontend
rm -rf node_modules
rm -rf dist
npm install
npm run build
```

---

## 附录

### A. HTTPS 配置（可选）

使用 Let's Encrypt 免费证书：

```bash
# 安装 Certbot
sudo apt install -y certbot python3-certbot-nginx

# 获取并安装证书
sudo certbot --nginx -d your-domain.com

# 自动续期（已配置好）
sudo systemctl status certbot.timer
```

### B. 防火墙配置

```bash
# 启用 UFW 防火墙
sudo ufw enable

# 允许必要端口
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
sudo ufw allow 22/tcp

# 查看状态
sudo ufw status
```

### C. 性能优化建议

1. **启用 Gzip 压缩**（在 Nginx 配置中添加）
2. **配置 CDN** 加速静态资源
3. **升级数据库** 到 MySQL/PostgreSQL（用户量 > 100 时）
4. **添加缓存** 使用 Redis 缓存热点数据
5. **负载均衡** 流量大时使用多台服务器

---

**文档版本**: v1.0
**最后更新**: 2024年
**维护者**: 开发团队
