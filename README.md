# Wazuh-Labor: Erkennung verdächtiger PowerShell-Aktivitäten

Wie verändert sich die Erkennung, wenn Wazuh zusätzlich zu seinen Standardregeln den Kontext eines PowerShell-Aufrufs berücksichtigt? Ein Beispiel aus dem geplanten Testkatalog sind kodierte Aufrufe: Sie kommen sowohl in legitimen Administrationsaufgaben als auch in verdächtigen Szenarien vor. Deshalb soll geprüft werden, was sich aus Befehlszeile, Elternprozess und Skriptinhalt ableiten lässt.

## Stand: Windows-Endpunkt und lokale Sysmon-Telemetrie eingerichtet (01.12.2026)

Die VirtualBox-VM `Wazuh-Lab` läuft mit **Ubuntu Server 24.04.5 LTS**. Wazuh Manager, Indexer, Dashboard und Filebeat wurden installiert; alle vier Dienste wurden als `active` geprüft. Das Dashboard ist vom Ubuntu-Host über die isolierte Host-only-Verbindung erreichbar (`https://192.168.56.10`; laborspezifische Adresse).

**Zugriffsentscheidung:** Das Labor bleibt vorerst lokal. Die Host-only-Adresse `192.168.56.10` ist für den Ubuntu-Host und VMs im selben virtuellen Netz vorgesehen; es ist kein Fernzugriff per VPN oder Router-Portweiterleitung eingerichtet. Der Server kann über den separaten NAT-Adapter weiterhin ausgehende Internetverbindungen nutzen. Siehe [Laborjournal](docs/laborjournal.md) für Sicherheitsgrenzen und Folgeaufgaben.

**Windows-Endpunkt:** Windows 11 Pro in der VM `Windows-Lab` (Hostname `WIN-PS-LAB01`) ist installiert. Die VM wurde mit einem wiederverwendbaren Bash-Skript vorbereitet. Ping und TCP-Verbindungen zum Manager auf Port 1514 und 1515 waren erfolgreich. Der Wazuh-Agent ist registriert und das Dashboard zeigt einen aktiven Agenten.

**Telemetrie:** Sysmon ist installiert; lokale Process-Create-Ereignisse (Event ID 1) mit Befehlszeile, Elternprozess und SHA256 wurden nachgewiesen. Der Agent wurde für den Sysmon-Operational-Kanal konfiguriert und neu gestartet.

**Noch offen:** Nachweis des Empfangs eines konkreten Sysmon-Ereignisses auf dem Manager, PowerShell Script Block Logging (Event ID 4104), Versions- und Snapshot-Dokumentation, Pilottest, Regelsatzvergleich und Evaluation. Die Einrichtung, Prüfbelege und aufgetretenen Fehler sind im [Laborjournal](docs/laborjournal.md) dokumentiert.

## Geplanter Vergleich

- **Regelsatz A:** unveränderte Wazuh-Standardregeln.
- **Regelsatz B:** Standardregeln mit vier bis sechs eigenen oder angepassten Erkennungsregeln.
- **Datenquelle:** Der eingerichtete Windows-Endpunkt soll Sysmon- und PowerShell-Ereignisse über den Wazuh-Agenten an die separate Manager-VM auf dem Ubuntu-Host senden.
- **Auswertung:** Mit ungefährlichen Simulationen und legitimen Vergleichsfällen werden Recall, False-Positive-Rate und ergänzend Precision untersucht. Für die Evaluation sind 20 von der Entwicklung getrennte Varianten mit je fünf Wiederholungen pro Regelsatz geplant. Der Pilottest soll zeigen, ob dieser Umfang praktikabel ist.

Der erste technische Meilenstein ist ein nachvollziehbarer Ereignisweg: eine bekannte PowerShell-Aktion auf Windows ausführen und das zugehörige Ereignis in Wazuh wiederfinden. Erst danach beginnt die Bewertung der Regeln.
