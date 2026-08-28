import { PrismaClient, AktivitaetKategorie, Role } from "../src/generated/prisma/client";
import { PrismaPg } from "@prisma/adapter-pg";
import bcrypt from "bcryptjs";

if (!process.env.DATABASE_URL) {
  throw new Error("DATABASE_URL fehlt (Postgres-Connection-String).");
}
const adapter = new PrismaPg({ connectionString: process.env.DATABASE_URL });
const prisma = new PrismaClient({ adapter });

// Katalog der "Alltagshelden"-Tätigkeiten. Bewusst beschränkt auf
// hauswirtschaftliche Hilfen & Alltagsbegleitung gemäß § 45a SGB XI / AnFöVO NRW –
// keine medizinische Behandlungspflege oder Grundpflege.
const AKTIVITAETEN: { label: string; kategorie: AktivitaetKategorie }[] = [
  // Haushalt
  { label: "Einkaufen", kategorie: "HAUSHALT" },
  { label: "Wohnung wischen", kategorie: "HAUSHALT" },
  { label: "Staubsaugen", kategorie: "HAUSHALT" },
  { label: "Kochen", kategorie: "HAUSHALT" },
  { label: "Aufräumen", kategorie: "HAUSHALT" },
  { label: "Wäsche waschen", kategorie: "HAUSHALT" },
  { label: "Wäsche bügeln", kategorie: "HAUSHALT" },
  { label: "Fenster putzen", kategorie: "HAUSHALT" },
  { label: "Bett beziehen", kategorie: "HAUSHALT" },
  { label: "Müll rausbringen", kategorie: "HAUSHALT" },
  { label: "Pflanzen gießen", kategorie: "HAUSHALT" },
  { label: "Leichte Gartenarbeit", kategorie: "HAUSHALT" },

  // Begleitung
  { label: "Spazieren gehen", kategorie: "BEGLEITUNG" },
  { label: "Begleitung zum Arzt", kategorie: "BEGLEITUNG" },
  { label: "Begleitung bei Behördengängen", kategorie: "BEGLEITUNG" },
  { label: "Begleitung beim Einkaufen", kategorie: "BEGLEITUNG" },
  { label: "Begleitung zu Terminen", kategorie: "BEGLEITUNG" },

  // Soziales
  { label: "Gesellschaft leisten", kategorie: "SOZIALES" },
  { label: "Spiele spielen", kategorie: "SOZIALES" },
  { label: "Vorlesen", kategorie: "SOZIALES" },
  { label: "Gedächtnistraining", kategorie: "SOZIALES" },
  { label: "Gemeinsames Kochen/Backen", kategorie: "SOZIALES" },
  { label: "Erinnerungen austauschen / Fotoalben ansehen", kategorie: "SOZIALES" },

  // Sonstiges
  { label: "Post / Schriftverkehr erledigen", kategorie: "SONSTIGES" },
  { label: "Erinnerung an Medikamenteneinnahme (nur Erinnerung)", kategorie: "SONSTIGES" },
  { label: "Haustierversorgung", kategorie: "SONSTIGES" },
  { label: "Technikhilfe (Handy/TV/PC)", kategorie: "SONSTIGES" },
];

async function main() {
  console.log("Seed: Aktivitätenkatalog...");
  for (const [i, a] of AKTIVITAETEN.entries()) {
    await prisma.aktivitaet.upsert({
      where: { label: a.label },
      update: { kategorie: a.kategorie, reihenfolge: i },
      create: { label: a.label, kategorie: a.kategorie, reihenfolge: i },
    });
  }

  console.log("Seed: Demo-Nutzer...");
  const gruenderPw = await bcrypt.hash("gruender123!", 10);
  const mitarbeiterPw = await bcrypt.hash("helden123!", 10);

  await prisma.user.upsert({
    where: { email: "gruender@owl-alltagshelden.de" },
    update: {},
    create: {
      name: "Mo Lamkemeyer",
      email: "gruender@owl-alltagshelden.de",
      passwordHash: gruenderPw,
      role: Role.GRUENDER,
    },
  });

  const mitarbeiter = await prisma.user.upsert({
    where: { email: "helferin@owl-alltagshelden.de" },
    update: {},
    create: {
      name: "Lena Beispiel",
      email: "helferin@owl-alltagshelden.de",
      passwordHash: mitarbeiterPw,
      role: Role.MITARBEITER,
    },
  });

  console.log("Seed: Demo-Kundin...");
  const kunde = await prisma.kunde.upsert({
    where: { id: "demo-kunde-1" },
    update: {},
    create: {
      id: "demo-kunde-1",
      vorname: "Erika",
      nachname: "Musterfrau",
      strasse: "Musterstraße 12",
      plz: "33330",
      ort: "Gütersloh",
      telefon: "05241 1234567",
      pflegegrad: 2,
      pflegekasse: "AOK NordWest",
      kontaktPerson: "Peter Musterfrau (Sohn)",
      kontaktTelefon: "0170 1234567",
      besonderheiten:
        "Schlüssel liegt bei Nachbarin Fr. Schmidt (Whg. 3). Mag keinen Kaffee, gerne Tee. Hund 'Bello' ist harmlos.",
      zustaendige: { connect: [{ id: mitarbeiter.id }] },
    },
  });

  console.log("Seed: Beispiel-Termin (heute, geplant)...");
  const heute = new Date();
  const start = new Date(heute);
  start.setHours(10, 0, 0, 0);
  const ende = new Date(heute);
  ende.setHours(12, 0, 0, 0);

  await prisma.termin.upsert({
    where: { id: "demo-termin-1" },
    update: {},
    create: {
      id: "demo-termin-1",
      kundeId: kunde.id,
      mitarbeiterId: mitarbeiter.id,
      geplantStart: start,
      geplantEnde: ende,
      notizVorab: "Wocheneinkauf steht an, Liste liegt in der Küche.",
    },
  });

  console.log("Fertig.");
  console.log("Login Gründer:     gruender@owl-alltagshelden.de / gruender123!");
  console.log("Login Mitarbeiter: helferin@owl-alltagshelden.de / helden123!");
}

main()
  .catch((e) => {
    console.error(e);
    process.exit(1);
  })
  .finally(async () => {
    await prisma.$disconnect();
  });
