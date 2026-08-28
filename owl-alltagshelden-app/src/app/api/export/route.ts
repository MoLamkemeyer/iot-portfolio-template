import { NextResponse } from "next/server";
import { auth } from "@/auth";
import { prisma } from "@/lib/prisma";
import { dauerInStunden, formatDatumKurz, formatUhrzeit } from "@/lib/format";

// CSV-Export aller abgeschlossenen Besuche – Grundlage für die Abrechnung
// mit den Pflegekassen (Stunden je Kund:in/Mitarbeiter:in) bzw. für die
// Übernahme in eine Branchensoftware (z. B. MediFox/myneva).
export async function GET() {
  const session = await auth();
  if (!session?.user || session.user.role !== "GRUENDER") {
    return NextResponse.json({ error: "Nicht erlaubt" }, { status: 403 });
  }

  const termine = await prisma.termin.findMany({
    where: { status: "ABGESCHLOSSEN" },
    include: { kunde: true, mitarbeiter: true, bericht: true },
    orderBy: { geplantStart: "asc" },
  });

  const kopf = [
    "Datum",
    "Start (geplant)",
    "Ende (geplant)",
    "Start (tatsächlich)",
    "Ende (tatsächlich)",
    "Stunden",
    "Kund:in",
    "Pflegekasse",
    "Pflegegrad",
    "Mitarbeiter:in",
    "Tätigkeiten",
    "Auffälligkeitsgrad",
    "Unterschrift vorhanden",
  ];

  const zeilen = termine.map((t) => {
    const start = t.tatsaechlichStart ?? t.geplantStart;
    const ende = t.tatsaechlichEnde ?? t.geplantEnde;
    const taetigkeiten: string[] = t.bericht
      ? JSON.parse(t.bericht.aktivitaeten || "[]")
      : [];
    return [
      formatDatumKurz(t.geplantStart),
      formatUhrzeit(t.geplantStart),
      formatUhrzeit(t.geplantEnde),
      formatUhrzeit(start),
      formatUhrzeit(ende),
      String(dauerInStunden(start, ende)).replace(".", ","),
      `${t.kunde.vorname} ${t.kunde.nachname}`,
      t.kunde.pflegekasse ?? "",
      t.kunde.pflegegrad ? String(t.kunde.pflegegrad) : "",
      t.mitarbeiter.name,
      taetigkeiten.join("; "),
      t.bericht?.auffaelligkeitsgrad ?? "",
      t.bericht?.unterschriftBild ? "Ja" : "Nein",
    ];
  });

  const csv = [kopf, ...zeilen]
    .map((zeile) => zeile.map(csvFeld).join(";"))
    .join("\r\n");

  // BOM für korrekte Umlaute in Excel.
  const body = "﻿" + csv;

  return new NextResponse(body, {
    headers: {
      "Content-Type": "text/csv; charset=utf-8",
      "Content-Disposition": `attachment; filename="owl-alltagshelden-besuche-${new Date()
        .toISOString()
        .slice(0, 10)}.csv"`,
    },
  });
}

function csvFeld(v: string) {
  if (v.includes(";") || v.includes('"') || v.includes("\n")) {
    return `"${v.replace(/"/g, '""')}"`;
  }
  return v;
}
