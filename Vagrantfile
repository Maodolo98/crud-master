# -*- mode: ruby -*-
# vi: set ft=ruby :

# Charger les variables d'environnement depuis .env
def load_env_vars
  env_vars = {}
  if File.exist?('.env')
    File.readlines('.env').each do |line|
      line = line.strip
      next if line.empty? || line.start_with?('#')
      key, value = line.split('=', 2)
      env_vars[key] = value
    end
  end
  env_vars
end

# Charger les variables
env_vars = load_env_vars

Vagrant.configure("2") do |config|
  # Configuration de base pour toutes les VMs
  config.vm.box = "ubuntu/jammy64"  # Ubuntu 22.04 LTS
  config.vm.box_check_update = false
  config.vm.boot_timeout = 600  # Augmenter le timeout à 10 minutes
  
  # Configuration SSH plus permissive
  config.ssh.insert_key = false
  config.ssh.forward_agent = true
  config.vm.provision "shell", inline: "echo 'SSH configuration OK'"
  
  # Configuration du provider VirtualBox
  config.vm.provider "virtualbox" do |vb|
    vb.memory = "1024"
    vb.cpus = 1
    vb.linked_clone = true
  end

  # VM 1: Gateway
  config.vm.define "gateway-vm" do |gateway|
    gateway.vm.hostname = "gateway-vm"
    gateway.vm.network "private_network", ip: env_vars['GATEWAY_IP'] || "192.168.56.10"
    
    gateway.vm.provider "virtualbox" do |vb|
      vb.name = "CRUD-Gateway-VM"
      vb.memory = "512"
    end
    
    # Synchronisation des fichiers
    gateway.vm.synced_folder "./srcs/api-gateway", "/home/vagrant/api-gateway"
    
    # Provisioning
    gateway.vm.provision "shell", path: "scripts/setup_gateway.sh", env: {
      "GATEWAY_PORT" => env_vars['GATEWAY_PORT'],
      "INVENTORY_IP" => env_vars['INVENTORY_IP'],
      "INVENTORY_PORT" => env_vars['INVENTORY_PORT'],
      "BILLING_IP" => env_vars['BILLING_IP'],
      "RABBITMQ_HOST" => env_vars['BILLING_IP'], # RabbitMQ est sur la VM billing
      "RABBITMQ_PORT" => env_vars['RABBITMQ_PORT'],
      "RABBITMQ_USER" => env_vars['RABBITMQ_USER'],
      "RABBITMQ_PASSWORD" => env_vars['RABBITMQ_PASSWORD'],
      "RABBITMQ_QUEUE" => env_vars['RABBITMQ_QUEUE'],
      "NODE_ENV" => env_vars['NODE_ENV']
    }
  end

  # VM 2: Inventory
  config.vm.define "inventory-vm" do |inventory|
    inventory.vm.hostname = "inventory-vm"
    inventory.vm.network "private_network", ip: env_vars['INVENTORY_IP'] || "192.168.56.11"
    
    inventory.vm.provider "virtualbox" do |vb|
      vb.name = "CRUD-Inventory-VM"
      vb.memory = "1024"
    end
    
    # Synchronisation des fichiers
    inventory.vm.synced_folder "./srcs/inventory-app", "/home/vagrant/inventory-app"
    
    # Provisioning
    inventory.vm.provision "shell", path: "scripts/setup_inventory.sh", env: {
      "INVENTORY_PORT" => env_vars['INVENTORY_PORT'],
      "INVENTORY_DB_HOST" => env_vars['INVENTORY_DB_HOST'],
      "INVENTORY_DB_PORT" => env_vars['INVENTORY_DB_PORT'],
      "INVENTORY_DB_NAME" => env_vars['INVENTORY_DB_NAME'],
      "INVENTORY_DB_USER" => env_vars['INVENTORY_DB_USER'],
      "INVENTORY_DB_PASSWORD" => env_vars['INVENTORY_DB_PASSWORD'],
      "NODE_ENV" => env_vars['NODE_ENV']
    }
  end

  # VM 3: Billing
  config.vm.define "billing-vm" do |billing|
    billing.vm.hostname = "billing-vm"
    billing.vm.network "private_network", ip: env_vars['BILLING_IP'] || "192.168.56.12"
    
    billing.vm.provider "virtualbox" do |vb|
      vb.name = "CRUD-Billing-VM"
      vb.memory = "1024"
    end
    
    # Synchronisation des fichiers
    billing.vm.synced_folder "./srcs/billing-app", "/home/vagrant/billing-app"
    
    # Provisioning
    billing.vm.provision "shell", path: "scripts/setup_billing.sh", env: {
      "BILLING_PORT" => env_vars['BILLING_PORT'],
      "BILLING_DB_HOST" => env_vars['BILLING_DB_HOST'],
      "BILLING_DB_PORT" => env_vars['BILLING_DB_PORT'],
      "BILLING_DB_NAME" => env_vars['BILLING_DB_NAME'],
      "BILLING_DB_USER" => env_vars['BILLING_DB_USER'],
      "BILLING_DB_PASSWORD" => env_vars['BILLING_DB_PASSWORD'],
      "RABBITMQ_HOST" => env_vars['RABBITMQ_HOST'],
      "RABBITMQ_PORT" => env_vars['RABBITMQ_PORT'],
      "RABBITMQ_USER" => env_vars['RABBITMQ_USER'],
      "RABBITMQ_PASSWORD" => env_vars['RABBITMQ_PASSWORD'],
      "RABBITMQ_QUEUE" => env_vars['RABBITMQ_QUEUE'],
      "NODE_ENV" => env_vars['NODE_ENV']
    }
  end
end