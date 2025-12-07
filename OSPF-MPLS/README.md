# 🌐 Laboratoire Complet MPLS/MPLS-TE/SDN/NFV

## 📖 Description

Ce projet est un laboratoire pratique complet permettant de maîtriser l'évolution d'une infrastructure réseau d'entreprise moderne, depuis les protocoles de routage classiques (OSPF) jusqu'aux technologies émergentes (MPLS-TE, SDN, NFV).

## 🎯 Objectifs Pédagogiques

- ✅ Concevoir et déployer une architecture OSPF multi-area
- ✅ Implémenter MPLS avec distribution de labels (LDP)
- ✅ Déployer des MPLS VPN Layer 3
- ✅ Mettre en œuvre MPLS Traffic Engineering (MPLS-TE)
- ✅ Intégrer SDN avec un réseau MPLS existant
- ✅ Virtualiser des fonctions réseau (NFV)
- ✅ Mesurer et comparer les performances

## 🏗️ Architecture

### Phase 1: Backbone OSPF (8 routeurs)
```
         R1 -------- R2 -------- R3
         |           |           |
    [Area 2]    [Area 0]    [Area 1]
         |           |           |
         R8 ------- R5 -------- R4
         |           |           |
      Site-D     R6---R7      Site-A
                  |
               Site-B/C
```

### Phase 2: Migration vers MPLS
```
  PE1(R1) ---- P1(R2) ---- PE2(R3)
     |          |            |
  [Site-D]  [Core MPLS]  [Site-A]
     |          |            |
  PE4(R8) ---- P2(R5) ---- PE3(R4)
                |
             P3(R6)--P4(R7)
                |
             [Site-B/C]
```

**Rôles MPLS:**
- **PE (Provider Edge)**: R1, R3, R4, R8 - Gestion VPN clients
- **P (Provider Core)**: R2, R5, R6, R7 - Commutation de labels

## 🛠️ Technologies Utilisées

- **ContainerLab**: Orchestration de lab réseau
- **FRR (Free Range Routing)**: Stack de routage open-source
- **Docker**: Conteneurisation
- **OSPF**: Protocole de routage IGP
- **MPLS**: Multi-Protocol Label Switching
- **LDP**: Label Distribution Protocol
- **BGP**: Border Gateway Protocol (VPNv4)
- **RSVP-TE**: Réservation de ressources
- **Python**: Scripts d'automatisation et tests

## 📋 Prérequis

### Système
- **OS**: Linux (Ubuntu 20.04+, Debian 11+, ou similaire)
- **RAM**: 16 GB minimum (32 GB recommandé)
- **CPU**: 8 cœurs recommandés
- **Stockage**: 20 GB disponibles

### Logiciels
```bash
# Docker
curl -fsSL https://get.docker.com | sh

# ContainerLab
bash -c "$(curl -sL https://get.containerlab.dev)"

# Python 3 (pour les scripts de test)
sudo apt install python3 python3-pip

# Outils optionnels
sudo apt install wireshark mtr iperf3
```

## 🚀 Installation Rapide

### 1. Cloner et préparer le projet
```bash
# Créer la structure
mkdir -p ~/mpls-lab/{configs,scripts,docs,captures,topologies}
cd ~/mpls-lab

# Copier les fichiers du projet
# (Assurez-vous d'avoir tous les fichiers artifacts)
```

### 2. Rendre les scripts exécutables
```bash
chmod +x scripts/*.sh
chmod +x scripts/*.py
```

### 3. Télécharger l'image FRR
```bash
docker pull frrouting/frr:latest
```

## 📚 Guide d'Utilisation

### Phase 1: OSPF Multi-Area

#### 1. Générer les configurations
```bash
cd scripts
bash generate-phase1-configs.sh
cd ..
```

#### 2. Déployer le laboratoire
```bash
sudo containerlab deploy -t topologies/topology-phase1-ospf.yml
```

#### 3. Vérifier OSPF
```bash
# Script automatique
bash scripts/verify-ospf.sh

# Ou manuellement
docker exec -it clab-mpls-lab-phase1-R1 vtysh -c "show ip ospf neighbor"
```

#### 4. Tests de connectivité
```bash
# Ping Site-A → Site-D
docker exec clab-mpls-lab-phase1-Site-A ping -c 5 192.168.4.10

# Traceroute
docker exec clab-mpls-lab-phase1-Site-A traceroute 192.168.4.10
```

