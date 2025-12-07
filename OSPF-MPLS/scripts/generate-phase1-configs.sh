#!/bin/bash

# Script pour générer toutes les configurations OSPF Phase 1
# Utilisation: ./generate-phase1-configs.sh

mkdir -p ../configs/phase1-ospf

# ===== R4 Configuration (ABR - Area 0 et Area 1) =====
cat > ../configs/phase1-ospf/R4.conf << 'EOF'
frr version 8.4
frr defaults traditional
hostname R4
log syslog informational
no ipv6 forwarding
service integrated-vtysh-config
!
interface lo
 ip address 4.4.4.4/32
 ip ospf area 0
!
interface eth1
 description Link to R3 (Area 1)
 ip address 10.0.34.2/30
 ip ospf area 1
 ip ospf network point-to-point
!
interface eth2
 description Link to R5 (Backbone Area 0)
 ip address 10.0.45.1/30
 ip ospf area 0
 ip ospf network point-to-point
!
interface eth3
 description Link to Site-B (Area 1)
 ip address 192.168.2.1/24
 ip ospf area 1
 ip ospf passive
!
router ospf
 ospf router-id 4.4.4.4
 log-adjacency-changes detail
 auto-cost reference-bandwidth 10000
 area 1 range 192.168.2.0/24
 network 4.4.4.4/32 area 0
 network 10.0.34.0/30 area 1
 network 10.0.45.0/30 area 0
 network 192.168.2.0/24 area 1
!
line vty
!
EOF

# ===== R5 Configuration (Backbone Area 0) =====
cat > ../configs/phase1-ospf/R5.conf << 'EOF'
frr version 8.4
frr defaults traditional
hostname R5
log syslog informational
no ipv6 forwarding
service integrated-vtysh-config
!
interface lo
 ip address 5.5.5.5/32
 ip ospf area 0
!
interface eth1
 description Link to R2 (Backbone)
 ip address 10.0.25.2/30
 ip ospf area 0
 ip ospf network point-to-point
!
interface eth2
 description Link to R4 (Backbone)
 ip address 10.0.45.2/30
 ip ospf area 0
 ip ospf network point-to-point
!
interface eth3
 description Link to R6 (Backbone)
 ip address 10.0.56.1/30
 ip ospf area 0
 ip ospf network point-to-point
!
interface eth4
 description Link to R8 (Area 2)
 ip address 10.0.58.1/30
 ip ospf area 2
 ip ospf network point-to-point
!
router ospf
 ospf router-id 5.5.5.5
 log-adjacency-changes detail
 auto-cost reference-bandwidth 10000
 network 5.5.5.5/32 area 0
 network 10.0.25.0/30 area 0
 network 10.0.45.0/30 area 0
 network 10.0.56.0/30 area 0
 network 10.0.58.0/30 area 2
!
line vty
!
EOF

# ===== R6 Configuration (Backbone Area 0) =====
cat > ../configs/phase1-ospf/R6.conf << 'EOF'
frr version 8.4
frr defaults traditional
hostname R6
log syslog informational
no ipv6 forwarding
service integrated-vtysh-config
!
interface lo
 ip address 6.6.6.6/32
 ip ospf area 0
!
interface eth1
 description Link to R5 (Backbone)
 ip address 10.0.56.2/30
 ip ospf area 0
 ip ospf network point-to-point
!
interface eth2
 description Link to R7 (Backbone)
 ip address 10.0.67.1/30
 ip ospf area 0
 ip ospf network point-to-point
!
interface eth3
 description Link to Site-B (Area 0)
 ip address 192.168.3.1/24
 ip ospf area 0
 ip ospf passive
!
router ospf
 ospf router-id 6.6.6.6
 log-adjacency-changes detail
 auto-cost reference-bandwidth 10000
 network 6.6.6.6/32 area 0
 network 10.0.56.0/30 area 0
 network 10.0.67.0/30 area 0
 network 192.168.3.0/24 area 0
!
line vty
!
EOF

# ===== R7 Configuration (Backbone Area 0) =====
cat > ../configs/phase1-ospf/R7.conf << 'EOF'
frr version 8.4
frr defaults traditional
hostname R7
log syslog informational
no ipv6 forwarding
service integrated-vtysh-config
!
interface lo
 ip address 7.7.7.7/32
 ip ospf area 0
!
interface eth1
 description Link to R6 (Backbone)
 ip address 10.0.67.2/30
 ip ospf area 0
 ip ospf network point-to-point
!
interface eth2
 description Link to R8 (Area 2)
 ip address 10.0.78.1/30
 ip ospf area 2
 ip ospf network point-to-point
!
router ospf
 ospf router-id 7.7.7.7
 log-adjacency-changes detail
 auto-cost reference-bandwidth 10000
 network 7.7.7.7/32 area 0
 network 10.0.67.0/30 area 0
 network 10.0.78.0/30 area 2
!
line vty
!
EOF

# ===== R8 Configuration (Area 2) =====
cat > ../configs/phase1-ospf/R8.conf << 'EOF'
frr version 8.4
frr defaults traditional
hostname R8
log syslog informational
no ipv6 forwarding
service integrated-vtysh-config
!
interface lo
 ip address 8.8.8.8/32
 ip ospf area 2
!
interface eth1
 description Link to R1 (Area 2)
 ip address 10.0.18.2/30
 ip ospf area 2
 ip ospf network point-to-point
!
interface eth2
 description Link to R5 (Area 2)
 ip address 10.0.58.2/30
 ip ospf area 2
 ip ospf network point-to-point
!
interface eth3
 description Link to Site-C (Area 2)
 ip address 192.168.5.1/24
 ip ospf area 2
 ip ospf passive
!
router ospf
 ospf router-id 8.8.8.8
 log-adjacency-changes detail
 auto-cost reference-bandwidth 10000
 area 2 range 192.168.5.0/24
 network 8.8.8.8/32 area 2
 network 10.0.18.0/30 area 2
 network 10.0.58.0/30 area 2
 network 192.168.5.0/24 area 2
!
line vty
!
EOF

echo "✅ Toutes les configurations Phase 1 ont été générées!"
echo "📁 Fichiers créés dans: ../configs/phase1-ospf/"
ls -lh ../configs/phase1-ospf/