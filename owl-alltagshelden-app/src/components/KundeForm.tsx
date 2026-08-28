import type { Kunde } from "@/generated/prisma/client";

function toDateInputValue(d: Date | null | undefined) {
  if (!d) return "";
  return new Date(d).toISOString().slice(0, 10);
}

export function KundeForm({
  action,
  kunde,
}: {
  action: (formData: FormData) => Promise<void>;
  kunde?: Kunde;
}) {
  return (
    <form action={action} className="space-y-6 max-w-2xl">
      <fieldset className="space-y-4">
        <legend className="font-semibold text-brand-dark mb-1">Stammdaten</legend>
        <div className="grid sm:grid-cols-2 gap-4">
          <Field label="Vorname" name="vorname" required defaultValue={kunde?.vorname} />
          <Field label="Nachname" name="nachname" required defaultValue={kunde?.nachname} />
        </div>
        <Field label="Straße & Hausnummer" name="strasse" required defaultValue={kunde?.strasse} />
        <div className="grid sm:grid-cols-2 gap-4">
          <Field label="PLZ" name="plz" required defaultValue={kunde?.plz} />
          <Field label="Ort" name="ort" required defaultValue={kunde?.ort} />
        </div>
        <div className="grid sm:grid-cols-2 gap-4">
          <Field label="Telefon" name="telefon" type="tel" defaultValue={kunde?.telefon ?? undefined} />
          <Field
            label="Geburtsdatum"
            name="geburtsdatum"
            type="date"
            defaultValue={toDateInputValue(kunde?.geburtsdatum)}
          />
        </div>
      </fieldset>

      <fieldset className="space-y-4">
        <legend className="font-semibold text-brand-dark mb-1">Pflege &amp; Abrechnung</legend>
        <div className="grid sm:grid-cols-2 gap-4">
          <div>
            <label className="block text-sm font-medium mb-1" htmlFor="pflegegrad">
              Pflegegrad
            </label>
            <select
              id="pflegegrad"
              name="pflegegrad"
              defaultValue={kunde?.pflegegrad ?? ""}
              className="w-full rounded-md border border-black/15 px-3 py-2 focus:outline-none focus:ring-2 focus:ring-brand bg-white"
            >
              <option value="">– unbekannt –</option>
              {[1, 2, 3, 4, 5].map((g) => (
                <option key={g} value={g}>
                  Pflegegrad {g}
                </option>
              ))}
            </select>
          </div>
          <Field label="Pflegekasse" name="pflegekasse" defaultValue={kunde?.pflegekasse ?? undefined} />
        </div>
      </fieldset>

      <fieldset className="space-y-4">
        <legend className="font-semibold text-brand-dark mb-1">Notfall / Angehörige</legend>
        <div className="grid sm:grid-cols-2 gap-4">
          <Field
            label="Kontaktperson (z. B. Angehörige:r)"
            name="kontaktPerson"
            defaultValue={kunde?.kontaktPerson ?? undefined}
          />
          <Field
            label="Telefon Kontaktperson"
            name="kontaktTelefon"
            type="tel"
            defaultValue={kunde?.kontaktTelefon ?? undefined}
          />
        </div>
      </fieldset>

      <div>
        <label className="block text-sm font-medium mb-1" htmlFor="besonderheiten">
          Besonderheiten &amp; dauerhafte Hinweise
        </label>
        <textarea
          id="besonderheiten"
          name="besonderheiten"
          rows={4}
          defaultValue={kunde?.besonderheiten ?? undefined}
          placeholder="z. B. Schlüssel bei Nachbarin, Vorlieben, Allergien, Haustier, besonderer Zugang zur Wohnung …"
          className="w-full rounded-md border border-black/15 px-3 py-2 focus:outline-none focus:ring-2 focus:ring-brand"
        />
        <p className="text-xs text-foreground/50 mt-1">
          Diese Infos sind dauerhaft für alle zuständigen Mitarbeitenden sichtbar (nicht der
          Besuchsbericht).
        </p>
      </div>

      <button
        type="submit"
        className="bg-brand hover:bg-brand-dark text-white font-semibold rounded-md px-6 py-2.5 transition-colors"
      >
        {kunde ? "Änderungen speichern" : "Kund:in anlegen"}
      </button>
    </form>
  );
}

function Field({
  label,
  name,
  required,
  type = "text",
  defaultValue,
}: {
  label: string;
  name: string;
  required?: boolean;
  type?: string;
  defaultValue?: string;
}) {
  return (
    <div>
      <label className="block text-sm font-medium mb-1" htmlFor={name}>
        {label}
        {required && <span className="text-danger"> *</span>}
      </label>
      <input
        id={name}
        name={name}
        type={type}
        required={required}
        defaultValue={defaultValue}
        className="w-full rounded-md border border-black/15 px-3 py-2 focus:outline-none focus:ring-2 focus:ring-brand"
      />
    </div>
  );
}
