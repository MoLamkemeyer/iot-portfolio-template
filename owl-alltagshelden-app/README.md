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
- **Prisma 7** als ORM, standardmäßig auf **SQLite** (Datei `dev.db`) – für den
  Produktivbetrieb einfach auf Postgres/MySQL umstellbar (siehe unten)
- **Auth.js / NextAuth v5** mit E-Mail+Passwort-Login (Credentials-Provider),
  Rollen `MITARBEITER` und `GRUENDER`
- Läuft als eigenständige Web-App/PWA-fähige Seite – keine Cloud-Bindung,
  selbst hostbar (wichtig für DSGVO-Konformität bei Gesundheits-/Pflegedaten)

## Schnellstart (lokal)

```bash
cd owl-alltagshelden-app
npm install                 # installiert Abhängigkeiten, generiert Prisma-Client
cp .env.example .env         # AUTH_SECRET per `openssl rand -base64 32` setzen
npm run db:migrate           # legt die lokale SQLite-DB inkl. Schema an
npm run db:seed              # Demo-Daten: Aktivitätenkatalog, Test-Login, Test-Kundin
npm run dev
```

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

## Von SQLite auf Postgres umstellen (Produktivbetrieb)

1. In `prisma/schema.prisma` den `datasource`-Provider auf `postgresql`
   ändern.
2. In `src/lib/prisma.ts` und `prisma/seed.ts` den SQLite-Adapter
   (`@prisma/adapter-better-sqlite3`) durch den Postgres-Adapter
   (`@prisma/adapter-pg`, `npm install pg @prisma/adapter-pg`) ersetzen.
3. `DATABASE_URL` in der `.env` auf die Postgres-Connection-String setzen.
4. `npm run db:migrate` erneut ausführen.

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
