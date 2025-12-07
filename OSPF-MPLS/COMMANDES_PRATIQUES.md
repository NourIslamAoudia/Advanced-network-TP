# 📚 Guide des Commandes Pratiques - TP MPLS

## 🚀 Démarrage Rapide

### Installation de l'environnement
```bash
# Installation Docker
curl -fsSL https://get.docker.com | sh
sudo usermod -aG docker $USER
newgrp docker

# Installation ContainerLab
bash -c "$(curl -sL https://get.containerlab.dev)"

# Vérification
containerlab version
docker --version
```

### Structure du projet
```bash
cd ~/mpls-lab
chmod +x scripts/*.sh scripts/*.py
```

## 📋 PHASE 1: OSPF

### Déploiement
```bash
# Générer les configurations
cd scripts
bash generate-phase1-configs.sh

# Déployer le lab
cd ..
sudo containerlab deploy -t topologies/topology-phase1-ospf.yml

# Vérifier le déploiement
bash scripts/verify-ospf.sh
```

### Commandes de vérification OSPF

#### Accéder à un routeur
```bash
# Via vtysh (CLI FRR)
docker exec -it clab-mpls-lab-phase1-R1 vtysh

# Via bash
docker exec -it clab-mpls-lab-phase1-R1 bash
```

#### Vérifications basiques
```bash
# Voir les voisins OSPF
docker exec clab-mpls-lab-phase1-R1 vtysh -c "show ip ospf neighbor"

# Voir la base de données OSPF
docker exec clab-mpls-lab-phase1-R1 vtysh -c "show ip ospf database"

# Voir les routes OSPF
docker exec clab-mpls-lab-phase1-R1 vtysh -c "show ip route ospf"

# Voir les interfaces OSPF
docker exec clab-mpls-lab-phase1-R1 vtysh -c "show ip ospf interface"

# Voir les informations détaillées d'une area
docker exec clab-mpls-lab-phase1-R1 vtysh -c "show ip ospf border-routers"
```

#### Vérifications avancées
```bash
# Voir les LSA Type 1 (Router LSA)
docker exec clab-mpls-lab-phase1-R1 vtysh -c "show ip ospf database router"

# Voir les LSA Type 3 (Summary LSA)
docker exec clab-mpls-lab-phase1-R1 vtysh -c "show ip ospf database summary"

# Voir les statistiques OSPF
docker exec clab-mpls-lab-phase1-R1 vtysh -c "show ip ospf statistics"

# Debug OSPF (à utiliser avec précaution)
docker exec clab-mpls-lab-phase1-R1 vtysh -c "debug ospf packet all"
```

### Tests de connectivité
```bash
# Ping depuis Site-A vers Site-D
docker exec clab-mpls-lab-phase1-Site-A ping -c 5 192.168.4.10

# Traceroute
docker exec clab-mpls-lab-phase1-Site-A traceroute 192.168.4.10

# Traceroute avec MTR (plus détaillé)
docker exec clab-mpls-lab-phase1-Site-A mtr -r -c 10 192.168.4.10
```

### Modification de la configuration
```bash
# Éditer la configuration
docker exec -it clab-mpls-lab-phase1-R1 vtysh

# En mode vtysh:
R1# configure terminal
R1(config)# router ospf
R1(config-router)# area 0 range 10.0.0.0/16
R1(config-router)# exit
R1(config)# exit
R1# write memory
```

## 📋 PHASE 2: MPLS

### Déploiement MPLS
```bash
# Générer les configurations MPLS
cd scripts
bash generate-phase2-configs.sh

# Appliquer les nouvelles configurations
# (Vous devez redéployer le lab ou appliquer manuellement)
cd ..
sudo containerlab destroy -t topologies/topology-phase1-ospf.yml
sudo containerlab deploy -t topologies/topology-phase1-ospf.yml

# Vérifier MPLS
bash scripts/verify-mpls.sh
```

### Commandes de vérification MPLS

#### Vérifier LDP
```bash
# Voir les voisins LDP
docker exec clab-mpls-lab-phase1-R1 vtysh -c "show mpls ldp neighbor"

# Voir les bindings de labels
docker exec clab-mpls-lab-phase1-R1 vtysh -c "show mpls ldp binding"

# Voir les interfaces MPLS
docker exec clab-mpls-lab-phase1-R1 vtysh -c "show mpls ldp interface"

# Voir les découvertes LDP
docker exec clab-mpls-lab-phase1-R1 vtysh -c "show mpls ldp discovery"
```

#### Table de forwarding MPLS
```bash
# Voir la table MPLS
docker exec clab-mpls-lab-phase1-R2 vtysh -c "show mpls table"

# Filtrer par label
docker exec clab-mpls-lab-phase1-R2 vtysh -c "show mpls table | grep 16"
```

