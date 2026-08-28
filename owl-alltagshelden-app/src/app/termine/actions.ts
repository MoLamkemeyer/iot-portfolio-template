"use server";

import { prisma } from "@/lib/prisma";
import { requireUser } from "@/lib/authz";
import { redirect } from "next/navigation";
import { revalidatePath } from "next/cache";

function str(fd: FormData, key: string): string | undefined {
  const v = fd.get(key);
  if (typeof v !== "string" || v.trim() === "") return undefined;
  return v.trim();
}

export async function terminAnlegen(formData: FormData) {
  const user = await requireUser();

  const kundeId = str(formData, "kundeId");
  const datum = str(formData, "datum");
  const startzeit = str(formData, "startzeit");
  const endzeit = str(formData, "endzeit");
  const mitarbeiterIdRaw = str(formData, "mitarbeiterId");

  if (!kundeId || !datum || !startzeit || !endzeit) {
    throw new Error("Bitte alle Pflichtfelder ausfüllen.");
  }

  // Mitarbeitende legen Termine für sich selbst an, Gründer:innen können
  // jede:n Mitarbeiter:in einplanen.
  const mitarbeiterId =
    user.role === "GRUENDER" && mitarbeiterIdRaw ? mitarbeiterIdRaw : user.id;

  const geplantStart = new Date(`${datum}T${startzeit}`);
  const geplantEnde = new Date(`${datum}T${endzeit}`);
  if (geplantEnde <= geplantStart) {
    throw new Error("Das Ende muss nach dem Start liegen.");
  }

  const termin = await prisma.termin.create({
    data: {
      kundeId,
      mitarbeiterId,
      geplantStart,
      geplantEnde,
      notizVorab: str(formData, "notizVorab"),
    },
  });

  revalidatePath("/termine");
  revalidatePath("/");
  redirect(`/termine/${termin.id}`);
}

export async function terminStornieren(terminId: string) {
  const user = await requireUser();
  const termin = await prisma.termin.findUniqueOrThrow({ where: { id: terminId } });
  if (user.role !== "GRUENDER" && termin.mitarbeiterId !== user.id) {
    throw new Error("Kein Zugriff auf diesen Termin.");
  }
  await prisma.termin.update({
    where: { id: terminId },
    data: { status: "STORNIERT" },
  });
  revalidatePath(`/termine/${terminId}`);
  revalidatePath("/termine");
}

export async function besuchStarten(terminId: string) {
  const user = await requireUser();
  const termin = await prisma.termin.findUniqueOrThrow({ where: { id: terminId } });
  if (user.role !== "GRUENDER" && termin.mitarbeiterId !== user.id) {
    throw new Error("Kein Zugriff auf diesen Termin.");
  }
  await prisma.termin.update({
    where: { id: terminId },
    data: { status: "LAEUFT", tatsaechlichStart: new Date() },
  });
  revalidatePath(`/termine/${terminId}`);
}
