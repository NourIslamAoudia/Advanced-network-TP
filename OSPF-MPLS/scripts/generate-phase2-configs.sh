#!/bin/bash

# Script pour générer les configurations MPLS Phase 2
# Utilisation: ./generate-phase2-configs.sh

mkdir -p ../configs/phase2-mpls

# ===== R1 - PE1 Configuration =====
cat > ../configs/phase2-mpls/R1.conf << 'EOF'
frr version 8.4
frr defaults traditional
hostname R1-PE1
log syslog informational
no ipv6 forwarding
service integrated-vtysh-config
!
interface lo
 ip address 1.1.1.1/32
 ip ospf area 0
!
interface eth1
 description Link to R2-P1
 ip address 10.0.12.1/30
 ip ospf area 0
 ip ospf network point-to-point
 mpls ldp sync
!
interface eth2
 description Link to R8-PE4
 ip address 10.0.18.1/30
 ip ospf area 2
 ip ospf network point-to-point
 mpls ldp sync
!
interface eth3
 description Link to Site-D (VPN-RED)
 ip address 192.168.4.1/24
!
! OSPF Configuration
router ospf
 ospf router-id 1.1.1.1
 log-adjacency-changes detail
 auto-cost reference-bandwidth 10000
 network 1.1.1.1/32 area 0
 network 10.0.12.0/30 area 0
 network 10.0.18.0/30 area 2
 mpls-te on
 mpls-te router-address 1.1.1.1
!
! MPLS Configuration
mpls ldp
 router-id 1.1.1.1
 address-family ipv4
  discovery transport-address 1.1.1.1
  interface eth1
  interface eth2
 exit-address-family
!
! BGP Configuration for MPLS VPN
router bgp 65000
 bgp router-id 1.1.1.1
 no bgp default ipv4-unicast
 neighbor 5.5.5.5 remote-as 65000
 neighbor 5.5.5.5 update-source lo
 !
 address-family ipv4 vpn
  neighbor 5.5.5.5 activate
 exit-address-family
!
! VRF Configuration
vrf VPN-RED
 vni 1000
!
router bgp 65000 vrf VPN-RED
 address-family ipv4 unicast
  rd 65000:1
  rt both 65000:1
  import vpn
  export vpn
  network 192.168.4.0/24
 exit-address-family
!
interface eth3
 ip vrf forwarding VPN-RED
 ip address 192.168.4.1/24
!
line vty
!
EOF

# ===== R2 - P1 Configuration =====
cat > ../configs/phase2-mpls/R2.conf << 'EOF'
frr version 8.4
frr defaults traditional
hostname R2-P1
log syslog informational
no ipv6 forwarding
service integrated-vtysh-config
!
interface lo
 ip address 2.2.2.2/32
 ip ospf area 0
!
interface eth1
 description Link to R1-PE1
 ip address 10.0.12.2/30
 ip ospf area 0
 ip ospf network point-to-point
 mpls ldp sync
!
interface eth2
 description Link to R3-PE2
 ip address 10.0.23.1/30
 ip ospf area 0
 ip ospf network point-to-point
 mpls ldp sync
!
interface eth3
 description Link to R5-P2
 ip address 10.0.25.1/30
 ip ospf area 0
 ip ospf network point-to-point
 mpls ldp sync
!
router ospf
 ospf router-id 2.2.2.2
 log-adjacency-changes detail
 auto-cost reference-bandwidth 10000
 network 2.2.2.2/32 area 0
 network 10.0.12.0/30 area 0
 network 10.0.23.0/30 area 0
 network 10.0.25.0/30 area 0
 mpls-te on
 mpls-te router-address 2.2.2.2
!
mpls ldp
 router-id 2.2.2.2
 address-family ipv4
  discovery transport-address 2.2.2.2
  interface eth1
  interface eth2
  interface eth3
 exit-address-family
!
line vty
!
EOF

# ===== R3 - PE2 Configuration =====
cat > ../configs/phase2-mpls/R3.conf << 'EOF'
frr version 8.4
frr defaults traditional
hostname R3-PE2
log syslog informational
no ipv6 forwarding
service integrated-vtysh-config
!
interface lo
 ip address 3.3.3.3/32
 ip ospf area 0
!
interface eth1
 description Link to R2-P1
 ip address 10.0.23.2/30
 ip ospf area 0
 ip ospf network point-to-point
 mpls ldp sync
!
interface eth2
 description Link to R4-PE3
 ip address 10.0.34.1/30
 ip ospf area 1
 ip ospf network point-to-point
 mpls ldp sync
!
interface eth3
 description Link to Site-A (VPN-RED)
 ip address 192.168.1.1/24
