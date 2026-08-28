# OWL Alltagshelden – Mitarbeiter-App

Interne Web-App für die OWL Alltagshelden GmbH. Sie richtet sich an die
**Angestellten** (Studierende, Azubis, Schüler:innen als Alltagshelfer:innen),
nicht an die betreuten Kund:innen. Die App deckt den kompletten
Arbeitsalltag eines Einsatzes ab:

- **Termine koordinieren** – eigene Einsätze im Überblick (heute/diese Woche),
  neue Termine anlegen.
- **Kund:innen aktiv verwalten** – Stammdaten, Pflegegrad, Notfallkontakt,
  dauerhafte Besonderheiten (Schlüssel, Vorlieben, Zugang zur Wohnung …).
- **Besuch dokumentieren** – Ankreuz-Liste typischer "Alltagshelden"-Tätigkeiten
  (Einkaufen, Wischen, Saugen, Kochen, Aufräumen, Spiele spielen, Spazieren
  gehen, Gesellschaft leisten, u. v. m.) plus Freitext für alles, was nicht in
  der Liste steht.
- **Bericht & Auffälligkeiten** – Freitext-Bericht zum Besuch und ein
  gesondertes Auffälligkeiten-Feld mit Dringlichkeitsstufe (Keine / Hinweis /
  Dringend), das direkt an die Gründung gemeldet wird.
- **Digitale Unterschrift** – die Kundin/der Kunde (oder eine anwesende
  Vertretung) bestätigt den Besuch bzw. die geleisteten Stunden per
  Finger-/Stift-Unterschrift auf dem Gerät der/des Mitarbeitenden. Ist das
  nicht möglich, wird stattdessen ein Grund dokumentiert.
- **Gründer-Übersicht** – die Geschäftsführung sieht jederzeit **alles**: alle
  Mitarbeitenden, alle Kund:innen, alle Termine/Berichte, alle gemeldeten
  Auffälligkeiten sowie einen CSV-Export aller abgeschlossenen Besuche als
  Grundlage für die Abrechnung.

Der Tätigkeitskatalog orientiert sich bewusst an den nach § 45a SGB XI /
AnFöVO NRW förderfähigen "Angeboten zur Unterstützung im Alltag"
(hauswirtschaftliche Hilfen & Alltagsbegleitung) – **keine** medizinische
Behandlungs- oder Grundpflege.

## Tech-Stack

- **Next.js 16** (App Router, TypeScript, Server Actions) + **Tailwind CSS 4**
- **Prisma 7** als ORM auf **Postgres** (läuft z. B. mit Neon oder Vercel
  Postgres als kostenloser Cloud-Datenbank, siehe Deploy-Anleitung unten)
- **Auth.js / NextAuth v5** mit E-Mail+Passwort-Login (Credentials-Provider),
  Rollen `MITARBEITER` und `GRUENDER`
- Läuft als eigenständige Web-App/PWA-fähige Seite – kein Vendor-Lock-in,
  selbst hostbar (wichtig für DSGVO-Konformität bei Gesundheits-/Pflegedaten)

## Live-Vorschau auf Vercel deployen (ohne Terminal)

Der schnellste Weg zu einer echten, klickbaren URL – ca. 5 Minuten, alles per
Maus im Browser:

