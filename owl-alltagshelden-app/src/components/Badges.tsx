import type { TerminStatus, Auffaelligkeitsgrad } from "@/generated/prisma/client";

const terminStyles: Record<TerminStatus, string> = {
  GEPLANT: "bg-blue-100 text-blue-800",
  LAEUFT: "bg-amber-100 text-amber-800",
  ABGESCHLOSSEN: "bg-emerald-100 text-emerald-800",
  STORNIERT: "bg-neutral-200 text-neutral-600 line-through",
};

const terminLabels: Record<TerminStatus, string> = {
  GEPLANT: "Geplant",
  LAEUFT: "Läuft",
  ABGESCHLOSSEN: "Abgeschlossen",
  STORNIERT: "Storniert",
};

export function TerminStatusBadge({ status }: { status: TerminStatus }) {
  return (
    <span
      className={`inline-flex items-center rounded-full px-2.5 py-0.5 text-xs font-medium ${terminStyles[status]}`}
    >
      {terminLabels[status]}
    </span>
  );
}

const auffaelligkeitStyles: Record<Auffaelligkeitsgrad, string> = {
  KEINE: "bg-neutral-100 text-neutral-500",
  HINWEIS: "bg-warn-light text-warn",
  DRINGEND: "bg-danger-light text-danger",
};

const auffaelligkeitLabels: Record<Auffaelligkeitsgrad, string> = {
  KEINE: "Keine Auffälligkeiten",
  HINWEIS: "Hinweis",
  DRINGEND: "Dringend",
};

export function AuffaelligkeitBadge({ grad }: { grad: Auffaelligkeitsgrad }) {
  if (grad === "KEINE") return null;
  return (
    <span
      className={`inline-flex items-center gap-1 rounded-full px-2.5 py-0.5 text-xs font-semibold ${auffaelligkeitStyles[grad]}`}
    >
      {grad === "DRINGEND" ? "⚠️" : "ℹ️"} {auffaelligkeitLabels[grad]}
    </span>
  );
}