### Phase 2: Migration MPLS

#### 1. Générer les configurations MPLS
```bash
cd scripts
bash generate-phase2-configs.sh
cd ..
```

#### 2. Redéployer avec MPLS
```bash
# Détruire le lab actuel
sudo containerlab destroy -t topologies/topology-phase1-ospf.yml

# Redéployer avec nouvelles configs
sudo containerlab deploy -t topologies/topology-phase1-ospf.yml
```

#### 3. Vérifier MPLS
```bash
# Script automatique
bash scripts/verify-mpls.sh

# Vérifications manuelles
docker exec clab-mpls-lab-phase1-R1 vtysh -c "show mpls ldp neighbor"
docker exec clab-mpls-lab-phase1-R2 vtysh -c "show mpls table"
docker exec clab-mpls-lab-phase1-R5 vtysh -c "show bgp ipv4 vpn summary"
```

#### 4. Tests VPN
```bash
# VPN-RED: Site-A → Site-D
docker exec clab-mpls-lab-phase1-Site-A ping -c 5 192.168.4.10

# Vérifier isolation VPN (doit échouer)
docker exec clab-mpls-lab-phase1-Site-A ping -c 3 192.168.3.10
```

### Tests de Performance

#### Tests automatiques
```bash
cd scripts
python3 performance-tests.py
```

#### Tests manuels
```bash
# Latence
docker exec clab-mpls-lab-phase1-Site-A ping -c 100 192.168.4.10

# Bande passante
docker exec -d clab-mpls-lab-phase1-Site-D iperf3 -s
docker exec clab-mpls-lab-phase1-Site-A iperf3 -c 192.168.4.10 -t 10
```

## 📁 Structure du Projet

```
mpls-lab/
├── README.md                          # Ce fichier
├── COMMANDES_PRATIQUES.md            # Guide des commandes
├── topologies/
│   └── topology-phase1-ospf.yml      # Topologie ContainerLab
├── configs/
│   ├── phase1-ospf/                  # Configurations OSPF
│   │   ├── R1.conf
│   │   ├── R2.conf
│   │   └── ...
│   ├── phase2-mpls/                  # Configurations MPLS
│   │   ├── R1.conf
│   │   └── ...
│   └── phase3-mpls-te/               # Configurations MPLS-TE
├── scripts/
│   ├── generate-phase1-configs.sh    # Génération configs OSPF
│   ├── generate-phase2-configs.sh    # Génération configs MPLS
│   ├── deploy-phase1.sh              # Déploiement automatique
│   ├── verify-ospf.sh                # Vérification OSPF
│   ├── verify-mpls.sh                # Vérification MPLS
│   └── performance-tests.py          # Tests de performance
├── docs/
│   └── rapport-final.md              # Documentation finale
└── captures/
    └── *.pcap                        # Captures réseau
```

## 🔍 Commandes Essentielles

### Gestion du Lab
```bash
# Déployer
sudo containerlab deploy -t topologies/topology-phase1-ospf.yml

# Inspecter
sudo containerlab inspect -t topologies/topology-phase1-ospf.yml

# Détruire
sudo containerlab destroy -t topologies/topology-phase1-ospf.yml
```

### Accès aux Routeurs
```bash
# Mode CLI (vtysh)
docker exec -it clab-mpls-lab-phase1-R1 vtysh

# Mode bash
docker exec -it clab-mpls-lab-phase1-R1 bash

# Commande unique
docker exec clab-mpls-lab-phase1-R1 vtysh -c "show ip ospf neighbor"
```

### Vérifications Rapides
```bash
# OSPF
docker exec clab-mpls-lab-phase1-R1 vtysh -c "show ip ospf neighbor"

# MPLS
docker exec clab-mpls-lab-phase1-R1 vtysh -c "show mpls ldp neighbor"
docker exec clab-mpls-lab-phase1-R2 vtysh -c "show mpls table"

# BGP
docker exec clab-mpls-lab-phase1-R5 vtysh -c "show bgp summary"

# VRF
docker exec clab-mpls-lab-phase1-R1 vtysh -c "show ip route vrf VPN-RED"
```

## 📊 Métriques à Mesurer

### Latence
```bash
docker exec clab-mpls-lab-phase1-Site-A ping -c 100 192.168.4.10 | tail -1
```

