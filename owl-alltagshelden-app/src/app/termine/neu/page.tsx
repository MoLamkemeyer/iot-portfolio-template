import { requireUser } from "@/lib/authz";
import { prisma } from "@/lib/prisma";
import { terminAnlegen } from "../actions";

export default async function NeuerTerminPage({
  searchParams,
}: PageProps<"/termine/neu">) {
  const user = await requireUser();
  const params = await searchParams;
  const vorausgewaehlterKundeId =
    typeof params.kundeId === "string" ? params.kundeId : undefined;

  const kunden = await prisma.kunde.findMany({
    where:
      user.role === "GRUENDER"
        ? { aktiv: true }
        : { aktiv: true, zustaendige: { some: { id: user.id } } },
    orderBy: { nachname: "asc" },
  });

  const mitarbeitende =
    user.role === "GRUENDER"
      ? await prisma.user.findMany({
          where: { role: "MITARBEITER", aktiv: true },
          orderBy: { name: "asc" },
        })
      : [];

  const heute = new Date().toISOString().slice(0, 10);

  return (
    <div className="max-w-lg space-y-6">
      <h1 className="text-2xl font-bold text-brand-dark">Neuer Termin</h1>

      {kunden.length === 0 ? (
        <p className="bg-warn-light text-warn rounded-lg p-4 text-sm">
          Es sind dir noch keine Kund:innen zugeordnet. Lege zuerst eine:n Kund:in an oder
          bitte die Gründung um Zuordnung.
        </p>
      ) : (
        <form action={terminAnlegen} className="space-y-4">
          <div>
            <label className="block text-sm font-medium mb-1" htmlFor="kundeId">
              Kund:in *
            </label>
            <select
              id="kundeId"
              name="kundeId"
              required
              defaultValue={vorausgewaehlterKundeId}
              className="w-full rounded-md border border-black/15 px-3 py-2 focus:outline-none focus:ring-2 focus:ring-brand bg-white"
            >
              <option value="">– bitte wählen –</option>
              {kunden.map((k) => (
                <option key={k.id} value={k.id}>
                  {k.vorname} {k.nachname} ({k.ort})
                </option>
              ))}
            </select>
          </div>

          {user.role === "GRUENDER" && (
            <div>
              <label className="block text-sm font-medium mb-1" htmlFor="mitarbeiterId">
                Mitarbeiter:in
              </label>
              <select
                id="mitarbeiterId"
                name="mitarbeiterId"
                defaultValue={user.id}
                className="w-full rounded-md border border-black/15 px-3 py-2 focus:outline-none focus:ring-2 focus:ring-brand bg-white"
              >
                {mitarbeitende.map((m) => (
                  <option key={m.id} value={m.id}>
                    {m.name}
                  </option>
                ))}
              </select>
            </div>
          )}

          <div>
            <label className="block text-sm font-medium mb-1" htmlFor="datum">
              Datum *
            </label>
            <input
              id="datum"
              name="datum"
              type="date"
              required
              defaultValue={heute}
              className="w-full rounded-md border border-black/15 px-3 py-2 focus:outline-none focus:ring-2 focus:ring-brand"
            />
          </div>

          <div className="grid grid-cols-2 gap-4">
            <div>
              <label className="block text-sm font-medium mb-1" htmlFor="startzeit">
                Start *
              </label>
              <input
                id="startzeit"
                name="startzeit"
                type="time"
                required
                defaultValue="10:00"
                className="w-full rounded-md border border-black/15 px-3 py-2 focus:outline-none focus:ring-2 focus:ring-brand"
              />
            </div>
            <div>
              <label className="block text-sm font-medium mb-1" htmlFor="endzeit">
                Ende *
              </label>
              <input
                id="endzeit"
                name="endzeit"
                type="time"
                required
                defaultValue="12:00"
                className="w-full rounded-md border border-black/15 px-3 py-2 focus:outline-none focus:ring-2 focus:ring-brand"
              />
            </div>
          </div>

          <div>
            <label className="block text-sm font-medium mb-1" htmlFor="notizVorab">
              Notiz vorab (optional)
            </label>
            <input
              id="notizVorab"
              name="notizVorab"
              type="text"
              placeholder="z. B. Einkaufsliste liegt bereit"
              className="w-full rounded-md border border-black/15 px-3 py-2 focus:outline-none focus:ring-2 focus:ring-brand"
            />
          </div>

          <button
            type="submit"
            className="bg-brand hover:bg-brand-dark text-white font-semibold rounded-md px-6 py-2.5 transition-colors"
          >
            Termin anlegen
          </button>
        </form>
      )}
    </div>
  );
}
