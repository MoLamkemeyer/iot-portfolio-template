"use server";

import { prisma } from "@/lib/prisma";
import { requireGruender } from "@/lib/authz";
import { redirect } from "next/navigation";
import { revalidatePath } from "next/cache";
import bcrypt from "bcryptjs";
import crypto from "node:crypto";

function str(fd: FormData, key: string): string | undefined {
  const v = fd.get(key);
  if (typeof v !== "string" || v.trim() === "") return undefined;
  return v.trim();
}

/**
 * Legt einen neuen Mitarbeiter-Zugang an und gibt ein zufälliges Startpasswort
 * zurück, das die Gründung einmalig an die neue Person weitergeben muss
 * (kein E-Mail-Versand in dieser Version).
 */
export async function mitarbeiterAnlegen(formData: FormData) {
  await requireGruender();

  const name = str(formData, "name");
  const email = str(formData, "email")?.toLowerCase();
  const rolle = str(formData, "role") === "GRUENDER" ? "GRUENDER" : "MITARBEITER";
  if (!name || !email) throw new Error("Name und E-Mail sind erforderlich.");

  const startPasswort = crypto.randomBytes(6).toString("base64url");
  const passwordHash = await bcrypt.hash(startPasswort, 10);

  await prisma.user.create({
    data: {
      name,
      email,
      role: rolle,
      telefon: str(formData, "telefon"),
      passwordHash,
    },
  });

  revalidatePath("/gruender/mitarbeiter");
  redirect(
    `/gruender/mitarbeiter?neuesPasswort=${encodeURIComponent(
      startPasswort
    )}&email=${encodeURIComponent(email)}`
  );
}

export async function mitarbeiterAktivStatusUmschalten(
  userId: string,
  aktiv: boolean
) {
  await requireGruender();
  await prisma.user.update({ where: { id: userId }, data: { aktiv } });
  revalidatePath("/gruender/mitarbeiter");
  revalidatePath("/gruender");
}
