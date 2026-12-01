# Laborjournal

## 09.11.2026 – Bestand der virtuellen Maschinen geprüft

**Ziel:** Vor dem Aufbau prüfen, ob auf dem Ubuntu-Host bereits eine eigene VM für Wazuh registriert ist.

```bash
VBoxManage list vms
```

**Beobachtung:** VirtualBox listete genau eine registrierte VM: `Parrot OS 7.1 KDE Security Edition`. Eine VM namens `Wazuh-Lab` war nicht aufgeführt. Der Befehl zeigt registrierte Maschinen an; ob sie gerade laufen, wurde damit nicht geprüft.

**Entscheidung:** Für den Vergleich der Wazuh-Regelsätze ist eine separate VM vorgesehen. Die bestehende Parrot-Umgebung wird dafür nicht benötigt.

**Nächster Nachweis:** Nach dem Anlegen von `Wazuh-Lab` die Liste erneut prüfen. Ein Eintrag bestätigt die Registrierung der VM; die Installation von Ubuntu Server, Wazuh und der Empfang eines Windows-Ereignisses sind eigene Meilensteine.

## 09.11.2026 – Eigene Labor-VM registriert

```bash
VBoxManage createvm --name "Wazuh-Lab" --ostype Ubuntu_64 --register
```

**Ergebnis:** VirtualBox bestätigte: `Virtual machine 'Wazuh-Lab' is created and registered.` Damit ist die VM für den geplanten Wazuh-Server angelegt. `Ubuntu_64` bezeichnet den gewählten Gasttyp; Ubuntu Server und Wazuh sind noch nicht installiert.

**Nächster Schritt:** 4 virtuelle CPUs und 8192 MB Arbeitsspeicher zuweisen und die VM-Konfiguration prüfen.

## 09.11.2026 – CPU und Arbeitsspeicher zugewiesen

```bash
VBoxManage modifyvm "Wazuh-Lab" --cpus 4 --memory 8192
VBoxManage showvminfo "Wazuh-Lab" --machinereadable | grep -E '^(cpus|memory)='
```

Ausgabe der Konfigurationsprüfung:

```text
memory=8192
cpus=4
```

Damit sind für die VM 8 GiB Arbeitsspeicher und vier virtuelle CPUs konfiguriert. Die Prüfung bestätigt die gespeicherten Einstellungen; eine Leistungsmessung wurde nicht durchgeführt.

## 09.11.2026 – Virtuelle Festplatte erstellt

```bash
VBoxManage createmedium disk \
  --filename "$HOME/VirtualBox VMs/Wazuh-Lab/Wazuh-Lab.vdi" \
  --size 102400 --format VDI --variant Standard
```

VirtualBox meldete `Medium created.` Die VDI-Datei wächst mit der Nutzung bis zur virtuellen Kapazität von 100 GiB. Sie ist für Ubuntu Server und die späteren Wazuh-Daten vorgesehen. Der Befehl erstellt das Medium; der Anschluss an die VM steht noch aus.

## 09.11.2026 – SATA-Controller für die Labor-VM

```bash
VBoxManage storagectl "Wazuh-Lab" --name "SATA" --add sata --controller IntelAhci
```

Die Ausführung wurde bestätigt. Der Controller stellt die virtuellen Anschlüsse für die Speichermedien bereit. Die Zuordnung der VDI-Datei zu einem Anschluss wird im nächsten Schritt vorgenommen und geprüft.

## 09.11.2026 – Anschluss der virtuellen Festplatte geprüft

```bash
VBoxManage storageattach "Wazuh-Lab" --storagectl "SATA" --port 0 --device 0 --type hdd --medium "$HOME/VirtualBox VMs/Wazuh-Lab/Wazuh-Lab.vdi"
VBoxManage showvminfo "Wazuh-Lab" --machinereadable | grep -F 'Wazuh-Lab.vdi'
```

**Prüfergebnis:** In der gespeicherten VM-Konfiguration verweist `SATA-0-0` auf `Wazuh-Lab.vdi`. Die Festplatte ist damit am SATA-Controller auf Port 0 als Gerät 0 angeschlossen. Ein Gastbetriebssystem wurde in diesem Schritt noch nicht installiert.

## 09.11.2026 – Installationsmedium heruntergeladen

Für den Gast ist Ubuntu Server 24.04.5 LTS (amd64) vorgesehen. Die Suche im Home-Verzeichnis ergab keinen Treffer für das erwartete ISO-Dateinamensmuster. Anschließend wurde das Installationsmedium von Ubuntu heruntergeladen:

```bash
wget -c -P "$HOME/ISO" "https://releases.ubuntu.com/24.04/ubuntu-24.04.5-live-server-amd64.iso"
```

`wget` meldete 100 % und **4.080.486.400 von 4.080.486.400 Bytes** gespeichert. Damit ist der Download abgeschlossen. Anschließend wurde die lokale ISO-Datei geprüft:

```bash
sha256sum "$HOME/ISO/ubuntu-24.04.5-live-server-amd64.iso"
```

