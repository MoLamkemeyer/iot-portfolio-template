import Link from "next/link";
import { auth, signOut } from "@/auth";

export async function NavBar() {
  const session = await auth();
  if (!session?.user) return null;

  const isGruender = session.user.role === "GRUENDER";

  return (
    <header className="bg-brand text-white sticky top-0 z-20 shadow-sm">
      <div className="mx-auto max-w-6xl px-4 py-3 flex flex-wrap items-center gap-x-6 gap-y-2">
        <Link href="/" className="font-bold text-lg tracking-tight shrink-0">
          🦸 OWL Alltagshelden
        </Link>
        <nav className="flex flex-wrap gap-4 text-sm font-medium flex-1">
          <Link href="/" className="hover:underline">
            Start
          </Link>
          <Link href="/termine" className="hover:underline">
            Termine
          </Link>
          <Link href="/kunden" className="hover:underline">
            Kund:innen
          </Link>
          {isGruender && (
            <>
              <Link href="/gruender" className="hover:underline font-semibold">
                Gründer-Übersicht
              </Link>
              <Link href="/gruender/mitarbeiter" className="hover:underline">
                Mitarbeitende
              </Link>
            </>
          )}
        </nav>
        <div className="flex items-center gap-3 text-sm shrink-0">
          <span className="hidden sm:inline opacity-90">
            {session.user.name}
            {isGruender ? " · Gründer:in" : " · Mitarbeitende:r"}
          </span>
          <form
            action={async () => {
              "use server";
              await signOut({ redirectTo: "/login" });
            }}
          >
            <button
              type="submit"
              className="bg-brand-dark hover:bg-black/30 rounded px-3 py-1.5 transition-colors"
            >
              Abmelden
            </button>
          </form>
        </div>
      </div>
    </header>
  );
}
