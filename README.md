README.md
markdown# CRUD Master - Architecture Microservices

## 📋 Description

CRUD Master est une plateforme de streaming de films basée sur une architecture microservices. Le projet comprend un API Gateway qui route les requêtes vers deux services distincts :
- **Inventory API** : Gestion des films (CRUD via HTTP)
- **Billing API** : Traitement des commandes (via RabbitMQ)

## 🏗️ Architecture
Client → API Gateway → {
HTTP → Inventory API → PostgreSQL (movies)
RabbitMQ → Billing API → PostgreSQL (orders)
}

## 🛠️ Stack Technique

- **Backend** : Node.js, Express.js
- **Base de données** : PostgreSQL
- **ORM** : Sequelize
- **Message Broker** : RabbitMQ
- **Virtualisation** : Vagrant + VirtualBox
- **Process Manager** : PM2
- **Tests** : Postman

## 📦 Prérequis

Avant de commencer, assurez-vous d'avoir installé :

- [VirtualBox](https://www.virtualbox.org/) (6.1+)
- [Vagrant](https://www.vagrantup.com/) (2.2+)
- [Postman](https://www.postman.com/) pour les tests
- Git pour cloner le projet

## 🚀 Installation et Démarrage

### 1. Cloner le projet
```bash
git clone <repository-url>
cd crud-master
2. Configuration
Le fichier .env contient toutes les variables d'environnement nécessaires. Vérifiez les valeurs par défaut ou modifiez-les selon vos besoins.
3. Démarrage des VMs
bash# Démarrer toutes les VMs
vagrant up

# Vérifier le statut
vagrant status

# Les VMs seront disponibles sur :
# - Gateway: http://192.168.56.10:3000
# - Inventory: http://192.168.56.11:8080
# - Billing: http://192.168.56.12:8081
4. Accès aux VMs
bash# Accéder à une VM spécifique
vagrant ssh gateway-vm
vagrant ssh inventory-vm
vagrant ssh billing-vm
🧪 Tests
Utiliser Postman

Importer la collection : postman/CRUD_Master_Collection.json
Les variables d'environnement sont préconfigurées
Exécuter les tests dans l'ordre :

Health Checks
Movies API
Billing API



Tests manuels avec cURL
API Movies
bash# Créer un film
curl -X POST http://192.168.56.10:3000/api/movies \
  -H "Content-Type: application/json" \
  -d '{"title": "Test Movie", "description": "Test Description"}'

# Récupérer tous les films
curl http://192.168.56.10:3000/api/movies

# Rechercher par titre
curl http://192.168.56.10:3000/api/movies?title=Test
API Billing
bash# Créer une commande
curl -X POST http://192.168.56.10:3000/api/billing \
  -H "Content-Type: application/json" \
  -d '{"user_id": "123", "number_of_items": "5", "total_amount": "100"}'
🔧 Gestion des Services
PM2 (Process Manager)
bash# Dans chaque VM, gérer les applications avec PM2
sudo pm2 list                    # Lister les apps
sudo pm2 stop inventory_app      # Arrêter une app
sudo pm2 start inventory_app     # Démarrer une app
sudo pm2 restart inventory_app   # Redémarrer une app
sudo pm2 logs inventory_app      # Voir les logs
PostgreSQL
bash# Accéder aux bases de données
vagrant ssh inventory-vm
sudo -i -u postgres
psql

# Commands utiles
\l                    # Lister les bases
\c movies             # Se connecter à movies
\dt                   # Lister les tables
TABLE movies;         # Voir le contenu
SELECT * FROM movies; # Requête SQL
RabbitMQ
bash# Interface web management
http://192.168.56.12:15672
# Utilisateur : admin
# Mot de passe : admin123

# Commandes CLI
vagrant ssh billing-vm
sudo rabbitmqctl list_queues
sudo rabbitmqctl list_connections
🧪 Test de Résilience
Pour tester la résilience du système de messaging :

Arrêter l'API Billing :
bashvagrant ssh billing-vm
sudo pm2 stop billing_app

Envoyer des commandes via l'API Gateway (elles seront mises en queue)
Redémarrer l'API Billing :
bashsudo pm2 start billing_app

Vérifier que les commandes en attente ont été traitées

📊 Endpoints API
Inventory API (via Gateway)

GET /api/movies - Lister tous les films
GET /api/movies?title=<search> - Rechercher par titre
POST /api/movies - Créer un film
GET /api/movies/:id - Récupérer un film
PUT /api/movies/:id - Modifier un film
DELETE /api/movies/:id - Supprimer un film
DELETE /api/movies - Supprimer tous les films

Billing API (via Gateway)

POST /api/billing - Créer une commande (envoyée via RabbitMQ)

Health Checks

GET /health - Status du Gateway

🗂️ Structure du Projet
crud-master/
├── README.md                    # Ce fichier
├── .env                         # Variables d'environnement
├── Vagrantfile                  # Configuration Vagrant
├── scripts/                     # Scripts d'installation
├── srcs/                        # Code source
│   ├── api-gateway/            # API Gateway
│   ├── inventory-app/          # API Inventory
│   └── billing-app/            # API Billing
├── postman/                     # Collection Postman
└── docs/                        # Documentation OpenAPI
🔍 Dépannage
Problèmes courants
VMs ne démarrent pas :

Vérifier que VirtualBox est installé et fonctionnel
Vérifier que la virtualisation est activée dans le BIOS
Essayer vagrant reload

Ports occupés :

Modifier les ports dans .env
Redémarrer avec vagrant reload

Base de données inaccessible :

Vérifier les logs : vagrant ssh <vm> && sudo pm2 logs
Redémarrer PostgreSQL : sudo systemctl restart postgresql

RabbitMQ ne fonctionne pas :

Vérifier le service : sudo systemctl status rabbitmq-server
Redémarrer : sudo systemctl restart rabbitmq-server

Logs utiles
bash# Logs des applications
sudo pm2 logs

# Logs système
sudo journalctl -u postgresql
sudo journalctl -u rabbitmq-server

# Logs Vagrant
vagrant global-status
📖 Documentation

Documentation OpenAPI
Collection Postman

🏁 Nettoyage
Pour arrêter et supprimer toutes les VMs :
bashvagrant halt      # Arrêter les VMs
vagrant destroy   # Supprimer les VMs
👥 Choix de Design
Architecture

Microservices : Séparation des responsabilités (inventory vs billing)
API Gateway : Point d'entrée unique pour le client
Message Queuing : Résilience et découplage pour la facturation
VMs séparées : Isolation complète des services

Technologies

Express.js : Framework web léger et performant
Sequelize : ORM mature avec support PostgreSQL
RabbitMQ : Message broker fiable avec persistance
PM2 : Gestion des processus et monitoring

Sécurité

Credentials centralisés dans .env
Isolation réseau via IPs privées
Validation des données d'entrée

Cette architecture permet une scalabilité horizontale et une maintenance facilitée de chaque service indépendamment.
