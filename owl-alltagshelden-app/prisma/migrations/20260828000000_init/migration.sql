-- CreateSchema
CREATE SCHEMA IF NOT EXISTS "public";

-- CreateEnum
CREATE TYPE "Role" AS ENUM ('MITARBEITER', 'GRUENDER');

-- CreateEnum
CREATE TYPE "TerminStatus" AS ENUM ('GEPLANT', 'LAEUFT', 'ABGESCHLOSSEN', 'STORNIERT');

-- CreateEnum
CREATE TYPE "AktivitaetKategorie" AS ENUM ('HAUSHALT', 'BEGLEITUNG', 'SOZIALES', 'SONSTIGES');

-- CreateEnum
CREATE TYPE "Auffaelligkeitsgrad" AS ENUM ('KEINE', 'HINWEIS', 'DRINGEND');

-- CreateTable
CREATE TABLE "User" (
    "id" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    "email" TEXT NOT NULL,
    "passwordHash" TEXT NOT NULL,
    "role" "Role" NOT NULL DEFAULT 'MITARBEITER',
    "telefon" TEXT,
    "aktiv" BOOLEAN NOT NULL DEFAULT true,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "User_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Kunde" (
    "id" TEXT NOT NULL,
    "vorname" TEXT NOT NULL,
    "nachname" TEXT NOT NULL,
    "strasse" TEXT NOT NULL,
    "plz" TEXT NOT NULL,
    "ort" TEXT NOT NULL,
    "telefon" TEXT,
    "geburtsdatum" TIMESTAMP(3),
    "pflegegrad" INTEGER,
    "pflegekasse" TEXT,
    "kontaktPerson" TEXT,
    "kontaktTelefon" TEXT,
    "besonderheiten" TEXT,
    "aktiv" BOOLEAN NOT NULL DEFAULT true,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "Kunde_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Termin" (
    "id" TEXT NOT NULL,
    "kundeId" TEXT NOT NULL,
    "mitarbeiterId" TEXT NOT NULL,
    "geplantStart" TIMESTAMP(3) NOT NULL,
    "geplantEnde" TIMESTAMP(3) NOT NULL,
    "tatsaechlichStart" TIMESTAMP(3),
    "tatsaechlichEnde" TIMESTAMP(3),
    "status" "TerminStatus" NOT NULL DEFAULT 'GEPLANT',
    "notizVorab" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "Termin_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Aktivitaet" (
    "id" TEXT NOT NULL,
    "label" TEXT NOT NULL,
    "kategorie" "AktivitaetKategorie" NOT NULL,
    "reihenfolge" INTEGER NOT NULL DEFAULT 0,
    "aktiv" BOOLEAN NOT NULL DEFAULT true,

    CONSTRAINT "Aktivitaet_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Besuchsbericht" (
    "id" TEXT NOT NULL,
    "terminId" TEXT NOT NULL,
    "erstellerId" TEXT NOT NULL,
    "aktivitaeten" TEXT NOT NULL DEFAULT '[]',
    "weitereTaetigkeit" TEXT,
    "bericht" TEXT,
    "auffaelligkeiten" TEXT,
    "auffaelligkeitsgrad" "Auffaelligkeitsgrad" NOT NULL DEFAULT 'KEINE',
    "unterschriftBild" TEXT,
    "unterschriftName" TEXT,
    "unterschriftZeitpunkt" TIMESTAMP(3),
    "keineUnterschriftGrund" TEXT,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "Besuchsbericht_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "_KundeMitarbeiter" (
    "A" TEXT NOT NULL,
    "B" TEXT NOT NULL,

    CONSTRAINT "_KundeMitarbeiter_AB_pkey" PRIMARY KEY ("A","B")
);

-- CreateIndex
CREATE UNIQUE INDEX "User_email_key" ON "User"("email");

-- CreateIndex
CREATE INDEX "Termin_mitarbeiterId_geplantStart_idx" ON "Termin"("mitarbeiterId", "geplantStart");

-- CreateIndex
CREATE INDEX "Termin_kundeId_geplantStart_idx" ON "Termin"("kundeId", "geplantStart");

-- CreateIndex
CREATE UNIQUE INDEX "Aktivitaet_label_key" ON "Aktivitaet"("label");

-- CreateIndex
CREATE UNIQUE INDEX "Besuchsbericht_terminId_key" ON "Besuchsbericht"("terminId");

-- CreateIndex
CREATE INDEX "Besuchsbericht_erstellerId_idx" ON "Besuchsbericht"("erstellerId");

-- CreateIndex
CREATE INDEX "Besuchsbericht_auffaelligkeitsgrad_idx" ON "Besuchsbericht"("auffaelligkeitsgrad");

-- CreateIndex
CREATE INDEX "_KundeMitarbeiter_B_index" ON "_KundeMitarbeiter"("B");

-- AddForeignKey
ALTER TABLE "Termin" ADD CONSTRAINT "Termin_kundeId_fkey" FOREIGN KEY ("kundeId") REFERENCES "Kunde"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Termin" ADD CONSTRAINT "Termin_mitarbeiterId_fkey" FOREIGN KEY ("mitarbeiterId") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Besuchsbericht" ADD CONSTRAINT "Besuchsbericht_terminId_fkey" FOREIGN KEY ("terminId") REFERENCES "Termin"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Besuchsbericht" ADD CONSTRAINT "Besuchsbericht_erstellerId_fkey" FOREIGN KEY ("erstellerId") REFERENCES "User"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "_KundeMitarbeiter" ADD CONSTRAINT "_KundeMitarbeiter_A_fkey" FOREIGN KEY ("A") REFERENCES "Kunde"("id") ON DELETE CASCADE ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "_KundeMitarbeiter" ADD CONSTRAINT "_KundeMitarbeiter_B_fkey" FOREIGN KEY ("B") REFERENCES "User"("id") ON DELETE CASCADE ON UPDATE CASCADE;

