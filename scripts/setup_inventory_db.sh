#!/bin/bash

# Installation de PostgreSQL
sudo apt-get update
sudo apt-get install -y postgresql postgresql-contrib

# Démarrage du service
sudo systemctl start postgresql
sudo systemctl enable postgresql

# Configuration de l'utilisateur et de la base de données
sudo -u postgres psql -c "CREATE USER postgres WITH PASSWORD 'password123';"
sudo -u postgres psql -c "ALTER USER postgres CREATEDB;"
sudo -u postgres psql -c "CREATE DATABASE movies OWNER postgres;"

# Configuration pour accepter les connexions
sudo sed -i "s/#listen_addresses = 'localhost'/listen_addresses = '*'/" /etc/postgresql/*/main/postgresql.conf
echo "host all all 0.0.0.0/0 md5" | sudo tee -a /etc/postgresql/*/main/pg_hba.conf

# Redémarrage du service
sudo systemctl restart postgresql

echo "Base de données inventory configurée!"