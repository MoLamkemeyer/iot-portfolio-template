import { PrismaClient } from "@/generated/prisma/client";
import { PrismaBetterSqlite3 } from "@prisma/adapter-better-sqlite3";

// Verhindert, dass im Next.js-Dev-Modus (Hot Reload) bei jeder Änderung eine
// neue PrismaClient-Instanz (und damit neue DB-Verbindungen) erzeugt wird.
const globalForPrisma = globalThis as unknown as {
  prisma: PrismaClient | undefined;
};

function createPrismaClient() {
  const databaseUrl = process.env.DATABASE_URL ?? "file:./dev.db";
  // Prisma 7 Treiber-Adapter für SQLite erwarten den Dateipfad ohne "file:" Präfix.
  const sqliteUrl = databaseUrl.replace(/^file:/, "");
  const adapter = new PrismaBetterSqlite3({ url: sqliteUrl });
  return new PrismaClient({ adapter });
}

export const prisma = globalForPrisma.prisma ?? createPrismaClient();

if (process.env.NODE_ENV !== "production") {
  globalForPrisma.prisma = prisma;
}
