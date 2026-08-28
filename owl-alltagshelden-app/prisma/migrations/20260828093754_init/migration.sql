-- CreateTable
CREATE TABLE "User" (
    "id" TEXT NOT NULL PRIMARY KEY,
    "name" TEXT NOT NULL,
    "email" TEXT NOT NULL,
    "passwordHash" TEXT NOT NULL,
    "role" TEXT NOT NULL DEFAULT 'MITARBEITER',
    "telefon" TEXT,
    "aktiv" BOOLEAN NOT NULL DEFAULT true,
    "createdAt" DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- CreateTable
CREATE TABLE "Kunde" (
    "id" TEXT NOT NULL PRIMARY KEY,
    "vorname" TEXT NOT NULL,
    "nachname" TEXT NOT NULL,
    "strasse" TEXT NOT NULL,
    "plz" TEXT NOT NULL,
    "ort" TEXT NOT NULL,
    "telefon" TEXT,
    "geburtsdatum" DATETIME,
    "pflegegrad" INTEGER,
    "pflegekasse" TEXT,
    "kontaktPerson" TEXT,
    "kontaktTelefon" TEXT,
    "besonderheiten" TEXT,
    "aktiv" BOOLEAN NOT NULL DEFAULT true,
    "createdAt" DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP
);

-- CreateTable
CREATE TABLE "Termin" (
    "id" TEXT NOT NULL PRIMARY KEY,
    "kundeId" TEXT NOT NULL,
    "mitarbeiterId" TEXT NOT NULL,
    "geplantStart" DATETIME NOT NULL,
    "geplantEnde" DATETIME NOT NULL,
    "tatsaechlichStart" DATETIME,
    "tatsaechlichEnde" DATETIME,
    "status" TEXT NOT NULL DEFAULT 'GEPLANT',
    "notizVorab" TEXT,
    "createdAt" DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT "Termin_kundeId_fkey" FOREIGN KEY ("kundeId") REFERENCES "Kunde" ("id") ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT "Termin_mitarbeiterId_fkey" FOREIGN KEY ("mitarbeiterId") REFERENCES "User" ("id") ON DELETE CASCADE ON UPDATE CASCADE
);

-- CreateTable
CREATE TABLE "Aktivitaet" (
    "id" TEXT NOT NULL PRIMARY KEY,
    "label" TEXT NOT NULL,
    "kategorie" TEXT NOT NULL,
    "reihenfolge" INTEGER NOT NULL DEFAULT 0,
    "aktiv" BOOLEAN NOT NULL DEFAULT true
);

-- CreateTable
CREATE TABLE "Besuchsbericht" (
    "id" TEXT NOT NULL PRIMARY KEY,
    "terminId" TEXT NOT NULL,
    "erstellerId" TEXT NOT NULL,
    "aktivitaeten" TEXT NOT NULL DEFAULT '[]',
    "weitereTaetigkeit" TEXT,
    "bericht" TEXT,
    "auffaelligkeiten" TEXT,
    "auffaelligkeitsgrad" TEXT NOT NULL DEFAULT 'KEINE',
    "unterschriftBild" TEXT,
    "unterschriftName" TEXT,
    "unterschriftZeitpunkt" DATETIME,
    "keineUnterschriftGrund" TEXT,
    "createdAt" DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "updatedAt" DATETIME NOT NULL,
    CONSTRAINT "Besuchsbericht_terminId_fkey" FOREIGN KEY ("terminId") REFERENCES "Termin" ("id") ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT "Besuchsbericht_erstellerId_fkey" FOREIGN KEY ("erstellerId") REFERENCES "User" ("id") ON DELETE RESTRICT ON UPDATE CASCADE
);

-- CreateTable
CREATE TABLE "_KundeMitarbeiter" (
    "A" TEXT NOT NULL,
    "B" TEXT NOT NULL,
    CONSTRAINT "_KundeMitarbeiter_A_fkey" FOREIGN KEY ("A") REFERENCES "Kunde" ("id") ON DELETE CASCADE ON UPDATE CASCADE,
    CONSTRAINT "_KundeMitarbeiter_B_fkey" FOREIGN KEY ("B") REFERENCES "User" ("id") ON DELETE CASCADE ON UPDATE CASCADE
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
CREATE UNIQUE INDEX "_KundeMitarbeiter_AB_unique" ON "_KundeMitarbeiter"("A", "B");

-- CreateIndex
CREATE INDEX "_KundeMitarbeiter_B_index" ON "_KundeMitarbeiter"("B");
