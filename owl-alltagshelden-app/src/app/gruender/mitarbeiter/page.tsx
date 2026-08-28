import Link from "next/link";
import { requireGruender } from "@/lib/authz";
import { prisma } from "@/lib/prisma";
import { mitarbeiterAktivStatusUmschalten } from "./actions";

export default async function MitarbeiterListePage({
  searchParams,
}: PageProps<"/gruender/mitarbeiter">) {
  await requireGruender();
  const params = await searchParams;
  const neuesPasswort =
    typeof params.neuesPasswort === "string" ? params.neuesPasswort : undefined;
  const email = typeof params.email === "string" ? params.email : undefined;

  const nutzer = await prisma.user.findMany({
    orderBy: [{ aktiv: "desc" }, { name: "asc" }],
    include: { _count: { select: { kunden: true, termine: true } } },
  });

  return (
    <div className="space-y-6">
      <div className="flex items-center justify-between flex-wrap gap-3">
        <h1 className="text-2xl font-bold text-brand-dark">Mitarbeitende</h1>
        <Link
          href="/gruender/mitarbeiter/neu"
          className="bg-brand hover:bg-brand-dark text-white font-medium rounded-md px-4 py-2 text-sm transition-colors"
        >
          + Neue:r Mitarbeiter:in
        </Link>
      </div>

      {neuesPasswort && (
        <div className="bg-brand-light border border-brand/30 rounded-lg p-4 text-sm">
          <p className="font-medium text-brand-dark">
            Zugang für {email} wurde angelegt.
          </p>
          <p className="mt-1">
            Startpasswort:{" "}
            <code className="bg-white px-2 py-0.5 rounded border border-black/10">
              {neuesPasswort}
            </code>
          </p>
          <p className="text-xs text-foreground/60 mt-1">
            Bitte sicher weitergeben – wird hier nur einmalig angezeigt.
          </p>
        </div>
      )}

      <ul className="space-y-2">
        {nutzer.map((n) => (
          <li
            key={n.id}
            className="flex items-center justify-between gap-3 bg-white border border-black/10 rounded-lg px-4 py-3 flex-wrap"
          >
            <div>
              <div className="font-medium flex items-center gap-2">
                {n.name}
                <span
                  className={`text-xs rounded-full px-2 py-0.5 ${
                    n.role === "GRUENDER"
                      ? "bg-brand-light text-brand-dark"
                      : "bg-neutral-100 text-neutral-600"
                  }`}
                >
                  {n.role === "GRUENDER" ? "Gründer:in" : "Mitarbeiter:in"}
                </span>
                {!n.aktiv && (
                  <span className="text-xs bg-danger-light text-danger rounded-full px-2 py-0.5">
                    inaktiv
                  </span>
                )}
              </div>
              <div className="text-sm text-foreground/60">{n.email}</div>
              <div className="text-xs text-foreground/50">
                {n._count.kunden} Kund:innen · {n._count.termine} Termine
              </div>
            </div>
            <form
              action={async () => {
                "use server";
                await mitarbeiterAktivStatusUmschalten(n.id, !n.aktiv);
              }}
            >
              <button
                type="submit"
                className="text-sm rounded-md px-3 py-1.5 border border-black/15 hover:bg-black/5"
              >
                {n.aktiv ? "Deaktivieren" : "Aktivieren"}
              </button>
            </form>
          </li>
        ))}
      </ul>
    </div>
  );
}
