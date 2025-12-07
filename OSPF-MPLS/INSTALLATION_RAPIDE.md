# 🚀 Guide d'Installation Rapide - Laboratoire MPLS

## ⚡ Installation en 5 Minutes

### Étape 1: Prérequis Système
```bash
# Vérifier votre système
cat /etc/os-release
free -h  # Minimum 16 GB RAM
df -h    # Minimum 20 GB espace disque
```

### Étape 2: Installer Docker
```bash
# Installation automatique
curl -fsSL https://get.docker.com | sh

# Ajouter votre utilisateur au groupe docker
sudo usermod -aG docker $USER

# Appliquer les changements (ou redémarrer)
newgrp docker

# Vérifier l'installation
docker --version
docker run hello-world
```

### Étape 3: Installer ContainerLab
```bash
# Installation automatique
bash -c "$(curl -sL https://get.containerlab.dev)"

# Vérifier l'installation
containerlab version
```

### Étape 4: Créer la Structure du Projet
```bash
# Créer le répertoire principal
mkdir -p ~/mpls-lab
cd ~/mpls-lab

# Créer la structure
mkdir -p configs/{phase1-ospf,phase2-mpls,phase3-mpls-te,phase4-sdn,phase5-nfv}
mkdir -p scripts
mkdir -p topologies
mkdir -p docs
mkdir -p captures

# Vérifier la structure
tree -L 2
```

### Étape 5: Copier les Fichiers du Projet

Vous devez maintenant placer tous les fichiers artifacts dans les bons répertoires:

```
~/mpls-lab/
├── README.md
├── COMMANDES_PRATIQUES.md
├── INSTALLATION_RAPIDE.md
├── topologies/
│   └── topology-phase1-ospf.yml
├── scripts/
│   ├── generate-phase1-configs.sh
│   ├── generate-phase2-configs.sh
│   ├── deploy-phase1.sh
│   ├── verify-ospf.sh
│   ├── verify-mpls.sh
│   ├── performance-tests.py
│   └── master-deploy.sh
└── configs/
    └── (sera généré automatiquement)
```

### Étape 6: Rendre les Scripts Exécutables
```bash
chmod +x scripts/*.sh
chmod +x scripts/*.py
```

### Étape 7: Lancer le Déploiement Automatique
```bash
# Option 1: Mode interactif
bash scripts/master-deploy.sh

# Option 2: Déploiement automatique complet
bash scripts/master-deploy.sh auto
```

---

## 📋 Checklist de Vérification Post-Installation

### ✅ Vérifications Docker
```bash
# Docker fonctionne
docker ps

# Images téléchargées
docker images | grep -E "frr|alpine"
```

### ✅ Vérifications ContainerLab
```bash
# Lab déployé
sudo containerlab inspect

# Conteneurs actifs
docker ps | grep clab-mpls
```

### ✅ Vérifications Réseau
```bash
# OSPF fonctionne
docker exec clab-mpls-lab-phase1-R1 vtysh -c "show ip ospf neighbor"

# Connectivité
docker exec clab-mpls-lab-phase1-Site-A ping -c 3 192.168.4.10
```

---

## 🎯 Démarrage Rapide des Phases

### Phase 1: OSPF (Temps: ~5 minutes)
```bash
# Générer configs
cd scripts
bash generate-phase1-configs.sh

# Déployer
cd ..
sudo containerlab deploy -t topologies/topology-phase1-ospf.yml

# Attendre 60 secondes puis vérifier
sleep 60
bash scripts/verify-ospf.sh
```

### Phase 2: MPLS (Temps: ~10 minutes)
```bash
# Générer configs MPLS
cd scripts
bash generate-phase2-configs.sh

# Redéployer
cd ..
sudo containerlab destroy -t topologies/topology-phase1-ospf.yml
sudo containerlab deploy -t topologies/topology-phase1-ospf.yml

# Activer MPLS sur kernel
for r in R1 R2 R3 R4 R5 R6 R7 R8; do
  docker exec clab-mpls-lab-phase1-$r sysctl -w net.mpls.conf.lo.input=1
  docker exec clab-mpls-lab-phase1-$r sysctl -w net.mpls.platform_labels=100000
  for iface in eth1 eth2 eth3 eth4; do
    docker exec clab-mpls-lab-phase1-$r sysctl -w net.mpls.conf.$iface.input=1 2>/dev/null || true
  done
done

# Attendre 90 secondes puis vérifier
sleep 90
bash scripts/verify-mpls.sh
```

---

## 🔧 Dépannage Express

### Problème: Docker ne démarre pas
```bash
# Vérifier le service
sudo systemctl status docker

# Redémarrer
sudo systemctl restart docker

# Voir les logs
sudo journalctl -u docker -n 50
```

### Problème: Permission refusée
```bash
# Vérifier votre groupe
groups

# Si docker n'y est pas
sudo usermod -aG docker $USER
newgrp docker
```

