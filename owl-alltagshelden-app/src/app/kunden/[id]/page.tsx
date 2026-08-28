import Link from "next/link";
import { notFound } from "next/navigation";
import { requireUser } from "@/lib/authz";
import { prisma } from "@/lib/prisma";
import { TerminStatusBadge, AuffaelligkeitBadge } from "@/components/Badges";
import { formatDatumKurz, formatUhrzeit } from "@/lib/format";
import {
  zustaendigkeitUmschalten,
  kundeAktivStatusUmschalten,
} from "../actions";

export default async function KundeDetailPage({
  params,
}: PageProps<"/kunden/[id]">) {
  const { id } = await params;
  const user = await requireUser();
  const isGruender = user.role === "GRUENDER";

  const kunde = await prisma.kunde.findUnique({
    where: { id },
    include: {
      zustaendige: true,
      termine: {
        orderBy: { geplantStart: "desc" },
        take: 20,
        include: {
          mitarbeiter: { select: { name: true } },
          bericht: { select: { auffaelligkeitsgrad: true } },
        },
      },
    },
  });

  if (!kunde) notFound();

  const darfSehen =
    isGruender || kunde.zustaendige.some((m) => m.id === user.id);
  if (!darfSehen) notFound();

  const alleMitarbeiter = isGruender
    ? await prisma.user.findMany({
        where: { role: "MITARBEITER" },
        orderBy: { name: "asc" },
      })
    : [];

  const kommendeTermine = kunde.termine.filter((t) => t.status === "GEPLANT");
  const vergangeneTermine = kunde.termine.filter(
    (t) => t.status !== "GEPLANT"
  );

  return (
    <div className="space-y-8">
      <div className="flex items-start justify-between flex-wrap gap-3">
        <div>
          <h1 className="text-2xl font-bold text-brand-dark">
            {kunde.vorname} {kunde.nachname}
            {!kunde.aktiv && (
              <span className="ml-2 text-sm font-normal text-foreground/50">
                (inaktiv)
              </span>
            )}
          </h1>
          <p className="text-foreground/60">
            {kunde.strasse}, {kunde.plz} {kunde.ort}
          </p>
        </div>
        <div className="flex gap-2">
          <Link
            href={`/termine/neu?kundeId=${kunde.id}`}
            className="bg-brand hover:bg-brand-dark text-white font-medium rounded-md px-4 py-2 text-sm transition-colors"
          >
            + Termin
          </Link>
          <Link
            href={`/kunden/${kunde.id}/bearbeiten`}
            className="bg-white border border-black/15 hover:bg-black/5 font-medium rounded-md px-4 py-2 text-sm transition-colors"
          >
            Bearbeiten
          </Link>
        </div>
      </div>

      <div className="grid md:grid-cols-3 gap-6">
        <div className="md:col-span-2 space-y-6">
          <section className="bg-white border border-black/10 rounded-lg p-5">
            <h2 className="font-semibold text-brand-dark mb-3">Übersicht</h2>
            <dl className="grid sm:grid-cols-2 gap-x-4 gap-y-2 text-sm">
              <InfoRow label="Telefon" value={kunde.telefon} />
              <InfoRow
                label="Geburtsdatum"
                value={kunde.geburtsdatum ? formatDatumKurz(kunde.geburtsdatum) : undefined}
              />
              <InfoRow
                label="Pflegegrad"
                value={kunde.pflegegrad ? String(kunde.pflegegrad) : undefined}
              />
              <InfoRow label="Pflegekasse" value={kunde.pflegekasse} />
              <InfoRow label="Kontaktperson" value={kunde.kontaktPerson} />
              <InfoRow label="Telefon Kontaktperson" value={kunde.kontaktTelefon} />
            </dl>
            {kunde.besonderheiten && (
              <div className="mt-4 pt-4 border-t border-black/5">
                <div className="text-xs font-medium text-foreground/50 mb-1">
                  Besonderheiten &amp; Hinweise
                </div>
                <p className="text-sm whitespace-pre-wrap">{kunde.besonderheiten}</p>
              </div>
            )}
          </section>

          <section>
            <h2 className="font-semibold text-brand-dark mb-3">Kommende Termine</h2>
            {kommendeTermine.length === 0 ? (
              <p className="text-sm text-foreground/60">Keine kommenden Termine.</p>
            ) : (
              <TerminListe termine={kommendeTermine} isGruender={isGruender} />
            )}
          </section>

          <section>
            <h2 className="font-semibold text-brand-dark mb-3">
              Verlauf &amp; Besuchsberichte
            </h2>
            {vergangeneTermine.length === 0 ? (
              <p className="text-sm text-foreground/60">Noch keine vergangenen Besuche.</p>
            ) : (
              <TerminListe termine={vergangeneTermine} isGruender={isGruender} />
            )}
          </section>
        </div>

        <div className="space-y-6">
          <section className="bg-white border border-black/10 rounded-lg p-5">
            <h2 className="font-semibold text-brand-dark mb-3">Zuständig</h2>
            {!isGruender ? (
              <ul className="text-sm space-y-1">
                {kunde.zustaendige.map((m) => (
                  <li key={m.id}>{m.name}</li>
                ))}
              </ul>
            ) : (
              <ul className="space-y-2">
                {alleMitarbeiter.map((m) => {
                  const aktiv = kunde.zustaendige.some((z) => z.id === m.id);
                  return (
                    <li key={m.id}>
                      <form
                        action={async () => {
                          "use server";
                          await zustaendigkeitUmschalten(kunde.id, m.id, !aktiv);
                        }}
                      >
                        <button
                          type="submit"
                          className={`w-full text-left text-sm rounded-md px-3 py-1.5 border transition-colors ${
                            aktiv
                              ? "bg-brand-light border-brand/30 text-brand-dark"
                              : "border-black/10 text-foreground/60 hover:bg-black/5"
                          }`}
                        >
                          {aktiv ? "✓ " : ""}
                          {m.name}
                        </button>
                      </form>
                    </li>
                  );
                })}
              </ul>
            )}
          </section>

          {isGruender && (
            <section className="bg-white border border-black/10 rounded-lg p-5">
              <h2 className="font-semibold text-brand-dark mb-3">Verwaltung</h2>
              <form
                action={async () => {
                  "use server";
                  await kundeAktivStatusUmschalten(kunde.id, !kunde.aktiv);
                }}
              >
                <button
                  type="submit"
                  className="text-sm rounded-md px-3 py-1.5 border border-black/15 hover:bg-black/5 w-full"
                >
                  {kunde.aktiv ? "Als inaktiv markieren" : "Wieder aktivieren"}
                </button>
              </form>
            </section>
          )}
        </div>
      </div>
    </div>
  );
}

