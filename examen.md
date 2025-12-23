# EXAMEN - RÉSEAUX AVANCÉS (MPLS, SDN, TOPOLOGIE ENTREPRISE)
## Master RSD - 2025
### USSIT / École d'Ingénierie

---

## **CAS D'ÉTUDE : MODERNISATION D'UN RÉSEAU MULTI-SITE POUR UNE ENTREPRISE AGRO-INDUSTRIELLE**

### **Contexte Réel**

**TechAgro Solutions** est une entreprise agro-industrielle opérant 4 sites :
- **Site Principal (Alger)** : Siège, centre de données, ERP
- **Site Production (Béjaïa)** : Usine de transformation, capteurs IoT, système de supervision
- **Site Distribution (Oran)** : Centre logistique, gestion d'inventaire
- **Site Commercial (Constantine)** : Ventes, relation clients, télétravail hybride

L'entreprise a actuellement une infrastructure basée sur :
- Connexion Internet à deux FAI (Dual-ISP) via deux pare-feu redondants
- Routing statique entre sites
- Pas de qualité de service (QoS)
- Services réseau fragmentés (DNS, DHCP, Active Directory en mode legacy)
- Tolérance aux pannes insuffisante
- Sécurité réseau basique

**Problématiques identifiées** :
1. Latence importante entre sites (200-300ms) → Impact sur ERP temps réel
2. Capteurs IoT à Béjaïa non intégrés dans réseau sécurisé
3. Ruptures de service lors de pannes ISP → Impact business critique
4. Pas de segmentation réseau → Risques de sécurité
5. Gestion manuelle des services → Coûts opérationnels élevés

---

## **QUESTIONS D'EXAMEN**

### **PARTIE 1 : DIAGNOSTIQUE ET PLANIFICATION (7 pts)**

**Question 1.1 (3 pts)** - *Topologie et Services Réseau*

Décrivez une **architecture réseau d'entreprise optimale** pour TechAgro Solutions incluant :

a) **Topologie physique** (détaillez les composants de chaque site : switchs, routeurs, pare-feux, serveurs)

b) **Topologie logique** (segmentation par VLAN, concept de Zero Trust, isolation des zones)

c) **Services réseau fondamentaux obligatoires** et justifiez chaque choix parmi :
   - DNS (autorité locale + sécurité DNSSEC)
   - DHCP (configuration centralisée multi-site)
   - NTP (synchronisation temporelle)
   - LDAP/Active Directory (authentification unifiée)
   - SNMP/Syslog (monitoring distribué)
   - NetFlow (analysis du trafic)

**Critères d'évaluation** :
- Schéma clair incluant les 4 sites avec connectivité Dual-ISP
- Identification des équipements clés (ABR, PE, P, Core switches)
- Justification des services basée sur contexte métier

---

**Question 1.2 (2 pts)** - *Protocoles de Routage Avancés*

TechAgro doit choisir entre **OSPF**, **EIGRP** et **BGP** pour son backbone. 

a) **Comparez ces trois protocoles** selon :
   - Type (IGP/EGP)
   - Convergence
   - Métrique
   - Compatibilité fabricant
   - Scalabilité pour 4 sites

b) **Proposez la meilleure stratégie** combinée et justifiez (ex: OSPF en interne + BGP vers FAI)

---

**Question 1.3 (2 pts)** - *Haute Disponibilité et Redondance*

a) **Proposez un schéma de redondance** pour :
   - Les deux FAI (Dual-ISP failover automatique)
   - Les pare-feux (cascade ou redondance active-passive)
   - Les switches de cœur (LACP, spanning-tree, redundance)
   - Les serveurs critiques

b) **Définissez les objectifs** :
   - RTO (Recovery Time Objective) en minutes
   - RPO (Recovery Point Objective) en minutes
   - Disponibilité cible en pourcentage

---

### **PARTIE 2 : CONFIGURATION ET IMPLÉMENTATION MPLS/MPLS-TE (8 pts)**

**Question 2.1 (3 pts)** - *Architecture MPLS*

Pour accélérer le routage inter-site et appliquer la QoS, TechAgro envisage **MPLS avec MPLS-TE**.

