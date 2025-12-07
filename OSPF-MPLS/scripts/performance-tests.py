#!/usr/bin/env python3
"""
Script de tests de performance pour comparer OSPF vs MPLS vs MPLS-TE vs SDN
Mesure: latence, gigue, perte de paquets, bande passante
"""

import subprocess
import json
import csv
import re
import time
from datetime import datetime
from statistics import mean, stdev

class NetworkPerformanceTester:
    def __init__(self):
        self.results = []
        self.lab_prefix = "clab-mpls-lab-phase1"
        
    def run_command(self, container, command):
        """Exécute une commande dans un conteneur"""
        try:
            result = subprocess.run(
                ["docker", "exec", f"{self.lab_prefix}-{container}"] + command.split(),
                capture_output=True,
                text=True,
                timeout=30
            )
            return result.stdout
        except Exception as e:
            print(f"❌ Erreur: {e}")
            return None
    
    def test_latency(self, source, target, count=100):
        """Mesure la latence avec ping"""
        print(f"  📊 Test de latence: {source} → {target} ({count} paquets)")
        
        output = self.run_command(source, f"ping -c {count} -i 0.2 {target}")
        
        if not output:
            return None
        
        # Parser les résultats
        stats_match = re.search(r'rtt min/avg/max/mdev = ([\d.]+)/([\d.]+)/([\d.]+)/([\d.]+)', output)
        packet_match = re.search(r'(\d+) packets transmitted, (\d+) received, ([\d.]+)% packet loss', output)
        
        if stats_match and packet_match:
            return {
                'min_ms': float(stats_match.group(1)),
                'avg_ms': float(stats_match.group(2)),
                'max_ms': float(stats_match.group(3)),
                'jitter_ms': float(stats_match.group(4)),
                'packet_loss_pct': float(packet_match.group(3)),
                'packets_sent': int(packet_match.group(1)),
                'packets_received': int(packet_match.group(2))
            }
        return None
    
    def test_bandwidth(self, source, target, duration=10):
        """Mesure la bande passante avec iperf3"""
        print(f"  🚀 Test de bande passante: {source} → {target} ({duration}s)")
        
        # Démarrer le serveur iperf3 sur la cible
        print(f"    Démarrage serveur iperf3 sur {target}...")
        subprocess.Popen(
            ["docker", "exec", "-d", f"{self.lab_prefix}-{target}", "iperf3", "-s"],
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL
        )
        
        time.sleep(2)  # Attendre que le serveur démarre
        
        # Exécuter le test depuis la source
        output = self.run_command(source, f"iperf3 -c {target} -t {duration} -J")
        
        # Arrêter le serveur
        subprocess.run(
            ["docker", "exec", f"{self.lab_prefix}-{target}", "pkill", "iperf3"],
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL
        )
        
        if not output:
            return None
        
        try:
            data = json.loads(output)
            return {
                'bandwidth_mbps': data['end']['sum_received']['bits_per_second'] / 1_000_000,
                'retransmits': data['end']['sum_sent']['retransmits'],
                'jitter_ms': data['end']['sum_received'].get('jitter_ms', 0)
            }
        except:
            return None
    
    def test_convergence(self, source, target, interface_to_disable, router):
        """Teste le temps de convergence après une panne"""
        print(f"  ⚡ Test de convergence: panne de {interface_to_disable} sur {router}")
        
        # Enregistrer l'heure de début
        start_time = time.time()
        
        # Désactiver l'interface
        self.run_command(router, f"ip link set {interface_to_disable} down")
        
        # Mesurer combien de temps avant que la connectivité soit rétablie
        packets_lost = 0
        convergence_time = None
        
        for i in range(60):  # Test pendant 60 secondes max
            result = subprocess.run(
                ["docker", "exec", f"{self.lab_prefix}-{source}", "ping", "-c", "1", "-W", "1", target],
                capture_output=True
            )
            
            if result.returncode != 0:
                packets_lost += 1
            else:
                if convergence_time is None:
                    convergence_time = time.time() - start_time
                    break
            
            time.sleep(1)
        
        # Réactiver l'interface
        self.run_command(router, f"ip link set {interface_to_disable} up")
        
        return {
            'convergence_time_s': convergence_time if convergence_time else None,
            'packets_lost': packets_lost
        }
    
    def run_all_tests(self, scenario_name, tests_config):
        """Exécute tous les tests pour un scénario donné"""
        print(f"\n{'='*60}")
        print(f"🧪 Scénario: {scenario_name}")
        print(f"{'='*60}")
        
        scenario_results = {
            'scenario': scenario_name,
            'timestamp': datetime.now().isoformat(),
            'tests': {}
        }
        
        # Test de latence
        if 'latency' in tests_config:
            for test in tests_config['latency']:
                key = f"{test['source']}_to_{test['target']}"
                result = self.test_latency(test['source'], test['target'], test.get('count', 100))
                scenario_results['tests'][f'latency_{key}'] = result
        
        # Test de bande passante
        if 'bandwidth' in tests_config:
            for test in tests_config['bandwidth']:
                key = f"{test['source']}_to_{test['target']}"
                result = self.test_bandwidth(test['source'], test['target'], test.get('duration', 10))
                scenario_results['tests'][f'bandwidth_{key}'] = result
        
        # Test de convergence
        if 'convergence' in tests_config:
            for test in tests_config['convergence']:
                key = f"{test['router']}_{test['interface']}"
                result = self.test_convergence(
                    test['source'], 
                    test['target'], 
                    test['interface'], 
                    test['router']
                )
                scenario_results['tests'][f'convergence_{key}'] = result
        
        self.results.append(scenario_results)
        return scenario_results
    
    def export_results(self, filename='performance_results.json'):
        """Exporte les résultats en JSON"""
        with open(filename, 'w') as f:
            json.dump(self.results, f, indent=2)
        print(f"\n✅ Résultats exportés vers: {filename}")
    
    def export_csv(self, filename='performance_results.csv'):
        """Exporte les résultats en CSV"""
        if not self.results:
            return
        
        with open(filename, 'w', newline='') as f:
            writer = csv.writer(f)
            
            # En-têtes
            writer.writerow([
                'Scenario', 'Test Type', 'Route',
                'Avg Latency (ms)', 'Jitter (ms)', 'Packet Loss (%)',
                'Bandwidth (Mbps)', 'Convergence Time (s)'
            ])
            
            # Données
            for result in self.results:
                scenario = result['scenario']
                for test_name, test_data in result['tests'].items():
                    if not test_data:
                        continue
                    
                    test_type = test_name.split('_')[0]
                    route = '_'.join(test_name.split('_')[1:])
                    
                    row = [scenario, test_type, route]
                    
                    if test_type == 'latency':
                        row.extend([
                            test_data.get('avg_ms', ''),
                            test_data.get('jitter_ms', ''),
                            test_data.get('packet_loss_pct', ''),
                            '', ''
                        ])
                    elif test_type == 'bandwidth':
                        row.extend([
                            '', '', '',
                            test_data.get('bandwidth_mbps', ''),
                            ''
                        ])
                    elif test_type == 'convergence':
                        row.extend([
                            '', '', '',
                            '',
                            test_data.get('convergence_time_s', '')
                        ])
                    
                    writer.writerow(row)
        
        print(f"✅ Résultats exportés vers: {filename}")
    
    def print_summary(self):
        """Affiche un résumé des résultats"""
        print(f"\n{'='*60}")
        print("📊 RÉSUMÉ DES TESTS DE PERFORMANCE")
        print(f"{'='*60}\n")
        
        for result in self.results:
            print(f"Scénario: {result['scenario']}")
            print("-" * 40)
            
            for test_name, test_data in result['tests'].items():
                if not test_data:
                    print(f"  ❌ {test_name}: ÉCHEC")
                    continue
                
                if 'latency' in test_name:
                    print(f"  📊 {test_name}:")
                    print(f"     Latence moy: {test_data['avg_ms']:.2f} ms")
                    print(f"     Gigue: {test_data['jitter_ms']:.2f} ms")
                    print(f"     Perte: {test_data['packet_loss_pct']:.2f}%")
                
                elif 'bandwidth' in test_name:
                    print(f"  🚀 {test_name}:")
                    print(f"     Bande passante: {test_data['bandwidth_mbps']:.2f} Mbps")
                
                elif 'convergence' in test_name:
                    print(f"  ⚡ {test_name}:")
                    conv_time = test_data['convergence_time_s']
                    if conv_time:
                        print(f"     Temps de convergence: {conv_time:.2f} s")
                        print(f"     Paquets perdus: {test_data['packets_lost']}")
                    else:
                        print(f"     ❌ Pas de convergence!")
            
            print()


