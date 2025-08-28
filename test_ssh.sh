#!/bin/bash

# Script de test SSH pour les VMs CRUD Master

RED='\033[0;31m'
GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m'

print_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

print_info() {
    echo -e "${BLUE}ℹ️  $1${NC}"
}

# Test SSH vers chaque VM
test_ssh() {
    local vm_name="$1"
    local vm_ip="$2"
    
    print_info "Test SSH vers $vm_name ($vm_ip)..."
    
    # Test de connexion SSH simple
    if vagrant ssh "$vm_name" -c 'echo "SSH OK"' &>/dev/null; then
        print_success "SSH vers $vm_name fonctionne"
        return 0
    else
        print_error "SSH vers $vm_name échoue"
        return 1
    fi
}

# Test des services dans les VMs
test_services() {
    local vm_name="$1"
    
    print_info "Test des services dans $vm_name..."
    
    case $vm_name in
        "gateway-vm")
            if vagrant ssh "$vm_name" -c 'sudo pm2 list | grep api_gateway' &>/dev/null; then
                print_success "Service Gateway actif"
            else
                print_error "Service Gateway inactif"
            fi
            ;;
        "inventory-vm")
            if vagrant ssh "$vm_name" -c 'sudo pm2 list | grep inventory_app' &>/dev/null; then
                print_success "Service Inventory actif"
            else
                print_error "Service Inventory inactif"
            fi
            ;;
        "billing-vm")
            if vagrant ssh "$vm_name" -c 'sudo pm2 list | grep billing_app' &>/dev/null; then
                print_success "Service Billing actif"
            else
                print_error "Service Billing inactif"
            fi
            ;;
    esac
}

# Test de résilience PM2
test_pm2_resilience() {
    print_info "Test de résilience PM2 avec billing-vm..."
    
    # Arrêter le service
    if vagrant ssh billing-vm -c 'sudo pm2 stop billing_app' &>/dev/null; then
        print_success "Service billing arrêté avec succès"
        
        # Vérifier qu'il est arrêté
        if vagrant ssh billing-vm -c 'sudo pm2 list | grep stopped' &>/dev/null; then
            print_success "Service confirmé arrêté"
        fi
        
        # Redémarrer
        if vagrant ssh billing-vm -c 'sudo pm2 start billing_app' &>/dev/null; then
            print_success "Service billing redémarré avec succès"
        else
            print_error "Échec redémarrage service billing"
        fi
    else
        print_error "Impossible d'arrêter le service billing"
    fi
}

# Test complet
run_full_test() {
    print_info "Test SSH complet des VMs CRUD Master"
    echo
    
    # Vérifier le statut des VMs
    print_info "Statut des VMs:"
    vagrant status
    echo
    
    # Test SSH vers chaque VM
    vms=("gateway-vm:192.168.56.10" "inventory-vm:192.168.56.11" "billing-vm:192.168.56.12")
    
    for vm_info in "${vms[@]}"; do
        vm_name="${vm_info%:*}"
        vm_ip="${vm_info#*:}"
        
        if test_ssh "$vm_name" "$vm_ip"; then
            test_services "$vm_name"
        fi
        echo
    done
    
    # Test de résilience si SSH fonctionne
    if test_ssh "billing-vm" "192.168.56.12"; then
        test_pm2_resilience
    fi
    
    print_info "Test SSH terminé"
}

# Menu principal
case "${1:-full}" in
    "gateway")
        test_ssh "gateway-vm" "192.168.56.10"
        test_services "gateway-vm"
        ;;
    "inventory") 
        test_ssh "inventory-vm" "192.168.56.11"
        test_services "inventory-vm"
        ;;
    "billing")
        test_ssh "billing-vm" "192.168.56.12"
        test_services "billing-vm"
        ;;
    "resilience")
        test_pm2_resilience
        ;;
    "full")
        run_full_test
        ;;
    *)
        echo "Usage: $0 [gateway|inventory|billing|resilience|full]"
        exit 1
        ;;
esac