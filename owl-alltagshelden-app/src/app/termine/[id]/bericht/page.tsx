import { notFound } from "next/navigation";
import { requireUser } from "@/lib/authz";
import { prisma } from "@/lib/prisma";
import { SignaturePad } from "@/components/SignaturePad";
import { formatDatumKurz, formatUhrzeit } from "@/lib/format";
import { besuchsberichtSpeichern } from "./actions";
import type { AktivitaetKategorie } from "@/generated/prisma/client";

const KATEGORIE_LABEL: Record<AktivitaetKategorie, string> = {
  HAUSHALT: "🧹 Haushalt",
  BEGLEITUNG: "🚶 Begleitung",
  SOZIALES: "❤️ Gesellschaft & Aktivierung",
  SONSTIGES: "📋 Sonstiges",
};

export default async function BesuchsberichtPage({
  params,
}: PageProps<"/termine/[id]/bericht">) {
  const { id } = await params;
  const user = await requireUser();

  const termin = await prisma.termin.findUnique({
    where: { id },
    include: { kunde: true, bericht: true },
  });
  if (!termin) notFound();
  if (user.role !== "GRUENDER" && termin.mitarbeiterId !== user.id) notFound();

  const aktivitaeten = await prisma.aktivitaet.findMany({
    where: { aktiv: true },
    orderBy: [{ kategorie: "asc" }, { reihenfolge: "asc" }],
  });

  const gruppen = aktivitaeten.reduce<Record<string, typeof aktivitaeten>>(
    (acc, a) => {
      (acc[a.kategorie] ??= []).push(a);
      return acc;
    },
    {}
  );

  const bestehendeAktivitaeten: string[] = termin.bericht
    ? JSON.parse(termin.bericht.aktivitaeten || "[]")
    : [];

  async function action(formData: FormData) {
    "use server";
    await besuchsberichtSpeichern(id, formData);
  }

  return (
    <div className="max-w-2xl space-y-6">
      <div>
        <h1 className="text-2xl font-bold text-brand-dark">Besuchsbericht</h1>
        <p className="text-foreground/60">
          {termin.kunde.vorname} {termin.kunde.nachname} · {formatDatumKurz(termin.geplantStart)},{" "}
          {formatUhrzeit(termin.geplantStart)}–{formatUhrzeit(termin.geplantEnde)} Uhr
        </p>
      </div>

      <form action={action} className="space-y-8">
        <fieldset className="space-y-4">
          <legend className="font-semibold text-brand-dark">
            Was wurde heute erledigt?
          </legend>
          {(Object.keys(KATEGORIE_LABEL) as AktivitaetKategorie[]).map((kat) =>
            gruppen[kat] ? (
              <div key={kat}>
                <div className="text-sm font-medium text-foreground/70 mb-2">
                  {KATEGORIE_LABEL[kat]}
                </div>
                <div className="grid sm:grid-cols-2 gap-2">
                  {gruppen[kat].map((a) => (
                    <label
                      key={a.id}
                      className="flex items-center gap-2 text-sm bg-white border border-black/10 rounded-md px-3 py-2 cursor-pointer hover:border-brand/40"
                    >
                      <input
                        type="checkbox"
                        name="aktivitaeten"
                        value={a.label}
                        defaultChecked={bestehendeAktivitaeten.includes(a.label)}
                        className="accent-brand w-4 h-4"
                      />
                      {a.label}
                    </label>
                  ))}
                </div>
              </div>
            ) : null
          )}
          <div>
            <label className="block text-sm font-medium mb-1" htmlFor="weitereTaetigkeit">
              Weitere Tätigkeit (nicht in der Liste)
            </label>
            <input
              id="weitereTaetigkeit"
              name="weitereTaetigkeit"
              type="text"
              defaultValue={termin.bericht?.weitereTaetigkeit ?? ""}
              placeholder="Freitext …"
              className="w-full rounded-md border border-black/15 px-3 py-2 focus:outline-none focus:ring-2 focus:ring-brand"
            />
          </div>
        </fieldset>

        <fieldset>
          <legend className="font-semibold text-brand-dark mb-2">
            Bericht zum Besuch
          </legend>
          <textarea
            name="bericht"
            rows={4}
            defaultValue={termin.bericht?.bericht ?? ""}
            placeholder="Wie ist der Besuch verlaufen? Allgemeine Notizen für die Akte …"
            className="w-full rounded-md border border-black/15 px-3 py-2 focus:outline-none focus:ring-2 focus:ring-brand"
          />
        </fieldset>

        <fieldset className="space-y-3">
          <legend className="font-semibold text-brand-dark mb-2">Auffälligkeiten</legend>
          <div className="flex gap-3">
            {(
              [
                { value: "KEINE", label: "Keine", cls: "border-black/15" },
                { value: "HINWEIS", label: "Hinweis", cls: "border-warn text-warn" },
                { value: "DRINGEND", label: "Dringend", cls: "border-danger text-danger" },
              ] as const
            ).map((opt) => (
              <label
                key={opt.value}
                className={`flex items-center gap-2 text-sm border rounded-md px-3 py-2 cursor-pointer ${opt.cls}`}
              >
                <input
                  type="radio"
                  name="auffaelligkeitsgrad"
                  value={opt.value}
                  defaultChecked={
                    (termin.bericht?.auffaelligkeitsgrad ?? "KEINE") === opt.value
                  }
                  className="accent-brand"
                />
                {opt.label}
              </label>
            ))}
          </div>
          <textarea
            name="auffaelligkeiten"
            rows={3}
            defaultValue={termin.bericht?.auffaelligkeiten ?? ""}
            placeholder="z. B. gesundheitliche Veränderung, Sturzgefahr, Stimmung, Haushalt, Sonstiges … (wird direkt an die Gründung gemeldet)"
            className="w-full rounded-md border border-black/15 px-3 py-2 focus:outline-none focus:ring-2 focus:ring-brand"
          />
        </fieldset>

        <fieldset className="space-y-3">
          <legend className="font-semibold text-brand-dark mb-2">
            Bestätigung durch Kund:in
          </legend>
          <p className="text-sm text-foreground/60">
            Die Kund:in (oder eine anwesende Vertretung) bestätigt hiermit mit ihrer
            Unterschrift die geleisteten Stunden und den Besuch.
          </p>
          <div>
            <label className="block text-sm font-medium mb-1" htmlFor="unterschriftName">
              Name der unterschreibenden Person
            </label>
            <input
              id="unterschriftName"
              name="unterschriftName"
              type="text"
              defaultValue={termin.bericht?.unterschriftName ?? termin.kunde.vorname + " " + termin.kunde.nachname}
              className="w-full rounded-md border border-black/15 px-3 py-2 focus:outline-none focus:ring-2 focus:ring-brand"
            />
          </div>
          <SignaturePad fieldName="unterschriftBild" />

          <div className="pt-2 border-t border-black/5">
            <label className="block text-sm font-medium mb-1" htmlFor="keineUnterschriftGrund">
              Falls keine Unterschrift möglich war – Grund angeben
            </label>
            <input
              id="keineUnterschriftGrund"
              name="keineUnterschriftGrund"
              type="text"
              defaultValue={termin.bericht?.keineUnterschriftGrund ?? ""}
              placeholder="z. B. Kund:in schläft, ist nicht ansprechbar …"
              className="w-full rounded-md border border-black/15 px-3 py-2 focus:outline-none focus:ring-2 focus:ring-brand"
            />
          </div>
        </fieldset>

        <button
          type="submit"
          className="bg-brand hover:bg-brand-dark text-white font-semibold rounded-md px-6 py-3 w-full sm:w-auto transition-colors"
        >
          Besuch abschließen &amp; Bericht speichern
        </button>
      </form>
    </div>
  );
}
