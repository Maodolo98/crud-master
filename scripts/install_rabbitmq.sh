#!/bin/bash

# Installation d'Erlang (requis pour RabbitMQ)
sudo apt-get update
sudo apt-get install -y erlang-nox

# Installation de RabbitMQ
sudo apt-get install -y rabbitmq-server

# Démarrage du service
sudo systemctl start rabbitmq-server
sudo systemctl enable rabbitmq-server

# Activation du management plugin
sudo rabbitmq-plugins enable rabbitmq_management

# Création d'un utilisateur admin
sudo rabbitmqctl add_user admin admin123
sudo rabbitmqctl set_user_tags admin administrator
sudo rabbitmqctl set_permissions -p / admin ".*" ".*" ".*"

# Configuration du firewall si nécessaire
sudo ufw allow 5672
sudo ufw allow 15672

echo "RabbitMQ installé et configuré!"
echo "Management UI disponible sur http://localhost:15672"
echo "Utilisateur: admin, Mot de passe: admin123"