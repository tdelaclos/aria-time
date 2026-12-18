// Tests des règles de sécurité Firestore (firestore.rules), dans l'émulateur.
//   cd rules-test && npm install && npm test
import {after, before, beforeEach, describe, test} from "node:test";
import {readFileSync} from "node:fs";
import {
  assertFails,
  assertSucceeds,
  initializeTestEnvironment,
} from "@firebase/rules-unit-testing";
import {doc, getDoc, setDoc, updateDoc} from "firebase/firestore";

let env;
const GIVER = "giver-uid";
const ARIA = "aria-uid";
const STRANGER = "stranger-uid";

const booking = {
  start: "2027-01-04-am",
  end: "2027-01-04-pm",
  originalEnd: "2027-01-04-pm",
  cost: 2,
  status: "active",
  tasks: [{id: "courses", label: "Courses"}, {id: "linge", label: "Linge"}],
  doneTaskIds: [],
  archived: false,
};
const request = {
  day: "2027-01-05",
  status: "active",
  tasks: [{id: "repas", label: "Repas"}, {id: "jardin", label: "Jardin"}],
  doneTaskIds: [],
};

const as = (uid) => env.authenticatedContext(uid).firestore();

before(async () => {
  env = await initializeTestEnvironment({
    projectId: "demo-aria-time",
    firestore: {rules: readFileSync("../firestore.rules", "utf8")},
  });
});

after(() => env.cleanup());

beforeEach(async () => {
  await env.clearFirestore();
  await env.withSecurityRulesDisabled(async (ctx) => {
    const db = ctx.firestore();
    await setDoc(doc(db, "users", GIVER), {role: "giver", name: "Thomas", fids: []});
    await setDoc(doc(db, "users", ARIA), {role: "aria", name: "Aria", fids: []});
    await setDoc(doc(db, "bookings", "b1"), booking);
    await setDoc(doc(db, "taskRequests", "r1"), request);
    await setDoc(doc(db, "grants", "g1"), {halfDays: 4, revoked: false});
  });
});

describe("accès", () => {
  test("un inconnu ne lit rien", async () => {
    await assertFails(getDoc(doc(as(STRANGER), "bookings", "b1")));
  });
  test("les deux comptes lisent", async () => {
    await assertSucceeds(getDoc(doc(as(ARIA), "bookings", "b1")));
    await assertSucceeds(getDoc(doc(as(GIVER), "bookings", "b1")));
  });
});

describe("retrait d'une tâche", () => {
  test("Aria retire une tâche d'une réservation", async () => {
    await assertSucceeds(updateDoc(doc(as(ARIA), "bookings", "b1"), {
      tasks: [{id: "linge", label: "Linge"}],
      doneTaskIds: [],
    }));
  });
  test("Aria ne peut pas ajouter de tâche par ce biais", async () => {
    await assertFails(updateDoc(doc(as(ARIA), "bookings", "b1"), {
      tasks: [...booking.tasks, {id: "repas", label: "Repas"}],
    }));
  });
  test("Aria ne peut pas changer le coût en même temps", async () => {
    await assertFails(updateDoc(doc(as(ARIA), "bookings", "b1"), {
      tasks: [{id: "linge", label: "Linge"}],
      cost: 1,
    }));
  });
  test("le donneur ne retire pas de tâche", async () => {
    await assertFails(updateDoc(doc(as(GIVER), "bookings", "b1"), {
      tasks: [{id: "linge", label: "Linge"}],
    }));
  });
  test("Aria retire une tâche d'une demande", async () => {
    await assertSucceeds(updateDoc(doc(as(ARIA), "taskRequests", "r1"), {
      tasks: [{id: "jardin", label: "Jardin"}],
      doneTaskIds: [],
    }));
  });
});

describe("effacer les historiques", () => {
  test("les deux comptes archivent une réservation", async () => {
    await assertSucceeds(updateDoc(doc(as(ARIA), "bookings", "b1"), {archived: true}));
    await assertSucceeds(updateDoc(doc(as(GIVER), "taskRequests", "r1"), {archived: true}));
  });
  test("archiver ne permet pas de toucher au coût", async () => {
    await assertFails(updateDoc(doc(as(GIVER), "bookings", "b1"), {archived: true, cost: 0}));
  });
  test("le donneur archive un crédit, Aria non", async () => {
    await assertSucceeds(updateDoc(doc(as(GIVER), "grants", "g1"), {archived: true}));
    await assertFails(updateDoc(doc(as(ARIA), "grants", "g1"), {archived: true}));
  });
  test("on ne peut pas désarchiver", async () => {
    await assertFails(updateDoc(doc(as(GIVER), "grants", "g1"), {archived: false}));
  });
});

describe("parcours existants", () => {
  test("Aria réserve, le donneur non", async () => {
    await assertSucceeds(setDoc(doc(as(ARIA), "bookings", "b2"), booking));
    await assertFails(setDoc(doc(as(GIVER), "bookings", "b3"), booking));
  });
  test("Aria annule en rendant des crédits", async () => {
    await assertSucceeds(updateDoc(doc(as(ARIA), "bookings", "b1"), {
      status: "cancelled",
      cost: 0,
      refund: 2,
    }));
  });
  test("les deux cochent une tâche", async () => {
    await assertSucceeds(updateDoc(doc(as(GIVER), "bookings", "b1"), {doneTaskIds: ["courses"]}));
  });
  test("le donneur ajoute et retire des crédits, Aria non", async () => {
    await assertSucceeds(setDoc(doc(as(GIVER), "grants", "g2"), {halfDays: 2, revoked: false}));
    await assertSucceeds(updateDoc(doc(as(GIVER), "grants", "g1"), {revoked: true}));
    await assertFails(setDoc(doc(as(ARIA), "grants", "g3"), {halfDays: 2, revoked: false}));
  });
  test("chacun enregistre son téléphone", async () => {
    await assertSucceeds(updateDoc(doc(as(ARIA), "users", ARIA), {fids: ["abc"]}));
    await assertFails(updateDoc(doc(as(ARIA), "users", ARIA), {role: "giver"}));
  });
});
