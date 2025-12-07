#!/bin/bash

###############################################################################
# Script de déploiement principal - Laboratoire MPLS Complet
# Ce script automatise toutes les phases du laboratoire
###############################################################################

set -e  # Arrêter en cas d'erreur

# Couleurs pour l'affichage
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
PURPLE='\033[0;35m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# Variables globales
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
PROJECT_DIR="$(dirname "$SCRIPT_DIR")"
LAB_NAME="mpls-lab-phase1"

###############################################################################
# Fonctions utilitaires
###############################################################################

print_header() {
    echo -e "${BLUE}"
    echo "╔═══════════════════════════════════════════════════════════════════╗"
    echo "║                                                                   ║"
    echo "║        🌐 LABORATOIRE MPLS/MPLS-TE/SDN/NFV                       ║"
    echo "║           Script de Déploiement Principal                        ║"
    echo "║                                                                   ║"
    echo "╚═══════════════════════════════════════════════════════════════════╝"
    echo -e "${NC}"
}

print_step() {
    echo -e "\n${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"
    echo -e "${CYAN}🔹 $1${NC}"
    echo -e "${CYAN}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}\n"
}

print_success() {
    echo -e "${GREEN}✅ $1${NC}"
}

print_error() {
    echo -e "${RED}❌ $1${NC}"
}

print_warning() {
    echo -e "${YELLOW}⚠️  $1${NC}"
}

print_info() {
    echo -e "${PURPLE}ℹ️  $1${NC}"
}

check_command() {
    if command -v $1 &> /dev/null; then
        print_success "$1 est installé"
        return 0
    else
        print_error "$1 n'est pas installé"
        return 1
    fi
}

###############################################################################
# Vérifications préalables
###############################################################################

check_prerequisites() {
    print_step "Vérification des prérequis"
    
    local all_ok=true
    
    # Vérifier Docker
    if check_command docker; then
        docker_version=$(docker --version | grep -oP '\d+\.\d+\.\d+')
        print_info "Version Docker: $docker_version"
    else
        print_error "Docker n'est pas installé. Installez-le avec:"
        print_info "curl -fsSL https://get.docker.com | sh"
        all_ok=false
    fi
    
    # Vérifier ContainerLab
    if check_command containerlab; then
        clab_version=$(containerlab version | head -1)
        print_info "$clab_version"
    else
        print_error "ContainerLab n'est pas installé. Installez-le avec:"
        print_info "bash -c \"\$(curl -sL https://get.containerlab.dev)\""
        all_ok=false
    fi
    
    # Vérifier Python3
    if check_command python3; then
        python_version=$(python3 --version)
        print_info "$python_version"
    else
        print_warning "Python3 n'est pas installé (optionnel pour les tests)"
    fi
    
    # Vérifier les permissions sudo
    if sudo -n true 2>/dev/null; then
        print_success "Permissions sudo disponibles"
    else
        print_warning "Certaines opérations nécessiteront sudo"
    fi
    
    # Vérifier l'espace disque
    available_space=$(df -BG "$PROJECT_DIR" | awk 'NR==2 {print $4}' | sed 's/G//')
    if [ "$available_space" -gt 10 ]; then
        print_success "Espace disque suffisant: ${available_space}G disponibles"
    else
        print_warning "Espace disque faible: ${available_space}G disponibles (10G recommandés)"
    fi
    
    if [ "$all_ok" = false ]; then
        print_error "Certains prérequis manquent. Veuillez les installer avant de continuer."
        exit 1
    fi
    
    print_success "Tous les prérequis sont satisfaits!"
}

###############################################################################
# Préparation de l'environnement
###############################################################################

