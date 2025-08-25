#!/bin/bash

# Script de configuration pour Inventory VM
echo "🚀 Configuration de l'Inventory VM en cours..."

# Mise à jour du système
echo "📦 Mise à jour des paquets..."
apt-get update -y
apt-get upgrade -y

# Installation de Node.js 18.x
echo "📦 Installation de Node.js..."
curl -fsSL https://deb.nodesource.com/setup_18.x | sudo -E bash -
apt-get install -y nodejs

# Installation de PostgreSQL
echo "📦 Installation de PostgreSQL..."
apt-get install -y postgresql postgresql-contrib

# Installation de PM2
echo "📦 Installation de PM2..."
npm install -g pm2

# Vérification des versions
echo "✅ Versions installées:"
node --version
npm --version
pm2 --version
psql --version

# Configuration de PostgreSQL
echo "🗄️  Configuration de PostgreSQL..."
systemctl start postgresql
systemctl enable postgresql

# Configuration de l'utilisateur PostgreSQL
sudo -u postgres psql << EOF
CREATE USER ${INVENTORY_DB_USER} WITH PASSWORD '${INVENTORY_DB_PASSWORD}';
CREATE DATABASE ${INVENTORY_DB_NAME} OWNER ${INVENTORY_DB_USER};
GRANT ALL PRIVILEGES ON DATABASE ${INVENTORY_DB_NAME} TO ${INVENTORY_DB_USER};
\q
EOF

# Configuration de pg_hba.conf pour autoriser les connexions locales
echo "⚙️  Configuration des accès PostgreSQL..."
sudo -u postgres sed -i "s/#listen_addresses = 'localhost'/listen_addresses = '*'/" /etc/postgresql/12/main/postgresql.conf
sudo -u postgres echo "host ${INVENTORY_DB_NAME} ${INVENTORY_DB_USER} 127.0.0.1/32 md5" >> /etc/postgresql/12/main/pg_hba.conf

# Redémarrer PostgreSQL
systemctl restart postgresql

# Test de connexion à la base
echo "🔍 Test de connexion à la base de données..."
export PGPASSWORD=${INVENTORY_DB_PASSWORD}
psql -h localhost -U ${INVENTORY_DB_USER} -d ${INVENTORY_DB_NAME} -c "SELECT version();"

# Configuration des variables d'environnement
echo "⚙️  Configuration des variables d'environnement..."
cat > /home/vagrant/.env << EOF
INVENTORY_PORT=${INVENTORY_PORT}
INVENTORY_DB_HOST=${INVENTORY_DB_HOST}
INVENTORY_DB_PORT=${INVENTORY_DB_PORT}
INVENTORY_DB_NAME=${INVENTORY_DB_NAME}
INVENTORY_DB_USER=${INVENTORY_DB_USER}
INVENTORY_DB_PASSWORD=${INVENTORY_DB_PASSWORD}
NODE_ENV=${NODE_ENV}
EOF

# Copier le fichier .env dans le répertoire de l'application
cp /home/vagrant/.env /home/vagrant/inventory-app/

# Changer le propriétaire des fichiers
chown -R vagrant:vagrant /home/vagrant/inventory-app
chown vagrant:vagrant /home/vagrant/.env

# Installation des dépendances Node.js
echo "📦 Installation des dépendances de l'API Inventory..."
cd /home/vagrant/inventory-app
sudo -u vagrant npm install

# Configuration de PM2 pour l'utilisateur vagrant
echo "⚙️  Configuration de PM2..."
sudo -u vagrant pm2 startup
env PATH=$PATH:/usr/bin pm2 startup systemd -u vagrant --hp /home/vagrant

# Créer le fichier de configuration PM2
cat > /home/vagrant/inventory-app/ecosystem.config.js << EOF
module.exports = {
  apps: [{
    name: 'inventory_app',
    script: './server.js',
    instances: 1,
    autorestart: true,
    watch: false,
    max_memory_restart: '512M',
    env: {
      NODE_ENV: 'production',
      PORT: ${INVENTORY_PORT}
    }
  }]
}
EOF

chown vagrant:vagrant /home/vagrant/inventory-app/ecosystem.config.js

# Démarrer l'application avec PM2
echo "🚀 Démarrage de l'API Inventory..."
cd /home/vagrant/inventory-app
sudo -u vagrant pm2 start ecosystem.config.js
sudo -u vagrant pm2 save

# Vérifier le statut
echo "📊 Statut des applications:"
sudo -u vagrant pm2 list

# Configuration du firewall
echo "🔒 Configuration du firewall..."
ufw allow ${INVENTORY_PORT}
ufw allow 5432
ufw --force enable

echo "✅ Configuration de l'Inventory VM terminée!"
echo "🎬 API Inventory disponible sur: http://localhost:${INVENTORY_PORT}"
echo "🗄️  Base de données PostgreSQL configurée: ${INVENTORY_DB_NAME}"