!
router ospf
 ospf router-id 3.3.3.3
 log-adjacency-changes detail
 auto-cost reference-bandwidth 10000
 network 3.3.3.3/32 area 0
 network 10.0.23.0/30 area 0
 network 10.0.34.0/30 area 1
 mpls-te on
 mpls-te router-address 3.3.3.3
!
mpls ldp
 router-id 3.3.3.3
 address-family ipv4
  discovery transport-address 3.3.3.3
  interface eth1
  interface eth2
 exit-address-family
!
router bgp 65000
 bgp router-id 3.3.3.3
 no bgp default ipv4-unicast
 neighbor 5.5.5.5 remote-as 65000
 neighbor 5.5.5.5 update-source lo
 !
 address-family ipv4 vpn
  neighbor 5.5.5.5 activate
 exit-address-family
!
vrf VPN-RED
 vni 1000
!
router bgp 65000 vrf VPN-RED
 address-family ipv4 unicast
  rd 65000:1
  rt both 65000:1
  import vpn
  export vpn
  network 192.168.1.0/24
 exit-address-family
!
interface eth3
 ip vrf forwarding VPN-RED
 ip address 192.168.1.1/24
!
line vty
!
EOF

# ===== R4 - PE3 Configuration =====
cat > ../configs/phase2-mpls/R4.conf << 'EOF'
frr version 8.4
frr defaults traditional
hostname R4-PE3
log syslog informational
no ipv6 forwarding
service integrated-vtysh-config
!
interface lo
 ip address 4.4.4.4/32
 ip ospf area 0
!
interface eth1
 description Link to R3-PE2
 ip address 10.0.34.2/30
 ip ospf area 1
 ip ospf network point-to-point
 mpls ldp sync
!
interface eth2
 description Link to R5-P2
 ip address 10.0.45.1/30
 ip ospf area 0
 ip ospf network point-to-point
 mpls ldp sync
!
interface eth3
 description Link to Site-B (VPN-BLUE)
 ip address 192.168.2.1/24
!
router ospf
 ospf router-id 4.4.4.4
 log-adjacency-changes detail
 auto-cost reference-bandwidth 10000
 network 4.4.4.4/32 area 0
 network 10.0.34.0/30 area 1
 network 10.0.45.0/30 area 0
 mpls-te on
 mpls-te router-address 4.4.4.4
!
mpls ldp
 router-id 4.4.4.4
 address-family ipv4
  discovery transport-address 4.4.4.4
  interface eth1
  interface eth2
 exit-address-family
!
router bgp 65000
 bgp router-id 4.4.4.4
 no bgp default ipv4-unicast
 neighbor 5.5.5.5 remote-as 65000
 neighbor 5.5.5.5 update-source lo
 !
 address-family ipv4 vpn
  neighbor 5.5.5.5 activate
 exit-address-family
!
vrf VPN-BLUE
 vni 2000
!
router bgp 65000 vrf VPN-BLUE
 address-family ipv4 unicast
  rd 65000:2
  rt both 65000:2
  import vpn
  export vpn
  network 192.168.2.0/24
 exit-address-family
!
interface eth3
 ip vrf forwarding VPN-BLUE
 ip address 192.168.2.1/24
!
line vty
!
EOF

# ===== R5 - P2 (Route Reflector) Configuration =====
cat > ../configs/phase2-mpls/R5.conf << 'EOF'
frr version 8.4
frr defaults traditional
hostname R5-P2-RR
log syslog informational
no ipv6 forwarding
service integrated-vtysh-config
!
interface lo
 ip address 5.5.5.5/32
 ip ospf area 0
!
interface eth1
 description Link to R2-P1
 ip address 10.0.25.2/30
 ip ospf area 0
 ip ospf network point-to-point
 mpls ldp sync
!
interface eth2
 description Link to R4-PE3
 ip address 10.0.45.2/30
 ip ospf area 0
 ip ospf network point-to-point
 mpls ldp sync
!
interface eth3
 description Link to R6-P3
 ip address 10.0.56.1/30
 ip ospf area 0
 ip ospf network point-to-point
 mpls ldp sync
!
interface eth4
 description Link to R8-PE4
 ip address 10.0.58.1/30
 ip ospf area 2
 ip ospf network point-to-point
 mpls ldp sync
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
 mpls-te on
 mpls-te router-address 5.5.5.5
!
mpls ldp
 router-id 5.5.5.5
 address-family ipv4
  discovery transport-address 5.5.5.5
  interface eth1
  interface eth2
  interface eth3
  interface eth4
 exit-address-family
