import NextAuth from "next-auth";
import { NextResponse } from "next/server";
import { authConfig } from "@/auth.config";

// Eigene, schlanke NextAuth-Instanz nur mit der Edge-tauglichen Basis-Config
// (kein Credentials-Provider/Prisma) – Middleware läuft in der Edge-Runtime.
const { auth } = NextAuth(authConfig);

// Schützt alle Seiten außer Login/Auth-API/statischen Assets.
// Gründer-Bereich (/gruender/**) ist zusätzlich auf die Rolle GRUENDER beschränkt.
export default auth((req) => {
  const { pathname } = req.nextUrl;
  const isLoggedIn = !!req.auth;
  const isPublic = pathname === "/login" || pathname.startsWith("/api/auth");

  if (!isLoggedIn && !isPublic) {
    const loginUrl = new URL("/login", req.nextUrl.origin);
    loginUrl.searchParams.set("callbackUrl", pathname);
    return NextResponse.redirect(loginUrl);
  }

  if (isLoggedIn && pathname.startsWith("/gruender") && req.auth?.user.role !== "GRUENDER") {
    return NextResponse.redirect(new URL("/", req.nextUrl.origin));
  }

  if (isLoggedIn && pathname === "/login") {
    return NextResponse.redirect(new URL("/", req.nextUrl.origin));
  }

  return NextResponse.next();
});

export const config = {
  matcher: ["/((?!_next/static|_next/image|favicon.ico|.*\\.png$|.*\\.svg$).*)"],
};
