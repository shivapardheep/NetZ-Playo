import { id } from "./db.mjs";

// One-class replacement; regular membership and paid-plan state never move.
export function createAcademySwitches({
  db,
  fail,
  once,
  audit,
  notify,
  clock = Date.now,
}) {
  const get = (q, ...a) => db.prepare(q).get(...a);
  const all = (q, ...a) => db.prepare(q).all(...a);
  const run = (q, ...a) => db.prepare(q).run(...a);
  const start = (c) =>
    Date.parse(`${c.date}T${String(c.hour).padStart(2, "0")}:00:00+05:30`);
  db.exec(`CREATE TABLE IF NOT EXISTS academy_switches(
    id TEXT PRIMARY KEY,user_id TEXT NOT NULL REFERENCES users(id),member_id TEXT NOT NULL REFERENCES academy_members(id),
    from_class_id TEXT NOT NULL REFERENCES academy_classes(id),to_class_id TEXT NOT NULL REFERENCES academy_classes(id),
    month TEXT NOT NULL,created TEXT NOT NULL);
    CREATE INDEX IF NOT EXISTS academy_switch_month ON academy_switches(user_id,month);`);
  function allowance(userId) {
    const month = new Date(clock() + 19800000).toISOString().slice(0, 7);
    const [year, m] = month.split("-").map(Number);
    const used = get(
      "SELECT count(*) n FROM academy_switches WHERE user_id=? AND month=?",
      userId,
      month,
    ).n;
    return {
      month,
      limit: 3,
      used,
      remaining: Math.max(0, 3 - used),
      timezone: "Asia/Kolkata",
      resets_at: new Date(Date.UTC(year, m, 1) - 19800000).toISOString(),
      rollover: false,
    };
  }
  const classRows = () =>
    all(`SELECT c.*,b.name batch,b.venue_id,b.level,b.plan,b.capacity,b.coach_id,
    v.name venue,u.name coach,(SELECT count(*) FROM academy_roster r WHERE r.class_id=c.id) occupied
    FROM academy_classes c JOIN academy_batches b ON b.id=c.batch_id JOIN venues v ON v.id=b.venue_id JOIN users u ON u.id=b.coach_id`);
  function source(userId, classId) {
    const c = classRows().find((c) => c.id === classId);
    const m = get(
      `SELECT m.*,r.status attendance,b.venue_id,b.level,b.plan FROM academy_roster r
      JOIN academy_members m ON m.id=r.member_id JOIN academy_batches b ON b.id=m.batch_id
      WHERE r.class_id=? AND m.user_id=?`,
      classId,
      userId,
    );
    if (!c || !m)
      fail(403, "This class is not on your timetable. Refresh your classes.");
    if (
      m.status !== "active" ||
      c.status !== "scheduled" ||
      start(c) - 5 * 60000 < clock() ||
      m.attendance !== "unmarked"
    )
      fail(
        409,
        "Switch classes at least 5 minutes before your unmarked upcoming class starts.",
      );
    return { c, m };
  }
  function suitable(userId, src, target) {
    if (
      target.id === src.c.id ||
      target.status !== "scheduled" ||
      start(target) <= clock() ||
      start(target) === start(src.c)
    )
      return false;
    if (
      target.venue_id !== src.m.venue_id ||
      target.level !== src.m.level ||
      target.plan !== src.m.plan
    )
      return false;
    if (target.occupied >= target.capacity) return false;
    if (
      !get(
        "SELECT 1 FROM grants WHERE user_id=? AND role='coach' AND scope IN ('*',?)",
        target.coach_id,
        target.venue_id,
      )
    )
      return false;
    return !get(
      `SELECT 1 FROM academy_roster r JOIN academy_members m ON m.id=r.member_id JOIN academy_classes c ON c.id=r.class_id
      WHERE m.user_id=? AND c.id!=? AND c.status!='cancelled' AND c.date=? AND c.hour=?`,
      userId,
      src.c.id,
      target.date,
      target.hour,
    );
  }
  function options(userId, classId) {
    const src = source(userId, classId);
    return {
      source: src.c,
      allowance: allowance(userId),
      options: classRows()
        .filter((c) => suitable(userId, src, c))
        .sort((a, b) => start(a) - start(b))
        .map((c) => ({ ...c, available_seats: c.capacity - c.occupied })),
    };
  }
  function move(req, user, classId, body) {
    if (typeof body.target_class_id !== "string")
      fail(400, "Choose an available class.");
    return once(
      req,
      user,
      "academy.class.switch",
      { from_class_id: classId, target_class_id: body.target_class_id },
      () => {
        const quota = allowance(user.id);
        if (quota.remaining === 0)
          fail(
            409,
            "You have used all 3 class switches this month. Your allowance resets on the first of next month (IST); unused switches do not carry over.",
          );
        const src = source(user.id, classId),
          target = classRows().find((c) => c.id === body.target_class_id);
        if (!target || !suitable(user.id, src, target))
          fail(
            409,
            "That class is no longer available or does not match your academy, level and programme. Refresh available times.",
          );
        run(
          "DELETE FROM academy_roster WHERE class_id=? AND member_id=?",
          src.c.id,
          src.m.id,
        );
        run(
          "INSERT INTO academy_roster(class_id,member_id,status) VALUES(?,?,'unmarked')",
          target.id,
          src.m.id,
        );
        // A stale coach roster must not overwrite a student's new class choice.
        run(
          "UPDATE academy_classes SET version=version+1 WHERE id IN (?,?)",
          src.c.id,
          target.id,
        );
        const oldLeave = get(
          "SELECT * FROM academy_leave WHERE class_id=? AND member_id=?",
          src.c.id,
          src.m.id,
        );
        if (oldLeave)
          run(
            "UPDATE academy_leave SET status='superseded' WHERE id=?",
            oldLeave.id,
          );
        const key = id(),
          created = new Date(clock()).toISOString();
        run(
          "INSERT INTO academy_switches VALUES(?,?,?,?,?,?,?)",
          key,
          user.id,
          src.m.id,
          src.c.id,
          target.id,
          quota.month,
          created,
        );
        audit(user.id, "academy.class.switched", key, {
          from: src.c.id,
          to: target.id,
          regular_batch: src.m.batch_id,
          previous_leave: oldLeave || null,
        });
        notify(
          user.id,
          "Your class has been switched",
          `${target.batch} · ${target.date} · ${target.hour}:00 IST. Your regular batch stays the same.`,
        );
        const studentName =
          get("SELECT name FROM users WHERE id=?", user.id)?.name || "A learner";
        const branchCoaches = all(
          "SELECT DISTINCT user_id FROM grants WHERE scope=? AND role IN ('chief_coach','head_coach','senior_coach','assistant_coach','coach')",
          src.m.venue_id,
        ).map((row) => row.user_id);
        for (const coachId of new Set([
          src.c.coach_id,
          target.coach_id,
          ...branchCoaches,
        ]))
          notify(
            coachId,
            "Class roster updated",
            `${studentName} switched from ${src.c.batch} (${src.c.date} ${src.c.hour}:00 IST) to ${target.batch} (${target.date} ${target.hour}:00 IST). Refresh before marking attendance.`,
          );
        return {
          id: key,
          from_class_id: src.c.id,
          to_class_id: target.id,
          allowance: allowance(user.id),
        };
      },
    );
  }
  function history(userId) {
    return all(
      `SELECT s.*,a.date from_date,a.hour from_hour,ab.name from_batch,b.date to_date,b.hour to_hour,bb.name to_batch
      FROM academy_switches s JOIN academy_classes a ON a.id=s.from_class_id JOIN academy_batches ab ON ab.id=a.batch_id
      JOIN academy_classes b ON b.id=s.to_class_id JOIN academy_batches bb ON bb.id=b.batch_id WHERE s.user_id=? ORDER BY s.created DESC`,
      userId,
    );
  }
  return { allowance, options, move, history };
}
