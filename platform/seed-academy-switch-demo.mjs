import { createPlatform } from "./server.mjs";
import { id } from "./db.mjs";

// Explicit opt-in extension for the existing Demo Player; no startup mutation.
const p = createPlatform(),
  db = p.db;
const get = (q, ...a) => db.prepare(q).get(...a),
  run = (q, ...a) => db.prepare(q).run(...a);
let added = 0,
  skipped = 0;
db.exec("BEGIN IMMEDIATE");
try {
  const batch = "demo-batch-flex-evening";
  run(
    "INSERT OR IGNORE INTO academy_batches VALUES(?,?,?,?,?,?,?,?,?)",
    batch,
    "b1",
    "coach",
    "Flexible evening · Demo",
    "Beginner",
    8,
    "Same academy and level, a later class time for one-class switches.",
    "Monthly programme",
    new Date().toISOString(),
  );
  for (const offset of [1, 3, 5]) {
    const key = `demo-flex-class-${offset}`;
    if (get("SELECT id FROM academy_classes WHERE id=?", key)) continue;
    const date = new Date(Date.now() + 19800000 + offset * 86400000)
      .toISOString()
      .slice(0, 10);
    if (
      get(
        "SELECT id FROM allocations WHERE venue_id='b1' AND court=2 AND date=? AND hour=19",
        date,
      ) ||
      get(
        "SELECT c.id FROM academy_classes c JOIN academy_batches b ON b.id=c.batch_id WHERE b.coach_id='coach' AND c.date=? AND c.hour=19 AND c.status!='cancelled'",
        date,
      )
    ) {
      skipped++;
      continue;
    }
    run(
      "INSERT INTO academy_classes VALUES(?,?,?,?,?,?,?,1,?)",
      key,
      batch,
      date,
      19,
      2,
      "Demo · Flexible evening training",
      "scheduled",
      new Date().toISOString(),
    );
    run(
      "INSERT INTO allocations VALUES(?,?,?,?,?,?,?)",
      id(),
      "b1",
      2,
      date,
      19,
      "academy",
      key,
    );
    added++;
  }
  run(
    "INSERT INTO audit VALUES(?,?,?,?,?,?)",
    id(),
    "local-demo-import",
    "academy.switch_demo.seeded",
    batch,
    JSON.stringify({ added, skipped }),
    new Date().toISOString(),
  );
  db.exec("COMMIT");
  console.log(JSON.stringify({ added, skipped }));
} catch (e) {
  db.exec("ROLLBACK");
  throw e;
} finally {
  db.close();
}
