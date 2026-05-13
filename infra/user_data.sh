#!/bin/bash
set -ex

# -------------------------------------------------------
# 1. Cambiar puerto SSH a ${ssh_port}
# -------------------------------------------------------
echo "Port ${ssh_port}" >> /etc/ssh/sshd_config

if command -v semanage &> /dev/null; then
  semanage port -a -t ssh_port_t -p tcp ${ssh_port} 2>/dev/null || true
else
  yum install -y policycoreutils-python-utils
  semanage port -a -t ssh_port_t -p tcp ${ssh_port} 2>/dev/null || true
fi

systemctl restart sshd

# -------------------------------------------------------
# 2. Instalar Node.js 20 LTS
# -------------------------------------------------------
curl -fsSL https://rpm.nodesource.com/setup_20.x | bash -
yum install -y nodejs git

# -------------------------------------------------------
# 3. Instalar stress (para componente 5 - stress test)
# -------------------------------------------------------
yum install -y stress || true

# -------------------------------------------------------
# 4. Instalar PM2 globalmente
# -------------------------------------------------------
npm install -g pm2

# -------------------------------------------------------
# 5. Instalar Nginx como reverse proxy
# -------------------------------------------------------
yum install -y nginx

# Crear config de reverse proxy (sin tocar nginx.conf)
cat > /etc/nginx/conf.d/nexacloud.conf << 'NGINXEOF'
server {
    listen 80;
    server_name _;

    location / {
        proxy_pass http://localhost:3000;
        proxy_http_version 1.1;
        proxy_set_header Upgrade $http_upgrade;
        proxy_set_header Connection 'upgrade';
        proxy_set_header Host $host;
        proxy_cache_bypass $http_upgrade;
    }
}
NGINXEOF

# Deshabilitar el server block default comentando el bloque en nginx.conf
# En Amazon Linux 2023, el default está en nginx.conf directamente
cp /etc/nginx/nginx.conf /etc/nginx/nginx.conf.bak
python3 -c "
import re
with open('/etc/nginx/nginx.conf') as f:
    content = f.read()
# Comentar el server block dentro del http block
content = re.sub(r'(\s+server\s*\{.*?\n\s+\})', lambda m: ''.join('# ' + line + '\n' if line.strip() else '\n' for line in m.group(1).split('\n')), content, flags=re.DOTALL)
with open('/etc/nginx/nginx.conf', 'w') as f:
    f.write(content)
" 2>/dev/null || cp /etc/nginx/nginx.conf.bak /etc/nginx/nginx.conf

# Si el truco de python falla, simplemente agregamos listen en otro puerto al default
nginx -t 2>/dev/null || cp /etc/nginx/nginx.conf.bak /etc/nginx/nginx.conf

systemctl enable nginx
systemctl start nginx || systemctl restart nginx

# -------------------------------------------------------
# 6. Clonar el proyecto y configurar
# -------------------------------------------------------
mkdir -p /home/ec2-user/app
cd /home/ec2-user/app
git clone https://github.com/vincent-restrepo/servicios-nube-proyecto-2026.git .

# Variables de entorno
cat > .env << ENVEOF
COMPANY_NAME=${company_name}
STRESS_PATH="/usr/bin/stress"
ENVEOF

# Instalar dependencias y construir
npm install
npm run build

# Permisos (antes de PM2 para que ejecute como ec2-user)
chown -R ec2-user:ec2-user /home/ec2-user/app

# Arrancar con PM2 como ec2-user
su - ec2-user -c "cd /home/ec2-user/app && PORT=3000 pm2 start npm --name nexacloud -- start && pm2 save"
env PATH=\$PATH:/usr/bin pm2 startup systemd -u ec2-user --hp /home/ec2-user
