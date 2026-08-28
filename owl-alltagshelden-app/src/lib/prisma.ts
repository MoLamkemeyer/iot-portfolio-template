import { PrismaClient } from "@/generated/prisma/client";
import { PrismaPg } from "@prisma/adapter-pg";

// Verhindert, dass im Next.js-Dev-Modus (Hot Reload) bei jeder Änderung eine
// neue PrismaClient-Instanz (und damit neue DB-Verbindungen) erzeugt wird.
const globalForPrisma = globalThis as unknown as {
  prisma: PrismaClient | undefined;
};

function createPrismaClient() {
  const connectionString = process.env.DATABASE_URL;
  if (!connectionString) {
    throw new Error(
      "DATABASE_URL fehlt. Bitte in der .env (lokal) bzw. den Umgebungsvariablen " +
        "des Hosters (z. B. Vercel) eine Postgres-Connection-String hinterlegen."
    );
  }
  const adapter = new PrismaPg({ connectionString });
  return new PrismaClient({ adapter });
}

export const prisma = globalForPrisma.prisma ?? createPrismaClient();

if (process.env.NODE_ENV !== "production") {
  globalForPrisma.prisma = prisma;
}
