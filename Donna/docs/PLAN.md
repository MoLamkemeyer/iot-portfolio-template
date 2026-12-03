# Donna: Umsetzungsplan

Stand: 03.12.2026. Grundlage ist die MVP-Spezifikation „Donna“.

## Arbeitsweise

- Der Code entsteht in einer Cloud-Sitzung ohne Xcode. Gebaut und getestet wird auf dem Mac (siehe `README.md`).
- Jeder Meilenstein endet mit einem Commit. Fehlermeldungen aus Xcode gehen zurück in den Chat und werden im nächsten Commit behoben.
- Die reine Logik liegt in `DonnaCore` und hat Unit-Tests.

## Meilensteine

| # | Inhalt | Status |
|---|---|---|
| 1 | Gerüst: Module, Design-System, Tab-Leiste mit Mikrofon-Button, aufklappbare Seitenleiste (Wischen vom Rand), iPad-Split-View, Dunkelmodus, Seitenleiste sortieren und ausblenden | erledigt, Build auf dem Mac ausstehend |
| 2 | Aufgaben (Wiederholung fest und als Spanne, Übertrag, 3 Hauptaufgaben), Notizen, Erinnerungen, Heute-Feed mit Karten (SwiftData) | offen |
| 3 | Vision Board, Story-Leiste, Ziele und Etappen, Profil, einfaches Onboarding | offen |
| 4 | Kalender (EventKit), Vorbereitungs-Vorlagen, Konflikterkennung | teilweise: Termine lesen und Konflikterkennung fertig, Vorlagen offen |
| 5 | Sprache: Mikrofon, deutscher Befehls-Parser offline, Vorlesen, Siri App Intents | offen |
| 6 | Assistent: Backend-Proxy (Cloudflare Worker), Tool Use, Gedächtnis, Persönlichkeit, Briefing, Review | offen |
| 7 | Fokus-Wächter: FamilyControls, DeviceActivity, Shield, Mitteilung, Kurzbefehle-Zählung, Tausch-Angebot | offen |
| 8 | Fitness: Muskelkarte vorne/hinten, Übungen, HealthKit, Wochenplan | teilweise: Muskelkarte, Übungskatalog mit eigenen Übungen, Trainingstage, Satz-Erfassung mit Bewertung 1 bis 10, Erholung und Belastungssteuerung fertig. HealthKit und Wochenplan offen |
| 9 | Ernährung: 3 Rezepte, Einkaufsliste, Kochmodus mit Wake Word | offen |
| 10 | Menschen, Freizeit, Lesen, Tagesmodus, Lebensrad | offen |
| 11 | Widgets, Onboarding komplett, leere Zustände, Barrierefreiheit, Tests | offen |

## iOS-Grenzen und gewählte Lösungen

1. **Shield zeigt kein großes Bild.** `ShieldConfiguration` erlaubt nur Icon, Titel, Untertitel, zwei Buttons und Hintergrund. Vision-Bild als Icon, Ziel als Titel, Tausch-Aufgabe als Untertitel. Vollbild läuft in Donna.
2. **Shield kann Donna nicht öffnen.** Der Button löst eine lokale Mitteilung aus, ein Tipp öffnet Donna.
3. **Atempause nicht im Shield möglich.** Läuft in Donna nach dem Tipp auf die Mitteilung.
4. **„Zeit am Stück“ gibt es nicht.** DeviceActivity zählt die Nutzung pro Zeitfenster. Umsetzung als „15 Minuten pro Zeitfenster“ mit stündlichen Fenstern.
5. **Siri-Phrasen ohne freien Text.** Siri startet die Aktion und fragt dann nach dem Inhalt. Feste Befehle gehen in einem Satz.
6. **Wake Word nur im Vordergrund** und nur im Kochmodus, Spracherkennung auf dem Gerät.
7. **Pinterest:** Bildadresse oder Screenshot, keine Pin-URL.
8. **Rezepte:** mitgelieferte Grundsammlung, Claude ergänzt online.
9. **Proxy-Absicherung:** App Attest plus Rate-Limit.

## Offene Entscheidungen

- Eigenes Repo für Donna statt Unterordner im Portfolio-Repo?
- Bundle-ID final (aktuell `de.lamkemeyer.donna`), Markenprüfung „Donna“
- Apple Developer Account (nötig ab M5/M7/M8 auf echten Geräten)
- Backend: Cloudflare Worker, Anthropic-API-Key
- Fitness-Uhr

## Connectoren

- **App (iOS):** Kalender über EventKit. Google-Kalender erscheinen, wenn sie unter iOS-Einstellungen, Kalender, Accounts eingebunden sind. Kein eigener Google-Login nötig.
- **Browser-Vorschau:** liest den Google Kalender live über den claude.ai-Connector (nur lesen, nächste 14 Tage). Termine werden nicht in der Seite gespeichert.

## Trainingslogik (DonnaCore/TrainingScience.swift)

- **Belastungsart** nach Wiederholungen: bis 5 Maximalkraft, 6 bis 12 Muskelaufbau, 13 bis 20 Kraftausdauer, darüber Ausdauer.
- **Bewertung 1 bis 10** pro Satz (10 = nichts mehr drin). Ohne Bewertung wird mit 7 gerechnet.
- **Maximalgewicht** geschätzt nach Epley, ergänzt um die Wiederholungen, die noch drin gewesen wären.
- **Erholung** = Grundzeit (24, 48 oder 72 h je Muskel) × Intensität (8/10 = 1,0, je Punkt 12 %) × Umfang (harte Sätze) × Belastungsart (schwer 1,1, über 15 Wdh. 0,9), begrenzt auf 12 bis 96 h. Hilfsmuskeln zählen halb.
- **Belastungssteuerung** (doppelte Progression): obere Wiederholungszahl bei höchstens 8/10 geschafft, dann mehr Gewicht. Bei höchstens 7/10 mehr Gewicht, bei 8 oder 9 eine Wiederholung mehr, bei 10/10 5 % leichter. Ist der Muskel noch nicht erholt, 10 % leichter.
- Claude ergänzt das ab Meilenstein 6 (Muster, Schlaf, Wochenplanung). Die Regeln bleiben die Grundlage, damit alles offline funktioniert.