!
! BGP Route Reflector Configuration
router bgp 65000
 bgp router-id 5.5.5.5
 bgp cluster-id 5.5.5.5
 no bgp default ipv4-unicast
 neighbor PE-CLIENTS peer-group
 neighbor PE-CLIENTS remote-as 65000
 neighbor PE-CLIENTS update-source lo
 neighbor 1.1.1.1 peer-group PE-CLIENTS
 neighbor 3.3.3.3 peer-group PE-CLIENTS
 neighbor 4.4.4.4 peer-group PE-CLIENTS
 neighbor 8.8.8.8 peer-group PE-CLIENTS
 !
 address-family ipv4 vpn
  neighbor PE-CLIENTS activate
  neighbor PE-CLIENTS route-reflector-client
 exit-address-family
!
line vty
!
EOF

# ===== R6, R7, R8 - Configurations P3, P4, PE4 =====
cat > ../configs/phase2-mpls/R6.conf << 'EOF'
frr version 8.4
frr defaults traditional
hostname R6-P3
log syslog informational
no ipv6 forwarding
service integrated-vtysh-config
!
interface lo
 ip address 6.6.6.6/32
 ip ospf area 0
!
interface eth1
 description Link to R5-P2
 ip address 10.0.56.2/30
 ip ospf area 0
 ip ospf network point-to-point
 mpls ldp sync
!
interface eth2
 description Link to R7-P4
 ip address 10.0.67.1/30
 ip ospf area 0
 ip ospf network point-to-point
 mpls ldp sync
!
interface eth3
 description Link to Site-B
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
 mpls-te on
 mpls-te router-address 6.6.6.6
!
mpls ldp
 router-id 6.6.6.6
 address-family ipv4
  discovery transport-address 6.6.6.6
  interface eth1
  interface eth2
 exit-address-family
!
line vty
!
EOF

cat > ../configs/phase2-mpls/R7.conf << 'EOF'
frr version 8.4
frr defaults traditional
hostname R7-P4
log syslog informational
no ipv6 forwarding
service integrated-vtysh-config
!
interface lo
 ip address 7.7.7.7/32
 ip ospf area 0
!
interface eth1
 description Link to R6-P3
 ip address 10.0.67.2/30
 ip ospf area 0
 ip ospf network point-to-point
 mpls ldp sync
!
interface eth2
 description Link to R8-PE4
 ip address 10.0.78.1/30
 ip ospf area 2
 ip ospf network point-to-point
 mpls ldp sync
!
router ospf
 ospf router-id 7.7.7.7
 log-adjacency-changes detail
 auto-cost reference-bandwidth 10000
 network 7.7.7.7/32 area 0
 network 10.0.67.0/30 area 0
 network 10.0.78.0/30 area 2
 mpls-te on
 mpls-te router-address 7.7.7.7
!
mpls ldp
 router-id 7.7.7.7
 address-family ipv4
  discovery transport-address 7.7.7.7
  interface eth1
  interface eth2
 exit-address-family
!
line vty
!
EOF

cat > ../configs/phase2-mpls/R8.conf << 'EOF'
frr version 8.4
frr defaults traditional
hostname R8-PE4
log syslog informational
no ipv6 forwarding
service integrated-vtysh-config
!
interface lo
 ip address 8.8.8.8/32
 ip ospf area 2
!
interface eth1
 description Link to R1-PE1
 ip address 10.0.18.2/30
 ip ospf area 2
 ip ospf network point-to-point
 mpls ldp sync
!
interface eth2
 description Link to R5-P2
 ip address 10.0.58.2/30
 ip ospf area 2
 ip ospf network point-to-point
 mpls ldp sync
!
interface eth3
 description Link to Site-C (VPN-BLUE)
 ip address 192.168.5.1/24
!
router ospf
 ospf router-id 8.8.8.8
 log-adjacency-changes detail
 auto-cost reference-bandwidth 10000
 network 8.8.8.8/32 area 2
 network 10.0.18.0/30 area 2
 network 10.0.58.0/30 area 2
 mpls-te on
 mpls-te router-address 8.8.8.8
!
mpls ldp
 router-id 8.8.8.8
 address-family ipv4
  discovery transport-address 8.8.8.8
  interface eth1
  interface eth2
 exit-address-family
!
router bgp 65000
 bgp router-id 8.8.8.8
 no bgp default ipv4-unicast
 neighbor 5.5.5.5 remote-as 65000
 neighbor 5.5.5.5 update-source lo
 !
 address-family ipv4 vpn
  neighbor 5.5.5.5 activate
 exit-address-family
!
vrf VPN-BLUE
 vni 2000
!
router bgp 65000 vrf VPN-BLUE
 address-family ipv4 unicast
  rd 65000:2
  rt both 65000:2
  import vpn
  export vpn
  network 192.168.5.0/24
 exit-address-family
!
interface eth3
 ip vrf forwarding VPN-BLUE
 ip address 192.168.5.1/24
!
line vty
!
EOF

echo "✅ Toutes les configurations MPLS Phase 2 ont été générées!"
echo "📁 Fichiers créés dans: ../configs/phase2-mpls/"
ls -lh ../configs/phase2-mpls/