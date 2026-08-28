import Link from "next/link";
import { requireUser } from "@/lib/authz";
import { prisma } from "@/lib/prisma";
import { TerminStatusBadge, AuffaelligkeitBadge } from "@/components/Badges";
import { formatDatumKurz, formatUhrzeit, relativTag } from "@/lib/format";

export default async function TermineListePage() {
  const user = await requireUser();
  const isGruender = user.role === "GRUENDER";

  const termine = await prisma.termin.findMany({
    where: isGruender ? {} : { mitarbeiterId: user.id },
    include: {
      kunde: true,
      mitarbeiter: { select: { name: true } },
      bericht: { select: { auffaelligkeitsgrad: true } },
    },
    orderBy: { geplantStart: "desc" },
    take: 100,
  });

  const kommend = termine
    .filter((t) => t.status === "GEPLANT" || t.status === "LAEUFT")
    .sort((a, b) => a.geplantStart.getTime() - b.geplantStart.getTime());
  const vergangen = termine.filter(
    (t) => t.status === "ABGESCHLOSSEN" || t.status === "STORNIERT"
  );

  return (
    <div className="space-y-8">
      <div className="flex items-center justify-between flex-wrap gap-3">
        <h1 className="text-2xl font-bold text-brand-dark">
          {isGruender ? "Alle Termine" : "Meine Termine"}
        </h1>
        <Link
          href="/termine/neu"
          className="bg-brand hover:bg-brand-dark text-white font-medium rounded-md px-4 py-2 text-sm transition-colors"
        >
          + Neuer Termin
        </Link>
      </div>

      <section>
        <h2 className="text-lg font-semibold mb-3">Anstehend</h2>
        {kommend.length === 0 ? (
          <p className="text-foreground/60 bg-white border border-black/10 rounded-lg p-6 text-center">
            Keine anstehenden Termine.
          </p>
        ) : (
          <TerminTabelle termine={kommend} isGruender={isGruender} zeigeRelativ />
        )}
      </section>

      <section>
        <h2 className="text-lg font-semibold mb-3">Vergangen</h2>
        {vergangen.length === 0 ? (
          <p className="text-foreground/60 text-sm">Noch keine vergangenen Termine.</p>
        ) : (
          <TerminTabelle termine={vergangen} isGruender={isGruender} />
        )}
      </section>
    </div>
  );
}

function TerminTabelle({
  termine,
  isGruender,
  zeigeRelativ,
}: {
  termine: Array<{
    id: string;
    geplantStart: Date;
    geplantEnde: Date;
    status: "GEPLANT" | "LAEUFT" | "ABGESCHLOSSEN" | "STORNIERT";
    kunde: { vorname: string; nachname: string; ort: string };
    mitarbeiter: { name: string };
    bericht: { auffaelligkeitsgrad: "KEINE" | "HINWEIS" | "DRINGEND" } | null;
  }>;
  isGruender: boolean;
  zeigeRelativ?: boolean;
}) {
  return (
    <ul className="space-y-2">
      {termine.map((t) => (
        <li key={t.id}>
          <Link
            href={`/termine/${t.id}`}
            className="flex items-center justify-between gap-3 bg-white border border-black/10 rounded-lg px-4 py-3 hover:border-brand/50 hover:shadow-sm transition-all flex-wrap"
          >
            <div className="min-w-0">
              <div className="font-medium truncate">
                {t.kunde.vorname} {t.kunde.nachname}
              </div>
              <div className="text-sm text-foreground/60">
                {zeigeRelativ ? relativTag(t.geplantStart) : formatDatumKurz(t.geplantStart)},{" "}
                {formatUhrzeit(t.geplantStart)}–{formatUhrzeit(t.geplantEnde)} Uhr · {t.kunde.ort}
                {isGruender && ` · ${t.mitarbeiter.name}`}
              </div>
            </div>
            <div className="flex items-center gap-2">
              {t.bericht && <AuffaelligkeitBadge grad={t.bericht.auffaelligkeitsgrad} />}
              <TerminStatusBadge status={t.status} />
            </div>
          </Link>
        </li>
      ))}
    </ul>
  );
}
