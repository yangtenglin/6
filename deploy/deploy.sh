#!/bin/bash

set -e

PROJECT_DIR="/var/www/hotel-sim"
BACKEND_DIR="$PROJECT_DIR/backend"
FRONTEND_DIR="$PROJECT_DIR/frontend"
GIT_REPO="your-git-repo-url"

echo "=========================================="
echo "开始部署酒店模拟经营教学平台"
echo "=========================================="

if [ ! -d "$PROJECT_DIR" ]; then
    echo "创建项目目录..."
    sudo mkdir -p $PROJECT_DIR
    sudo chown -R $USER:$USER $PROJECT_DIR
fi

echo "更新代码..."
cd $PROJECT_DIR
if [ -d ".git" ]; then
    git pull origin main
else
    git clone $GIT_REPO .
fi

echo "部署后端..."
cd $BACKEND_DIR

if [ ! -d "venv" ]; then
    echo "创建 Python 虚拟环境..."
    python3 -m venv venv
fi

source venv/bin/activate

echo "安装 Python 依赖..."
pip install --upgrade pip
pip install -r requirements.txt
pip install gunicorn

echo "创建必要目录..."
mkdir -p staticfiles media logs run

echo "设置环境变量..."
if [ ! -f ".env" ]; then
    cp .env.example .env
    echo "请编辑 .env 文件配置环境变量"
fi

echo "数据库迁移..."
python manage.py migrate --settings=hotel_sim.settings_prod

echo "收集静态文件..."
python manage.py collectstatic --noinput --settings=hotel_sim.settings_prod

echo "初始化数据（可选）..."
read -p "是否初始化示例数据？(y/n): " init_data
if [ "$init_data" = "y" ]; then
    python manage.py shell < init_data.py --settings=hotel_sim.settings_prod || echo "数据初始化脚本不存在或执行失败"
fi

echo "设置目录权限..."
sudo chown -R www-data:www-data $BACKEND_DIR
sudo chmod -R 755 $BACKEND_DIR

echo "部署前端..."
cd $FRONTEND_DIR

echo "安装 Node.js 依赖..."
npm install

echo "构建生产版本..."
npm run build

echo "设置前端目录权限..."
sudo chown -R www-data:www-data $FRONTEND_DIR/dist

echo "配置 Nginx..."
sudo cp $PROJECT_DIR/deploy/nginx/hotel-sim.conf /etc/nginx/sites-available/
sudo ln -sf /etc/nginx/sites-available/hotel-sim.conf /etc/nginx/sites-enabled/

echo "测试 Nginx 配置..."
sudo nginx -t

echo "配置 Systemd 服务..."
sudo cp $PROJECT_DIR/deploy/systemd/hotel-sim.service /etc/systemd/system/

echo "重启服务..."
sudo systemctl daemon-reload
sudo systemctl restart hotel-sim
sudo systemctl enable hotel-sim
sudo systemctl restart nginx

echo "=========================================="
echo "部署完成！"
echo "=========================================="
echo "服务状态: sudo systemctl status hotel-sim"
echo "查看日志: sudo journalctl -u hotel-sim -f"
echo "访问地址: http://your-domain.com"
echo "=========================================="