a) **Décrivez l'architecture MPLS complète** :
   - Rôles des routeurs : CE (Customer Edge), PE (Provider Edge), P (Provider Core)
   - Distribution des labels : LDP vs RSVP-TE
   - MPLS VPN Layer 3 pour les clients critiques

b) **Expliquez MPLS-TE (Traffic Engineering)** :
   - Création de tunnels explicites
   - Réservation RSVP-TE de bande passante
   - Optimisation versus routage classique OSPF

c) **Quel impact sur les performances** ?
   - Réduction de latence (coût constant vs plus court chemin)
   - Priorisation du trafic ERP (classe AF41 DiffServ)
   - Résilience des tunnels en cas de panne

**Critères d'évaluation** :
- Distinction claire CE/PE/P et rôles dans réseau
- Compréhension de la distribution de labels et LSP
- Démontre l'intérêt de MPLS-TE vs OSPF simple

---

**Question 2.2 (2 pts)** - *Configuration MPLS/QoS*

Vous configurer un routeur PE1 (Alger) connecté à un P1 (relais).

Fournissez les **étapes de configuration** (pseudo-code ou syntaxe Cisco IOS) pour :

a) **Activation MPLS** :
   - Activation MPLS sur interface (label switching)
   - Configuration LDP ou RSVP-TE
   - Annonce des loopbacks en tant que Router-ID

b) **Tunnel MPLS-TE** de Alger vers Béjaïa (via relai) :
   - Tunnel explicite avec bande passante réservée 100 Mbps
   - Chemin obligatoire : PE1 → P1 → PE2
   - Priority EF (Expedited Forwarding) pour trafic critique

c) **QoS dans le tunnel** :
   - Marquage DSCP (EF pour ERP, AF41 pour IoT, BE pour best-effort)
   - Classe of Service en tunnels MPLS

---

**Question 2.3 (2 pts)** - *Problème de Redistribution et Filtrage*

TechAgro maintient actuellement des routes EIGRP (legacy Cisco) mais veut migrer progressivement vers OSPF.

a) **Configurez une redistribution EIGRP ↔ OSPF** sans risque de boucles :
   - Utilisez route-maps et prefix-lists
   - Taggez les routes originaires d'EIGRP
   - Empêchez les boucles via filtres

b) **Décrivez les pièges courants** :
   - Perte de métrique
   - Suboptimalité des chemins
   - Convergence lente

---

**Question 2.4 (1 pt)** - *Split-Horizon et Stabilité Routage*

Expliquez le concept **Split-Horizon** dans EIGRP/RIP et pourquoi c'est crucial pour éviter les boucles. Quand le désactiver ?

---

### **PARTIE 3 : SEGMENTATION, SÉCURITÉ ET TOPOLOGIE (7 pts)**

**Question 3.1 (2 pts)** - *VLANs et Topologie Logique*

TechAgro doit segmenter son réseau par fonction.

Proposez une **table VLANs** incluant :

| VLAN ID | Nom | Subnets | Équipements | Routage Intra-VLAN | Filtrage |
|---------|-----|---------|-------------|-------------------|----------|
| 10 | ADMIN | 10.10.0.0/24 | Administrateurs, management | ? | ? |
| 20 | ERP | 10.20.0.0/24 | Serveurs ERP, utilisateurs Alger | ? | ? |
| 30 | IOT | 10.30.0.0/24 | Capteurs Béjaïa, gateway IoT | ? | ? |
| 40 | LOGISTIQUE | 10.40.0.0/24 | Serveurs inventaire Oran | ? | ? |
| 50 | VENTES | 10.50.0.0/24 | Commerciaux Constantine, télétravail | ? | ? |
| 60 | GUEST | 10.60.0.0/24 | Visiteurs, partenaires | ? | ? |
| 99 | MANAGEMENT | 10.99.0.0/24 | SSH/SNMP, Syslog | ? | ? |

Complétez pour chaque VLAN :
- Routage inter-VLAN (SVI, option 1)
- Filtrage ACL (qui peut communiquer vers qui)

Exemple partiel :
- VLAN 10 (ADMIN) → peut accéder à tous les VLANs
- VLAN 30 (IOT) → isolé, remontée seulement logs/données vers VLAN 20 (ERP)
- VLAN 50 (VENTES) → accès limité à VLAN 40 (inventaire) sur port 443 uniquement

**Critères** : Alignement avec Zero Trust security model, segmentation fonctionnelle claire

