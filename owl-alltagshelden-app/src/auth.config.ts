import type { NextAuthConfig } from "next-auth";

// Edge-taugliche Basis-Konfiguration (keine Node-APIs wie Prisma/bcrypt hier!).
// Wird sowohl von der vollen Auth-Konfiguration (src/auth.ts, für die
// API-Route) als auch von der Middleware (Edge-Runtime) verwendet.
export const authConfig: NextAuthConfig = {
  session: { strategy: "jwt" },
  pages: {
    signIn: "/login",
  },
  providers: [],
  callbacks: {
    async jwt({ token, user }) {
      if (user) {
        token.role = (user as { role: string }).role;
        token.id = (user as { id: string }).id;
      }
      return token;
    },
    async session({ session, token }) {
      if (session.user) {
        session.user.id = token.id as string;
        session.user.role = token.role as "MITARBEITER" | "GRUENDER";
      }
      return session;
    },
  },
};
