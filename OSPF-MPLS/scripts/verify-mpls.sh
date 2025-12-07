#!/bin/bash

# Script de vérification MPLS
# Utilisation: ./verify-mpls.sh

echo "🔍 Vérification de la configuration MPLS"
echo "========================================="

GREEN='\033[0;32m'
RED='\033[0;31m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

echo ""
echo -e "${BLUE}📊 1. Vérification des voisins LDP${NC}"
echo "------------------------------------"
for router in R1 R2 R3 R4 R5 R6 R7 R8; do
    echo ""
    echo -e "${YELLOW}=== $router ===${NC}"
    docker exec clab-mpls-lab-phase1-$router vtysh -c "show mpls ldp neighbor" 2>/dev/null || echo "❌ Erreur"
done

echo ""
echo ""
echo -e "${BLUE}🏷️  2. Vérification des bindings de labels${NC}"
echo "-------------------------------------------"
echo -e "${YELLOW}=== R1-PE1 ===${NC}"
docker exec clab-mpls-lab-phase1-R1 vtysh -c "show mpls ldp binding" 2>/dev/null | head -30

echo ""
echo ""
echo -e "${BLUE}📋 3. Table de forwarding MPLS${NC}"
echo "--------------------------------"
echo -e "${YELLOW}=== R2-P1 (Core) ===${NC}"
docker exec clab-mpls-lab-phase1-R2 vtysh -c "show mpls table" 2>/dev/null

echo ""
echo ""
echo -e "${BLUE}🌐 4. Vérification BGP VPNv4${NC}"
echo "------------------------------"
echo -e "${YELLOW}=== R5-RR (Route Reflector) ===${NC}"
docker exec clab-mpls-lab-phase1-R5 vtysh -c "show bgp ipv4 vpn summary" 2>/dev/null

echo ""
echo -e "${YELLOW}=== R1-PE1 VPNv4 Routes ===${NC}"
docker exec clab-mpls-lab-phase1-R1 vtysh -c "show bgp ipv4 vpn" 2>/dev/null

echo ""
echo ""
echo -e "${BLUE}🔐 5. Vérification des VRF${NC}"
echo "---------------------------"
for pe in R1 R3 R4 R8; do
    echo ""
    echo -e "${YELLOW}=== $pe ===${NC}"
    docker exec clab-mpls-lab-phase1-$pe vtysh -c "show vrf" 2>/dev/null
    docker exec clab-mpls-lab-phase1-$pe vtysh -c "show ip route vrf VPN-RED" 2>/dev/null 2>&1 | head -20
    docker exec clab-mpls-lab-phase1-$pe vtysh -c "show ip route vrf VPN-BLUE" 2>/dev/null 2>&1 | head -20
done

echo ""
echo ""
echo -e "${BLUE}🔗 6. Tests de connectivité VPN${NC}"
echo "--------------------------------"

# VPN RED: Site-A <-> Site-D
echo -n "VPN-RED: Site-A → Site-D (192.168.4.10): "
if docker exec clab-mpls-lab-phase1-Site-A ping -c 3 -W 2 192.168.4.10 > /dev/null 2>&1; then
    echo -e "${GREEN}✅ OK${NC}"
else
    echo -e "${RED}❌ ÉCHEC${NC}"
fi

# VPN BLUE: Site-B <-> Site-C
echo -n "VPN-BLUE: Site-B → Site-C (192.168.5.10): "
if docker exec clab-mpls-lab-phase1-Site-B ping -c 3 -W 2 192.168.5.10 > /dev/null 2>&1; then
    echo -e "${GREEN}✅ OK${NC}"
else
    echo -e "${RED}❌ ÉCHEC (VPN isolation attendue)${NC}"
fi

# Isolation VPN: Site-A ne doit PAS atteindre Site-B
echo -n "Isolation VPN: Site-A → Site-B (devrait échouer): "
if docker exec clab-mpls-lab-phase1-Site-A ping -c 3 -W 2 192.168.3.10 > /dev/null 2>&1; then
    echo -e "${RED}❌ ÉCHEC - Pas d'isolation VPN!${NC}"
else
    echo -e "${GREEN}✅ OK - VPN isolé${NC}"
fi

echo ""
echo ""
echo -e "${BLUE}🛣️  7. Traceroute avec labels MPLS${NC}"
echo "-----------------------------------"
echo "Traceroute Site-A → Site-D (devrait montrer labels):"
docker exec clab-mpls-lab-phase1-Site-A traceroute -n -w 1 192.168.4.10 2>/dev/null

echo ""
echo ""
echo -e "${BLUE}📈 8. Statistiques MPLS${NC}"
echo "-----------------------"
echo -e "${YELLOW}=== R2-P1 - MPLS Forwarding Stats ===${NC}"
docker exec clab-mpls-lab-phase1-R2 vtysh -c "show mpls table" 2>/dev/null | grep -E "Label|in-label|out-label"

echo ""
echo ""
echo "✅ Vérification MPLS terminée!"
echo ""
echo "📝 Commandes supplémentaires utiles:"
echo "  - show mpls ldp discovery"
echo "  - show mpls ldp interface"
echo "  - show bgp l2vpn evpn summary"
echo "  - show mpls ldp binding summary"
echo "  - show ip bgp vpnv4 all neighbors"