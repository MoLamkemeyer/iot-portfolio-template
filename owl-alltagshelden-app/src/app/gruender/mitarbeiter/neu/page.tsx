import { requireGruender } from "@/lib/authz";
import { mitarbeiterAnlegen } from "../actions";

export default async function NeuerMitarbeiterPage() {
  await requireGruender();

  return (
    <div className="max-w-md space-y-6">
      <h1 className="text-2xl font-bold text-brand-dark">Neue:r Mitarbeiter:in</h1>
      <form action={mitarbeiterAnlegen} className="space-y-4">
        <div>
          <label className="block text-sm font-medium mb-1" htmlFor="name">
            Name *
          </label>
          <input
            id="name"
            name="name"
            type="text"
            required
            className="w-full rounded-md border border-black/15 px-3 py-2 focus:outline-none focus:ring-2 focus:ring-brand"
          />
        </div>
        <div>
          <label className="block text-sm font-medium mb-1" htmlFor="email">
            E-Mail *
          </label>
          <input
            id="email"
            name="email"
            type="email"
            required
            className="w-full rounded-md border border-black/15 px-3 py-2 focus:outline-none focus:ring-2 focus:ring-brand"
          />
        </div>
        <div>
          <label className="block text-sm font-medium mb-1" htmlFor="telefon">
            Telefon
          </label>
          <input
            id="telefon"
            name="telefon"
            type="tel"
            className="w-full rounded-md border border-black/15 px-3 py-2 focus:outline-none focus:ring-2 focus:ring-brand"
          />
        </div>
        <div>
          <label className="block text-sm font-medium mb-1" htmlFor="role">
            Rolle
          </label>
          <select
            id="role"
            name="role"
            defaultValue="MITARBEITER"
            className="w-full rounded-md border border-black/15 px-3 py-2 focus:outline-none focus:ring-2 focus:ring-brand bg-white"
          >
            <option value="MITARBEITER">Mitarbeiter:in (Alltagsheld:in)</option>
            <option value="GRUENDER">Gründer:in (Vollzugriff)</option>
          </select>
        </div>
        <button
          type="submit"
          className="bg-brand hover:bg-brand-dark text-white font-semibold rounded-md px-6 py-2.5 transition-colors"
        >
          Zugang anlegen
        </button>
        <p className="text-xs text-foreground/50">
          Es wird automatisch ein zufälliges Startpasswort erzeugt, das nach dem Anlegen
          einmalig angezeigt wird.
        </p>
      </form>
    </div>
  );
}
