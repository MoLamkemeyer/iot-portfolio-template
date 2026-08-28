import Link from "next/link";
import { requireUser } from "@/lib/authz";
import { prisma } from "@/lib/prisma";

export default async function KundenListePage() {
  const user = await requireUser();
  const isGruender = user.role === "GRUENDER";

  const kunden = await prisma.kunde.findMany({
    where: isGruender ? {} : { zustaendige: { some: { id: user.id } } },
    include: { zustaendige: { select: { id: true, name: true } } },
    orderBy: [{ aktiv: "desc" }, { nachname: "asc" }],
  });

  return (
    <div className="space-y-6">
      <div className="flex items-center justify-between flex-wrap gap-3">
        <h1 className="text-2xl font-bold text-brand-dark">
          {isGruender ? "Alle Kund:innen" : "Meine Kund:innen"}
        </h1>
        <Link
          href="/kunden/neu"
          className="bg-brand hover:bg-brand-dark text-white font-medium rounded-md px-4 py-2 text-sm transition-colors"
        >
          + Neue:r Kund:in
        </Link>
      </div>

      {kunden.length === 0 ? (
        <p className="text-foreground/60 bg-white border border-black/10 rounded-lg p-6 text-center">
          Noch keine Kund:innen erfasst.
        </p>
      ) : (
        <div className="grid sm:grid-cols-2 lg:grid-cols-3 gap-3">
          {kunden.map((k) => (
            <Link
              key={k.id}
              href={`/kunden/${k.id}`}
              className={`bg-white border rounded-lg p-4 hover:shadow-sm hover:border-brand/50 transition-all ${
                k.aktiv ? "border-black/10" : "border-black/10 opacity-50"
              }`}
            >
              <div className="font-semibold">
                {k.vorname} {k.nachname}
                {!k.aktiv && (
                  <span className="ml-2 text-xs font-normal text-foreground/50">
                    (inaktiv)
                  </span>
                )}
              </div>
              <div className="text-sm text-foreground/60 mt-0.5">
                {k.strasse}, {k.plz} {k.ort}
              </div>
              <div className="flex items-center gap-2 mt-2 flex-wrap">
                {k.pflegegrad && (
                  <span className="text-xs bg-brand-light text-brand-dark rounded-full px-2 py-0.5">
                    Pflegegrad {k.pflegegrad}
                  </span>
                )}
                {isGruender &&
                  (k.zustaendige.length > 0 ? (
                    k.zustaendige.map((m) => (
                      <span
                        key={m.id}
                        className="text-xs bg-neutral-100 text-neutral-600 rounded-full px-2 py-0.5"
                      >
                        {m.name}
                      </span>
                    ))
                  ) : (
                    <span className="text-xs bg-warn-light text-warn rounded-full px-2 py-0.5">
                      Keine Zuständigkeit
                    </span>
                  ))}
              </div>
            </Link>
          ))}
        </div>
      )}
    </div>
  );
}
