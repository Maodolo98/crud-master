# -*- mode: ruby -*-
# vi: set ft=ruby :

# Configuration des variables d'environnement directement dans le Vagrantfile
ENV_CONFIG = {
  'GATEWAY_IP' => '192.168.56.10',
  'INVENTORY_IP' => '192.168.56.11',
  'BILLING_IP' => '192.168.56.12',
  'GATEWAY_PORT' => '3000',
  'INVENTORY_PORT' => '8080',
  'BILLING_PORT' => '8081',
  'DB_USER' => 'postgres',
  'DB_PASSWORD' => 'password123',
  'DB_NAME_INVENTORY' => 'movies',
  'DB_NAME_BILLING' => 'orders',
  'DB_PORT' => '5432',
  'RABBITMQ_HOST' => '192.168.56.12',
  'RABBITMQ_PORT' => '5672',
  'RABBITMQ_USER' => 'admin',
  'RABBITMQ_PASSWORD' => 'admin123',
  'RABBITMQ_QUEUE' => 'billing_queue'
}

Vagrant.configure("2") do |config|
  # Configuration générale
  config.vm.box = "ubuntu/focal64"
  config.vm.box_check_update = false
  config.vm.boot_timeout = 600  # 10 minutes timeout
  
  # Désactiver les symbolic links pour éviter les erreurs npm
  config.vm.synced_folder ".", "/vagrant", SharedFoldersEnableSymlinksCreate: false

  # Gateway VM
  config.vm.define "gateway-vm" do |gateway|
    gateway.vm.hostname = "gateway"
    gateway.vm.network "private_network", ip: ENV_CONFIG['GATEWAY_IP']
    gateway.vm.network "forwarded_port", guest: ENV_CONFIG['GATEWAY_PORT'].to_i, host: ENV_CONFIG['GATEWAY_PORT'].to_i
    
    gateway.vm.provider "virtualbox" do |vb|
      vb.name = "gateway-vm"
      vb.memory = "1024"
      vb.cpus = 1
      vb.customize ["modifyvm", :id, "--natdnshostresolver1", "on"]
      vb.customize ["modifyvm", :id, "--natdnsproxy1", "on"]
    end
    
    gateway.vm.provision "shell", path: "scripts/install_node.sh"
    gateway.vm.provision "shell", inline: <<-SHELL
      # Créer le fichier .env dans la VM
      cat > /vagrant/srcs/api-gateway/.env << EOF
GATEWAY_PORT=#{ENV_CONFIG['GATEWAY_PORT']}
INVENTORY_IP=#{ENV_CONFIG['INVENTORY_IP']}
INVENTORY_PORT=#{ENV_CONFIG['INVENTORY_PORT']}
BILLING_IP=#{ENV_CONFIG['BILLING_IP']}
BILLING_PORT=#{ENV_CONFIG['BILLING_PORT']}
RABBITMQ_HOST=#{ENV_CONFIG['RABBITMQ_HOST']}
RABBITMQ_PORT=#{ENV_CONFIG['RABBITMQ_PORT']}
RABBITMQ_USER=#{ENV_CONFIG['RABBITMQ_USER']}
RABBITMQ_PASSWORD=#{ENV_CONFIG['RABBITMQ_PASSWORD']}
RABBITMQ_QUEUE=#{ENV_CONFIG['RABBITMQ_QUEUE']}
EOF

      cd /vagrant/srcs/api-gateway
      # Installer sans symbolic links
      npm install --no-bin-links
      sudo npm install -g pm2
      pm2 start server.js --name gateway_app
      pm2 startup
      pm2 save
    SHELL
  end

  # Inventory VM
  config.vm.define "inventory-vm" do |inventory|
    inventory.vm.hostname = "inventory"
    inventory.vm.network "private_network", ip: ENV_CONFIG['INVENTORY_IP']
    inventory.vm.network "forwarded_port", guest: ENV_CONFIG['INVENTORY_PORT'].to_i, host: ENV_CONFIG['INVENTORY_PORT'].to_i
    
    inventory.vm.provider "virtualbox" do |vb|
      vb.name = "inventory-vm"
      vb.memory = "1536"  # Réduire la mémoire
      vb.cpus = 1         # Réduire les CPUs
      vb.customize ["modifyvm", :id, "--natdnshostresolver1", "on"]
      vb.customize ["modifyvm", :id, "--natdnsproxy1", "on"]
    end
    
    inventory.vm.provision "shell", path: "scripts/install_node.sh"
    inventory.vm.provision "shell", path: "scripts/setup_inventory_db.sh", env: ENV_CONFIG
    inventory.vm.provision "shell", inline: <<-SHELL
      # Créer le fichier .env dans la VM
      cat > /vagrant/srcs/inventory-app/.env << EOF