#### Vérifier BGP pour MPLS VPN
```bash
# Voir les voisins BGP
docker exec clab-mpls-lab-phase1-R1 vtysh -c "show bgp summary"

# Voir les routes VPNv4
docker exec clab-mpls-lab-phase1-R1 vtysh -c "show bgp ipv4 vpn"

# Voir les routes d'un VRF spécifique
docker exec clab-mpls-lab-phase1-R1 vtysh -c "show ip route vrf VPN-RED"

# Voir les VRF configurés
docker exec clab-mpls-lab-phase1-R1 vtysh -c "show vrf"
```

#### Debug MPLS
```bash
# Debug LDP
docker exec clab-mpls-lab-phase1-R1 vtysh -c "debug mpls ldp messages"

# Debug BGP
docker exec clab-mpls-lab-phase1-R1 vtysh -c "debug bgp updates"
```

### Tests de connectivité VPN
```bash
# Test VPN-RED: Site-A → Site-D
docker exec clab-mpls-lab-phase1-Site-A ping -c 5 192.168.4.10

# Test VPN-BLUE: Site-B → Site-C
docker exec clab-mpls-lab-phase1-Site-B ping -c 5 192.168.5.10

# Vérifier l'isolation VPN (devrait échouer)
docker exec clab-mpls-lab-phase1-Site-A ping -c 3 -W 2 192.168.3.10
```

## 📊 Tests de Performance

### Exécuter les tests automatiques
```bash
# Lancer le script de tests
cd scripts
python3 performance-tests.py

# Voir les résultats
cat performance_results.json
cat performance_results.csv
```

### Tests manuels

#### Test de latence
```bash
# Ping avec statistiques détaillées
docker exec clab-mpls-lab-phase1-Site-A ping -c 100 -i 0.2 192.168.4.10

# MTR pour voir latence par hop
docker exec clab-mpls-lab-phase1-Site-A mtr -r -c 100 192.168.4.10
```

#### Test de bande passante
```bash
# Démarrer serveur iperf3 sur Site-D
docker exec -d clab-mpls-lab-phase1-Site-D iperf3 -s

# Test depuis Site-A (TCP)
docker exec clab-mpls-lab-phase1-Site-A iperf3 -c 192.168.4.10 -t 10

# Test UDP avec limite de bande passante
docker exec clab-mpls-lab-phase1-Site-A iperf3 -c 192.168.4.10 -u -b 100M -t 10

# Test bidirectionnel
docker exec clab-mpls-lab-phase1-Site-A iperf3 -c 192.168.4.10 -d -t 10

# Arrêter le serveur
docker exec clab-mpls-lab-phase1-Site-D pkill iperf3
```

#### Test de convergence
```bash
# Désactiver une interface
docker exec clab-mpls-lab-phase1-R2 ip link set eth1 down

# Ping continu pour mesurer la perte
docker exec clab-mpls-lab-phase1-Site-A ping -i 0.2 192.168.4.10

# Réactiver l'interface
docker exec clab-mpls-lab-phase1-R2 ip link set eth1 up
```

## 🔍 Capture de Paquets

### Avec tcpdump
```bash
# Capturer sur une interface spécifique
docker exec clab-mpls-lab-phase1-R1 tcpdump -i eth1 -w /tmp/capture.pcap

# Capturer uniquement OSPF
docker exec clab-mpls-lab-phase1-R1 tcpdump -i eth1 'ip proto 89'

# Capturer BGP
docker exec clab-mpls-lab-phase1-R1 tcpdump -i eth1 'port 179'

# Capturer LDP
docker exec clab-mpls-lab-phase1-R1 tcpdump -i eth1 'tcp port 646'

# Copier la capture vers l'hôte
docker cp clab-mpls-lab-phase1-R1:/tmp/capture.pcap ./captures/
```

### Analyser avec Wireshark
```bash
# Ouvrir directement dans Wireshark
wireshark ./captures/capture.pcap &
```

## 🛠️ Dépannage

### Problèmes courants

#### Les routeurs ne démarrent pas
```bash
# Vérifier les logs
docker logs clab-mpls-lab-phase1-R1

# Vérifier l'état des conteneurs
docker ps -a | grep clab-mpls-lab

# Redémarrer un conteneur
docker restart clab-mpls-lab-phase1-R1
```

#### OSPF ne forme pas d'adjacence
```bash
# Vérifier que les interfaces sont up
docker exec clab-mpls-lab-phase1-R1 ip addr show

# Vérifier la configuration OSPF
docker exec clab-mpls-lab-phase1-R1 vtysh -c "show running-config"

# Vérifier les timers OSPF
docker exec clab-mpls-lab-phase1-R1 vtysh -c "show ip ospf interface eth1"

# Vérifier la connectivité réseau
docker exec clab-mpls-lab-phase1-R1 ping -c 3 10.0.12.2
```

