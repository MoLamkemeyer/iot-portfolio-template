import { auth } from "@/auth";
import { redirect } from "next/navigation";

/**
 * Holt die aktuelle Session oder leitet zum Login weiter.
 * Für Server Components / Server Actions gedacht (Middleware deckt Seiten
 * bereits ab, das hier ist die zweite Absicherungsebene + Zugriff auf User-Daten).
 */
export async function requireUser() {
  const session = await auth();
  if (!session?.user) {
    redirect("/login");
  }
  return session.user;
}

export async function requireGruender() {
  const user = await requireUser();
  if (user.role !== "GRUENDER") {
    redirect("/");
  }
  return user;
}