prepare_environment() {
    print_step "Préparation de l'environnement"
    
    # Créer la structure de répertoires
    print_info "Création de la structure de répertoires..."
    mkdir -p "$PROJECT_DIR"/{configs/{phase1-ospf,phase2-mpls,phase3-mpls-te,phase4-sdn,phase5-nfv},scripts,topologies,docs,captures}
    
    # Télécharger l'image FRR si nécessaire
    if docker images | grep -q "frrouting/frr"; then
        print_success "Image FRR déjà présente"
    else
        print_info "Téléchargement de l'image FRR..."
        docker pull frrouting/frr:latest
    fi
    
    # Télécharger Alpine pour les clients
    if docker images | grep -q "alpine.*latest"; then
        print_success "Image Alpine déjà présente"
    else
        print_info "Téléchargement de l'image Alpine..."
        docker pull alpine:latest
    fi
    
    print_success "Environnement préparé!"
}

###############################################################################
# Phase 1: OSPF
###############################################################################

deploy_phase1() {
    print_step "PHASE 1: Déploiement OSPF Multi-Area"
    
    # Générer les configurations
    print_info "Génération des configurations OSPF..."
    cd "$SCRIPT_DIR"
    if [ -f "generate-phase1-configs.sh" ]; then
        bash generate-phase1-configs.sh
    else
        print_warning "Script de génération OSPF non trouvé, configurations manuelles nécessaires"
    fi
    
    # Déployer la topologie
    print_info "Déploiement de la topologie ContainerLab..."
    cd "$PROJECT_DIR"
    
    if [ -f "topologies/topology-phase1-ospf.yml" ]; then
        sudo containerlab deploy -t topologies/topology-phase1-ospf.yml
        
        # Attendre le démarrage
        print_info "Attente du démarrage des services (30 secondes)..."
        sleep 30
        
        # Activer IP forwarding
        print_info "Configuration du routage IP..."
        for router in R1 R2 R3 R4 R5 R6 R7 R8; do
            docker exec clab-$LAB_NAME-$router sysctl -w net.ipv4.ip_forward=1 > /dev/null 2>&1 || true
        done
        
        # Installer les outils sur les clients
        print_info "Installation des outils sur les sites clients..."
        for site in Site-A Site-D Site-B Site-C; do
            docker exec clab-$LAB_NAME-$site apk add --no-cache iproute2 iputils tcpdump iperf3 mtr > /dev/null 2>&1 || true
        done
        
        # Attendre la convergence OSPF
        print_info "Attente de la convergence OSPF (60 secondes)..."
        sleep 60
        
        print_success "Phase 1 déployée avec succès!"
    else
        print_error "Fichier topology-phase1-ospf.yml non trouvé!"
        exit 1
    fi
}

verify_phase1() {
    print_step "Vérification OSPF"
    
    cd "$SCRIPT_DIR"
    if [ -f "verify-ospf.sh" ]; then
        bash verify-ospf.sh
    else
        print_warning "Script de vérification OSPF non trouvé"
        
        # Vérifications basiques manuelles
        print_info "Vérifications basiques:"
        echo ""
        
        print_info "Voisins OSPF sur R1:"
        docker exec clab-$LAB_NAME-R1 vtysh -c "show ip ospf neighbor" 2>/dev/null || true
        
        echo ""
        print_info "Test de connectivité Site-A → Site-D:"
        if docker exec clab-$LAB_NAME-Site-A ping -c 3 -W 2 192.168.4.10 > /dev/null 2>&1; then
            print_success "Connectivité OK"
        else
            print_error "Connectivité KO"
        fi
    fi
}

###############################################################################
# Phase 2: MPLS
###############################################################################