---

**Question 3.2 (2 pts)** - *ACL et Pare-Feu*

a) **Créez une ACL étendue** (Cisco) pour :
   - Autoriser SSH (port 22) de VLAN ADMIN (10.10.0.0/24) vers tous les routeurs
   - Bloquer Telnet (port 23) → tout
   - Autoriser HTTPS (port 443) de VLAN VENTES vers ERP seulement
   - Logs des tentatives de connexion bloquées

b) **Décrivez la philosophie de firewall** :
   - Approche default-deny (implicit deny)
   - Zones de sécurité (DMZ, interne, externe)
   - Filtrage stateful pour protocoles de routage

---

**Question 3.3 (2 pts)** - *Dual-ISP avec BGP/Routage Politique*

TechAgro est connectée à deux FAI :

```
[FAI1: AS 65001, 203.0.113.0/24] ------ PE1-Alger (AS 65100)
[FAI2: AS 65002, 198.51.100.0/24] ------ PE1-Alger (AS 65100)
```

a) **Configurez BGP** pour :
   - Peering avec FAI1 et FAI2
   - Annonce de la route par défaut (0.0.0.0/0) via les deux FAI
   - Failover automatique en cas de perte de session BGP

b) **Policy-Based Routing** : Comment router le trafic ERP critique via FAI1 et le trafic best-effort via FAI2 ?

c) **Prévention des faux positifs** : Empêchez TechAgro d'annoncer des routes qu'elle ne possède pas

---

**Question 3.4 (1 pt)** - *Topologie d'Entreprise Multi-Sites*

Selon l'activité "Maîtriser la topologie", décrivez les **éléments clés** d'une topologie d'entreprise moderne TechAgro :

- Connectivité **Dual-ISP** pour haute disponibilité
- Switchs de **cœur avec routage dynamique** (OSPF/BGP)
- Switchs de **distribution** pour segmentation VLAN
- Switchs d'**accès** pour utilisateurs
- **Placement des serveurs** en DMZ sécurisée
- **Redondance complète** (pas de SPOF - Single Point of Failure)

---

### **PARTIE 4 : MIGRATION VERS SDN/NFV (5 pts)**

**Question 4.1 (2 pts)** - *SDN (Software-Defined Networking)*

TechAgro explore **SDN (OpenFlow/ONOS)** pour automatiser son réseau.

a) **Expliquez la séparation SDN** :
   - Plan de contrôle (Controller : décisions de routage)
   - Plan de données (Switches OpenFlow : forwarding)

b) **Avantages pour TechAgro** vs réseau traditionnel :
   - Centralisation des politiques
   - Automatisation rapide
   - Flexibilité de reconfiguration

c) **Intégration SDN + MPLS** :
   - Rôle du contrôleur ODL/ONOS dans gestion des LSPs
   - API RESTCONF pour programmabilité
   - Orchestration dynamique des tunnels

---

**Question 4.2 (2 pts)** - *NFV (Network Functions Virtualization)*

TechAgro remplace ses pare-feux physiques (coûteux) par des **vFirewalls (NFV)**.

a) **Architecture NFV** :
   - VNF (Virtual Network Function) : vRouter, vFirewall, vLoadBalancer
   - NFVI (infrastructure) : serveurs hyperviseur (KVM/VMware)
   - Orchestrateur (OpenStack/OSM) : déploiement/scaling automatique

b) **Chaîne de service** (Service Chaining) :
   ```
   Trafic utilisateur → vRouter → vFirewall → vIDS (Suricata) → Serveur ERP
   ```
   Comment assurer un cheminement transparent (L3 unchanged) ?

c) **Avantages résilience** :
   - Relancer un VNF échoué en 10s vs replacer firewall physique en 30min
   - Scaling horizontal en cas de charge élevée

d) **Défis** :
   - Performance (overhead virtualisation)
   - Gestion d'état (conntrack, session firewall)
   - Latence additionnelle

---

**Question 4.3 (1 pt)** - *Relation SDN + NFV*

Expliquez comment **SDN et NFV sont complémentaires** :
- SDN = contrôle réseau programmable
- NFV = fonctions réseau virtualisées
- Ensemble = infrastructure agile à 100%

---

### **PARTIE 5 : SERVICES RÉSEAU INTÉGRÉS (6 pts)**