Die berechnete Prüfsumme `97f3d7ffb032c3eb3b23d2c8be9cc76e60c2c1f2c0146ba5ba9fe01cafae0fd8` stimmt mit dem Eintrag für diese Server-ISO in [Ubuntus SHA256SUMS](https://releases.ubuntu.com/24.04/SHA256SUMS) überein.

## 09.11.2026 – Installationsmedium als DVD eingebunden

```bash
VBoxManage storageattach "Wazuh-Lab" --storagectl "SATA" --port 1 --device 0 --type dvddrive --medium "$HOME/ISO/ubuntu-24.04.5-live-server-amd64.iso"
VBoxManage showvminfo "Wazuh-Lab" --machinereadable | grep -F 'ubuntu-24.04.5-live-server-amd64.iso'
```

**Prüfergebnis:** `SATA-1-0` verweist auf die geprüfte Ubuntu-Server-ISO. Der virtuelle Datenträger an Port 0 bleibt das Installationsziel. Der Eintrag bestätigt die Zuordnung; der Start vom Installationsmedium wird separat geprüft.

## 09.11.2026 – Erster Start vom Installationsmedium

Die VM `Wazuh-Lab` lief im VirtualBox-Fenster. Das GRUB-Menü der Ubuntu-Server-ISO zeigte den markierten Eintrag `Try or Install Ubuntu Server`. Damit ist der Start vom Installationsmedium bestätigt. Eine Installation auf die virtuelle Festplatte ist zu diesem Zeitpunkt noch nicht nachgewiesen.

## 09.11.2026 – Netzwerkzugriff im Installer nachgewiesen

Im Ubuntu-Server-Installer erhielt die Schnittstelle `enp0s3` per DHCP die IPv4-Adresse `10.0.2.15/24`. Auf der folgenden Mirror-Seite bestand `http://de.archive.ubuntu.com/ubuntu` den Verbindungstest; der Installer rief die Release-Metadaten für `noble`, `noble-updates` und `noble-backports` ab.

Damit ist ausgehender Zugriff auf diesen Ubuntu-Paketserver nachgewiesen. Die Erreichbarkeit der VM vom separaten Windows-System und vom Host-Browser ist damit noch nicht geprüft. Die Netzwerkverbindung für den späteren Wazuh-Agenten wird nach der Betriebssysteminstallation eingerichtet und getestet.

## 09.11.2026 – Ubuntu Server installiert und per SSH erreichbar

Ubuntu Server **24.04.5 LTS** wurde auf der virtuellen Festplatte der VM `Wazuh-Lab` installiert. Der Installer meldete `Installation complete!`; `openssh-server` wurde im Installationsablauf installiert. Nach dem Neustart war die Anmeldung als normaler Benutzer am Hostnamen `wazuh-manager` möglich. Die Serverkonsole zeigte die IPv4-Adresse `10.0.2.15` für `enp0s3` (VirtualBox-NAT).

Das System wurde anschließend über `sudo apt update` und `sudo apt upgrade -y` aktualisiert. Der Upgrade-Prozess kehrte ohne sichtbare Fehler zum Prompt zurück. Ein Upgrade der Ubuntu-Hauptversion wurde nicht durchgeführt.

## 09.11.2026 – Host-only-Netzwerk und statische Serveradresse

Für die Laborverbindung wurde auf dem Ubuntu-Host ein VirtualBox-Host-only-Netzwerk mit der Schnittstelle `vboxnet0` eingerichtet. Die VM verwendet **Adapter 1: NAT** für ausgehende Verbindungen und **Adapter 2: Host-only (`vboxnet0`)** für die Kommunikation mit Host und späterem Windows-Gast. Der Ubuntu-Host hat auf dieser Laborverbindung `192.168.56.1/24`.

Der VirtualBox-DHCP-Dienst für dieses Host-only-Netzwerk war aktiviert mit `192.168.56.100` als DHCP-Serveradresse und dem Vergabebereich `192.168.56.101` bis `192.168.56.254`. Zunächst erhielt `enp0s8` per DHCP `192.168.56.101/24`. Anschließend wurde außerhalb des Vergabebereichs die statische Adresse **`192.168.56.10/24`** für den Wazuh-Server konfiguriert. Die Adresse ist eine laborspezifische Beispielkonfiguration und muss in einer anderen Umgebung gegebenenfalls angepasst werden.

Die Konfiguration wurde in `/etc/netplan/99-wazuh-hostonly.yaml` hinterlegt:

```yaml
network:
  version: 2
  ethernets:
    enp0s8:
      dhcp4: false
      addresses:
        - 192.168.56.10/24
```

Die vorhandene NAT-Konfiguration für `enp0s3` (`dhcp4: true`) blieb erhalten. Nach `sudo netplan generate` und `sudo netplan try` wurde die Konfiguration bestätigt (`Configuration accepted.`). `ip -br a` zeigte `enp0s3` als `UP` mit `10.0.2.15/24` und `enp0s8` als `UP` mit `192.168.56.10/24`.

**SSH-Nachweis:** Vom Ubuntu-Host gelang die Verbindung mit `ssh mohammed@192.168.56.10`. `echo "$SSH_CONNECTION"` zeigte `192.168.56.1 47366 192.168.56.10 22`. Port `47366` ist ein temporärer Clientport, `22` der SSH-Port des Servers.

## 09.11.2026 – Ressourcenprüfung und Sicherungspunkt

Im Gast wurden die Ressourcen wie folgt geprüft:

```bash
nproc
free -h
df -h /
```

**Beobachtete Werte:** 4 vCPU; ca. 7,8 GiB RAM; 4,0 GiB Swap; Root-Dateisystem ca. 98 GB groß, davon ca. 87 GB frei (zum Messzeitpunkt).

Vor der Wazuh-Installation wurde in VirtualBox ein Snapshot angelegt, der in der VM-Titelleiste als `Ubuntu-Clean-Before-Wazuh-01` angezeigt wurde. Dieser Sicherungspunkt dokumentiert den Ausgangszustand vor der Installation; spätere Änderungen erfolgen im aktuellen VM-Zustand.

## 09.11.2026 – Wazuh All-in-One installiert und geprüft

Der Wazuh-Installationsassistent wurde vom Wazuh-Paketserver (Pfad `4.14`) heruntergeladen und als All-in-One-Installation ausgeführt:

```bash
curl -fsSLO https://packages.wazuh.com/4.14/wazuh-install.sh
sudo bash ./wazuh-install.sh -a
```

Der Assistent meldete am **09.11.2026 um 19:26:55**: `INFO: Installation finished.` Die vier Dienste wurden anschließend mit folgendem Befehl geprüft:

```bash
systemctl is-active wazuh-manager wazuh-indexer wazuh-dashboard filebeat
```

**Ergebnis:** Alle vier Dienste meldeten `active` (vom Benutzer bestätigt). Die genaue installierte Paketversion wurde noch nicht gesondert ausgelesen; der Pfad `4.14` bezeichnet den Download-Zweig des Installationsskripts.

Das Dashboard konnte vom Ubuntu-Host unter `https://192.168.56.10` geöffnet und nach Anmeldung angezeigt werden. Auf der Übersichtsseite stand **`This instance has no agents registered`**. Angezeigte lokale Alerts sind noch kein Nachweis für erkannte Windows-/PowerShell-Ereignisse.

**Offener nächster Meilenstein:** Windows-VM einrichten, Sysmon und PowerShell-Protokollierung vorbereiten, Wazuh-Agent anbinden und die vollständige Ereigniskette mit einem reproduzierbaren Testfall nachweisen. Erst anschließend werden Regelsatz A/B und Messungen angegangen. Zugangsdaten, Zertifikatsschlüssel und Installationsarchive mit Secrets werden nicht ins Repository übernommen.

## 09.11.2026 – Entscheidung zur Netzisolation und zum Fernzugriff

**Entscheidung:** Der Wazuh-Laborserver bleibt vorerst **nur lokal** erreichbar. Es wird aktuell **kein externer Fernzugriff** (z. B. über Tailscale/VPN oder Portweiterleitungen am Router) eingerichtet. Das ist eine bewusste Eingrenzung der Angriffsfläche für die Entwicklungs- und Testphase; Fernzugriff ist keine Voraussetzung für den geplanten Vergleich der Erkennungsregeln.

**Geltende Architektur:**

- `enp0s3` (NAT, `10.0.2.15/24`) dient ausgehenden Verbindungen, z. B. für Paketupdates; NAT richtet keine eingehenden Internetverbindungen automatisch ein.
- `enp0s8` (Host-only, statisch `192.168.56.10/24`) dient der Kommunikation mit dem Ubuntu-Host (`192.168.56.1`) und späteren VMs im selben Host-only-Netz.
- SSH (Port `22`) und die Dashboard-Oberfläche (HTTPS) wurden vom Ubuntu-Host innerhalb dieser Laborverbindung erfolgreich erreicht. Eine Erreichbarkeit von außerhalb wurde nicht eingerichtet oder getestet. Host-only bedeutet nicht automatisch Zugriff durch andere Geräte im Heim-WLAN.

**Sicherheitsgrenzen:** Eine lokale Host-only-Verbindung macht Dienste nicht grundsätzlich immun gegen Angriffe: Berechtigte oder kompromittierte Geräte innerhalb des Labor-/Host-Netzes könnten zugängliche Dienste angreifen. SSH-Schlüssel statt Passwortauthentifizierung, gezielte Firewall-Regeln und weitere Härtung bleiben geplante Schutzmaßnahmen, nicht bereits umgesetzte Konfiguration.

**Voraussetzung für späteren Fernzugriff:** Falls notwendig, wird eine authentifizierte VPN-Lösung mit eingeschränkten Zugriffsregeln separat geplant, getestet und dokumentiert; SSH- oder Dashboard-Ports werden nicht ohne konkrete Notwendigkeit öffentlich freigegeben.


## 01.12.2026 – Wazuh-Server erneut in Betrieb genommen

Auf dem Ubuntu-Host waren die VMs `Parrot OS 7.1 KDE Security Edition` und `Wazuh-Lab` registriert; zunächst lief keine VM. Der Server wurde ohne grafische Oberfläche gestartet:

```bash
VBoxManage list vms
VBoxManage list runningvms
VBoxManage startvm "Wazuh-Lab" --type headless
```

Der erste SSH-Versuch auf `192.168.56.10` scheiterte mit `No route to host`. Die Schnittstelle `vboxnet0` war laut `ip -br a` aktiv und hatte weiterhin `192.168.56.1/24`. Ein anschließender Ping ergab 0 % Paketverlust; danach gelang die SSH-Anmeldung. Eine verzögerte Startphase ist eine plausible Ursache, wurde aber nicht gesondert nachgewiesen.

```bash
ping -c 4 192.168.56.10
ssh <laborbenutzer>@192.168.56.10
systemctl is-active wazuh-manager wazuh-indexer wazuh-dashboard filebeat
```

Die erneute Dienstprüfung wurde vom Benutzer als erfolgreich bestätigt. Das Dashboard war erreichbar. Es wurde kein Upgrade von Wazuh durchgeführt.

## 01.12.2026 – Windows-Testsystem automatisiert vorbereitet

**Entscheidung:** Eine eigene Windows-VM statt eines physischen Alltagsgeräts ermöglicht besser reproduzierbare Testbedingungen und Snapshots. Die Verbindung zum Manager bleibt im Host-only-Netz.

Für die Erstellung wurde ein wiederverwendbares Bash-Skript [`create_vm.sh`](../scripts/create_vm.sh) (Version 2) eingesetzt. Es prüft Werkzeuge, VM-Namen, ISO, Ressourcen und Host-only-Schnittstelle vor der Erstellung, verwendet eine neue UUID und enthält eine Bereinigung für fehlgeschlagene Erstellungsschritte. Ein absichtlich ausgelöster Fehler zur Prüfung der Bereinigung wurde nicht getestet.

Beim ersten Versuch war die lokal kopierte Skriptdatei unvollständig (u. a. fehlende Variablen und Funktion `fail`). Sie wurde durch die vollständige Datei ersetzt. `bash -n create_vm.sh` war anschließend erfolgreich. Die Ausführung mit `bash create_vm.sh` meldete VirtualBox `7.2.6r172322`.

**Installationsmedium:** Windows 11 x64, Deutsch, von der [Microsoft-Downloadseite](https://www.microsoft.com/de-de/software-download/windows11). Lokaler Dateiname: `Windows11_Client_x64_de-de_26300_9457.iso`.

Berechnete SHA256-Prüfsumme:

```text
193bbde65ec84e298a1c798959489c8375ed501cf973c6d37fa52bb22ee8d43b
```

Das Skript meldete, dass kein Referenzhash übergeben worden war. Der Lauf wurde manuell fortgesetzt; ein automatischer Abgleich mit einem Herstellerhash ist somit für diesen Lauf nicht belegt. Die genaue installierte Windows-Buildnummer ist noch mit `winver` zu erfassen; aus dem ISO-Dateinamen allein wird keine Buildnummer abgeleitet.

| Einstellung | Konfiguration des Erstellungsskripts |
| --- | --- |
| VM | Windows-Lab |
| Gasttyp | Windows11_64 |
| RAM | 6144 MiB |
| vCPU | 2 |
| Datenträger | Dynamische VDI, 81920 MiB |
| Firmware / TPM | EFI / TPM 2.0 |
| Secure Boot | Im Skript aktiviert |
| Netzwerk | NAT + Host-only (vboxnet0) |
| Grafik | VBoxSVGA, 128 MiB |

Die tatsächlichen Hardwareparameter sind noch mit `VBoxManage showvminfo "Windows-Lab"` zu protokollieren. Beim ersten Start erschien ein Bootfehler; nach erneutem Einbinden des ISO und Wiederholen des Startvorgangs öffnete sich der Windows-Installer. Die genaue Ursache des ersten Bootfehlers wurde nicht bestimmt. Der Installer erkannte den virtuellen 80-GiB-Datenträger.

## 01.12.2026 – Windows 11 Pro installiert

Windows 11 Pro wurde auf dem virtuellen Datenträger installiert. Die Einrichtung erfolgte mit dem Rechnernamen `WIN-PS-LAB01` und einem lokalen Laborkonto. Pro wurde gewählt, um unter anderem Gruppenrichtlinien für PowerShell-Protokollierung konfigurieren zu können. Kennwörter und Schlüssel werden nicht dokumentiert.

VirtualBox Guest Additions 7.2.6 (amd64) wurden installiert und der Gast neu gestartet. Die automatische Bildschirmgrößenanpassung funktionierte noch nicht wie erwartet; dies blockiert die Tests nicht. Ein Windows-Snapshot und eine feste Windows-IP-Adresse sind bislang nicht bestätigt.

## 01.12.2026 – Netzwerkverbindung und Wazuh-Ports nachgewiesen

In PowerShell auf dem Windows-Gast:

```powershell
ping 192.168.56.10
Test-NetConnection 192.168.56.10 -Port 1514
Test-NetConnection 192.168.56.10 -Port 1515
```

**Ergebnis:** Ping: vier gesendete und vier empfangene Pakete, 0 % Verlust. Beide TCP-Tests lieferten laut Benutzer `TcpTestSucceeded : True`.

| Port | Zweck | Ergebnis |
| --- | --- | --- |
| 1514/TCP | Agent-Kommunikation | Erreichbar |
| 1515/TCP | Agent-Registrierung | Erreichbar |

Damit ist die Erreichbarkeit der benötigten Schnittstellen nachgewiesen, noch nicht die Übertragung eines konkreten Sysmon-Ereignisses.

## 01.12.2026 – Wazuh-Agent installiert und registriert

Über die Dashboard-Funktion **Deploy new agent** wurde das Windows-MSI-Paket ausgewählt und der vom Dashboard generierte PowerShell-Installationsbefehl als Administrator ausgeführt. Manager: `192.168.56.10`, Agent-Name: `WIN-PS-LAB01`, Gruppe: `default`. Die genaue Agent-Paketversion wird noch separat erfasst.

```powershell
NET START Wazuh
```

Windows meldete, dass der Dienst erfolgreich gestartet wurde. Im Wazuh-Dashboard erschien **Active (1)**. Damit ist die Agent-Registrierung und aktive Verbindung bestätigt. Ein Nachweis für die Verarbeitung bestimmter Windows-Ereignisse steht noch aus.

## 01.12.2026 – Sysmon installiert und lokale Ereignisse geprüft

Sysmon wurde von Microsoft Sysinternals heruntergeladen und entpackt:

```powershell
Invoke-WebRequest -Uri "https://download.sysinternals.com/files/Sysmon.zip" -OutFile "$env:TEMP\Sysmon.zip"
Expand-Archive -Path "$env:TEMP\Sysmon.zip" -DestinationPath "C:\Sysmon" -Force
```

Die Datei `C:\Sysmon\sysmonconfig.xml` enthält die folgende minimale Konfiguration (Repo-Kopie: [`configs/sysmonconfig.xml`](../configs/sysmonconfig.xml)). Process Creation wird ohne Ausschlussbedingungen erfasst; SHA256 ist der konfigurierte Hashalgorithmus. Die Datenerfassung soll später für Regelsatz A und B gleich bleiben.

```xml
<Sysmon schemaversion="4.90">
    <HashAlgorithms>SHA256</HashAlgorithms>
    <EventFiltering>
        <ProcessCreate onmatch="exclude" />
    </EventFiltering>
</Sysmon>
```

Installation als Administrator:

```powershell
C:\Sysmon\Sysmon64.exe -accepteula -i C:\Sysmon\sysmonconfig.xml
```

Beobachtete Ausgabe:

```text
Loading configuration file with schema version 4.90
Sysmon schema version: 4.91
Configuration file validated.
Sysmon64 installed.
SysmonDrv installed.
Starting SysmonDrv.
SysmonDrv started.
Starting Sysmon64..
Sysmon64 started.
```

Lokale Prüfung:

```powershell
Get-WinEvent -FilterHashtable @{
    LogName='Microsoft-Windows-Sysmon/Operational'
    Id=1
} -MaxEvents 3 | Format-List TimeCreated, Id, Message
```

Die Ausgabe enthielt drei Process-Create-Ereignisse (Event ID 1) vom 01.12.2026 zwischen 14:22:09 und 14:22:11 lokaler Zeit. Beobachtete Prozesse: `WmiPrvSE.exe`, `MoUsoCoreWorker.exe` und `svchost.exe`. Die Felder Image, CommandLine, ParentImage, ParentCommandLine, User, IntegrityLevel, UtcTime und SHA256 waren vorhanden. Damit ist die lokale Sysmon-Telemetrie nachgewiesen; diese drei Beispiele sind keine Angriffserkennung.

## 01.12.2026 – Sysmon-Kanal in Wazuh-Agent konfiguriert

Die Datei `C:\Program Files (x86)\ossec-agent\ossec.conf` wurde um genau einen lokalen Eventchannel-Eintrag innerhalb von `<ossec_config>` ergänzt. Die bisherigen Einstellungen blieben erhalten.

```xml
<localfile>
    <location>Microsoft-Windows-Sysmon/Operational</location>
    <log_format>eventchannel</log_format>
</localfile>
```

Anschließend wurde der Agent neu gestartet und seine Dienstprüfung vom Benutzer als erledigt bestätigt:

```powershell
Restart-Service -Name WazuhSvc
Get-Service -Name WazuhSvc
```

**Stand am Ende der Sitzung:** Windows-VM, aktive Agent-Verbindung und lokale Sysmon-Event-ID-1-Aufzeichnung sind nachgewiesen. Die Sammlung des Sysmon-Kanals ist konfiguriert; der Empfang eines konkreten neuen Sysmon-Ereignisses auf dem Manager ist noch nicht nachgewiesen.

**Nächste Schritte:**

1. Eine harmlose PowerShell-Prozesserstellung mit eindeutiger Testmarkierung ausführen, lokal im Sysmon-Eventlog und anschließend auf dem Wazuh-Manager nachweisen. Falls kein Alert entsteht, Rohereignis-Empfang separat prüfen; ein fehlender Alert ist nicht automatisch ein Transportfehler.
2. PowerShell Script Block Logging (Event ID 4104) aktivieren, den PowerShell-Operational-Kanal in Wazuh aufnehmen und den Ereignisweg prüfen.
3. Softwareversionen, Gast-IP, VM-Konfiguration und einen definierten Snapshot dokumentieren; Zwischenablage nach Bedarf wieder deaktivieren.
4. Erst danach mit dem Pilottest und dem Vergleich der Regelsätze A/B beginnen. Keine Messwerte für Recall, Precision oder False-Positive-Rate liegen bisher vor.

## 01.12.2026 – Sysmon-Ereignisse im Wazuh-Dashboard nachgewiesen

Der harmlose PowerShell-Test `powershell.exe -NoProfile -Command "Write-Output 'WAZUH-LAB-TEST-001'"` gab die erwartete Markierung aus. `logall` und `logall_json` blieben deaktiviert. Die erste Suche nach der Markierung in Threat Hunting lieferte keine Treffer; daraus lässt sich kein Transportfehler ableiten.

Die anschließende DQL-Abfrage in Threat Hunting → Events ergab am 01.12.2026 um ca. 14:44 Uhr bei einem Zeitraum von 24 Stunden **25 Treffer**:

```text
agent.name: "WIN-PS-LAB01" AND data.win.system.eventID: "1" AND data.win.system.channel: "Microsoft-Windows-Sysmon/Operational"
```

Unter den sichtbaren Alerts befanden sich die Standardregeln 92027 (PowerShell process spawned powershell instance, Level 4), 92032 (Level 3), 92052 (Level 4), 92031 (Level 3), 92021 (Level 3) und 92066 (Level 4). Damit ist der Empfang und die Verarbeitung von Sysmon-Process-Create-Ereignissen durch Wazuh bis zum Dashboard nachgewiesen. Die Zuordnung des Alerts 92027 vom 01.12.2026 um 14:36:16.365 zur konkreten Testmarkierung ist noch durch Öffnen des Ereignisses und Prüfung der CommandLine zu bestätigen. Die 25 Treffer sind Alerts, keine vollständige Anzahl aller erzeugten Sysmon-Ereignisse und keine Evaluationsmessung.

Der Screenshot wurde lokal als `05-wazuh-sysmon-alerts.png` vorbereitet; die Bilddatei ist noch nicht im Repository hochgeladen.

## 01.12.2026 – Konkreter Sysmon-Test end-to-end bestätigt

Im Detail des Alerts 92027 (Level 4, Agent WIN-PS-LAB01, ca. 14:36:16) wurde die Befehlszeile mit der eindeutigen Markierung `WAZUH-LAB-TEST-001` bestätigt. Die Prozess- und Elternprozess-Abbilder waren jeweils powershell.exe. Damit ist der zuvor offene Nachweis der Kette Windows → Sysmon Event ID 1 → Wazuh Agent → Manager → Dashboard erbracht. Die Aktion war harmlos; der Alert beschreibt eine tatsächlich beobachtete Prozessbeziehung. Eine Einordnung als False Positive im Rahmen der Studie setzt die vorherige Definition der Ground Truth und des Detektionskriteriums voraus. Dieser Funktionstest zählt nicht zur formalen Evaluation.

## 01.12.2026 – PowerShell Script Block Logging eingerichtet und geprüft

Unter `gpedit.msc` → Computerkonfiguration → Administrative Vorlagen → Windows-Komponenten → Windows PowerShell wurde die Richtlinie zur Protokollierung von PowerShell-Skriptblöcken aktiviert. Die zusätzliche Protokollierung von Aufrufbeginn und -ende wurde nicht ausgewählt. Anschließend wurde `gpupdate /force` ausgeführt.

```powershell
powershell.exe -NoProfile -Command "Write-Output 'WAZUH-LAB-4104-TEST-001'"
Get-WinEvent -FilterHashtable @{
    LogName='Microsoft-Windows-PowerShell/Operational'
    Id=4104
} -MaxEvents 5 | Format-List TimeCreated, Id, Message
```

**Lokaler Nachweis:** Am 01.12.2026 um 15:05:24 erschien Event ID 4104 mit ScriptBlockText `Write-Output 'WAZUH-LAB-4104-TEST-001'` und ScriptBlock-ID `fa07d9ba-8e74-40a1-bd3d-c699cfad7ba7`.

In der lokalen Agent-Konfiguration `C:\Program Files (x86)\ossec-agent\ossec.conf` wurde zusätzlich zum Sysmon-Kanal folgender Eintrag ergänzt:

```xml
<localfile>
    <location>Microsoft-Windows-PowerShell/Operational</location>
    <log_format>eventchannel</log_format>
</localfile>
```

Der Agent wurde mit `Restart-Service -Name WazuhSvc` neu gestartet. Danach wurde ein weiterer Test mit der Markierung `WAZUH-LAB-4104-TEST-002` ausgeführt. Die Markierung war in einem Sysmon-Alert sichtbar. Die anschließende Dashboard-Abfrage `agent.name: "WIN-PS-LAB01" AND data.win.system.eventID: "4104"` ergab acht Treffer; ein aufgeklappter Alert zeigte ScriptBlockText und ScriptBlockId. Agent-ID: 001, angezeigte IP: 192.168.56.102 (keine statische Zuweisung nachgewiesen). Somit ist die Übermittlung und Verarbeitung von 4104-Ereignissen grundsätzlich nachgewiesen. Die konkrete Zuordnung der Markierung TEST-002 zu einem 4104-Alert ist noch offen. `logall_json` blieb deaktiviert; fehlende Alerts sind daher kein Beweis für fehlende Rohereignisse.

## 01.12.2026 – Integrität und Versionsstand erfasst

```powershell
Get-AuthenticodeSignature C:\Sysmon\Sysmon64.exe |
    Format-List Status, SignerCertificate
(Get-Item C:\Sysmon\Sysmon64.exe).VersionInfo |
    Format-List FileVersion, ProductVersion
Get-ItemProperty 'HKLM:\SOFTWARE\Microsoft\Windows NT\CurrentVersion' |
    Select-Object ProductName, DisplayVersion, CurrentBuild, UBR, EditionID
(Get-Item "C:\Program Files (x86)\ossec-agent\wazuh-agent.exe").VersionInfo |
    Select-Object FileVersion, ProductVersion
```

Sysmon: Authenticode-Status Valid, Signer Microsoft Windows Publisher (Microsoft Corporation), Issuer Windows Production PCA 2023. FileVersion und ProductVersion: 15.22. Registry-Ausgabe: ProductName Windows 10 Pro (Legacy-Bezeichnung), DisplayVersion 26H2, CurrentBuild 26300, UBR 9457, EditionID Professional; der installierte Gast wurde im Installer als Windows 11 Pro ausgewählt. Agent: v4.14.10.

Auf dem Manager:

```bash
sudo /var/ossec/bin/wazuh-control info
```

```text
WAZUH_VERSION="v4.14.10"
WAZUH_REVISION="rc2"
WAZUH_TYPE="server"
```

| Komponente | Beobachteter Stand |
| --- | --- |
| VirtualBox / Guest Additions | 7.2.6 |
| Ubuntu Server | 24.04.5 LTS |
| Windows 11 Pro | 26H2, Build 26300.9457 |
| Sysmon | 15.22; Schema 4.91, Konfiguration 4.90 |
| Wazuh Agent | v4.14.10 |
| Wazuh Manager | v4.14.10, Revision rc2 |

Der Manager-Revisionswert wird unverändert dokumentiert. Weitere Paketstände (Indexer, Dashboard, Filebeat) sind noch separat zu erfassen. Der Signaturtest betrifft die Sysmon-EXE, nicht das Windows-ISO. Ein Hersteller-Referenzhash für das ISO ist im Laborjournal weiterhin nicht unabhängig belegt.

## 01.12.2026 – Windows-Baseline gesichert

Auf dem Ubuntu-Host:

```bash
VBoxManage snapshot "Windows-Lab" take "Windows-Baseline-01" --description "Windows 11 Pro, Wazuh Agent 4.14.10, Sysmon 15.22, PowerShell Script Block Logging enabled, before detection rule optimization"
```

Ausgabe: `Snapshot taken. UUID: 1e255c1d-5fad-4707-9f0d-ba371dea5652`. Damit wurde der Zustand des Windows-Gasts nach den technischen Funktionstests und vor der Regeloptimierung gesichert. Eine Wiederherstellung wurde noch nicht getestet. Der Manager und seine Daten sind nicht Bestandteil dieses Snapshots.

**Offen vor der formalen Evaluation:** Manager-Konfiguration und Standardregelbestand sichern, VM- und Paketstände vervollständigen, tatsächliche Sysmon-Konfiguration kontrollieren, Ground Truth und Alert-Zuordnung definieren, identische Telemetrie für A und B festlegen und einen Pilottest durchführen. Keine Recall-, Precision- oder FPR-Werte werden aus den bisherigen Funktionstests abgeleitet. Die fünf Wiederholungen je Variante bleiben zunächst geplant; ihre Begründung und die Trennung von Entwicklungs- und Evaluationsfällen werden vor der Messung geprüft.

## 01.12.2026 – Manager-Konfiguration gesichert und Standardregeln eingefroren

Vor der Regelentwicklung wurde auf dem Manager ein lokales Backup der Konfiguration, lokalen Regeln, Decoder und des mitgelieferten Rulesets erstellt:

```bash
sudo tar -czf /root/wazuh-baseline-2026-12-01.tar.gz /var/ossec/etc/ossec.conf /var/ossec/etc/rules /var/ossec/etc/decoders /var/ossec/ruleset
sudo gzip -t /root/wazuh-baseline-2026-12-01.tar.gz && echo "Backup OK"
```

Tar meldete lediglich das Entfernen führender Schrägstriche aus Archivpfaden. Die anschließende Integritätsprüfung wurde vom Benutzer als erfolgreich bestätigt; eine Wiederherstellung wurde nicht getestet. Das Archiv bleibt lokal.

```bash
sudo find /var/ossec/ruleset/rules -type f -name '*.xml' -exec sha256sum {} + | sort -k2 > ~/ruleset-A.sha256
wc -l ~/ruleset-A.sha256
sudo sha256sum -c ~/ruleset-A.sha256 --quiet && echo "Ruleset A: Integrity OK"
```

Ergebnis: 168 XML-Dateien; die Prüfung auf dem Manager wurde als erfolgreich bestätigt. Das per SCP übertragene Manifest wurde auf 168 syntaktisch gültige SHA256-Einträge mit eindeutigen Dateipfaden geprüft und unter [`baseline/ruleset-A.sha256`](../baseline/ruleset-A.sha256) veröffentlicht. Der veröffentlichte Text wurde erneut aus GitHub gelesen und verglichen. SHA256 des hochgeladenen Ausgangsmanifests: `3d4eb37812ee903282ea04eeb3b1a26bcf86c9a3fa5d685e9672aba5b8122820`.

Das Manifest erfasst die mitgelieferten Regeldateien, nicht automatisch alle tatsächlich geladenen Regeln oder lokale Überschreibungen. Vor der formalen Evaluation sind Regel-Ladepfade und lokale Regeln zu prüfen. Manager-Snapshot steht noch aus. Die Ausführungsumgebung der Testfälle muss für A und B gleich sein; insbesondere wird Regel 92027 durch die Eltern-Kind-Prozessbeziehung ausgelöst. Die Zuordnung von Alerts zur Testhandlung wird vor der Messung festgelegt.


## 01.12.2026 – Manager-Snapshot und statische Analyse der Baseline A

Auf dem Ubuntu-Host wurde der Snapshot `Manager-Baseline-01` der VM `Wazuh-Lab` erfolgreich erstellt (UUID: `5d5ea9d2-41d9-4da8-bc81-22f7c7276d81`). Eine Wiederherstellung wurde noch nicht getestet.

Die sichtbare Ruleset-Konfiguration in `ossec.conf` enthält die Regelverzeichnisse `ruleset/rules` und `etc/rules`, die Decoder-Verzeichnisse `ruleset/decoders` und `etc/decoders` sowie den Ausschluss `0215-policy_rules.xml`. Das Verzeichnis `/var/ossec/etc/rules/` enthält laut Listing nur `local_rules.xml` (497 Bytes); im gezeigten Ausschnitt befindet sich die SSH-Beispielregel 100001. Keine benutzerdefinierte PowerShell-Regel wurde im gezeigten Inhalt festgestellt. Die vollständige Konfiguration und die lokalen Decoder wurden noch nicht abschließend geprüft.

Die beiden übertragenen XML-Dateien wurden per SHA256 mit dem Manifest verglichen; beide Hashes stimmen überein. Beide Dateien sind mit Python ElementTree parsebar. `0915-win-powershell_rules.xml` enthält 45 Regeln, `0800-sysmon_id_1.xml` enthält 82 Regeln.

### Statische MITRE-Zuordnung T1059.001

Die Suche nach dem exakten XML-Tag und die anschließende XML-Auswertung auf dem Manager ergaben:

| Datei | Regel-IDs (Level) | Anzahl |
| --- | --- | ---: |
| 0800-sysmon_id_1.xml | 92023 (8), 92024 (14), 92027 (4), 92028 (0), 92029 (6), 92033 (3), 92057 (12), 92059 (14), 92065 (6), 92066 (4), 92070 (6), 92071 (12) | 12 |
| 0820-sysmon_id_7.xml | 92151 (12) | 1 |
| 0830-sysmon_id_11.xml | 92216 (0) | 1 |
| 0915-win-powershell_rules.xml | 91822 (12), 91823 (14), 91837 (4), 91843 (3), 91844 (12) | 5 |
| Gesamt | | 19 |

Level-Verteilung: 0: 2; 3: 2; 4: 3; 6: 3; 8: 1; 12: 5; 14: 3.

Dies ist eine statische Inventarisierung expliziter MITRE-Tags, kein Nachweis der empirischen Erkennungsleistung. Andere relevante Regeln ohne diesen Tag können existieren. Telemetrie für Sysmon Event ID 1 und PowerShell Event ID 4104 ist grundsätzlich nachgewiesen; Event IDs 7 und 11 sind nicht verifiziert. Regel 92027 kann auch bei harmlosen verschachtelten PowerShell-Aufrufen auslösen. Die Regeln 91801 und 91802 (Level 0) gruppieren den PowerShell-Kanal bzw. Ereignisse mit ScriptBlockId.

### Alert-Schwelle

```xml
<alerts>
    <log_alert_level>3</log_alert_level>
    <email_alert_level>12</email_alert_level>
</alerts>
```

Der Log-Schwellenwert 3 bleibt für A und B konstant. Die E-Mail-Schwelle 12 belegt nicht, dass E-Mail-Versand aktiv ist. Level-0-Regeln werden nicht als eigenständige Alerts protokolliert. Die 17 explizit getaggten Regeln ab Level 3 sind potenziell alertfähig, jedoch nur bei passenden Ereignissen und erfüllten Regelbedingungen.

Vor der Evaluation werden Ground Truth, feste Ausführungsmethode, eindeutige Run-Zuordnung, der gemeinsame Detektionsendpunkt und der Umgang mit fehlender Telemetrie festgelegt. Entwicklungs-/Pilotfälle werden von den 20 Evaluationsvarianten getrennt. Bis hierher wurden keine Erkennungsregeln geändert und keine empirischen Recall-/FPR-Werte ermittelt.


## 01.12.2026 – Telemetrie-Konfiguration und erster Pilotversuch DEV-001

Die Ausgabe von `C:\Sysmon\Sysmon64.exe -c` bestätigte Sysmon 15.22, Konfigurationsschema 4.90, SHA256 und ProcessCreate (onmatch: exclude). Angezeigter Konfigurationshash: `C0D1D461E075AE2A2DF237997A8F06BA2AC9C37D4927BA9800053143302AD56A`. Image Loading und Network Connection waren deaktiviert. FileCreate war nicht explizit konfiguriert; dessen tatsächliche Ereignisverfügbarkeit wurde nicht geprüft. Der Registry-Wert `EnableScriptBlockLogging` unter `HKLM:\SOFTWARE\Policies\Microsoft\Windows\PowerShell\ScriptBlockLogging` war 1.

Unter `C:\WazuhLab\Tests` wurden Development, Suspicious, Benign und Results angelegt. Entwicklungsversuche gehören nicht zu den 200 geplanten Evaluationsdurchläufen. Geplante Aufteilung: 10 verdächtige und 10 gutartige Varianten, je fünf Wiederholungen pro Ruleset.

DEV-001 (Ground Truth: gutartige Prozessabfrage) wurde zunächst wegen der Execution Policy blockiert. Alle fünf Scopes wurden als Undefined angezeigt. Anschließend wurde für labadmin `Set-ExecutionPolicy -ExecutionPolicy RemoteSigned -Scope CurrentUser` gesetzt. Die Änderung ist nach dem Windows-Baseline-Snapshot erfolgt und muss bei späterer Wiederherstellung berücksichtigt werden. Ausführung aus CMD:

```cmd
powershell.exe -NoProfile -File "C:\WazuhLab\Tests\Development\DEV-001.ps1"
```

Skriptinhalt:

```powershell
Write-Output "WAZUH-DEV-001"; Get-Process | Select-Object -First 5
```

Die Ausgabe enthielt den Marker und fünf Prozesse. Im Dashboard wurde ein zugehöriger Alert gefunden und als JSON aus der Nutzereingabe rekonstruiert (siehe [DEV-001-A-4104.json](../evidence/pilot/DEV-001-A-4104.json); keine byteidentische Exportdatei).

| Merkmal | Beobachtung |
| --- | --- |
| Ruleset | A |
| Agent | WIN-PS-LAB01 / 001 |
| Event-ID / Record-ID | 4104 / 295 |
| Prozess-ID | 4276 |
| Regel | 91815, Level 4 |
| MITRE | T1057 (Process Discovery) |
| Windows-Zeit (UTC) | 2026-12-01T15:06:51.3841504Z |
| Alert-Zeit (UTC) | 2026-12-01T15:06:51.615Z |

Die Differenz der Zeitstempel beträgt etwa 231 ms; ohne verifizierte Uhrensynchronisation keine belastbare Latenzmessung. Die Regel beschreibt die Prozessabfrage korrekt. Ob der Alert als False Positive zählt, hängt vom vorab festzulegenden Detektionsendpunkt ab; insbesondere trägt er nicht T1059.001. Kein Eintrag in der finalen Konfusionsmatrix. Die Korrelation mit Sysmon Event ID 1 über Prozess-ID und Zeit ist noch offen.


## 01.12.2026 – Rohereignisse, Archivindex und endgültiger Untersuchungsumfang

Beim ersten DEV-001-Lauf war Sysmon Event 1 für PID 4276 lokal nachweisbar (15:06:50.354 UTC; Elternprozess cmd.exe). Im Alert-Index wurde kein passender Sysmon-Alert gefunden. Deshalb wurde nach dem ursprünglichen Manager-Snapshot in ossec.conf logall_json auf yes gesetzt (logall bleibt no). Konfigurationsprüfung mit wazuh-analysisd -t und Neustart des Managers wurden durchgeführt; die Ausgabe von archives.json bestätigte neue JSON-Ereignisse.

Ein erneuter DEV-001-Lauf aus CMD lieferte folgende korrelierbare Archivdaten:

| Event-ID | Record-ID | Ziel-PID | Archivzeit UTC | Regel |
| --- | --- | --- | --- | --- |
| 1 | 2103 | 10152 | 17:31:04.212 | kein rule-Feld |
| 4104 | 301 | 10152 | 17:31:05.313 | 91815, Level 4, T1057 |
| 4100 | 302 | 10152 | 17:31:05.315 | kein rule-Feld |

Sysmon ProcessGuid: de10a9be-0457-6b0f-1e06-000000000400; PowerShell ScriptBlockId: 443f8f46-15dc-4c5b-8cb5-d556b4fca78b. Die Sysmon-Ziel-PID steht unter eventdata.processId, die PowerShell-PID unter system.processID. Event 4100 enthält die Warnung Systemfehler; Ursache nicht geklärt, daher vor der Evaluation prüfen. Der Marker und der Skriptpfad sind in den korrelierten Daten sichtbar. Eine grep-Suche nach DEV-001 erfasste zusätzlich einen Manager-Alert 5402, vermutlich durch den Suchbefehl selbst; die Ursache wurde nicht separat verifiziert. Mit jq 1.7 und Filtern auf Agent 001 sowie Event 1/4104 wurden die zwei gewünschten Ereignisse extrahiert.

In /etc/filebeat/filebeat.yml wurde archives.enabled auf true gesetzt, alerts.enabled blieb true. Filebeat-Konfigurationstest und Neustart wurden vom Benutzer bestätigt. In Dashboards Management wurde wazuh-archives-* mit Zeitfeld @timestamp eingerichtet; der Tagesindex wazuh-archives-4.x-2026.12.01 wurde erkannt. Discover zeigte 819 Archivdokumente zum Zeitpunkt des Screenshots. Damit ist der Zugriff auf archivierte Ereignisse in der Oberfläche nachgewiesen; keine Aussage über langfristige Vollständigkeit.

Erweiterte MITRE-Menge: T1059.001, T1027, T1027.010, T1140, T1105, T1620. Die lokale grep-Suche ergab 48 Tag-Treffer, die anschließende XML-Auswertung 47 Regeln (0800: 20; 0820: 1; 0830: 17; 0915: 8; 0990: 1). Die beiden primären Dateien enthalten 28 Kandidaten. In 0915 wurden keine expliziten Referenzen auf 4103, 4104, payload oder contextInfo gefunden. Discover zeigte beim vorgesehenen Event-11-Filter keine Ergebnisse im ausgewählten 24-Stunden-Fenster; das Archiv war nicht während des gesamten Fensters aktiv, und die Suchleiste ist im Screenshot teilweise abgeschnitten. Event 11 wird nicht in den Detektionsendpunkt aufgenommen. Primärer Umfang: Sysmon Event 1 und PowerShell Event 4104.

Der vorab vereinbarte Methodenrahmen ist in [evaluation/protocol.md](../evaluation/protocol.md) dokumentiert. Die konkreten Testfälle und der Korrelationscode sind noch nicht fertiggestellt. Keine formale Evaluation und keine Änderung von Erkennungsregeln bis zu diesem Stand.
