#!/bin/bash

# Script de vérification OSPF
# Utilisation: ./verify-ospf.sh

echo "🔍 Vérification de la configuration OSPF"
echo "========================================"

# Couleurs pour l'affichage
GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Liste des routeurs
ROUTERS=("R1" "R2" "R3" "R4" "R5" "R6" "R7" "R8")

echo ""
echo "📊 1. Vérification des voisins OSPF"
echo "------------------------------------"
for router in "${ROUTERS[@]}"; do
    echo ""
    echo -e "${YELLOW}=== $router ===${NC}"
    docker exec clab-mpls-lab-phase1-$router vtysh -c "show ip ospf neighbor" 2>/dev/null || echo "❌ Erreur sur $router"
done

echo ""
echo ""
echo "🗺️  2. Vérification des routes OSPF"
echo "------------------------------------"
for router in R1 R3; do
    echo ""
    echo -e "${YELLOW}=== $router (ABR) ===${NC}"
    docker exec clab-mpls-lab-phase1-$router vtysh -c "show ip route ospf" 2>/dev/null
done

echo ""
echo ""
echo "📡 3. Vérification de la base de données OSPF"
echo "----------------------------------------------"
echo -e "${YELLOW}=== R2 (Backbone) ===${NC}"
docker exec clab-mpls-lab-phase1-R2 vtysh -c "show ip ospf database" 2>/dev/null

echo ""
echo ""
echo "🔗 4. Tests de connectivité"
echo "----------------------------"

# Test Site-A vers Site-D
echo -n "Site-A → Site-D (192.168.4.10): "
if docker exec clab-mpls-lab-phase1-Site-A ping -c 3 -W 2 192.168.4.10 > /dev/null 2>&1; then
    echo -e "${GREEN}✅ OK${NC}"
else
    echo -e "${RED}❌ ÉCHEC${NC}"
fi

# Test Site-A vers Site-B
echo -n "Site-A → Site-B (192.168.3.10): "
if docker exec clab-mpls-lab-phase1-Site-A ping -c 3 -W 2 192.168.3.10 > /dev/null 2>&1; then
    echo -e "${GREEN}✅ OK${NC}"
else
    echo -e "${RED}❌ ÉCHEC${NC}"
fi

# Test Site-A vers Site-C
echo -n "Site-A → Site-C (192.168.5.10): "
if docker exec clab-mpls-lab-phase1-Site-A ping -c 3 -W 2 192.168.5.10 > /dev/null 2>&1; then
    echo -e "${GREEN}✅ OK${NC}"
else
    echo -e "${RED}❌ ÉCHEC${NC}"
fi

# Test Site-D vers Site-B
echo -n "Site-D → Site-B (192.168.3.10): "
if docker exec clab-mpls-lab-phase1-Site-D ping -c 3 -W 2 192.168.3.10 > /dev/null 2>&1; then
    echo -e "${GREEN}✅ OK${NC}"
else
    echo -e "${RED}❌ ÉCHEC${NC}"
fi

echo ""
echo ""
echo "🛣️  5. Traceroute Site-A → Site-D"
echo "---------------------------------"
docker exec clab-mpls-lab-phase1-Site-A traceroute -n -w 1 192.168.4.10 2>/dev/null

echo ""
echo ""
echo "📈 6. Mesure des performances (baseline)"
echo "----------------------------------------"

# Latence
echo "Latence Site-A → Site-D:"
docker exec clab-mpls-lab-phase1-Site-A ping -c 20 192.168.4.10 2>/dev/null | tail -1

# Bande passante (si iperf3 est disponible)
echo ""
echo "💡 Pour tester la bande passante:"
echo "  Sur Site-D: docker exec -d clab-mpls-lab-phase1-Site-D iperf3 -s"
echo "  Sur Site-A: docker exec clab-mpls-lab-phase1-Site-A iperf3 -c 192.168.4.10 -t 10"

echo ""
echo ""
echo "✅ Vérification terminée!"
echo ""
echo "📝 Commandes supplémentaires utiles:"
echo "  - show ip ospf interface"
echo "  - show ip ospf database router"
echo "  - show ip ospf database summary"
echo "  - show ip ospf border-routers"