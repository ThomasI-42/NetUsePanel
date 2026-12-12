# NetUsePanel

Kleines Windows-Tool zum Verbinden und Trennen von Netzlaufwerken per Klick – als Ersatz für `net use`-Batchdateien.

![NetUsePanel](docs/screenshot.png)

## Funktionen

- **Kachel pro Laufwerk** – verbundene Laufwerke bleiben „eingerastet“ (blau mit Häkchen). Ist der Buchstabe bereits mit einem anderen Pfad belegt, wird die Kachel orange markiert.
- **Gruppen** – Laufwerke lassen sich gruppieren (z. B. Büro, Zuhause) und pro Gruppe gemeinsam verbinden oder trennen.
- **Meldungen bei Fehlern** – kann ein Laufwerk nicht verbunden werden, erscheint der Grund im Protokoll (mit Windows-Fehlercode).
- **Keine Passwörter in Dateien** – fehlen Anmeldedaten, öffnet Windows den eigenen Anmeldedialog. Mit „Anmeldedaten speichern“ landen sie verschlüsselt in der Windows-Anmeldeinformationsverwaltung.
- **Bearbeitungsmaske** – Gruppen und Laufwerke im Programm erfassen, ändern und per Ziehen oder Hoch/Runter-Buttons sortieren.
- **Start ohne Konfiguration** – fehlt die INI, kann sie direkt im Programm erfasst werden.
- **Fensterposition** wird gespeichert. Liegt sie auf einem nicht mehr vorhandenen Monitor, öffnet das Fenster auf dem Hauptmonitor.
- Windows-11-Optik, Per-Monitor-DPI.

## Download

Die fertige `NetUsePanel.exe` (Win64) gibt es unter [Releases](../../releases/latest). Keine Installation nötig: EXE und `NetUsePanel.ini` in einen Ordner legen und starten.

## Konfiguration

Standardmässig wird `NetUsePanel.ini` neben der EXE verwendet. Ein anderer Pfad kann als Parameter übergeben werden:

```
NetUsePanel.exe "D:\Config\MeineLaufwerke.ini"
```

Jede Sektion ist ein Laufwerk, die Reihenfolge in der Datei bestimmt die Reihenfolge im Fenster:

```ini
[Buero.P]
Group=Buero
Letter=P
Path=\\fileserver\projekte
User=FIRMA\max.muster
Caption=Projekte
```

| Schlüssel          | Bedeutung                                                                  |
|--------------------|----------------------------------------------------------------------------|
| `Group`            | Gruppe (eine Karte pro Gruppe)                                             |
| `Letter`           | Laufwerksbuchstabe                                                         |
| `Path`             | UNC-Pfad                                                                   |
| `User`             | Benutzer, wird im Anmeldedialog vorgeschlagen (optional)                   |
| `Caption`          | Beschriftung der Kachel                                                    |
| `ConnectWithGroup` | `0` = bei „Alle verbinden“ auslassen, z. B. bei doppeltem Buchstaben       |

Beim Speichern aus der Bearbeitungsmaske wird die bisherige Datei als `.bak` gesichert.

## Selbst bauen

Benötigt Delphi 13 (RAD Studio 37.0), nur VCL, keine Fremdkomponenten.

- In der IDE `NetUsePanel.dproj` öffnen und kompilieren, oder
- auf der Kommandozeile `build.bat [Debug|Release] [Win32|Win64]`. Die Ausgabe landet unter `%onsDelphi%\%onsDelphiVersion%\osTools\NetUsePanel\…` (Standard `C:\Delphi\D37_Florence\…`).

## Lizenz

[MIT](LICENSE)
