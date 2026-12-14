/**
 * Mise en forme des textes de notification, en français.
 * Mêmes conventions que lib/ui/shared/format.dart côté application.
 */

const dayFormat = new Intl.DateTimeFormat("fr-FR", {
  weekday: "short",
  day: "numeric",
  month: "short",
  timeZone: "UTC",
});

/** "2026-12-15" → Date UTC à minuit, pour un affichage sans décalage horaire. */
function parseDay(key: string): Date {
  const [y, m, d] = key.split("-").map(Number);
  return new Date(Date.UTC(y, m - 1, d));
}

/** "2026-12-15" → "mar. 15 déc." */
export function formatDay(dayKey: string): string {
  return dayFormat.format(parseDay(dayKey));
}

interface Slot {
  day: string;
  half: "am" | "pm";
}

function parseSlot(key: string): Slot {
  const i = key.lastIndexOf("-");
  return {day: key.slice(0, i), half: key.slice(i + 1) as "am" | "pm"};
}

const halfLabel = (h: "am" | "pm") => (h === "am" ? "matin" : "après-midi");

/** "2026-12-15-pm" → "mar. 15 déc. après-midi" */
export function formatSlot(key: string): string {
  const s = parseSlot(key);
  return `${formatDay(s.day)} ${halfLabel(s.half)}`;
}

/** Période lisible, ex. "du lun. 21 déc. au mer. 23 déc. matin". */
export function formatPeriod(startKey: string, endKey: string): string {
  if (startKey === endKey) return formatSlot(startKey);
  const start = parseSlot(startKey);
  const end = parseSlot(endKey);
  if (start.day === end.day) return `${formatDay(start.day)} (journée)`;
  const from = start.half === "am" ? formatDay(start.day) : formatSlot(startKey);
  const to = end.half === "pm" ? formatDay(end.day) : formatSlot(endKey);
  return `du ${from} au ${to}`;
}

/** 1 → "1 demi-journée", 3 → "3 demi-journées (1,5 j)" */
export function formatCredits(halfDays: number): string {
  if (halfDays <= 1) return `${halfDays} demi-journée`;
  const days = halfDays % 2 === 0 ? `${halfDays / 2}` : `${Math.floor(halfDays / 2)},5`;
  return `${halfDays} demi-journées (${days} j)`;
}

/** Liste des tâches d'une réservation ou d'une demande. */
export function formatTasks(tasks: unknown): string | null {
  if (!Array.isArray(tasks) || tasks.length === 0) return null;
  return tasks.map((t) => (t as {label?: string}).label ?? "?").join(", ");
}