INVENTORY_PORT=#{ENV_CONFIG['INVENTORY_PORT']}
DB_HOST_INVENTORY=localhost
DB_PORT=#{ENV_CONFIG['DB_PORT']}
DB_USER=#{ENV_CONFIG['DB_USER']}
DB_PASSWORD=#{ENV_CONFIG['DB_PASSWORD']}
DB_NAME_INVENTORY=#{ENV_CONFIG['DB_NAME_INVENTORY']}
EOF

      cd /vagrant/srcs/inventory-app
      npm install --no-bin-links
      sudo npm install -g pm2
      pm2 start server.js --name inventory_app
      pm2 startup
      pm2 save
    SHELL
  end

  # Billing VM
  config.vm.define "billing-vm" do |billing|
    billing.vm.hostname = "billing"
    billing.vm.network "private_network", ip: ENV_CONFIG['BILLING_IP']
    billing.vm.network "forwarded_port", guest: ENV_CONFIG['BILLING_PORT'].to_i, host: ENV_CONFIG['BILLING_PORT'].to_i
    billing.vm.network "forwarded_port", guest: 15672, host: 15672  # RabbitMQ Management
    
    billing.vm.provider "virtualbox" do |vb|
      vb.name = "billing-vm"
      vb.memory = "1536"  # Réduire la mémoire
      vb.cpus = 1         # Réduire les CPUs
      vb.customize ["modifyvm", :id, "--natdnshostresolver1", "on"]
      vb.customize ["modifyvm", :id, "--natdnsproxy1", "on"]
    end
    
    billing.vm.provision "shell", path: "scripts/install_node.sh"
    billing.vm.provision "shell", path: "scripts/setup_billing_db.sh", env: ENV_CONFIG
    billing.vm.provision "shell", path: "scripts/install_rabbitmq.sh", env: ENV_CONFIG
    billing.vm.provision "shell", inline: <<-SHELL
      # Créer le fichier .env dans la VM
      cat > /vagrant/srcs/billing-app/.env << EOF
BILLING_PORT=#{ENV_CONFIG['BILLING_PORT']}
DB_HOST_BILLING=localhost
DB_PORT=#{ENV_CONFIG['DB_PORT']}
DB_USER=#{ENV_CONFIG['DB_USER']}
DB_PASSWORD=#{ENV_CONFIG['DB_PASSWORD']}
DB_NAME_BILLING=#{ENV_CONFIG['DB_NAME_BILLING']}
RABBITMQ_HOST=localhost
RABBITMQ_PORT=#{ENV_CONFIG['RABBITMQ_PORT']}
RABBITMQ_USER=#{ENV_CONFIG['RABBITMQ_USER']}
RABBITMQ_PASSWORD=#{ENV_CONFIG['RABBITMQ_PASSWORD']}
RABBITMQ_QUEUE=#{ENV_CONFIG['RABBITMQ_QUEUE']}
EOF

      cd /vagrant/srcs/billing-app
      npm install --no-bin-links
      sudo npm install -g pm2
      sleep 10  # Attendre que RabbitMQ soit prêt
      pm2 start server.js --name billing_app
      pm2 startup
      pm2 save
    SHELL
  end
end