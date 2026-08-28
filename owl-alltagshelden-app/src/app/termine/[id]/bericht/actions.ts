"use server";

import { prisma } from "@/lib/prisma";
import { requireUser } from "@/lib/authz";
import { redirect } from "next/navigation";
import { revalidatePath } from "next/cache";
import type { Auffaelligkeitsgrad } from "@/generated/prisma/client";

function str(fd: FormData, key: string): string | undefined {
  const v = fd.get(key);
  if (typeof v !== "string" || v.trim() === "") return undefined;
  return v.trim();
}

const GUELTIGE_GRADE: Auffaelligkeitsgrad[] = ["KEINE", "HINWEIS", "DRINGEND"];

export async function besuchsberichtSpeichern(terminId: string, formData: FormData) {
  const user = await requireUser();

  const termin = await prisma.termin.findUnique({ where: { id: terminId } });
  if (!termin) throw new Error("Termin nicht gefunden.");
  if (user.role !== "GRUENDER" && termin.mitarbeiterId !== user.id) {
    throw new Error("Kein Zugriff auf diesen Termin.");
  }

  const aktivitaeten = formData.getAll("aktivitaeten").filter(
    (v): v is string => typeof v === "string"
  );

  const gradRaw = str(formData, "auffaelligkeitsgrad") ?? "KEINE";
  const auffaelligkeitsgrad = GUELTIGE_GRADE.includes(gradRaw as Auffaelligkeitsgrad)
    ? (gradRaw as Auffaelligkeitsgrad)
    : "KEINE";

  const unterschriftBild = str(formData, "unterschriftBild");
  const keineUnterschriftGrund = str(formData, "keineUnterschriftGrund");

  if (!unterschriftBild && !keineUnterschriftGrund) {
    throw new Error(
      "Bitte den Besuch entweder unterschreiben lassen oder einen Grund angeben, warum keine Unterschrift möglich war."
    );
  }

  const jetzt = new Date();

  await prisma.besuchsbericht.upsert({
    where: { terminId },
    create: {
      terminId,
      erstellerId: user.id,
      aktivitaeten: JSON.stringify(aktivitaeten),
      weitereTaetigkeit: str(formData, "weitereTaetigkeit"),
      bericht: str(formData, "bericht"),
      auffaelligkeiten: str(formData, "auffaelligkeiten"),
      auffaelligkeitsgrad,
      unterschriftBild: unterschriftBild ?? null,
      unterschriftName: unterschriftBild ? str(formData, "unterschriftName") : null,
      unterschriftZeitpunkt: unterschriftBild ? jetzt : null,
      keineUnterschriftGrund: unterschriftBild ? null : keineUnterschriftGrund,
    },
    update: {
      aktivitaeten: JSON.stringify(aktivitaeten),
      weitereTaetigkeit: str(formData, "weitereTaetigkeit"),
      bericht: str(formData, "bericht"),
      auffaelligkeiten: str(formData, "auffaelligkeiten"),
      auffaelligkeitsgrad,
      unterschriftBild: unterschriftBild ?? null,
      unterschriftName: unterschriftBild ? str(formData, "unterschriftName") : null,
      unterschriftZeitpunkt: unterschriftBild ? jetzt : null,
      keineUnterschriftGrund: unterschriftBild ? null : keineUnterschriftGrund,
    },
  });

  await prisma.termin.update({
    where: { id: terminId },
    data: {
      status: "ABGESCHLOSSEN",
      tatsaechlichStart: termin.tatsaechlichStart ?? termin.geplantStart,
      tatsaechlichEnde: jetzt,
    },
  });

  revalidatePath(`/termine/${terminId}`);
  revalidatePath("/termine");
  revalidatePath("/gruender");
  redirect(`/termine/${terminId}`);
}
