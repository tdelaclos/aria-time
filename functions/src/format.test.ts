import {test} from "node:test";
import assert from "node:assert/strict";
import {formatCredits, formatDay, formatPeriod, formatTasks} from "./format";

test("jour", () => {
  assert.equal(formatDay("2026-12-15"), "mar. 15 déc.");
});

test("périodes", () => {
  assert.equal(formatPeriod("2026-12-15-am", "2026-12-15-am"), "mar. 15 déc. matin");
  assert.equal(formatPeriod("2026-12-15-am", "2026-12-15-pm"), "mar. 15 déc. (journée)");
  assert.equal(
    formatPeriod("2026-12-21-am", "2026-12-23-am"),
    "du lun. 21 déc. au mer. 23 déc. matin",
  );
  assert.equal(
    formatPeriod("2026-12-21-pm", "2026-12-23-pm"),
    "du lun. 21 déc. après-midi au mer. 23 déc.",
  );
});

test("crédits", () => {
  assert.equal(formatCredits(1), "1 demi-journée");
  assert.equal(formatCredits(3), "3 demi-journées (1,5 j)");
  assert.equal(formatCredits(4), "4 demi-journées (2 j)");
});

test("tâches", () => {
  assert.equal(formatTasks([]), null);
  assert.equal(formatTasks([{label: "🛒 Courses"}, {label: "Linge"}]), "🛒 Courses, Linge");
});
