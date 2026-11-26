import { randomBytes } from "node:crypto";
import { appendFileSync, mkdirSync } from "node:fs";
import { dirname, resolve } from "node:path";
import { fileURLToPath } from "node:url";
import { createPlatform } from "./server.mjs";
import { hash, id } from "./db.mjs";

// Populate only untouched, explicitly seeded learner records.
export function seedDemoSchoolContacts(db) {
  const added = db.prepare(`INSERT INTO academy_student_contacts(member_id,phone,emergency_name,emergency_phone,school_name)
    SELECT m.id,'','Demo emergency contact','+1 202 555 0142','Greenfield Demo School'
    FROM academy_members m JOIN users u ON u.id=m.user_id
    WHERE m.id='member-'||u.id AND u.id='demo-learner-'||m.batch_id||'-'||substr(u.id,-1)
      AND u.email=u.id||'@netz.local' AND m.batch_id LIKE 'demo-batch-%'
      AND NOT EXISTS(SELECT 1 FROM academy_student_contacts c WHERE c.member_id=m.id)
    RETURNING member_id`).all();
  const refresh = db.prepare("UPDATE academy_documents SET pdf=zeroblob(0) WHERE member_id=? AND kind IN ('admission','identity')");
  for (const row of added) refresh.run(row.member_id);
  return added.length;
}