### Bande Passante
```bash
# Serveur
docker exec -d clab-mpls-lab-phase1-Site-D iperf3 -s

# Client
docker exec clab-mpls-lab-phase1-Site-A iperf3 -c 192.168.4.10 -t 10
```

### Convergence
```bash
# Désactiver interface
docker exec clab-mpls-lab-phase1-R2 ip link set eth1 down

# Mesurer avec ping
docker exec clab-mpls-lab-phase1-Site-A ping -i 0.2 192.168.4.10

# Réactiver
docker exec clab-mpls-lab-phase1-R2 ip link set eth1 up
```

## 🐛 Dépannage

### Le lab ne démarre pas
```bash
# Vérifier Docker
sudo systemctl status docker

# Voir les logs
docker logs clab-mpls-lab-phase1-R1

# Nettoyer et recommencer
sudo containerlab destroy -t topologies/topology-phase1-ospf.yml
docker system prune -f
sudo containerlab deploy -t topologies/topology-phase1-ospf.yml
```

### OSPF ne forme pas d'adjacences
```bash
# Vérifier interfaces
docker exec clab-mpls-lab-phase1-R1 ip addr show

# Vérifier OSPF
docker exec clab-mpls-lab-phase1-R1 vtysh -c "show ip ospf interface"

# Vérifier connectivité
docker exec clab-mpls-lab-phase1-R1 ping 10.0.12.2
```

### MPLS ne fonctionne pas
```bash
# Activer MPLS sur le kernel
docker exec clab-mpls-lab-phase1-R1 sysctl -w net.mpls.conf.eth1.input=1
docker exec clab-mpls-lab-phase1-R1 sysctl -w net.mpls.platform_labels=100000

# Vérifier LDP
docker exec clab-mpls-lab-phase1-R1 vtysh -c "show mpls ldp neighbor detail"
```

## 📖 Documentation Supplémentaire

- [COMMANDES_PRATIQUES.md](./COMMANDES_PRATIQUES.md) - Guide complet des commandes
- [RFC 3031](https://www.rfc-editor.org/rfc/rfc3031.html) - MPLS Architecture
- [RFC 4364](https://www.rfc-editor.org/rfc/rfc4364.html) - BGP/MPLS IP VPNs
- [Documentation FRR](https://docs.frrouting.org/) - FRRouting

## 🤝 Contribution

Ce projet est à des fins éducatives. Les contributions sont les bienvenues:
1. Fork le projet
2. Créez une branche (`git checkout -b feature/amelioration`)
3. Committez vos changements (`git commit -m 'Ajout fonctionnalité'`)
4. Push vers la branche (`git push origin feature/amelioration`)
5. Ouvrez une Pull Request

## 📝 TODO

### Phase 3: MPLS-TE
- [ ] Configuration RSVP-TE
- [ ] Tunnels explicites
- [ ] Fast Reroute (FRR)
- [ ] Tests de résilience

### Phase 4: SDN
- [ ] Installation ONOS/OpenDaylight
- [ ] Intégration OpenFlow
- [ ] Path Computation Element (PCE)
- [ ] API REST pour gestion

### Phase 5: NFV
- [ ] Déploiement VNF (vRouter, vFirewall)
- [ ] Orchestration OSM
- [ ] Service Function Chaining
- [ ] Tests de performance VNF

## ⚠️ Notes Importantes

- **Ressources**: Ce lab nécessite des ressources significatives. Fermez les applications inutiles.
- **Permissions**: Certaines commandes nécessitent `sudo`.
- **Production**: Ce lab est à des fins éducatives uniquement.
- **Backup**: Sauvegardez vos configurations avant de faire des changements majeurs.

## 📧 Support

Pour toute question ou problème:
1. Consultez d'abord [COMMANDES_PRATIQUES.md](./COMMANDES_PRATIQUES.md)
2. Vérifiez les logs: `docker logs clab-mpls-lab-phase1-R1`
3. Cherchez dans la documentation FRR
4. Ouvrez une issue sur le projet

## 📄 Licence

Ce projet est fourni à des fins éducatives. Consultez les licences individuelles des composants utilisés (FRR, ContainerLab, etc.).

---

**🎓 Bon apprentissage et n'hésitez pas à expérimenter!**

**Créé pour le module de Réseaux Avancés** 🌐