**Question 5.1 (2 pts)** - *DNS, DHCP, LDAP Avancés*

a) **Architecture LDAP/Active Directory** pour TechAgro :
   - Serveur LDAP maître (Alger)
   - Répliques (Béjaïa, Oran, Constantine)
   - DN (Distinguished Names) complets pour chaque utilisateur
   - Intégration avec authentification RADIUS pour équipements réseau

b) **DHCP multi-site** :
   - Pool DHCP central (Alger)
   - DHCP relay (ip helper-address) sur chaque site
   - Réservations pour serveurs critiques
   - Options DHCP : Gateway, DNS, NTP, domain-name

c) **Sécurisation** :
   - DNSSEC pour éviter DNS spoofing
   - Authentification RADIUS/TACACS+ pour SSH des routeurs
   - Kerberos pour SSO (Single Sign-On) utilisateurs

---

**Question 5.2 (2 pts)** - *Monitoring et Supervision (SNMP, Syslog, NetFlow)*

TechAgro déploie une supervision centralisée avec **Prometheus + Grafana**.

a) **Architecture SNMP** :
   - Collecteur central (Alger)
   - SNMPv3 sécurisé (authentification + chiffrement)
   - MIB (Management Information Base) : quelles informations collecter ?
   - Seuils d'alerte (interface down, CPU >80%, bande passante saturée)

b) **Syslog centralisé** :
   - Serveur Syslog (Alger)
   - Niveaux de sévérité à monitorer
   - Alertes temps réel (mail/SMS) pour incidents critiques

c) **NetFlow/sFlow** pour analyse trafic :
   - Détection anomalies (DDoS, exfiltration de données)
   - Top applications consommant bande passante
   - Identification des conversations de longue durée

---

**Question 5.3 (2 pts)** - *Authentification et Sécurité Protocoles*

a) **Authentification multi-niveaux** :
   - RADIUS pour accès réseau (802.1X sur ports switchs)
   - TACACS+ pour équipements réseau (routeurs/switchs)
   - Kerberos pour utilisateurs domaine
   - OAuth/SAML pour accès web/cloud

b) **Sécurisation des protocoles de routage** :
   - Authentification MD5 OSPF (clé pré-partagée)
   - BGP MD5 TCP option (authentification de session)
   - Filtrage des peers non attendus
   - TTL (Time To Live) security pour OSPF/BGP (prevent spoofing)

c) **VPN et chiffrement inter-sites** :
   - IPSec comme backup si MPLS-TE échoue
   - Configuration IKEv2 + AES-256
   - Perfect Forward Secrecy (PFS)

---

### **PARTIE 6 : MODÉLISATION ET OPTIMISATION GLOBALE (5 pts)**

**Question 6.1 (3 pts)** - *Modèle Mathématique/Fonctionnel*

Modélisez le processus de **planification et optimisation du réseau TechAgro** en intégrant :

a) **Variables de décision** :
   - Capacité de chaque lien (bande passante)
   - Nombre de tunnels MPLS-TE
   - Allocation des VLANs
   - Placement des serveurs
   - QoS classes et priorités

b) **Contraintes** :
   - Débit utilisateur ≤ Capacité lien
   - SLA : latence < 100ms intra-site, < 150ms inter-site
   - Mobilité et handover < 1s (pour utilisateurs mobiles)
   - Taux de perte < 0.1%
   - Convergence OSPF/BGP < 50ms en cas de panne

c) **Fonction objectif** (minimiser) :
   - Coût total de propriété (équipements + ISP)
   - Énergie consommée
   - Complexité opérationnelle

Proposez des **relations** (formules) pour :
1. Lien entre capacité de lien et charge signalisation
2. Lien entre bande passante et facteur de mobilité (handovers fréquents = overhead)
3. Lien entre taux de couverture et rayon de couverture (Wi-Fi dans bâtiments)

---

**Question 6.2 (2 pts)** - *Processus de Planification Complet*

Décrivez le **processus itératif complet** de conception du réseau TechAgro :

1. **Modélisation initiale** : Capture des besoins (capacité, latence, SLA)
2. **Configuration initiale** : Adressage IP, topologie physique
3. **Simulation/Validation** : Tests dans GNS3/Containerlab
4. **Optimisation** : Ajustement des chemins, tunnel MPLS-TE, QoS
5. **Redimensionnement** : Augmentation bande passante si dépassement
6. **Re-planification** : Itération suite aux mesures réelles

