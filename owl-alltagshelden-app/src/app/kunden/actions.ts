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

export async function kundeAnlegen(formData: FormData) {
  const user = await requireUser();

  const vorname = str(formData, "vorname");
  const nachname = str(formData, "nachname");
  const strasse = str(formData, "strasse");
  const plz = str(formData, "plz");
  const ort = str(formData, "ort");
  if (!vorname || !nachname || !strasse || !plz || !ort) {
    throw new Error("Bitte alle Pflichtfelder ausfüllen.");
  }

  const pflegegradRaw = str(formData, "pflegegrad");
  const geburtsdatumRaw = str(formData, "geburtsdatum");

  const kunde = await prisma.kunde.create({
    data: {
      vorname,
      nachname,
      strasse,
      plz,
      ort,
      telefon: str(formData, "telefon"),
      pflegegrad: pflegegradRaw ? Number(pflegegradRaw) : undefined,
      pflegekasse: str(formData, "pflegekasse"),
      kontaktPerson: str(formData, "kontaktPerson"),
      kontaktTelefon: str(formData, "kontaktTelefon"),
      besonderheiten: str(formData, "besonderheiten"),
      geburtsdatum: geburtsdatumRaw ? new Date(geburtsdatumRaw) : undefined,
      // Wer legt an, betreut i.d.R. auch → automatisch als zuständig eintragen.
      zustaendige: { connect: [{ id: user.id }] },
    },
  });

  revalidatePath("/kunden");
  redirect(`/kunden/${kunde.id}`);
}

export async function kundeAktualisieren(kundeId: string, formData: FormData) {
  await requireUser();

  const vorname = str(formData, "vorname");
  const nachname = str(formData, "nachname");
  const strasse = str(formData, "strasse");
  const plz = str(formData, "plz");
  const ort = str(formData, "ort");
  if (!vorname || !nachname || !strasse || !plz || !ort) {
    throw new Error("Bitte alle Pflichtfelder ausfüllen.");
  }

  const pflegegradRaw = str(formData, "pflegegrad");
  const geburtsdatumRaw = str(formData, "geburtsdatum");

  await prisma.kunde.update({
    where: { id: kundeId },
    data: {
      vorname,
      nachname,
      strasse,
      plz,
      ort,
      telefon: str(formData, "telefon") ?? null,
      pflegegrad: pflegegradRaw ? Number(pflegegradRaw) : null,
      pflegekasse: str(formData, "pflegekasse") ?? null,
      kontaktPerson: str(formData, "kontaktPerson") ?? null,
      kontaktTelefon: str(formData, "kontaktTelefon") ?? null,
      besonderheiten: str(formData, "besonderheiten") ?? null,
      geburtsdatum: geburtsdatumRaw ? new Date(geburtsdatumRaw) : null,
    },
  });

  revalidatePath(`/kunden/${kundeId}`);
  redirect(`/kunden/${kundeId}`);
}

// Nur Gründer: Zuständigkeit (welche:r Mitarbeiter:in betreut diese:n Kund:in) pflegen.
export async function zustaendigkeitUmschalten(
  kundeId: string,
  mitarbeiterId: string,
  aktiv: boolean
) {
  const user = await requireUser();
  if (user.role !== "GRUENDER") {
    throw new Error("Nur Gründer:innen dürfen Zuständigkeiten ändern.");
  }

  await prisma.kunde.update({
    where: { id: kundeId },
    data: {
      zustaendige: aktiv
        ? { connect: [{ id: mitarbeiterId }] }
        : { disconnect: [{ id: mitarbeiterId }] },
    },
  });

  revalidatePath(`/kunden/${kundeId}`);
}

export async function kundeAktivStatusUmschalten(kundeId: string, aktiv: boolean) {
  const user = await requireUser();
  if (user.role !== "GRUENDER") {
    throw new Error("Nur Gründer:innen dürfen Kund:innen deaktivieren.");
  }
  await prisma.kunde.update({ where: { id: kundeId }, data: { aktiv } });
  revalidatePath("/kunden");
  revalidatePath(`/kunden/${kundeId}`);
}
