# CRUD Master - Architecture Microservices

🎬 **Plateforme de streaming de films avec architecture microservices**

Une infrastructure complète de microservices avec passerelle API, gestion d'inventaire des films, système de facturation et communication via RabbitMQ.

## 📋 Table des matières

- [Architecture] (#architecture)
- [Prérequis](#prérequis)
- [Installation rapide](#installation-rapide)
- [Structure du projet](#structure-du-projet)
- [APIs disponibles](#apis-disponibles)
- [Tests avec Postman](#tests-avec-postman)
- [Gestion des VMs](#gestion-des-vms)
- [Monitoring et debugging](#monitoring-et-debugging)
- [Architecture technique](#architecture-technique)

## 🏗️ Architecture

```
┌─────────────┐    HTTP     ┌──────────────┐    HTTP     ┌─────────────┐
│             │◄────────────┤              │◄────────────┤             │
│   Client    │             │ API Gateway  │             │ Inventory   │
│             │────────────►│              │────────────►│     API     │
└─────────────┘             └──────┬───────┘             └─────────────┘
                                   │                            │
                              RabbitMQ                   ┌─────────────┐
                                   │                     │ PostgreSQL  │
                                   ▼                     │  (movies)   │
                            ┌─────────────┐              └─────────────┘
                            │   Billing   │
                            │     API     │              ┌─────────────┐
                            └─────────────┘              │ PostgreSQL  │
                                                         │  (orders)   │
                                                         └─────────────┘
```

### Services déployés

- **Gateway-VM** (`192.168.56.10:3000`) - Passerelle API avec routage HTTP et RabbitMQ
- **Inventory-VM** (`192.168.56.11:8080`) - API CRUD pour les films + Base PostgreSQL
- **Billing-VM** (`192.168.56.12:8081`) - API de facturation + Base PostgreSQL + RabbitMQ

## 🛠️ Prérequis

### Logiciels requis
- **VirtualBox** >= 6.1 (ou VMWare)
- **Vagrant** >= 2.2
- **Node.js** >= 18.x (pour développement local)
- **Postman** (pour les tests)

### Installation des prérequis

**macOS:**
```bash
brew install virtualbox vagrant
```

**Ubuntu/Debian:**
```bash
sudo apt update
sudo apt install virtualbox vagrant
```

**Windows:**
- Télécharger VirtualBox: https://www.virtualbox.org/
- Télécharger Vagrant: https://www.vagrantup.com/

## 🚀 Installation rapide

### 1. Cloner le projet
```bash
git clone <repository-url>
cd crud-master
```

### 2. Installer les gems Ruby nécessaires (pour Vagrant)
```bash
gem install dotenv
```

### 3. Démarrer l'infrastructure complète
```bash
# Démarrer toutes les VMs (peut prendre 10-15 minutes)
vagrant up

# Vérifier le statut
vagrant status
```

### 4. Vérification rapide
```bash
# Tester la passerelle API
curl http://192.168.56.10:3000/health

# Tester l'API d'inventaire
curl http://192.168.56.11:8080/health

# Tester l'API de facturation
curl http://192.168.56.12:8081/health
```

## 📁 Structure du projet

```
crud-master/
├── README.md                    # Cette documentation
├── .env                         # Variables d'environnement
├── .gitignore                   # Fichiers ignorés par Git
├── Vagrantfile                  # Configuration des VMs
├── scripts/                     # Scripts d'installation
│   ├── setup_gateway.sh         # Configuration Gateway VM
│   ├── setup_inventory.sh       # Configuration Inventory VM
│   └── setup_billing.sh         # Configuration Billing VM
├── srcs/                        # Code source des applications
│   ├── api-gateway/             # Passerelle API
│   │   ├── package.json
│   │   ├── server.js
│   │   └── routes.js
│   ├── inventory-app/           # API d'inventaire
│   │   ├── package.json
│   │   ├── server.js
│   │   └── app/
│   │       ├── config/database.js
│   │       ├── models/movie.js
│   │       ├── controllers/movieController.js
│   │       └── routes/movieRoutes.js
│   └── billing-app/             # API de facturation
│       ├── package.json
│       ├── server.js
│       └── app/
│           ├── config/database.js
│           ├── models/order.js
│           └── controllers/orderController.js
└── docs/                        # Documentation API
    └── postman-collection.json  # Collection Postman
```

## 🌐 APIs disponibles

### API Gateway (Port 3000)

**Endpoints principaux:**
- `GET /health` - Health check de la gateway
- `GET /api/info` - Informations sur la gateway
- `ALL /api/movies/*` - Proxy vers l'API Inventory
- `POST /api/billing` - Envoi vers RabbitMQ pour facturation

### API Inventory (Port 8080)

**CRUD complet pour les films:**

| Méthode | Endpoint | Description |
|---------|----------|-------------|
| `GET` | `/api/movies` | Récupérer tous les films |
| `GET` | `/api/movies?title=keyword` | Rechercher par titre |
| `GET` | `/api/movies/:id` | Récupérer un film par ID |
| `POST` | `/api/movies` | Créer un nouveau film |
| `PUT` | `/api/movies/:id` | Mettre à jour un film |
| `DELETE` | `/api/movies/:id` | Supprimer un film |
| `DELETE` | `/api/movies` | Supprimer tous les films |

**Exemple de création de film:**
```json
POST /api/movies
Content-Type: application/json

{
  "title": "A new movie",
  "description": "Very short description"
}
```

### API Billing (Port 8081)

**Communication via RabbitMQ uniquement:**
- Reçoit les messages de la queue `billing_queue`
- Traite les commandes automatiquement
- `GET /api/orders` - Endpoint de debug pour voir les commandes

**Format des messages:**
```json
{
  "user_id": "3",
  "number_of_items": "5", 
  "total_amount": "180"
}
```

## 🧪 Tests avec Postman

### Collection Postman incluse
Une collection complète est disponible dans `docs/postman-collection.json`

### Tests manuels essentiels

**1. Test création de film:**
```bash
curl -X POST http://192.168.56.10:3000/api/movies \
  -H "Content-Type: application/json" \
  -d '{"title": "Inception", "description": "A mind-bending thriller"}'
```

**2. Test récupération des films:**
```bash
curl http://192.168.56.10:3000/api/movies
```

**3. Test facturation:**
```bash
curl -X POST http://192.168.56.10:3000/api/billing \
  -H "Content-Type: application/json" \
  -d '{"user_id": "42", "number_of_items": "3", "total_amount": "99.99"}'
```

**4. Vérification de la commande:**
```bash
# Se connecter à la VM billing
vagrant ssh billing-vm

# Vérifier en base de données
sudo -i -u postgres
psql
\c orders
TABLE orders;
```

## 🖥️ Gestion des VMs

### Commandes Vagrant essentielles

```bash
# Démarrer toutes les VMs
vagrant up

# Démarrer une VM spécifique
vagrant up gateway-vm

# Voir le statut
vagrant status

# Se connecter en SSH
vagrant ssh gateway-vm
vagrant ssh inventory-vm  
vagrant ssh billing-vm

# Arrêter les VMs
vagrant halt

# Redémarrer une VM
vagrant reload gateway-vm

# Supprimer les VMs
vagrant destroy
```

### Accès aux VMs

**SSH dans les VMs:**
```bash
# Gateway VM
vagrant ssh gateway-vm

# Inventory VM  
vagrant ssh inventory-vm

# Billing VM
vagrant ssh billing-vm
```

**IPs des VMs:**
- Gateway: `192.168.56.10`
- Inventory: `192.168.56.11`  
- Billing: `192.168.56.12`

## 📊 Monitoring et debugging

### Gestion des processus avec PM2

Dans chaque VM, les applications sont gérées par PM2:

```bash
# Voir les processus
sudo pm2 list

# Voir les logs
sudo pm2 logs

# Redémarrer une application
sudo pm2 restart api_gateway    # Gateway VM
sudo pm2 restart inventory_app  # Inventory VM
sudo pm2 restart billing_app    # Billing VM

# Arrêter/démarrer
sudo pm2 stop billing_app
sudo pm2 start billing_app
```

### Tests de résilience

**Test de résilience RabbitMQ:**
```bash
# 1. Arrêter l'API billing
vagrant ssh billing-vm
sudo pm2 stop billing_app

# 2. Envoyer des commandes (doivent réussir)
curl -X POST http://192.168.56.10:3000/api/billing \
  -H "Content-Type: application/json" \
  -d '{"user_id": "999", "number_of_items": "1", "total_amount": "50"}'

# 3. Redémarrer l'API billing
sudo pm2 start billing_app

# 4. Vérifier que la commande a été traitée
sudo -i -u postgres
psql -c "\c orders" -c "SELECT * FROM orders WHERE user_id = '999';"
```

### Accès aux bases de données

**Base Inventory (movies):**
```bash
vagrant ssh inventory-vm
sudo -i -u postgres
psql
\c movies
\dt  # Lister les tables
TABLE movies;  # Voir tous les films
```

**Base Billing (orders):**
```bash
vagrant ssh billing-vm
sudo -i -u postgres  
psql
\c orders
TABLE orders;  # Voir toutes les commandes
```

### RabbitMQ Management

Interface web disponible sur: `http://192.168.56.12:15672`
- Utilisateur: `rabbitmq_user`
- Mot de passe: `rabbitmq_pass`

## ⚙️ Architecture technique

### Choix technologiques

**Backend:**
- **Node.js + Express** - Framework web performant et léger
- **Sequelize** - ORM pour PostgreSQL avec migrations automatiques
- **PostgreSQL** - Base de données relationnelle robuste
- **RabbitMQ** - Message broker pour la communication asynchrone
- **PM2** - Gestionnaire de processus avec auto-restart

**Infrastructure:**
- **Vagrant + VirtualBox** - Virtualisation pour l'isolation des services
- **Ubuntu 20.04** - Distribution Linux stable et bien supportée

### Patterns implémentés

1. **API Gateway Pattern** - Point d'entrée unique avec routage
2. **Microservices Architecture** - Services découplés et indépendants  
3. **Database per Service** - Chaque service a sa propre base
4. **Asynchronous Messaging** - Communication via RabbitMQ
5. **Health Check Pattern** - Monitoring de l'état des services

### Sécurité

- Variables d'environnement pour les credentials
- Firewall UFW configuré sur chaque VM
- Isolation réseau via VirtualBox
- Validation des données d'entrée
- Gestion d'erreurs robuste

## 🔧 Dépannage

### Problèmes courants

**Les VMs ne démarrent pas:**
```bash
# Vérifier VirtualBox
VBoxManage --version

# Nettoyer et relancer
vagrant destroy -f
vagrant up
```

**Erreur de connexion base de données:**
```bash
# Dans la VM concernée
sudo systemctl status postgresql
sudo systemctl restart postgresql
```

**Problème RabbitMQ:**
```bash
# Dans billing-vm
sudo systemctl status rabbitmq-server
sudo rabbitmqctl status
```

**Application ne répond pas:**
```bash
# Vérifier PM2
sudo pm2 list
sudo pm2 logs

# Redémarrer
sudo pm2 restart all
```

## 📝 Variables d'environnement

Toutes les configurations sont centralisées dans le fichier `.env`:

```bash
# IPs des VMs
GATEWAY_IP=192.168.56.10
INVENTORY_IP=192.168.56.11  
BILLING_IP=192.168.56.12

# Ports des applications
GATEWAY_PORT=3000
INVENTORY_PORT=8080
BILLING_PORT=8081

# Bases de données PostgreSQL
INVENTORY_DB_NAME=movies
INVENTORY_DB_USER=inventory_user
INVENTORY_DB_PASSWORD=inventory_pass

BILLING_DB_NAME=orders
BILLING_DB_USER=billing_user
BILLING_DB_PASSWORD=billing_pass

# RabbitMQ
RABBITMQ_USER=rabbitmq_user
RABBITMQ_PASSWORD=rabbitmq_pass
RABBITMQ_QUEUE=billing_queue
```

---

## 🎯 Prochaines étapes

Ce projet peut être étendu avec:
- **Authentication/Authorization** (JWT tokens)
- **API Rate Limiting** 
- **Caching avec Redis**
- **Monitoring avec Prometheus/Grafana**
- **CI/CD avec GitHub Actions**
- **Containerisation avec Docker**
- **Orchestration avec Kubernetes**

---

**Auteur:** Student  
**Version:** 1.0.0  
**Licence:** MIT