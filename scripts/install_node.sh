#!/bin/bash

# Mise à jour du système
sudo apt-get update
sudo apt-get upgrade -y

# Installation de Node.js 16.x
curl -fsSL https://deb.nodesource.com/setup_16.x | sudo -E bash -
sudo apt-get install -y nodejs

# Installation des outils de build
sudo apt-get install -y build-essential

# Vérification de l'installation
echo "Node.js version: $(node --version)"
echo "NPM version: $(npm --version)"

# Installation de PM2 globalement
sudo npm install -g pm2

echo "Node.js et PM2 installés avec succès!"