function InfoRow({ label, value }: { label: string; value?: string | null }) {
  if (!value) return null;
  return (
    <div>
      <dt className="text-xs text-foreground/50">{label}</dt>
      <dd>{value}</dd>
    </div>
  );
}

function TerminListe({
  termine,
  isGruender,
}: {
  termine: Array<{
    id: string;
    geplantStart: Date;
    geplantEnde: Date;
    status: "GEPLANT" | "LAEUFT" | "ABGESCHLOSSEN" | "STORNIERT";
    mitarbeiter: { name: string };
    bericht: { auffaelligkeitsgrad: "KEINE" | "HINWEIS" | "DRINGEND" } | null;
  }>;
  isGruender: boolean;
}) {
  return (
    <ul className="space-y-2">
      {termine.map((t) => (
        <li key={t.id}>
          <Link
            href={`/termine/${t.id}`}
            className="flex items-center justify-between gap-3 bg-white border border-black/10 rounded-lg px-4 py-3 hover:border-brand/50 hover:shadow-sm transition-all"
          >
            <div>
              <div className="text-sm font-medium">
                {formatDatumKurz(t.geplantStart)} · {formatUhrzeit(t.geplantStart)}–
                {formatUhrzeit(t.geplantEnde)} Uhr
              </div>
              {isGruender && (
                <div className="text-xs text-foreground/50">{t.mitarbeiter.name}</div>
              )}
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