deploy_phase2() {
    print_step "PHASE 2: Migration vers MPLS"
    
    print_warning "Cette phase nécessite de redéployer le lab avec les nouvelles configurations"
    
    # Générer les configurations MPLS
    print_info "Génération des configurations MPLS..."
    cd "$SCRIPT_DIR"
    if [ -f "generate-phase2-configs.sh" ]; then
        bash generate-phase2-configs.sh
    else
        print_error "Script de génération MPLS non trouvé!"
        return 1
    fi
    
    # Demander confirmation pour redéployer
    echo ""
    read -p "Redéployer le lab avec les configurations MPLS? (y/N) " -n 1 -r
    echo ""
    
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        print_info "Destruction du lab actuel..."
        cd "$PROJECT_DIR"
        sudo containerlab destroy -t topologies/topology-phase1-ospf.yml || true
        
        sleep 5
        
        print_info "Redéploiement avec configurations MPLS..."
        sudo containerlab deploy -t topologies/topology-phase1-ospf.yml
        
        # Attendre le démarrage
        print_info "Attente du démarrage (30 secondes)..."
        sleep 30
        
        # Activer MPLS sur le kernel
        print_info "Activation de MPLS sur le kernel..."
        for router in R1 R2 R3 R4 R5 R6 R7 R8; do
            docker exec clab-$LAB_NAME-$router sysctl -w net.mpls.conf.lo.input=1 > /dev/null 2>&1 || true
            docker exec clab-$LAB_NAME-$router sysctl -w net.mpls.platform_labels=100000 > /dev/null 2>&1 || true
            
            # Activer MPLS sur toutes les interfaces ethernet
            for iface in eth1 eth2 eth3 eth4; do
                docker exec clab-$LAB_NAME-$router sysctl -w net.mpls.conf.$iface.input=1 > /dev/null 2>&1 || true
            done
        done
        
        # Attendre la convergence MPLS/BGP
        print_info "Attente de la convergence MPLS/BGP (90 secondes)..."
        sleep 90
        
        print_success "Phase 2 déployée avec succès!"
    else
        print_info "Déploiement MPLS annulé"
    fi
}

verify_phase2() {
    print_step "Vérification MPLS"
    
    cd "$SCRIPT_DIR"
    if [ -f "verify-mpls.sh" ]; then
        bash verify-mpls.sh
    else
        print_warning "Script de vérification MPLS non trouvé"
        
        # Vérifications basiques
        print_info "Vérifications basiques:"
        echo ""
        
        print_info "Voisins LDP sur R1:"
        docker exec clab-$LAB_NAME-R1 vtysh -c "show mpls ldp neighbor" 2>/dev/null || true
        
        echo ""
        print_info "Table MPLS sur R2:"
        docker exec clab-$LAB_NAME-R2 vtysh -c "show mpls table" 2>/dev/null | head -20 || true
        
        echo ""
        print_info "Test VPN-RED: Site-A → Site-D:"
        if docker exec clab-$LAB_NAME-Site-A ping -c 3 -W 2 192.168.4.10 > /dev/null 2>&1; then
            print_success "Connectivité VPN-RED OK"
        else
            print_error "Connectivité VPN-RED KO"
        fi
    fi
}

###############################################################################
# Tests de performance
###############################################################################

run_performance_tests() {
    print_step "Tests de Performance"
    
    cd "$SCRIPT_DIR"
    if [ -f "performance-tests.py" ] && command -v python3 &> /dev/null; then
        print_info "Exécution des tests automatiques..."
        python3 performance-tests.py
        
        if [ -f "performance_results.json" ]; then
            print_success "Résultats disponibles dans: performance_results.json"
        fi
    else
        print_warning "Tests automatiques non disponibles"
        
        # Tests manuels basiques
        print_info "Tests manuels de latence:"
        echo ""
        docker exec clab-$LAB_NAME-Site-A ping -c 20 192.168.4.10 | tail -1
    fi
}

###############################################################################
# Informations et aide
###############################################################################

