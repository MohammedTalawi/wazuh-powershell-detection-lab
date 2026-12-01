# Evaluationsprotokoll – Wazuh PowerShell Detection

Stand: 01.12.2026. Vorab festgelegter Methodenrahmen vor Entwicklung von Ruleset B und formaler Evaluation. Die bisherigen DEV-Pilotversuche sind keine Evaluationsdaten. Die konkreten Testfälle und der Korrelationscode werden separat vor der Messung versioniert.

## Forschungsfrage und Hypothesen

Kann ein optimiertes Wazuh-Regelwerk B gegenüber dem unveränderten Standardregelwerk A verdächtige PowerShell-Aktivitäten in einer kontrollierten Laborumgebung zuverlässiger erkennen, ohne die False Positive Rate zu erhöhen?

- H1: Recall(B) > Recall(A).
- H2: FPR(B) <= FPR(A).
- Precision als ergänzende Messgröße; keine Behauptung statistischer Signifikanz.

## Untersuchungsumfang

Primärer Endpunkt: Sysmon Event ID 1 (Process Creation) und Microsoft-Windows-PowerShell/Operational Event ID 4104 (Script Block Logging). Event IDs 3, 5, 7, 11, 4100 und 4103 sowie sonstige Datenquellen bleiben außerhalb des Endpunkts.

Am 01.12.2026 zeigte Discover im Index-Pattern wazuh-archives-* mit dem vorgesehenen Filter für Agent 001, Sysmon Operational und Event ID 11 im gewählten 24-Stunden-Fenster keine Treffer (Suchleiste im Screenshot teilweise abgeschnitten). Das belegt weder vollständige 24-Stunden-Abdeckung noch grundsätzlich deaktivierte Erfassung. Die statische Prüfung von 0915-win-powershell_rules.xml ergab keine expliziten Referenzen auf 4103, 4104, payload oder contextInfo. Die Regelhierarchie verwendet ScriptBlockId und überwiegend scriptBlockText. Ein 4104-Alert ist durch DEV-001 nachgewiesen.

168 Standard-XML-Dateien sind im SHA256-Manifest erfasst. Die erweiterte MITRE-Inventarisierung ergab 48 Tag-Treffer in 47 Regeln, darunter 28 Regeln in den Dateien 0800 (20) und 0915 (8). Das ist eine statische Kandidatenliste, keine empirische Abdeckungsquote oder abschließende Liste aller relevanten Regeln.

## Konstant gehaltene Bedingungen

A: unveränderte Standardregeln einschließlich vorhandener lokaler Beispielregel und bestehender Ladepfade/Ausschlüsse. B: dokumentierte, begründete lokale Ergänzungen bzw. Overrides. Kein Retagging oder Anheben von Levels allein zur Verbesserung der Messwerte. Vor der Evaluation werden beide effektiven Regelstände und die gemeinsamen Konfigurationen per Hash dokumentiert. Die ursprünglichen Snapshots stammen teilweise aus der Zeit vor den späteren Archivierungs- und Execution-Policy-Änderungen; Wiederherstellungen müssen dies berücksichtigen.

Sysmon-Konfiguration, Script Block Logging, Execution Policy RemoteSigned (CurrentUser), Log-Schwelle 3, logall_json=yes und Filebeat-Archivierung werden für beide Bedingungen identisch gehalten. Microsoft Defender und AMSI sollen aktiviert bleiben; der tatsächliche Schutzstatus ist vor der Messung zu überprüfen. Ausschließlich harmlose Testdaten und autorisierte lokale Simulationen. Keine reale Schadsoftware. Ausführungskontext je Variante ist in A und B gleich; Abweichungen zwischen Paaren sind explizite experimentelle Faktoren.

## Testdesign

- 20 Evaluationsvarianten: 10 verdächtige Simulationen und 10 legitime Aktivitäten, davon mindestens 4 Hard Negatives; geplant sind 5 vergleichbare Paare.
- Pro Variante und Regelwerk 5 gültige Wiederholungen, entsprechend 200 geplanten Basisdurchläufen.
- Separate Entwicklungsfälle (angestrebt 8–10). Evaluationsvarianten nicht zur Anpassung von B verwenden.
- Ground Truth wird vor dem Test anhand des vorgesehenen Szenarios und seines Kontexts festgelegt, nicht aus dem Alert abgeleitet. Ein technischer Indikator allein ist kein Beweis bösartiger Absicht.
- Vergleichspaare sollen sich in möglichst wenigen, vorab dokumentierten Kontextvariablen unterscheiden.
- Reihenfolge, Laufabstände, konkrete Fallimplementierungen und erwartete Telemetrie je Variante sind noch festzulegen. Gleicher Ablauf je Variante in A und B, keine überlappenden Testfenster.

## Detektionsendpunkt

Ein gültiger Lauf gilt als positiv erkannt, wenn mindestens ein dem Lauf eindeutig zuordenbarer Alert innerhalb von 120 Sekunden nach Testbeginn (UTC, dokumentierte Uhrenprüfung) vorliegt und alle folgenden Bedingungen erfüllt:

