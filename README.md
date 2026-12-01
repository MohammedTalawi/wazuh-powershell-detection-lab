# Wazuh-Labor: Erkennung verdächtiger PowerShell-Aktivitäten

Wie verändert sich die Erkennung, wenn Wazuh zusätzlich zu seinen Standardregeln den Kontext eines PowerShell-Aufrufs berücksichtigt? Ein Beispiel aus dem geplanten Testkatalog sind kodierte Aufrufe: Sie kommen sowohl in legitimen Administrationsaufgaben als auch in verdächtigen Szenarien vor. Deshalb soll geprüft werden, was sich aus Befehlszeile, Elternprozess und Skriptinhalt ableiten lässt.

## Stand: Laborumgebung und Telemetrie eingerichtet (01.12.2026)

Die VirtualBox-VM `Wazuh-Lab` läuft mit **Ubuntu Server 24.04.5 LTS**. Wazuh Manager, Indexer, Dashboard und Filebeat wurden installiert; alle vier Dienste wurden als `active` geprüft. Das Dashboard ist vom Ubuntu-Host über die isolierte Host-only-Verbindung erreichbar (`https://192.168.56.10`; laborspezifische Adresse).

**Zugriffsentscheidung:** Das Labor bleibt vorerst lokal. Die Host-only-Adresse `192.168.56.10` ist für den Ubuntu-Host und VMs im selben virtuellen Netz vorgesehen; es ist kein Fernzugriff per VPN oder Router-Portweiterleitung eingerichtet. Der Server kann über den separaten NAT-Adapter weiterhin ausgehende Internetverbindungen nutzen. Siehe [Laborjournal](docs/laborjournal.md) für Sicherheitsgrenzen und Folgeaufgaben.

**Windows-Endpunkt:** Windows 11 Pro in der VM `Windows-Lab` (Hostname `WIN-PS-LAB01`) ist installiert. Die VM wurde mit einem wiederverwendbaren Bash-Skript vorbereitet. Ping und TCP-Verbindungen zum Manager auf Port 1514 und 1515 waren erfolgreich. Der Wazuh-Agent ist registriert und das Dashboard zeigt einen aktiven Agenten.

**Telemetrie:** Sysmon Event ID 1 wurde anhand der Testmarkierung `WAZUH-LAB-TEST-001` bis zum Dashboard nachgewiesen (Standardregel 92027). PowerShell Script Block Logging (Event ID 4104) wurde aktiviert; lokale Skriptblock-Ereignisse und deren grundsätzlicher Empfang in Wazuh sind bestätigt. Die genaue Zuordnung der zweiten Testmarkierung zu einem 4104-Alert ist noch offen.

**Baseline:** Windows 11 Pro 26H2 (Build 26300.9457), Sysmon 15.22 (Microsoft-Signatur gültig), Wazuh Agent und Manager v4.14.10 (Manager-Revision rc2). Der Windows-Snapshot `Windows-Baseline-01` wurde erfolgreich erstellt.

**Noch offen:** Sicherung der Manager-Konfiguration, Definition der Ground Truth und Detektionskriterien, Pilottest, Regelsatzvergleich und Evaluation. Die Einrichtung, Prüfbelege und aufgetretenen Fehler sind im [Laborjournal](docs/laborjournal.md) dokumentiert.

## Geplanter Vergleich

- **Regelsatz A:** unveränderte Wazuh-Standardregeln.
- **Regelsatz B:** Standardregeln mit vier bis sechs eigenen oder angepassten Erkennungsregeln.
- **Datenquelle:** Der eingerichtete Windows-Endpunkt soll Sysmon- und PowerShell-Ereignisse über den Wazuh-Agenten an die separate Manager-VM auf dem Ubuntu-Host senden.
- **Auswertung:** Mit ungefährlichen Simulationen und legitimen Vergleichsfällen werden Recall, False-Positive-Rate und ergänzend Precision untersucht. Für die Evaluation sind 20 von der Entwicklung getrennte Varianten mit je fünf Wiederholungen pro Regelsatz geplant. Der Pilottest soll zeigen, ob dieser Umfang praktikabel ist.

Der erste technische Meilenstein (nachvollziehbarer Sysmon-Ereignisweg) ist erreicht. Die bisherigen Funktionstests sind keine formale Evaluation; es liegen noch keine Recall-, Precision- oder FPR-Messwerte vor.
