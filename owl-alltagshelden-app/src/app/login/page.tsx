import { signIn } from "@/auth";
import { AuthError } from "next-auth";
import { redirect } from "next/navigation";

export default async function LoginPage({
  searchParams,
}: PageProps<"/login">) {
  const params = await searchParams;
  const callbackUrl =
    typeof params.callbackUrl === "string" ? params.callbackUrl : "/";
  const error = typeof params.error === "string" ? params.error : undefined;

  async function loginAction(formData: FormData) {
    "use server";
    try {
      await signIn("credentials", {
        email: formData.get("email"),
        password: formData.get("password"),
        redirectTo: callbackUrl,
      });
    } catch (err) {
      if (err instanceof AuthError) {
        redirect(
          `/login?error=1&callbackUrl=${encodeURIComponent(callbackUrl)}`
        );
      }
      throw err;
    }
  }

  return (
    <div className="min-h-[70vh] flex items-center justify-center -mx-4">
      <div className="w-full max-w-sm bg-white rounded-xl shadow-md p-8 border border-black/5">
        <div className="text-center mb-6">
          <div className="text-3xl mb-1">🦸</div>
          <h1 className="text-xl font-bold text-brand-dark">OWL Alltagshelden</h1>
          <p className="text-sm text-foreground/60 mt-1">
            Anmeldung für Mitarbeitende & Gründer:innen
          </p>
        </div>

        {error && (
          <div className="mb-4 rounded-md bg-danger-light text-danger text-sm px-3 py-2">
            E-Mail oder Passwort ist falsch. Bitte erneut versuchen.
          </div>
        )}

        <form action={loginAction} className="space-y-4">
          <div>
            <label className="block text-sm font-medium mb-1" htmlFor="email">
              E-Mail
            </label>
            <input
              id="email"
              name="email"
              type="email"
              required
              autoComplete="username"
              className="w-full rounded-md border border-black/15 px-3 py-2 focus:outline-none focus:ring-2 focus:ring-brand"
              placeholder="du@owl-alltagshelden.de"
            />
          </div>
          <div>
            <label className="block text-sm font-medium mb-1" htmlFor="password">
              Passwort
            </label>
            <input
              id="password"
              name="password"
              type="password"
              required
              autoComplete="current-password"
              className="w-full rounded-md border border-black/15 px-3 py-2 focus:outline-none focus:ring-2 focus:ring-brand"
              placeholder="••••••••"
            />
          </div>
          <button
            type="submit"
            className="w-full bg-brand hover:bg-brand-dark text-white font-semibold rounded-md py-2.5 transition-colors"
          >
            Anmelden
          </button>
        </form>

        <p className="mt-6 text-xs text-foreground/50 text-center">
          Zugangsdaten erhalten neue Mitarbeitende von der Geschäftsführung.
        </p>
      </div>
    </div>
  );
}