1. Quelle ist Sysmon Event 1 oder PowerShell Event 4104 im jeweiligen Kanal.
2. Mindestens ein MITRE-Tag des Alerts liegt in der vorab festgelegten Menge: T1059.001, T1027, T1027.010, T1140, T1105, T1620. Exakte ID-Übereinstimmung; keine implizite Erweiterung auf sämtliche Untertechniken.
3. Der Wazuh-Regellevel erreicht die jeweilige Schwelle. Primär >= 6, sekundär >= 3 und >= 10.
4. Der Alert ist anhand der Run-ID und der Prozess-/Zeitkorrelation eindeutig der Testhandlung zugeordnet. Eine wörtliche Run-ID in jedem einzelnen Alert wird nicht vorausgesetzt.

Der gleiche Endpunkt gilt für A und B unabhängig von Regelnummern. Mehrere Alerts pro Lauf ergeben nur eine binäre Entscheidung. Zusätzlich wird eine Auswertung ausschließlich für T1059.001 berichtet. Der Endpunkt misst definierte sicherheitsrelevante Alerts, nicht jede mögliche Beobachtung oder jeden beliebigen Alert.

## Korrelation und Datenqualität

Run-ID ohne verdächtige Schlüsselwörter; identischer logischer Marker in A und B, getrennte Metadaten für Regelwerk, Versuch und Zeit. Ein Ausführungsprotokoll erfasst Start, Ende, Ausführungsstatus und erwartete Telemetrie. Prozessbaum anhand Sysmon eventdata.processGuid und parentProcessGuid rekonstruieren. PowerShell 4104 über system.processID mit Sysmon eventdata.processId, Agent, Zeitfenster und gegebenenfalls Skriptpfad verknüpfen; ScriptBlockId zur Gruppierung zusammengehöriger Skriptblöcke nutzen. PID-Wiederverwendung berücksichtigen. Sysmon system.processID ist nicht die PID des neu erzeugten Prozesses. Die Zuordnung soll automatisiert mit Python erfolgen und vor der Evaluation an Entwicklungsfällen geprüft werden.

Archive dienen als Empfangsnachweis, Alerts als Nachweis des Detektionsendpunkts. Keine fehlende Telemetrie automatisch als FN werten. Gültigkeit anhand der vorab je Fall festgelegten Ausführungs- und Telemetrieanforderungen, nicht anhand des Vorhandenseins eines Alerts, entscheiden. Blockierungen durch Defender/AMSI dokumentieren; bloße Prozessstarts belegen keine erfolgreiche Ausführung der Zielhandlung. Nicht ausgeführte Zielhandlungen gelten für die geplanten Ausführungsszenarien als ungültig. Ungültige Läufe mit Ursache protokollieren; bis zu 3 zusätzliche Versuche je Variante und Regelwerk. Werden 5 gültige Läufe nicht erreicht, ist die Variante für diese Bedingung nicht auswertbar. Ausfälle und Gründe transparent berichten.

## Auswertung

Primäre Analyseeinheit ist die Variante, nicht der einzelne Lauf. Eine Variante gilt je Schwelle als erkannt, wenn mindestens 4 ihrer 5 gültigen Läufe erkannt wurden. Für den direkten A/B-Vergleich nur beidseitig auswertbare Varianten verwenden; Ausfälle und tatsächliche Nenner je Klasse gesondert berichten.

| Ground Truth | Erkannt | Nicht erkannt |
| --- | --- | --- |
| Verdächtig | TP | FN |
| Legitim | FP | TN |

- Recall = TP / (TP + FN)
- FPR = FP / (FP + TN)
- Precision = TP / (TP + FP)
- Nenner 0: Kennzahl nicht definiert (NA).
- Wiederholungen separat als Stabilitätsmessung berichten (Erkennungsquote je Variante, Abweichungen, ungültige Läufe).
- Hintergrund-Alerts pro Stunde separat für A und B in gleich langen vergleichbaren Beobachtungsfenstern auswerten, nicht der Konfusionsmatrix zuordnen. Dauer und Filter vor der Messung festlegen.
- Bei 10 auswertbaren Varianten je Klasse verändern einzelne Fälle Recall bzw. FPR um 10 Prozentpunkte. Explorative Laborstudie; keine Generalisierung auf alle PowerShell-Angriffe oder Unternehmensnetze. Precision hängt vom künstlich ausgeglichenen Testkatalog ab.

## Vor der formalen Messung noch offen

1. evaluation/testcases.csv mit konkreten Fällen, Paarzuordnung, Ground Truth, Kontextfaktoren und erwarteter Telemetrie; getrenntes Entwicklungsmanifest.
2. Reproduzierbare Ausführung, Run-Protokoll und geprüfter Korrelationscode; feste Reihenfolge und Hintergrund-Messfenster.
3. Schutzstatus, Uhrensynchronisation, Konfigurationen, Speicherverbrauch und Wiederherstellbarkeit prüfen; finalen A-Zustand sichern.
4. B ausschließlich anhand der Entwicklungsfälle entwickeln, Änderungen dokumentieren und B vor Evaluation einfrieren.
5. Dieses Protokoll und die ergänzenden Dateien vor der Messung versionieren. Änderungen nachvollziehbar kennzeichnen; keine nachträgliche Anpassung an Evaluationsergebnisse.

Bis zu diesem Stand liegen keine formalen Recall-, FPR- oder Precision-Werte vor.
