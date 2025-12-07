#!/bin/bash

# Script de déploiement Phase 1 - OSPF Multi-Area
# Utilisation: ./deploy-phase1.sh

set -e

echo "🚀 Démarrage du déploiement Phase 1: OSPF Multi-Area"
echo "=================================================="

# Vérifier que Docker et ContainerLab sont installés
if ! command -v docker &> /dev/null; then
    echo "❌ Docker n'est pas installé!"
    exit 1
fi

if ! command -v containerlab &> /dev/null; then
    echo "❌ ContainerLab n'est pas installé!"
    exit 1
fi

# Générer les configurations
echo ""
echo "📝 Génération des configurations FRR..."
cd scripts
bash generate-phase1-configs.sh
cd ..

# Télécharger l'image FRR si nécessaire
echo ""
echo "📥 Téléchargement de l'image FRR..."
docker pull frrouting/frr:latest

# Déployer la topologie
echo ""
echo "🏗️  Déploiement de la topologie ContainerLab..."
sudo containerlab deploy -t topologies/topology-phase1-ospf.yml

# Attendre que les conteneurs démarrent
echo ""
echo "⏳ Attente du démarrage des services (30 secondes)..."
sleep 30

# Vérifier l'état des conteneurs
echo ""
echo "📊 État des conteneurs:"
sudo containerlab inspect -t topologies/topology-phase1-ospf.yml

# Activer le routage IP sur tous les routeurs
echo ""
echo "🔧 Configuration du routage IP..."
for router in R1 R2 R3 R4 R5 R6 R7 R8; do
    echo "  - Activation IP forwarding sur $router"
    docker exec clab-mpls-lab-phase1-$router sysctl -w net.ipv4.ip_forward=1 > /dev/null
done

# Installer les outils de diagnostic sur les sites clients
echo ""
echo "🛠️  Installation des outils sur les sites clients..."
for site in Site-A Site-D Site-B Site-C; do
    echo "  - Installation sur $site"
    docker exec clab-mpls-lab-phase1-$site apk add --no-cache iproute2 iputils tcpdump iperf3 mtr > /dev/null 2>&1
done

# Attendre la convergence OSPF
echo ""
echo "⏳ Attente de la convergence OSPF (60 secondes)..."
sleep 60

echo ""
echo "✅ Déploiement Phase 1 terminé!"
echo ""
echo "📋 Commandes utiles:"
echo "  - Accéder à un routeur: docker exec -it clab-mpls-lab-phase1-R1 vtysh"
echo "  - Voir l'état OSPF: docker exec clab-mpls-lab-phase1-R1 vtysh -c 'show ip ospf neighbor'"
echo "  - Test de connectivité: docker exec clab-mpls-lab-phase1-Site-A ping -c 5 192.168.4.10"
echo "  - Détruire le lab: sudo containerlab destroy -t topologies/topology-phase1-ospf.yml"