/** Explicit, repeat-safe fixture import. Never runs during normal server startup. */
export function seedAcademyDemo(
  db,
  { clock = Date.now, credentialsPath = null } = {},
) {
  const get = (q, ...a) => db.prepare(q).get(...a);
  const all = (q, ...a) => db.prepare(q).all(...a);
  const run = (q, ...a) => db.prepare(q).run(...a);
  const created = new Date(clock()).toISOString();
  const day = (offset) =>
    new Date(clock() + 19800000 + offset * 86400000).toISOString().slice(0, 10);
  const credentials = [];
  const result = { accounts: 0, batches: 0, classes: 0, skippedConflicts: 0 };
  function account(key, name, avatar, role, scope) {
    if (!get("SELECT id FROM users WHERE id=?", key)) {
      const password = randomBytes(18).toString("base64url");
      run(
        "INSERT INTO users(id,name,email,password,avatar,created) VALUES(?,?,?,?,?,?)",
        key,
        name,
        `${key}@netz.local`,
        hash(password),
        avatar,
        created,
      );
      credentials.push(
        `${name}\nEmail: ${key}@netz.local\nPassword: ${password}\n`,
      );
      result.accounts++;
    }
    if (role)
      run(
        "INSERT OR IGNORE INTO grants VALUES(?,?,?,?)",
        `grant-${key}-${scope}`,
        key,
        role,
        scope,
      );
  }
  db.exec("BEGIN IMMEDIATE");
  try {
    account("demo-coach-dev", "Coach Dev · Demo", 1, "coach", "b2");
    account("demo-coach-tara", "Coach Tara · Demo", 4, "coach", "b3");
    account("demo-coach-tara", "Coach Tara · Demo", 4, "coach", "b4");
    const specs = [
      [
        "demo-batch-foundation",
        "b1",
        "coach",
        "First rally club · Demo",
        "Beginner",
        7,
        "Monthly programme",
      ],
      [
        "demo-batch-rally",
        "b1",
        "coach",
        "Rally builders · Demo",
        "Intermediate",
        8,
        "Session package",
      ],
      [
        "demo-batch-performance",
        "b1",
        "coach",
        "Matchcraft studio · Demo",
        "Advanced",
        9,
        "Monthly programme",
      ],
      [
        "demo-batch-b2",
        "b2",
        "demo-coach-dev",
        "Morning movers · Demo",
        "Beginner",
        7,
        "Monthly programme",
      ],
      [
        "demo-batch-b3",
        "b3",
        "demo-coach-tara",
        "Rally lab · Demo",
        "Intermediate",
        8,
        "Session package",
      ],
      [
        "demo-batch-b4",
        "b4",
        "demo-coach-tara",
        "Evening matchcraft · Demo",
        "Advanced",
        18,
        "Monthly programme",
      ],
    ];
    for (const [batchId, venueId, coachId, name, level, hour, plan] of specs) {
      if (!get("SELECT id FROM academy_batches WHERE id=?", batchId)) {
        run(
          "INSERT INTO academy_batches VALUES(?,?,?,?,?,?,?,?,?)",
          batchId,
          venueId,
          coachId,
          name,
          level,
          8,
          "Demo programme: footwork, control, tactical patterns and friendly match practice.",
          plan,
          created,
        );
        result.batches++;
      }
      const batch = get("SELECT * FROM academy_batches WHERE id=?", batchId);
      // Never reinterpret a previously edited batch as this fixture.
      if (batch.venue_id !== venueId || batch.coach_id !== coachId) continue;
      const pupils = [];
      for (let n = 1; n <= 2; n++) {
        const key = `demo-learner-${batchId}-${n}`;
        account(
          key,
          n === 1 && batchId === "demo-batch-foundation"
            ? "Demo Player"
            : `Demo ${["Aarav", "Mira", "Kabir", "Riya", "Isha", "Arjun"][specs.findIndex((s) => s[0] === batchId)]} ${n}`,
          n === 1 ? 2 : 3,
        );
        const memberId = `member-${key}`;
        let member = get(
          "SELECT * FROM academy_members WHERE batch_id=? AND user_id=?",
          batchId,
          key,
        );
        if (
          !member &&
          get(
            "SELECT count(*) n FROM academy_members WHERE batch_id=? AND status='active'",
            batchId,
          ).n < batch.capacity
        ) {
          run(
            "INSERT INTO academy_members VALUES(?,?,?,?,?)",
            memberId,
            batchId,
            key,
            "active",
            created,
          );
          member = get("SELECT * FROM academy_members WHERE id=?", memberId);
        }
        if (member?.status === "active") pupils.push(member);
      }
      for (const offset of [-7, -3, 1, 3, 5]) {
        const classId = `demo-class-${batchId}-${offset}`;
        if (get("SELECT id FROM academy_classes WHERE id=?", classId)) continue;
        const date = day(offset),
          court = 2;
        if (
          get(
            "SELECT id FROM allocations WHERE venue_id=? AND court=? AND date=? AND hour=?",
            venueId,
            court,
            date,
            hour,
          ) ||
          get(
            "SELECT c.id FROM academy_classes c JOIN academy_batches b ON b.id=c.batch_id WHERE b.coach_id=? AND c.date=? AND c.hour=? AND c.status!='cancelled'",
            coachId,
            date,
            hour,
          )
        ) {
          result.skippedConflicts++;
          continue;
        }
        const status = offset < 0 ? "completed" : "scheduled";
        run(
          "INSERT INTO academy_classes VALUES(?,?,?,?,?,?,?,?,?)",
          classId,
          batchId,
          date,
          hour,
          court,
          offset === -7
            ? "Demo · Ready position & grip"
            : offset === -3
              ? "Demo · Control & consistency"
              : "Demo · Footwork & recovery",
          status,
          offset < 0 ? 2 : 1,
          created,
        );
        run(
          "INSERT INTO allocations VALUES(?,?,?,?,?,?,?)",
          id(),
          venueId,
          court,
          date,
          hour,
          "academy",
          classId,
        );
        for (const p of pupils)
          run(
            "INSERT INTO academy_roster VALUES(?,?,?)",
            classId,
            p.id,
            offset < 0 ? "present" : "unmarked",
          );
        result.classes++;
      }
      for (const p of pupils) {
        const noteId = `demo-assessment-${p.id}`;
        run(
          "INSERT OR IGNORE INTO academy_assessments VALUES(?,?,?,?,?,?,?)",
          noteId,
          p.id,
          coachId,
          "Footwork",
          3,
          "Demo assessment: a steady ready position. Practise a split step and recover to the centre after each shot.",
          created,
        );
      }
      if (
        pupils[1] &&
        get(
          "SELECT id FROM academy_classes WHERE id=?",
          `demo-class-${batchId}-1`,
        )
      )
        run(
          "INSERT OR IGNORE INTO academy_leave VALUES(?,?,?,?,?,?)",
          `demo-leave-${batchId}`,
          `demo-class-${batchId}-1`,
          pupils[1].id,
          "Demo request: unavailable for this session.",
          "requested",
          created,
        );
    }
    run(
      "INSERT INTO audit VALUES(?,?,?,?,?,?)",
      id(),
      "local-demo-import",
      "academy.demo.seeded",
      "academy-demo-v1",
      JSON.stringify(result),
      created,
    );
    // Save newly generated credentials before committing so a write failure rolls back accounts.
    if (credentialsPath && credentials.length) {
      mkdirSync(dirname(credentialsPath), { recursive: true });
      appendFileSync(
        credentialsPath,
        `\nACADEMY DEMO ACCOUNTS — synthetic adults, local testing only\n${created}\n\n${credentials.join("\n")}\n`,
        { mode: 0o600 },
      );
    }
    seedDemoSchoolContacts(db);
    db.exec("COMMIT");
    return result;
  } catch (e) {
    db.exec("ROLLBACK");
    throw e;
  }
}

if (
  process.argv[1] &&
  resolve(process.argv[1]) === fileURLToPath(import.meta.url)
) {
  const root = dirname(fileURLToPath(import.meta.url));
  const p = createPlatform();
  try {
    console.log(
      JSON.stringify(
        seedAcademyDemo(p.db, {
          credentialsPath: resolve(root, "data/ACADEMY_DEMO_ACCOUNTS.txt"),
        }),
      ),
    );
  } finally {
    p.db.close();
  }
}