1. **Datenbank anlegen:** Auf [neon.com](https://neon.com) kostenlos mit
   GitHub-Account anmelden → "Create a project" → einen Namen vergeben (z. B.
   `owl-alltagshelden`) → Region `Europe` wählen (DSGVO) → erstellen. Auf der
   Projektseite den **Connection String** kopieren (Format
   `postgresql://…`).
2. **Auf Vercel importieren:** Auf [vercel.com](https://vercel.com) kostenlos
   mit demselben GitHub-Account anmelden → "Add New…" → "Project" → das
   Repository `MoLamkemeyer/iot-portfolio-template` auswählen und importieren.
3. **Root Directory setzen:** Im Import-Dialog bei "Root Directory" auf
   "Edit" klicken und `owl-alltagshelden-app` auswählen (nicht das
   Repository-Wurzelverzeichnis).
4. **Umgebungsvariablen eintragen** (Abschnitt "Environment Variables"):
   - `DATABASE_URL` → der Connection String aus Schritt 1
   - `AUTH_SECRET` → ein beliebiger, langer Zufallswert (z. B. mit
     `openssl rand -base64 32` erzeugt, oder ein beliebiger Passwort-Generator)
   - `AUTH_TRUST_HOST` → `true`
5. Auf **"Deploy"** klicken und ein paar Minuten warten. Vercel führt beim
   ersten Deploy automatisch `prisma migrate deploy` (Datenbankschema
   anlegen) und das Seed-Skript (Demo-Daten) aus – siehe
   `"vercel-build"`-Skript in `package.json`.
6. Nach Abschluss zeigt Vercel eine URL wie `owl-alltagshelden-app.vercel.app`
   – die kannst du direkt öffnen und mit den Demo-Logins unten einloggen.

Jeder weitere Push auf den Branch deployt automatisch neu.

## Schnellstart (lokal, für Entwickler:innen)

```bash
cd owl-alltagshelden-app
npm install                  # installiert Abhängigkeiten, generiert Prisma-Client
cp .env.example .env         # DATABASE_URL (Postgres) + AUTH_SECRET setzen
npm run db:migrate           # legt das Schema in der Postgres-DB an
npm run db:seed              # Demo-Daten: Aktivitätenkatalog, Test-Login, Test-Kundin
npm run dev
```

Für `DATABASE_URL` reicht lokal auch eine kostenlose Neon-Datenbank (siehe
Schritt 1 oben) oder eine eigene lokale Postgres-Instanz.

Danach unter `http://localhost:3000` einloggen. Die Zugangsdaten aus dem Seed:

| Rolle       | E-Mail                              | Passwort      |
| ----------- | ------------------------------------ | -------------- |
| Gründer:in  | `gruender@owl-alltagshelden.de`      | `gruender123!` |
| Mitarbeiter | `helferin@owl-alltagshelden.de`      | `helden123!`   |

⚠️ Nur für lokale Demo-Zwecke – vor dem echten Betrieb Passwörter ändern
bzw. die Demo-Nutzer entfernen (siehe `prisma/seed.ts`).

## Neue Mitarbeitende anlegen

Als Gründer:in unter **Mitarbeitende → + Neue:r Mitarbeiter:in** einen Zugang
anlegen. Es wird automatisch ein zufälliges Startpasswort erzeugt und einmalig
angezeigt – dieses muss sicher (persönlich/verschlüsselt) an die neue Person
weitergegeben werden. Ein Passwort-Reset-Flow per E-Mail ist in dieser Version
noch nicht enthalten (kein Mailversand konfiguriert).

## Datenmodell (Kurzüberblick)

Siehe `prisma/schema.prisma` für Details.

- `User` – Mitarbeitende & Gründer:innen (Rolle, Zugangsdaten)
- `Kunde` – betreute Person, inkl. Pflegegrad, Notfallkontakt, dauerhaften
  Besonderheiten und den zuständigen Mitarbeitenden (n:m)
- `Termin` – geplanter/durchgeführter Einsatz bei einer/einem Kund:in
- `Aktivitaet` – Katalog der ankreuzbaren "Alltagshelden"-Tätigkeiten
  (kategorisiert: Haushalt, Begleitung, Soziales, Sonstiges)
- `Besuchsbericht` – 1:1 zu einem Termin: erledigte Aktivitäten, Freitext-
  Bericht, Auffälligkeiten inkl. Dringlichkeit, digitale Unterschrift

## Weiterführende Punkte für den echten Rollout

- **E-Mail-Versand** für Zugangsdaten/Passwort-Reset (z. B. über einen
  SMTP-Provider) statt der aktuellen "Startpasswort einmalig anzeigen"-Lösung.
- **Auftragsverarbeitung/Hosting** so wählen, dass Gesundheits-/Pflegedaten
  DSGVO-konform (Art. 9 DSGVO, besondere Kategorien) verarbeitet werden –
  Hosting in der EU, Verschlüsselung at rest, AV-Vertrag mit dem Hoster.
  Deshalb bewusst kein Cloud-Vendor-Lock-in: Next.js + Postgres lassen sich
  auf jedem eigenen Server oder EU-Hoster betreiben.
- **Anbindung an eine Branchen-/Abrechnungssoftware** (z. B. MediFox, myneva)
  über den CSV-Export als Startpunkt, später ggf. per DTA-Schnittstelle.
- **Offline-Fähigkeit** (PWA/Service Worker), falls Mitarbeitende regelmäßig
  ohne Empfang bei Kund:innen sind.
