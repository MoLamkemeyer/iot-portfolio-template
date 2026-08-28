import Link from "next/link";
import { notFound } from "next/navigation";
import { requireUser } from "@/lib/authz";
import { prisma } from "@/lib/prisma";
import { TerminStatusBadge, AuffaelligkeitBadge } from "@/components/Badges";
import { formatDatumKurz, formatUhrzeit, formatDatumUhrzeit } from "@/lib/format";
import { besuchStarten, terminStornieren } from "../actions";

export default async function TerminDetailPage({
  params,
}: PageProps<"/termine/[id]">) {
  const { id } = await params;
  const user = await requireUser();

  const termin = await prisma.termin.findUnique({
    where: { id },
    include: { kunde: true, mitarbeiter: true, bericht: true },
  });
  if (!termin) notFound();
  if (user.role !== "GRUENDER" && termin.mitarbeiterId !== user.id) notFound();

  const aktivitaeten: string[] = termin.bericht
    ? JSON.parse(termin.bericht.aktivitaeten || "[]")
    : [];

  return (
    <div className="max-w-2xl space-y-6">
      <div className="flex items-start justify-between flex-wrap gap-3">
        <div>
          <h1 className="text-2xl font-bold text-brand-dark">
            <Link href={`/kunden/${termin.kunde.id}`} className="hover:underline">
              {termin.kunde.vorname} {termin.kunde.nachname}
            </Link>
          </h1>
          <p className="text-foreground/60">
            {formatDatumKurz(termin.geplantStart)} · {formatUhrzeit(termin.geplantStart)}–
            {formatUhrzeit(termin.geplantEnde)} Uhr · {termin.kunde.strasse}, {termin.kunde.ort}
          </p>
          {user.role === "GRUENDER" && (
            <p className="text-sm text-foreground/50 mt-1">
              Mitarbeiter:in: {termin.mitarbeiter.name}
            </p>
          )}
        </div>
        <TerminStatusBadge status={termin.status} />
      </div>

      {termin.notizVorab && (
        <div className="bg-brand-light border border-brand/20 rounded-lg p-4 text-sm">
          <span className="font-medium">Notiz vorab: </span>
          {termin.notizVorab}
        </div>
      )}

      {termin.status !== "STORNIERT" && !termin.bericht && (
        <div className="flex gap-3 flex-wrap">
          {termin.status === "GEPLANT" && (
            <form
              action={async () => {
                "use server";
                await besuchStarten(id);
              }}
            >
              <button
                type="submit"
                className="bg-brand hover:bg-brand-dark text-white font-semibold rounded-md px-5 py-2.5 transition-colors"
              >
                ▶ Besuch starten
              </button>
            </form>
          )}
          <Link
            href={`/termine/${id}/bericht`}
            className="bg-white border border-brand text-brand-dark hover:bg-brand-light font-semibold rounded-md px-5 py-2.5 transition-colors"
          >
            📝 Besuchsbericht ausfüllen &amp; abschließen
          </Link>
          <form
            action={async () => {
              "use server";
              await terminStornieren(id);
            }}
          >
            <button
              type="submit"
              className="text-sm text-danger hover:underline px-2 py-2.5"
            >
              Termin stornieren
            </button>
          </form>
        </div>
      )}

      {termin.bericht && (
        <div className="space-y-6">
          <section className="bg-white border border-black/10 rounded-lg p-5 space-y-4">
            <div className="flex items-center justify-between">
              <h2 className="font-semibold text-brand-dark">Besuchsbericht</h2>
              <AuffaelligkeitBadge grad={termin.bericht.auffaelligkeitsgrad} />
            </div>

            {aktivitaeten.length > 0 && (
              <div>
                <div className="text-xs font-medium text-foreground/50 mb-1">
                  Erledigte Tätigkeiten
                </div>
                <div className="flex flex-wrap gap-1.5">
                  {aktivitaeten.map((a) => (
                    <span
                      key={a}
                      className="text-xs bg-brand-light text-brand-dark rounded-full px-2.5 py-1"
                    >
                      {a}
                    </span>
                  ))}
                </div>
              </div>
            )}
            {termin.bericht.weitereTaetigkeit && (
              <InfoBlock label="Weitere Tätigkeit" text={termin.bericht.weitereTaetigkeit} />
            )}
            {termin.bericht.bericht && (
              <InfoBlock label="Bericht" text={termin.bericht.bericht} />
            )}
            {termin.bericht.auffaelligkeiten && (
              <InfoBlock label="Auffälligkeiten" text={termin.bericht.auffaelligkeiten} warn />
            )}

            <Link
              href={`/termine/${id}/bericht`}
              className="inline-block text-sm text-brand-dark underline"
            >
              Bericht bearbeiten
            </Link>
          </section>

          <section className="bg-white border border-black/10 rounded-lg p-5">
            <h2 className="font-semibold text-brand-dark mb-3">Bestätigung</h2>
            {termin.bericht.unterschriftBild ? (
              <div>
                <div className="border border-black/10 rounded-md bg-neutral-50 p-2 inline-block">
                  {/* Base64-Signatur (Data-URL) – bewusst <img>, next/image optimiert keine Data-URLs */}
                  {/* eslint-disable-next-line @next/next/no-img-element */}
                  <img
                    src={termin.bericht.unterschriftBild}
                    alt={`Unterschrift von ${termin.bericht.unterschriftName ?? "Kund:in"}`}
                    className="max-w-full h-auto max-h-40"
                  />
                </div>
                <p className="text-sm text-foreground/60 mt-2">
                  Unterschrieben von <strong>{termin.bericht.unterschriftName}</strong>
                  {termin.bericht.unterschriftZeitpunkt &&
                    ` am ${formatDatumUhrzeit(termin.bericht.unterschriftZeitpunkt)}`}
                </p>
              </div>
            ) : (
              <p className="text-sm text-warn">
                Keine Unterschrift –{" "}
                {termin.bericht.keineUnterschriftGrund ?? "kein Grund angegeben"}
              </p>
            )}
          </section>
        </div>
      )}
    </div>
  );
}

function InfoBlock({
  label,
  text,
  warn,
}: {
  label: string;
  text: string;
  warn?: boolean;
}) {
  return (
    <div>
      <div
        className={`text-xs font-medium mb-1 ${warn ? "text-warn" : "text-foreground/50"}`}
      >
        {label}
      </div>
      <p className="text-sm whitespace-pre-wrap">{text}</p>
    </div>
  );
}
