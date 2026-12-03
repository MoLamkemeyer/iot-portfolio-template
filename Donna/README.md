# Donna

Persönlicher Assistent für iPhone und iPad (iOS/iPadOS 17+, SwiftUI).
Spezifikation und Plan: [`docs/PLAN.md`](docs/PLAN.md).

## Bauen auf dem Mac

Voraussetzungen: macOS mit Xcode 16 oder neuer, [Homebrew](https://brew.sh).

```bash
brew install xcodegen          # einmalig
cd Donna
xcodegen generate              # erzeugt Donna.xcodeproj aus project.yml
open Donna.xcodeproj
```

In Xcode: Target **Donna** > Signing & Capabilities > Team wählen, dann einen
iPhone- oder iPad-Simulator wählen und `Cmd + R`.

Nach jedem `git pull` erneut `xcodegen generate` ausführen, falls neue Dateien
dazugekommen sind.

### Build per Terminal (für Fehlermeldungen an Claude)

```bash
cd Donna
xcodegen generate
xcodebuild -project Donna.xcodeproj -scheme Donna \
  -destination 'generic/platform=iOS Simulator' build 2>&1 | grep -E "error:|warning:|BUILD" | head -50
```

Die Ausgabe einfach in den Chat kopieren.

### Logik-Tests (ohne Simulator)

```bash
cd Donna/Packages/DonnaKit
DONNA_CORE_ONLY=1 swift test
```

## Aufbau

```
Donna/
├─ project.yml              XcodeGen-Projektbeschreibung
├─ App/                     App-Hülle: Tab-Leiste, Seitenleiste, iPad-Split-View, Einstellungen
├─ Packages/DonnaKit/       Ein Package, ein Target pro Modul
│  ├─ DonnaCore             Modelle und Regeln, reines Swift, getestet
│  ├─ DesignSystem          Farben, Karten, leere Zustände, Story-Kreise
│  ├─ AssistantCore         KI-Assistent (ab M6)
│  ├─ VoiceCore             Sprache (ab M5)
│  └─ Feature*              je ein Modul (Heute, Vision, Notizen, ...)
└─ docs/                    Plan, Datenschutz, Lizenzen
```

Neues Modul hinzufügen: Fall in `AppModule` (DonnaCore) ergänzen, Ordner unter
`Packages/DonnaKit/Sources/Feature<Name>` anlegen, Namen in `Package.swift`
eintragen, Screen in `App/Shell/DestinationView.swift` zuordnen.