show_lab_info() {
    print_step "Informations sur le Laboratoire"
    
    echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║                    ACCÈS AUX ROUTEURS                         ║${NC}"
    echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    echo "Mode CLI (vtysh):"
    echo "  docker exec -it clab-$LAB_NAME-R1 vtysh"
    echo ""
    echo "Mode Bash:"
    echo "  docker exec -it clab-$LAB_NAME-R1 bash"
    echo ""
    echo "Commande unique:"
    echo "  docker exec clab-$LAB_NAME-R1 vtysh -c \"show ip ospf neighbor\""
    echo ""
    
    echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║                  COMMANDES UTILES                             ║${NC}"
    echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    echo "Inspecter le lab:"
    echo "  sudo containerlab inspect -t topologies/topology-phase1-ospf.yml"
    echo ""
    echo "Détruire le lab:"
    echo "  sudo containerlab destroy -t topologies/topology-phase1-ospf.yml"
    echo ""
    echo "Voir les logs d'un routeur:"
    echo "  docker logs clab-$LAB_NAME-R1"
    echo ""
    echo "Test de connectivité:"
    echo "  docker exec clab-$LAB_NAME-Site-A ping -c 5 192.168.4.10"
    echo ""
    
    echo -e "${CYAN}╔═══════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${CYAN}║                  ADRESSES IP                                  ║${NC}"
    echo -e "${CYAN}╚═══════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    echo "Loopbacks:"
    echo "  R1: 1.1.1.1/32    R2: 2.2.2.2/32"
    echo "  R3: 3.3.3.3/32    R4: 4.4.4.4/32"
    echo "  R5: 5.5.5.5/32    R6: 6.6.6.6/32"
    echo "  R7: 7.7.7.7/32    R8: 8.8.8.8/32"
    echo ""
    echo "Sites clients:"
    echo "  Site-A: 192.168.1.10/24"
    echo "  Site-D: 192.168.4.10/24"
    echo "  Site-B: 192.168.3.10/24"
    echo "  Site-C: 192.168.5.10/24"
    echo ""
}

###############################################################################
# Menu interactif
###############################################################################

show_menu() {
    echo ""
    echo -e "${PURPLE}╔═══════════════════════════════════════════════════════════════╗${NC}"
    echo -e "${PURPLE}║                         MENU PRINCIPAL                        ║${NC}"
    echo -e "${PURPLE}╚═══════════════════════════════════════════════════════════════╝${NC}"
    echo ""
    echo "  1) Déployer Phase 1 (OSPF)"
    echo "  2) Vérifier Phase 1 (OSPF)"
    echo "  3) Déployer Phase 2 (MPLS)"
    echo "  4) Vérifier Phase 2 (MPLS)"
    echo "  5) Exécuter tests de performance"
    echo "  6) Afficher informations du lab"
    echo "  7) Détruire le lab"
    echo "  8) Installation complète automatique"
    echo "  0) Quitter"
    echo ""
}

interactive_mode() {
    while true; do
        show_menu
        read -p "Choisissez une option: " choice
        
        case $choice in
            1) deploy_phase1 ;;
            2) verify_phase1 ;;
            3) deploy_phase2 ;;
            4) verify_phase2 ;;
            5) run_performance_tests ;;
            6) show_lab_info ;;
            7)
                print_warning "Destruction du lab..."
                sudo containerlab destroy -t "$PROJECT_DIR/topologies/topology-phase1-ospf.yml" || true
                print_success "Lab détruit"
                ;;
            8)
                check_prerequisites
                prepare_environment
                deploy_phase1
                verify_phase1
                show_lab_info
                ;;
            0)
                print_info "Au revoir!"
                exit 0
                ;;
            *)
                print_error "Option invalide"
                ;;
        esac
        
        echo ""
        read -p "Appuyez sur Entrée pour continuer..."
    done
}

###############################################################################
# Main
###############################################################################

main() {
    print_header
    
    # Mode interactif si aucun argument
    if [ $# -eq 0 ]; then
        interactive_mode
    fi
    
    # Traitement des arguments
    case "$1" in
        check)
            check_prerequisites
            ;;
        prepare)
            prepare_environment
            ;;
        deploy-ospf)
            deploy_phase1
            ;;
        verify-ospf)
            verify_phase1
            ;;
        deploy-mpls)
            deploy_phase2
            ;;
        verify-mpls)
            verify_phase2
            ;;
        test)
            run_performance_tests
            ;;
        info)
            show_lab_info
            ;;
        destroy)
            sudo containerlab destroy -t "$PROJECT_DIR/topologies/topology-phase1-ospf.yml" || true
            ;;
        auto)
            check_prerequisites
            prepare_environment
            deploy_phase1
            verify_phase1
            show_lab_info
            ;;
        *)
            echo "Usage: $0 [check|prepare|deploy-ospf|verify-ospf|deploy-mpls|verify-mpls|test|info|destroy|auto]"
            echo ""
            echo "Sans arguments, le mode interactif est lancé"
            exit 1
            ;;
    esac
}

# Lancer le script
main "$@"