#### LDP ne fonctionne pas
```bash
# Vérifier que MPLS est activé
docker exec clab-mpls-lab-phase1-R1 sysctl net.mpls.conf.eth1.input
docker exec clab-mpls-lab-phase1-R1 sysctl net.mpls.platform_labels

# Activer MPLS si nécessaire
docker exec clab-mpls-lab-phase1-R1 sysctl -w net.mpls.conf.eth1.input=1
docker exec clab-mpls-lab-phase1-R1 sysctl -w net.mpls.platform_labels=100000

# Vérifier la configuration LDP
docker exec clab-mpls-lab-phase1-R1 vtysh -c "show mpls ldp neighbor detail"
```

#### BGP VPNv4 ne s'établit pas
```bash
# Vérifier la connectivité avec le Route Reflector
docker exec clab-mpls-lab-phase1-R1 ping 5.5.5.5

# Vérifier la configuration BGP
docker exec clab-mpls-lab-phase1-R1 vtysh -c "show bgp neighbor 5.5.5.5"

# Vérifier les messages d'erreur
docker exec clab-mpls-lab-phase1-R1 vtysh -c "show bgp neighbor 5.5.5.5 | include Error"
```

## 🧹 Nettoyage

### Arrêter le lab
```bash
# Arrêter tous les conteneurs
sudo containerlab destroy -t topologies/topology-phase1-ospf.yml

# Vérifier que tout est arrêté
docker ps | grep clab-mpls-lab
```

### Nettoyer complètement
```bash
# Supprimer tous les conteneurs
docker rm -f $(docker ps -aq --filter "name=clab-mpls-lab")

# Supprimer les réseaux
docker network prune -f

# Supprimer les volumes
docker volume prune -f
```

## 📝 Configuration Interactive

### Modifier la configuration en live
```bash
# Accéder au routeur
docker exec -it clab-mpls-lab-phase1-R1 vtysh

# Entrer en mode configuration
R1# configure terminal

# Modifier OSPF
R1(config)# router ospf
R1(config-router)# auto-cost reference-bandwidth 100000

# Modifier MPLS
R1(config)# mpls ldp
R1(config-ldp)# address-family ipv4
R1(config-ldp-af)# label local allocate host-routes

# Sauvegarder
R1(config)# exit
R1# write memory

# Ou sauvegarder dans un fichier
R1# write file /etc/frr/frr.conf.backup
```

### Voir la configuration courante
```bash
# Configuration complète
docker exec clab-mpls-lab-phase1-R1 vtysh -c "show running-config"

# Configuration OSPF uniquement
docker exec clab-mpls-lab-phase1-R1 vtysh -c "show running-config | section ospf"

# Configuration MPLS uniquement
docker exec clab-mpls-lab-phase1-R1 vtysh -c "show running-config | section mpls"

# Configuration BGP uniquement
docker exec clab-mpls-lab-phase1-R1 vtysh -c "show running-config | section bgp"
```

## 📈 Monitoring Continu

### Monitoring en temps réel
```bash
# Surveiller les voisins OSPF
watch -n 2 "docker exec clab-mpls-lab-phase1-R1 vtysh -c 'show ip ospf neighbor'"

# Surveiller les labels MPLS
watch -n 2 "docker exec clab-mpls-lab-phase1-R2 vtysh -c 'show mpls table'"

# Surveiller la connectivité
watch -n 1 "docker exec clab-mpls-lab-phase1-Site-A ping -c 1 192.168.4.10"
```

### Logs en temps réel
```bash
# Voir les logs d'un routeur
docker logs -f clab-mpls-lab-phase1-R1

# Logs FRR spécifiques
docker exec clab-mpls-lab-phase1-R1 tail -f /var/log/frr/frr.log
```

## 🎯 Commandes Essentielles par Fonctionnalité

### OSPF
- `show ip ospf neighbor` - Voisins
- `show ip ospf database` - Base de données
- `show ip route ospf` - Routes apprises
- `show ip ospf interface` - Interfaces actives

### MPLS/LDP
- `show mpls ldp neighbor` - Voisins LDP
- `show mpls ldp binding` - Bindings labels
- `show mpls table` - Table de commutation

### BGP
- `show bgp summary` - Résumé des pairs
- `show bgp ipv4 vpn` - Routes VPNv4
- `show ip route vrf <VRF>` - Routes par VRF

### Système
- `show version` - Version FRR
- `show interfaces brief` - État interfaces
- `show ip route` - Table de routage complète

---

**💡 Astuce**: Créez des alias pour les commandes fréquentes:
```bash
alias r1='docker exec -it clab-mpls-lab-phase1-R1 vtysh'
alias r2='docker exec -it clab-mpls-lab-phase1-R2 vtysh'
alias sa='docker exec -it clab-mpls-lab-phase1-Site-A'
```