### Problème: Lab ne démarre pas
```bash
# Nettoyer complètement
sudo containerlab destroy -t topologies/topology-phase1-ospf.yml
docker system prune -af
docker volume prune -f

# Redéployer
sudo containerlab deploy -t topologies/topology-phase1-ospf.yml
```

### Problème: Pas de connectivité
```bash
# Vérifier interfaces
docker exec clab-mpls-lab-phase1-R1 ip addr

# Vérifier routage
docker exec clab-mpls-lab-phase1-R1 ip route

# Vérifier OSPF
docker exec clab-mpls-lab-phase1-R1 vtysh -c "show ip ospf neighbor"

# Redémarrer un routeur
docker restart clab-mpls-lab-phase1-R1
```

---

## 📝 Commandes les Plus Utilisées

### Accès Routeurs
```bash
# CLI FRR
docker exec -it clab-mpls-lab-phase1-R1 vtysh

# Shell
docker exec -it clab-mpls-lab-phase1-R1 bash

# Commande unique
docker exec clab-mpls-lab-phase1-R1 vtysh -c "show ip ospf neighbor"
```

### Tests Basiques
```bash
# Ping
docker exec clab-mpls-lab-phase1-Site-A ping -c 5 192.168.4.10

# Traceroute
docker exec clab-mpls-lab-phase1-Site-A traceroute 192.168.4.10

# MTR
docker exec clab-mpls-lab-phase1-Site-A mtr -r -c 10 192.168.4.10
```

### Vérifications OSPF
```bash
# Voisins
docker exec clab-mpls-lab-phase1-R1 vtysh -c "show ip ospf neighbor"

# Routes
docker exec clab-mpls-lab-phase1-R1 vtysh -c "show ip route ospf"

# Database
docker exec clab-mpls-lab-phase1-R1 vtysh -c "show ip ospf database"
```

### Vérifications MPLS
```bash
# Voisins LDP
docker exec clab-mpls-lab-phase1-R1 vtysh -c "show mpls ldp neighbor"

# Labels
docker exec clab-mpls-lab-phase1-R1 vtysh -c "show mpls ldp binding"

# Table MPLS
docker exec clab-mpls-lab-phase1-R2 vtysh -c "show mpls table"

# BGP VPNv4
docker exec clab-mpls-lab-phase1-R5 vtysh -c "show bgp ipv4 vpn summary"
```

### Gestion du Lab
```bash
# Inspecter
sudo containerlab inspect

# État conteneurs
docker ps | grep clab-mpls

# Logs
docker logs clab-mpls-lab-phase1-R1

# Détruire
sudo containerlab destroy -t topologies/topology-phase1-ospf.yml
```

---

## 🎓 Prochaines Étapes

### Pour Aller Plus Loin

1. **Documentation Complète**
   - Lisez `README.md` pour l'architecture complète
   - Consultez `COMMANDES_PRATIQUES.md` pour toutes les commandes

2. **Tests de Performance**
   ```bash
   python3 scripts/performance-tests.py
   ```

3. **Captures Réseau**
   ```bash
   # Capturer OSPF
   docker exec clab-mpls-lab-phase1-R1 tcpdump -i eth1 'ip proto 89' -w /tmp/ospf.pcap
   
   # Copier vers hôte
   docker cp clab-mpls-lab-phase1-R1:/tmp/ospf.pcap ./captures/
   
   # Analyser avec Wireshark
   wireshark ./captures/ospf.pcap
   ```

4. **Modification des Configurations**
   ```bash
   # Éditer
   docker exec -it clab-mpls-lab-phase1-R1 vtysh
   
   # En mode vtysh
   configure terminal
   router ospf
   area 0 range 10.0.0.0/16
   exit
   write memory
   ```

5. **Phase 3: MPLS-TE**
   - Configuration RSVP-TE
   - Tunnels explicites
   - Fast Reroute

6. **Phase 4: SDN**
   - Installation ONOS/ODL
   - Intégration OpenFlow
   - Automatisation via API REST

7. **Phase 5: NFV**
   - Déploiement VNF
   - Orchestration
   - Service Chaining

---


### Ressources
- **Documentation FRR**: https://docs.frrouting.org/
- **ContainerLab Docs**: https://containerlab.dev/
- **OSPF RFC 2328**: https://www.rfc-editor.org/rfc/rfc2328
- **MPLS RFC 3031**: https://www.rfc-editor.org/rfc/rfc3031

### Commandes de Debug
```bash
# Logs détaillés
docker logs --tail 100 clab-mpls-lab-phase1-R1

# État du système
docker exec clab-mpls-lab-phase1-R1 top

# Processus FRR
docker exec clab-mpls-lab-phase1-R1 ps aux | grep frr

# Interfaces réseau
docker exec clab-mpls-lab-phase1-R1 ip -s link

# Table de routage kernel
docker exec clab-mpls-lab-phase1-R1 ip route
```

---