def main():
    """Fonction principale"""
    tester = NetworkPerformanceTester()
    
    # Configuration des tests
    tests_config = {
        'latency': [
            {'source': 'Site-A', 'target': '192.168.4.10', 'count': 100},  # Site-A → Site-D
            {'source': 'Site-A', 'target': '192.168.3.10', 'count': 100},  # Site-A → Site-B
        ],
        'bandwidth': [
            {'source': 'Site-A', 'target': '192.168.4.10', 'duration': 10},
        ],
        # Décommenter pour tester la convergence (destructif!)
        # 'convergence': [
        #     {'source': 'Site-A', 'target': '192.168.4.10', 'interface': 'eth1', 'router': 'R2'},
        # ]
    }
    
    # Exécuter les tests
    print("🚀 Démarrage des tests de performance...")
    print("⚠️  Assurez-vous que le lab est déployé et opérationnel!\n")
    
    # Installer iperf3 sur les sites si nécessaire
    print("📦 Installation de iperf3...")
    for site in ['Site-A', 'Site-D', 'Site-B', 'Site-C']:
        subprocess.run(
            ["docker", "exec", f"{tester.lab_prefix}-{site}", 
             "apk", "add", "--no-cache", "iperf3"],
            stdout=subprocess.DEVNULL,
            stderr=subprocess.DEVNULL
        )
    
    # Phase 1: Tests OSPF
    tester.run_all_tests("Phase 1 - OSPF", tests_config)
    
    # Phase 2: Tests MPLS (après migration)
    # tester.run_all_tests("Phase 2 - MPLS", tests_config)
    
    # Phase 3: Tests MPLS-TE
    # tester.run_all_tests("Phase 3 - MPLS-TE", tests_config)
    
    # Phase 4: Tests SDN
    # tester.run_all_tests("Phase 4 - SDN", tests_config)
    
    # Afficher le résumé
    tester.print_summary()
    
    # Exporter les résultats
    tester.export_results()
    tester.export_csv()
    
    print("\n✅ Tests terminés!")


if __name__ == "__main__":
    main()