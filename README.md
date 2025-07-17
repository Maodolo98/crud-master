# CRUD Master - Structure du projet

## Étape 1 : Créer la structure des dossiers

```bash
mkdir crud-master
cd crud-master

# Structure principale
mkdir -p srcs/api-gateway/app
mkdir -p srcs/inventory-app/app
mkdir -p srcs/billing-app/app
mkdir -p scripts

# Fichiers principaux
touch README.md
touch .env
touch .gitignore
touch Vagrantfile
touch config.yaml
```

## Étape 2 : Créer les fichiers de base

### .gitignore
```
# Environnements virtuels Python
venv/
env/
__pycache__/
*.pyc
*.pyo
*.pyd

# Vagrant
.vagrant/

# Logs
*.log

# OS
.DS_Store
Thumbs.db

# IDE
.vscode/
.idea/
```

### .env (variables d'environnement)
```env
# Base de données
DB_HOST=localhost
DB_USER=postgres
DB_PASSWORD=password
DB_PORT=5432

# Inventory Database
INVENTORY_DB_NAME=movies_db
INVENTORY_DB_HOST=192.168.56.11
INVENTORY_DB_PORT=5432

# Billing Database  
BILLING_DB_NAME=billing_db
BILLING_DB_HOST=192.168.56.12
BILLING_DB_PORT=5432

# RabbitMQ
RABBITMQ_HOST=192.168.56.12
RABBITMQ_PORT=5672
RABBITMQ_USER=admin
RABBITMQ_PASSWORD=admin
RABBITMQ_QUEUE=billing_queue

# API Ports
API_GATEWAY_PORT=3000
INVENTORY_API_PORT=8080
BILLING_API_PORT=8081

# VM IPs
GATEWAY_VM_IP=192.168.56.10
INVENTORY_VM_IP=192.168.56.11
BILLING_VM_IP=192.168.56.12
```

## Étape 3 : Structure finale du projet

```
crud-master/
├── README.md
├── .env
├── .gitignore
├── Vagrantfile
├── config.yaml
├── scripts/
│   ├── setup-gateway.sh
│   ├── setup-inventory.sh
│   ├── setup-billing.sh
│   └── install-common.sh
├── srcs/
│   ├── api-gateway/
│   │   ├── app/
│   │   │   ├── __init__.py
│   │   │   ├── routes.py
│   │   │   └── config.py
│   │   ├── requirements.txt
│   │   └── server.py
│   ├── inventory-app/
│   │   ├── app/
│   │   │   ├── __init__.py
│   │   │   ├── models.py
│   │   │   ├── routes.py
│   │   │   └── config.py
│   │   ├── requirements.txt
│   │   └── server.py
│   └── billing-app/
│       ├── app/
│       │   ├── __init__.py
│       │   ├── models.py
│       │   ├── consumer.py
│       │   └── config.py
│       ├── requirements.txt
│       └── server.py
└── docs/
    └── api-documentation.yaml
```

## Prochaines étapes

1. ✅ Créer la structure de base
2. 🔄 Développer l'API d'inventaire
3. ⏳ Développer l'API de facturation
4. ⏳ Créer l'API Gateway
5. ⏳ Configurer les VMs avec Vagrant
6. ⏳ Créer les scripts d'installation
7. ⏳ Tester l'infrastructure complète
8. ⏳ Documenter l'API avec OpenAPI