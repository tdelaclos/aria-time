/**
 * Notifications push d'Aria Time.
 *
 * Chaque fonction réagit à un changement dans Firestore et envoie une notification
 * au bon téléphone, via les identifiants d'installation FCM (FID) enregistrés dans users/{uid}.fids.
 */
import {initializeApp} from "firebase-admin/app";
import {DocumentReference, FieldValue, getFirestore} from "firebase-admin/firestore";
import {getMessaging} from "firebase-admin/messaging";
import {setGlobalOptions, logger} from "firebase-functions/v2";
import {onDocumentCreated, onDocumentUpdated} from "firebase-functions/v2/firestore";
import {formatCredits, formatDay, formatPeriod, formatTasks} from "./format";

setGlobalOptions({region: "europe-west1", maxInstances: 2});
initializeApp();
const db = getFirestore();

type Role = "giver" | "aria";

/** Envoie une notification à tous les téléphones du rôle indiqué. */
async function notify(role: Role, title: string, body: string): Promise<void> {
  const users = await db.collection("users").where("role", "==", role).get();
  const targets: {ref: DocumentReference; fid: string}[] = [];
  for (const doc of users.docs) {
    for (const fid of (doc.get("fids") as string[] | undefined) ?? []) {
      targets.push({ref: doc.ref, fid});
    }
  }
  if (targets.length === 0) {
    logger.warn(`Aucun téléphone enregistré pour le rôle "${role}".`);
    return;
  }

  const res = await getMessaging().sendEachForMulticast({
    fids: targets.map((t) => t.fid),
    notification: {title, body},
    android: {priority: "high"},
  });

  // Nettoie les identifiants devenus invalides (application désinstallée, etc.).
  const stale = res.responses.flatMap((r, i) =>
    r.error?.code?.endsWith("installation-id-not-registered") ? [targets[i]] : [],
  );
  await Promise.all(
    stale.map((t) => t.ref.update({fids: FieldValue.arrayRemove(t.fid)})),
  );
  logger.info(`Notification "${title}" : ${res.successCount}/${targets.length} envoyée(s).`);
}

function withTasksAndNote(lines: string[], data: FirebaseFirestore.DocumentData): string {
  const tasks = formatTasks(data.tasks);
  if (tasks) lines.push(`Tâches : ${tasks}`);
  if (typeof data.note === "string" && data.note) lines.push(`« ${data.note} »`);
  return lines.join("\n");
}

/** Aria réserve du temps → notification au donneur. */
export const onBookingCreated = onDocumentCreated("bookings/{id}", async (event) => {
  const b = event.data?.data();
  if (!b) return;
  await notify(
    "giver",
    "Aria a réservé du temps",
    withTasksAndNote([`${formatPeriod(b.start, b.end)} · ${formatCredits(b.cost)}`], b),
  );
});

/** Libellés des tâches présentes avant et absentes après. */
function removedTasks(before: FirebaseFirestore.DocumentData, after: FirebaseFirestore.DocumentData): string[] {
  const kept = new Set(((after.tasks ?? []) as {id: string}[]).map((t) => t.id));
  return ((before.tasks ?? []) as {id: string; label: string}[])
    .filter((t) => !kept.has(t.id))
    .map((t) => t.label);
}

/** Aria annule une réservation ou en retire une tâche → notification au donneur. */
export const onBookingUpdated = onDocumentUpdated("bookings/{id}", async (event) => {
  const before = event.data?.before.data();
  const after = event.data?.after.data();
  if (!before || !after) return;

  const removed = after.status === "active" ? removedTasks(before, after) : [];
  if (removed.length > 0) {
    await notify(
      "giver",
      "Tâche retirée",
      `${formatPeriod(after.start, after.end)}\nPlus besoin : ${removed.join(", ")}`,
    );
    return;
  }
  if (before.status !== "active" || after.status !== "cancelled") return;

  const period = formatPeriod(before.start, before.end);
  const body = after.cost > 0 ?
    `${period}\nÉcourtée : ${formatCredits(after.cost)} utilisée(s), ` +
      `${formatCredits(after.refund ?? 0)} rendue(s).` :
    `${period}\n${formatCredits(after.refund ?? 0)} rendue(s).`;
  await notify("giver", "Réservation annulée", body);
});

/** Aria demande des tâches un jour non réservé → notification au donneur. */
export const onTaskRequestCreated = onDocumentCreated("taskRequests/{id}", async (event) => {
  const r = event.data?.data();
  if (!r) return;
  await notify(
    "giver",
    "Aria te demande un coup de main",
    withTasksAndNote([`Pour ${formatDay(r.day)}`], r),
  );
});

/** Aria annule une demande de tâches ou en retire une tâche → notification au donneur. */
export const onTaskRequestUpdated = onDocumentUpdated("taskRequests/{id}", async (event) => {
  const before = event.data?.before.data();
  const after = event.data?.after.data();
  if (!before || !after) return;

  const removed = after.status === "active" ? removedTasks(before, after) : [];
  if (removed.length > 0) {
    await notify(
      "giver",
      "Tâche retirée",
      `Pour ${formatDay(after.day)}\nPlus besoin : ${removed.join(", ")}`,
    );
    return;
  }
  if (before.status !== "active" || after.status !== "cancelled") return;
  await notify("giver", "Demande de tâches annulée", `Pour ${formatDay(after.day)}`);
});

/** Le donneur ajoute des crédits → notification à Aria. */
export const onGrantCreated = onDocumentCreated("grants/{id}", async (event) => {
  const g = event.data?.data();
  if (!g) return;
  const lines = [`+ ${formatCredits(g.halfDays)} à dépenser comme tu veux.`];
  if (typeof g.note === "string" && g.note) lines.push(`« ${g.note} »`);
  await notify("aria", "Du temps pour toi", lines.join("\n"));
});
