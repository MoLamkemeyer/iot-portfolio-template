import Link from "next/link";
import { requireGruender } from "@/lib/authz";
import { prisma } from "@/lib/prisma";
import { AuffaelligkeitBadge } from "@/components/Badges";
import { formatDatumUhrzeit, dauerInStunden } from "@/lib/format";

export default async function GruenderDashboardPage() {
  await requireGruender();

  const heuteStart = new Date();
  heuteStart.setHours(0, 0, 0, 0);
  const in7Tagen = new Date(heuteStart);
  in7Tagen.setDate(in7Tagen.getDate() + 7);
  const vor30Tagen = new Date(heuteStart);
  vor30Tagen.setDate(vor30Tagen.getDate() - 30);

  const [
    mitarbeitende,
    kunden,
    termineOffen,
    auffaelligeBerichte,
    abgeschlosseneTermine30Tage,
  ] = await Promise.all([
    prisma.user.findMany({
      where: { role: "MITARBEITER" },
      orderBy: { name: "asc" },
      include: {
        _count: { select: { termine: true, kunden: true } },
      },
    }),
    prisma.kunde.count({ where: { aktiv: true } }),
    prisma.termin.count({
      where: { geplantStart: { gte: heuteStart, lt: in7Tagen }, status: { in: ["GEPLANT", "LAEUFT"] } },
    }),
    prisma.besuchsbericht.findMany({
      where: { auffaelligkeitsgrad: { in: ["HINWEIS", "DRINGEND"] } },
      include: { termin: { include: { kunde: true, mitarbeiter: true } } },
      orderBy: { createdAt: "desc" },
      take: 15,
    }),
    prisma.termin.findMany({
      where: {
        status: "ABGESCHLOSSEN",
        tatsaechlichStart: { gte: vor30Tagen },
        tatsaechlichEnde: { not: null },
      },
      select: { tatsaechlichStart: true, tatsaechlichEnde: true },
    }),
  ]);

  const stundenLetzte30Tage = abgeschlosseneTermine30Tage.reduce((sum, t) => {
    if (!t.tatsaechlichStart || !t.tatsaechlichEnde) return sum;
    return sum + dauerInStunden(t.tatsaechlichStart, t.tatsaechlichEnde);
  }, 0);

  return (
    <div className="space-y-8">
      <div className="flex items-center justify-between flex-wrap gap-3">
        <h1 className="text-2xl font-bold text-brand-dark">Gründer-Übersicht</h1>
        <a
          href="/api/export"
          className="bg-white border border-black/15 hover:bg-black/5 font-medium rounded-md px-4 py-2 text-sm transition-colors"
        >
          ⬇ Besuche als CSV exportieren
        </a>
      </div>

      <div className="grid grid-cols-2 sm:grid-cols-4 gap-3">
        <Kennzahl label="Aktive Mitarbeitende" value={mitarbeitende.length} />
        <Kennzahl label="Aktive Kund:innen" value={kunden} />
        <Kennzahl label="Termine (7 Tage)" value={termineOffen} />
        <Kennzahl
          label="Std. geleistet (30 Tage)"
          value={Math.round(stundenLetzte30Tage * 10) / 10}
        />
      </div>

      <section>
        <h2 className="text-lg font-semibold mb-3">
          Auffälligkeiten <span className="text-sm font-normal text-foreground/50">(zuletzt gemeldet)</span>
        </h2>
        {auffaelligeBerichte.length === 0 ? (
          <p className="text-foreground/60 bg-white border border-black/10 rounded-lg p-6 text-center">
            Aktuell keine gemeldeten Auffälligkeiten. 🎉
          </p>
        ) : (
          <ul className="space-y-2">
            {auffaelligeBerichte.map((b) => (
              <li key={b.id}>
                <Link
                  href={`/termine/${b.terminId}`}
                  className="block bg-white border border-black/10 rounded-lg px-4 py-3 hover:border-brand/50 hover:shadow-sm transition-all"
                >
                  <div className="flex items-center justify-between gap-2 flex-wrap">
                    <div className="font-medium">
                      {b.termin.kunde.vorname} {b.termin.kunde.nachname}
                      <span className="text-foreground/50 font-normal">
                        {" "}
                        · von {b.termin.mitarbeiter.name}
                      </span>
                    </div>
                    <AuffaelligkeitBadge grad={b.auffaelligkeitsgrad} />
                  </div>
                  {b.auffaelligkeiten && (
                    <p className="text-sm text-foreground/70 mt-1 line-clamp-2">
                      {b.auffaelligkeiten}
                    </p>
                  )}
                  <p className="text-xs text-foreground/40 mt-1">
                    {formatDatumUhrzeit(b.createdAt)}
                  </p>
                </Link>
              </li>
            ))}
          </ul>
        )}
      </section>

      <section>
        <h2 className="text-lg font-semibold mb-3">Team</h2>
        <div className="grid sm:grid-cols-2 lg:grid-cols-3 gap-3">
          {mitarbeitende.map((m) => (
            <div
              key={m.id}
              className="bg-white border border-black/10 rounded-lg p-4"
            >
              <div className="font-medium flex items-center gap-2">
                {m.name}
                {!m.aktiv && (
                  <span className="text-xs bg-neutral-200 text-neutral-600 rounded-full px-2 py-0.5">
                    inaktiv
                  </span>
                )}
              </div>
              <div className="text-sm text-foreground/60">{m.email}</div>
              <div className="text-xs text-foreground/50 mt-2">
                {m._count.kunden} Kund:innen zugeordnet · {m._count.termine} Termine gesamt
              </div>
            </div>
          ))}
        </div>
      </section>
    </div>
  );
}

function Kennzahl({ label, value }: { label: string; value: number }) {
  return (
    <div className="rounded-lg border border-black/10 bg-white p-4">
      <div className="text-2xl font-bold text-brand-dark">{value}</div>
      <div className="text-xs text-foreground/60 mt-0.5">{label}</div>
    </div>
  );
}
