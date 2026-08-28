import Link from "next/link";
import { requireUser } from "@/lib/authz";
import { prisma } from "@/lib/prisma";
import { TerminStatusBadge } from "@/components/Badges";
import { formatUhrzeit, relativTag } from "@/lib/format";

export default async function HomePage() {
  const user = await requireUser();
  const isGruender = user.role === "GRUENDER";

  const heuteStart = new Date();
  heuteStart.setHours(0, 0, 0, 0);
  const inSiebenTagen = new Date(heuteStart);
  inSiebenTagen.setDate(inSiebenTagen.getDate() + 7);

  const meineTermine = await prisma.termin.findMany({
    where: {
      mitarbeiterId: user.id,
      geplantStart: { gte: heuteStart, lt: inSiebenTagen },
      status: { in: ["GEPLANT", "LAEUFT"] },
    },
    include: { kunde: true },
    orderBy: { geplantStart: "asc" },
    take: 10,
  });

  let kennzahlen: {
    mitarbeitende: number;
    kunden: number;
    termineHeute: number;
    offeneAuffaelligkeiten: number;
  } | null = null;

  if (isGruender) {
    const [mitarbeitende, kunden, termineHeute, offeneAuffaelligkeiten] =
      await Promise.all([
        prisma.user.count({ where: { role: "MITARBEITER", aktiv: true } }),
        prisma.kunde.count({ where: { aktiv: true } }),
        prisma.termin.count({
          where: { geplantStart: { gte: heuteStart, lt: inSiebenTagen } },
        }),
        prisma.besuchsbericht.count({
          where: { auffaelligkeitsgrad: { in: ["HINWEIS", "DRINGEND"] } },
        }),
      ]);
    kennzahlen = { mitarbeitende, kunden, termineHeute, offeneAuffaelligkeiten };
  }

  return (
    <div className="space-y-8">
      <div>
        <h1 className="text-2xl font-bold text-brand-dark">
          Hallo {user.name?.split(" ")[0]} 👋
        </h1>
        <p className="text-foreground/60 mt-1">
          {isGruender
            ? "Hier ist der Überblick über euer Team und alle Einsätze."
            : "Hier sind deine anstehenden Einsätze bei euren Kund:innen."}
        </p>
      </div>

      <div className="flex flex-wrap gap-3">
        <Link
          href="/termine/neu"
          className="bg-brand hover:bg-brand-dark text-white font-medium rounded-md px-4 py-2 text-sm transition-colors"
        >
          + Neuer Termin
        </Link>
        <Link
          href="/kunden/neu"
          className="bg-white border border-black/15 hover:bg-black/5 font-medium rounded-md px-4 py-2 text-sm transition-colors"
        >
          + Neue:r Kund:in
        </Link>
        {isGruender && (
          <Link
            href="/gruender"
            className="bg-white border border-black/15 hover:bg-black/5 font-medium rounded-md px-4 py-2 text-sm transition-colors"
          >
            Zur Gründer-Übersicht →
          </Link>
        )}
      </div>

      {kennzahlen && (
        <div className="grid grid-cols-2 sm:grid-cols-4 gap-3">
          <KennzahlCard label="Aktive Mitarbeitende" value={kennzahlen.mitarbeitende} />
          <KennzahlCard label="Aktive Kund:innen" value={kennzahlen.kunden} />
          <KennzahlCard label="Termine (7 Tage)" value={kennzahlen.termineHeute} />
          <KennzahlCard
            label="Offene Auffälligkeiten"
            value={kennzahlen.offeneAuffaelligkeiten}
            warn={kennzahlen.offeneAuffaelligkeiten > 0}
          />
        </div>
      )}

      <section>
        <h2 className="text-lg font-semibold mb-3">
          {isGruender ? "Deine eigenen Termine (nächste 7 Tage)" : "Deine Termine (nächste 7 Tage)"}
        </h2>
        {meineTermine.length === 0 ? (
          <p className="text-foreground/60 bg-white border border-black/10 rounded-lg p-6 text-center">
            Keine anstehenden Termine{isGruender ? " für dich persönlich" : ""}.
          </p>
        ) : (
          <ul className="space-y-2">
            {meineTermine.map((t) => (
              <li key={t.id}>
                <Link
                  href={`/termine/${t.id}`}
                  className="flex items-center justify-between gap-3 bg-white border border-black/10 rounded-lg px-4 py-3 hover:border-brand/50 hover:shadow-sm transition-all"
                >
                  <div className="min-w-0">
                    <div className="font-medium truncate">
                      {t.kunde.vorname} {t.kunde.nachname}
                    </div>
                    <div className="text-sm text-foreground/60">
                      {relativTag(t.geplantStart)}, {formatUhrzeit(t.geplantStart)}–
                      {formatUhrzeit(t.geplantEnde)} Uhr · {t.kunde.ort}
                    </div>
                  </div>
                  <TerminStatusBadge status={t.status} />
                </Link>
              </li>
            ))}
          </ul>
        )}
      </section>
    </div>
  );
}

function KennzahlCard({
  label,
  value,
  warn,
}: {
  label: string;
  value: number;
  warn?: boolean;
}) {
  return (
    <div
      className={`rounded-lg border p-4 ${
        warn ? "bg-warn-light border-warn/30" : "bg-white border-black/10"
      }`}
    >
      <div className={`text-2xl font-bold ${warn ? "text-warn" : "text-brand-dark"}`}>
        {value}
      </div>
      <div className="text-xs text-foreground/60 mt-0.5">{label}</div>
    </div>
  );
}