Intégrez les concepts clés :
- Variables de planification : capacité, débit, SLA, mobilité, propagation, chevauchement
- Données : couverture requise, bilan de liaison, perte sur trajet
- Perte vs gain : seuil de perte acceptable, seuil de sécurité, gain d'antenne (si Wi-Fi)
- Itération et boucle feedback

---

## **QUESTIONS TRANSVERSALES (2 pts)**

**Question Synthèse** :

Pour **TechAgro Solutions**, proposez une **matrice décisionnelle** :

| Technologie | Avantage | Inconvénient | Priorité d'implémentation | Coût |
|-------------|---------|-------------|-------------------------|------|
| Dual-ISP + BGP | Failover automatique | Complexité config | Phase 1 (mois 1) | Moyen |
| OSPF backbone | Fast convergence | Scalabilité limitée | Phase 1 (mois 1) | Bas |
| MPLS-TE | Optimisation latence | Coût équipements | Phase 2 (mois 3-6) | Haut |
| VLANs + VRRP | Segmentation + HA | Management complexe | Phase 1 (mois 1) | Bas |
| LDAP + RADIUS | Authentification centralisée | Dépendance LDAP | Phase 1 (mois 1) | Moyen |
| SDN + NFV | Automatisation, flexibilité | Immaturité opérationnelle | Phase 3 (mois 9-12) | Très haut |

Justifiez les phases et dépendances (ex: SDN nécessite MPLS stabiliisé).

---

## **CRITÈRES D'ÉVALUATION GLOBAUX**

### Note Finale = 40 pts

| Domaine | Points | Critères |
|---------|--------|----------|
| Compréhension architecturale | 10 | Schémas, composants clés, justifications |
| Routage et MPLS | 8 | Configuration, MPLS-TE, résilience |
| Sécurité et segmentation | 7 | VLANs, ACLs, authentification, Zero Trust |
| Services réseaux | 6 | DNS, DHCP, monitoring, intégration |
| SDN/NFV et innovation | 5 | Comprehension des technologies futures |
| Modélisation et optimisation | 4 | Mathématique, processus itératif |

### Barème Notation

- **16-20 pts** (A) : Maîtrise complète, bonnes justifications, schémas détaillés
- **14-16 pts** (B) : Bonne compréhension, quelques lacunes mineures
- **12-14 pts** (C) : Compréhension satisfaisante, erreurs corrigeables
- **10-12 pts** (D) : Compréhension basique, lacunes significatives
- **< 10 pts** (F) : Lacunes majeures, concepts mal assimilés

---

## **LIVRABLES ATTENDUS**

1. **Réponses détaillées** à chaque question (texte + pseudo-code)
2. **Schémas** (topologie physique + logique) : Dessinez ou utilisez outils comme Draw.io/Mermaid
3. **Table d'adressage** (IPv4/IPv6, VLAN, VRF si applicable)
4. **Configurations exemples** (Cisco IOS, Nokia SR Linux, ou pseudo-syntaxe)
5. **Justifications métier** pour chaque choix technologique
6. **Analyse comparatives** (OSPF vs MPLS, SDN vs traditionnel, etc.)

---

## **DURÉE ET CONDITIONS**

- **Durée** : 3 heures
- **Documents autorisés** : Vos notes de cours, cheatsheets protocolaires
- **Pas de** : Connexion internet (sauf documents offline), collaboration
- **Remise** : PDF ou Markdown formaté, noms fichiers = NOM_PRENOM_ExamReseaux2025.pdf

---

## **BONUS (jusqu'à +3 pts)**

- [ ] Dessinez une topologie complète TechAgro avec tous les composants (switchs, routeurs, pare-feux, serveurs)
- [ ] Proposez un script Python (NAPALM/Paramiko) pour automatiser la config des routeurs
- [ ] Comparez les outils (GNS3 vs Containerlab vs Mininet) pour laborer cette architecture
- [ ] Définissez un plan de test de résilience (chaos engineering) avec métriques mesurables
- [ ] Incluez un coût détaillé (CapEx + OpEx 3 ans) pour chaque phase

---

**Bonne chance! 🎓**
