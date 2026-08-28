import { format, isToday, isTomorrow, isThisWeek } from "date-fns";
import { de } from "date-fns/locale";

export function formatDatum(d: Date | string) {
  const date = typeof d === "string" ? new Date(d) : d;
  return format(date, "EEEE, d. MMMM yyyy", { locale: de });
}

export function formatDatumKurz(d: Date | string) {
  const date = typeof d === "string" ? new Date(d) : d;
  return format(date, "dd.MM.yyyy", { locale: de });
}

export function formatUhrzeit(d: Date | string) {
  const date = typeof d === "string" ? new Date(d) : d;
  return format(date, "HH:mm", { locale: de });
}

export function formatDatumUhrzeit(d: Date | string) {
  const date = typeof d === "string" ? new Date(d) : d;
  return format(date, "dd.MM.yyyy, HH:mm 'Uhr'", { locale: de });
}

export function relativTag(d: Date | string) {
  const date = typeof d === "string" ? new Date(d) : d;
  if (isToday(date)) return "Heute";
  if (isTomorrow(date)) return "Morgen";
  if (isThisWeek(date, { locale: de })) return format(date, "EEEE", { locale: de });
  return formatDatumKurz(date);
}

export function dauerInStunden(start: Date | string, ende: Date | string) {
  const s = typeof start === "string" ? new Date(start) : start;
  const e = typeof ende === "string" ? new Date(ende) : ende;
  const ms = e.getTime() - s.getTime();
  return Math.round((ms / (1000 * 60 * 60)) * 100) / 100;
}
