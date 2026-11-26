import { id } from "./db.mjs";
import { createAcademySwitches } from "./academy-switches.mjs";

// Additive local academy operations. A demo seat is not a paid entitlement.
export function createAcademyService(h) {
  const {
    db,
    fail,
    string,
    integer,
    date,
    transaction,
    has,
    session,
    admin,
    audit,
    notify,
    clock = Date.now,
  } = h;
  const all = (q, ...a) => db.prepare(q).all(...a);
  const get = (q, ...a) => db.prepare(q).get(...a);
  const run = (q, ...a) => db.prepare(q).run(...a);
  const now = () => new Date(clock()).toISOString();
  const start = (c) =>
    Date.parse(`${c.date}T${String(c.hour).padStart(2, "0")}:00:00+05:30`);
  const pick = (v, xs) =>
    xs.includes(v) ? v : fail(400, "Choose a supported option.");
  const record = (table, key) =>
    get(`SELECT * FROM ${table} WHERE id=?`, key) ||
    fail(404, "Academy record not found.");
  const manager = (u, v) => has(u.id, "super_admin") || has(u.id, "academy", v);
  const checkManager = (u, v) => {
    if (!manager(u, v)) fail(403, "This academy is outside your access.");
  };
  const coachRank = (u, v) => has(u.id, "head_coach", v);
  const requireChief = (u, v) => {
    if (!has(u.id, "chief_coach", v) && !(coachRank(u, v) && has(u.id, "head_batches", v)))
      fail(403, "Chief coach or batch access required for this branch.");
  };
  const assigned = (u, b) =>
    b.coach_id === u.id && has(u.id, "coach", b.venue_id);
  db.exec(`
    CREATE TABLE IF NOT EXISTS academy_batches(id TEXT PRIMARY KEY,venue_id TEXT NOT NULL REFERENCES venues(id),coach_id TEXT NOT NULL REFERENCES users(id),name TEXT NOT NULL,level TEXT NOT NULL,capacity INTEGER NOT NULL,focus TEXT NOT NULL,plan TEXT NOT NULL,created TEXT NOT NULL);
    CREATE TABLE IF NOT EXISTS academy_members(id TEXT PRIMARY KEY,batch_id TEXT NOT NULL REFERENCES academy_batches(id),user_id TEXT NOT NULL REFERENCES users(id),status TEXT NOT NULL CHECK(status IN ('requested','active','declined','withdrawn')),created TEXT NOT NULL,UNIQUE(batch_id,user_id));
    CREATE TABLE IF NOT EXISTS academy_classes(id TEXT PRIMARY KEY,batch_id TEXT NOT NULL REFERENCES academy_batches(id),date TEXT NOT NULL,hour INTEGER NOT NULL,court INTEGER NOT NULL,topic TEXT NOT NULL,status TEXT NOT NULL CHECK(status IN ('scheduled','completed','cancelled')),version INTEGER NOT NULL DEFAULT 1,created TEXT NOT NULL);
    CREATE TABLE IF NOT EXISTS academy_roster(class_id TEXT NOT NULL REFERENCES academy_classes(id),member_id TEXT NOT NULL REFERENCES academy_members(id),status TEXT NOT NULL DEFAULT 'unmarked',PRIMARY KEY(class_id,member_id));
    CREATE TABLE IF NOT EXISTS academy_leave(id TEXT PRIMARY KEY,class_id TEXT NOT NULL REFERENCES academy_classes(id),member_id TEXT NOT NULL REFERENCES academy_members(id),reason TEXT NOT NULL,status TEXT NOT NULL DEFAULT 'requested',created TEXT NOT NULL,UNIQUE(class_id,member_id));
    CREATE TABLE IF NOT EXISTS academy_assessments(id TEXT PRIMARY KEY,member_id TEXT NOT NULL REFERENCES academy_members(id),actor_id TEXT NOT NULL REFERENCES users(id),skill TEXT NOT NULL,rating INTEGER NOT NULL,note TEXT NOT NULL,created TEXT NOT NULL);
    CREATE TABLE IF NOT EXISTS academy_assessment_photos(id TEXT PRIMARY KEY,assessment_id TEXT NOT NULL REFERENCES academy_assessments(id),data_url TEXT NOT NULL,created TEXT NOT NULL);
    CREATE INDEX IF NOT EXISTS academy_class_date ON academy_classes(date,hour);
  `);
  const parseAssessmentPhotos = (raw) => {
    if (raw == null) return [];
    if (!Array.isArray(raw) || raw.length > 5)
      fail(400, "Attach up to 5 PNG or JPEG photos.");
    return raw.map((item) => {
      if (typeof item !== "string")
        fail(400, "Choose PNG or JPEG photos.");
      const match = /^data:image\/(png|jpe?g);base64,([A-Za-z0-9+/=]+)$/i.exec(
        item.trim(),
      );
      if (!match || item.length > 2200000)
        fail(400, "Photos must be PNG or JPEG images under 1.5 MB each.");
      const kind = match[1].toLowerCase() === "png" ? "png" : "jpeg";
      const buf = Buffer.from(match[2], "base64");
      if (!buf.length || buf.length > 1572864)
        fail(400, "Photos must be PNG or JPEG images under 1.5 MB each.");
      const isPng =
        buf.length >= 8 &&
        buf.subarray(0, 8).toString("hex") === "89504e470d0a1a0a";
      const isJpg =
        buf.length >= 3 && buf.subarray(0, 3).toString("hex") === "ffd8ff";
      if ((kind === "png" && !isPng) || (kind === "jpeg" && !isJpg))
        fail(400, "Uploaded file did not match a valid PNG or JPEG photo.");
      return `data:image/${kind};base64,${buf.toString("base64")}`;
    });
  };
  const switches = createAcademySwitches({ ...h });
  // Synthetic discovery data only. No automatic classes or invented student records.
  if (
    get("SELECT id FROM users WHERE id='coach'") &&
    !get("SELECT id FROM academy_batches LIMIT 1")
  ) {
    for (const [key, name, level, focus, plan] of [
      [
        "foundation",
        "First rally club",
        "Beginner",
        "Grip, ready position, footwork and a confident first rally.",
        "Monthly programme",
      ],
      [
        "rally",
        "Rally builders",
        "Intermediate",
        "Consistency, court movement and smart shot selection.",
        "Session package",
      ],
      [
        "performance",
        "Matchcraft studio",
        "Advanced",
        "Tactical patterns, doubles rotation and match preparation.",
        "Monthly programme",
      ],
    ])
      run(
        "INSERT INTO academy_batches VALUES(?,?,?,?,?,?,?,?,?)",
        key,
        "b1",
        "coach",
        name,
        level,
        8,
        focus,
        plan,
        now(),
      );
  }
  const batchRows = () =>
    all(`SELECT b.*,v.name venue,v.area,u.name coach,
    (SELECT count(*) FROM academy_members m WHERE m.batch_id=b.id AND m.status='active') enrolled
    FROM academy_batches b JOIN venues v ON v.id=b.venue_id JOIN users u ON u.id=b.coach_id ORDER BY b.created,b.name`);
  const classes = () =>
    all(`SELECT c.*,b.name batch,b.venue_id,b.coach_id,v.name venue,u.name coach
    FROM academy_classes c JOIN academy_batches b ON b.id=c.batch_id JOIN venues v ON v.id=b.venue_id
    JOIN users u ON u.id=b.coach_id ORDER BY c.date,c.hour`);
  const members = () =>
    all(`SELECT m.*,u.name,b.name batch,b.venue_id,b.coach_id FROM academy_members m
    JOIN users u ON u.id=m.user_id JOIN academy_batches b ON b.id=m.batch_id ORDER BY m.created`);
  const publicCatalog = () => ({
    batches: batchRows(),
    coaches: all(
      `SELECT DISTINCT u.id,u.name,u.avatar,g.scope venue_id FROM users u JOIN grants g ON g.user_id=u.id WHERE g.role='coach'`,
    ),
    classes: classes().filter(
      (c) => c.status === "scheduled" && start(c) > Date.now(),
    ),
  });
  function own(user) {
    let matchResults = [];
    let branchRanks = [];
    try {
      matchResults = all(
        `SELECT r.*,ua.name player_a,ub.name player_b,uw.name winner
        FROM academy_match_results r
        JOIN academy_members ma ON ma.id=r.player_a_member_id JOIN users ua ON ua.id=ma.user_id
        JOIN academy_members mb ON mb.id=r.player_b_member_id JOIN users ub ON ub.id=mb.user_id
        JOIN academy_members mw ON mw.id=r.winner_member_id JOIN users uw ON uw.id=mw.user_id
        WHERE ma.user_id=? OR mb.user_id=? ORDER BY r.match_date DESC, r.created DESC`,
        user.id,
        user.id,
      );
      const myVenueIds = [
        ...new Set(
          members()
            .filter((m) => m.user_id === user.id && m.status === "active")
            .map((m) => m.venue_id),
        ),
      ];
      for (const vid of myVenueIds) {
        const ms = all(
          `SELECT m.id member_id,m.user_id,u.name student,b.name batch
          FROM academy_members m JOIN users u ON u.id=m.user_id JOIN academy_batches b ON b.id=m.batch_id
          WHERE b.venue_id=? AND m.status='active'`,
          vid,
        );
        const s = new Map(
          ms.map((m) => [
            m.member_id,
            { ...m, venue_id: vid, played: 0, wins: 0, losses: 0, point_diff: 0 },
          ]),
        );
        for (const r of all(
          "SELECT player_a_member_id,player_b_member_id,score_a,score_b,winner_member_id FROM academy_match_results WHERE venue_id=?",
          vid,
        )) {
          const a = s.get(r.player_a_member_id),
            b = s.get(r.player_b_member_id);
          if (a) {
            a.played++;
            a.point_diff += r.score_a - r.score_b;
            if (r.winner_member_id === a.member_id) a.wins++;
            else a.losses++;
          }
          if (b) {
            b.played++;
            b.point_diff += r.score_b - r.score_a;
            if (r.winner_member_id === b.member_id) b.wins++;
            else b.losses++;
          }
        }
        const ordered = [...s.values()]
          .sort(
            (x, y) =>
              y.wins - x.wins ||
              y.point_diff - x.point_diff ||
              x.student.localeCompare(y.student),
          )
          .map((row, i) => ({ ...row, rank: i + 1 }));
        branchRanks.push(...ordered);
      }
    } catch {}
    let fees = [];
    try {
      const activeMembers = all(
        `SELECT m.id member_id,b.venue_id,b.name batch,b.plan
        FROM academy_members m JOIN academy_batches b ON b.id=m.batch_id
        WHERE m.user_id=? AND m.status='active' ORDER BY m.created DESC`,
        user.id,
      );
      for (const m of activeMembers) {
        const custom = get(
          "SELECT plan_name,amount,frequency,due_on,status,notes,updated FROM academy_fee_structures WHERE member_id=? AND is_custom=1",
          m.member_id,
        );
        const fixed = !custom
          ? get(
              "SELECT plan,amount,frequency,notes,updated FROM academy_branch_fees WHERE venue_id=? AND plan=?",
              m.venue_id,
              m.plan,
            )
          : null;
        const base = custom
          ? { ...custom, is_custom: true }
          : fixed
            ? {
                plan_name: `${fixed.plan} · Fixed`,
                amount: fixed.amount,
                frequency: fixed.frequency,
                due_on: "",
                status: "fixed",
                notes: fixed.notes,
                updated: fixed.updated,
                is_custom: false,
              }
            : null;
        if (!base) continue;
        const paidTotal =
          get(
            "SELECT coalesce(sum(amount),0) total FROM academy_payments WHERE member_id=?",
            m.member_id,
          )?.total || 0;
        const balance = Math.max(0, base.amount - paidTotal);
        fees.push({
          ...base,
          member_id: m.member_id,
          batch: m.batch,
          paid_total: paidTotal,
          balance,
          paid: base.status === "paid" || base.status === "waived" || balance === 0,
        });
      }
    } catch {}
    let announcements = [];
    try {
      announcements = all(
        `SELECT DISTINCT a.id,a.venue_id,a.batch_id,a.kind,a.title,a.message,a.created,
          v.name venue,coalesce(b.name,'All branch batches') batch,u.name sender
        FROM academy_announcements a
        JOIN venues v ON v.id=a.venue_id
        JOIN users u ON u.id=a.actor
        LEFT JOIN academy_batches b ON b.id=a.batch_id
        JOIN academy_members m ON m.user_id=? AND m.status='active'
        JOIN academy_batches mb ON mb.id=m.batch_id AND mb.venue_id=a.venue_id
        WHERE a.batch_id IS NULL OR a.batch_id=m.batch_id
        ORDER BY a.created DESC LIMIT 20`,
        user.id,
      );
    } catch {}
    return {
      switch_allowance: switches.allowance(user.id),
      switches: switches.history(user.id),
      memberships: members().filter((m) => m.user_id === user.id),
      fees,
      announcements,
      classes: classes().flatMap((c) =>
        all(
          `SELECT r.status attendance,m.id member_id FROM academy_roster r JOIN academy_members m ON m.id=r.member_id WHERE r.class_id=? AND m.user_id=?`,
          c.id,
          user.id,
        ).map((r) => ({ ...c, ...r })),
      ),
      leave: all(
        "SELECT l.* FROM academy_leave l JOIN academy_members m ON m.id=l.member_id WHERE m.user_id=?",
        user.id,
      ),
      assessments: all(
        `SELECT a.*,u.name coach,b.name batch FROM academy_assessments a JOIN users u ON u.id=a.actor_id JOIN academy_members m ON m.id=a.member_id JOIN academy_batches b ON b.id=m.batch_id WHERE m.user_id=? ORDER BY a.created DESC`,
        user.id,
      ).map((a) => ({
        ...a,
        rating: a.rating || null,
        photos: all(
          "SELECT data_url FROM academy_assessment_photos WHERE assessment_id=? ORDER BY rowid",
          a.id,
        ).map((p) => p.data_url),
      })),
      match_results: matchResults,
      rankings: branchRanks,
    };
  }
  function workspace(user, isAdmin = false) {
    const batches = batchRows().filter((b) =>
      isAdmin ? manager(user, b.venue_id) : assigned(user, b),
    );
    const ids = new Set(batches.map((b) => b.id));
    const regular = members().filter((m) => ids.has(m.batch_id));
    const mids = new Set(regular.map((m) => m.id));
    const scopedClasses = classes()
      .filter((c) => ids.has(c.batch_id))
      .map((c) => ({
        ...c,
        roster: all(
          `SELECT r.*,u.name,CASE WHEN m.batch_id=? THEN 0 ELSE 1 END is_guest FROM academy_roster r
       JOIN academy_members m ON m.id=r.member_id JOIN users u ON u.id=m.user_id WHERE class_id=?`,
          c.batch_id,
          c.id,
        ),
      }));
    const pupils = [...regular];
    for (const c of scopedClasses)
      for (const r of c.roster)
        if (!pupils.some((m) => m.id === r.member_id))
          pupils.push({
            id: r.member_id,
            name: r.name,
            batch: c.batch,
            venue_id: c.venue_id,
            coach_id: c.coach_id,
            status: "active",
            is_guest: true,
          });
    let coachMatchResults = [],
      coachRankings = [],
      branchMembers = [];
    if (!isAdmin) {
      const coachVenues = [
        ...new Set(batches.map((b) => b.venue_id)),
      ].filter(
        (vid) =>
          has(user.id, "chief_coach", vid) ||
          (has(user.id, "head_coach", vid) && has(user.id, "head_matches", vid)),
      );
      try {
        for (const vid of coachVenues) {
          const ms = all(
            `SELECT m.id,m.user_id,u.name,b.id batch_id,b.name batch,b.venue_id
            FROM academy_members m JOIN users u ON u.id=m.user_id JOIN academy_batches b ON b.id=m.batch_id
            WHERE b.venue_id=? AND m.status='active' ORDER BY b.name,u.name`,
            vid,
          );
          branchMembers.push(...ms);
          coachMatchResults.push(
            ...all(
              `SELECT r.*,ua.name player_a,ub.name player_b,ba.name batch_a,bb.name batch_b,uw.name winner
              FROM academy_match_results r
              JOIN academy_members ma ON ma.id=r.player_a_member_id JOIN users ua ON ua.id=ma.user_id
              JOIN academy_members mb ON mb.id=r.player_b_member_id JOIN users ub ON ub.id=mb.user_id
              JOIN academy_members mw ON mw.id=r.winner_member_id JOIN users uw ON uw.id=mw.user_id
              LEFT JOIN academy_batches ba ON ba.id=r.batch_a_id
              LEFT JOIN academy_batches bb ON bb.id=r.batch_b_id
              WHERE r.venue_id=? ORDER BY r.match_date DESC, r.created DESC`,
              vid,
            ),
          );
          const s = new Map(
            ms.map((m) => [
              m.id,
              {
                member_id: m.id,
                user_id: m.user_id,
                student: m.name,
                batch: m.batch,
                venue_id: vid,
                played: 0,
                wins: 0,
                losses: 0,
                point_diff: 0,
              },
            ]),
          );
          for (const r of all(
            "SELECT player_a_member_id,player_b_member_id,score_a,score_b,winner_member_id FROM academy_match_results WHERE venue_id=?",
            vid,
          )) {
            const a = s.get(r.player_a_member_id),
              b = s.get(r.player_b_member_id);
            if (a) {
              a.played++;
              a.point_diff += r.score_a - r.score_b;
              if (r.winner_member_id === a.member_id) a.wins++;
              else a.losses++;
            }
            if (b) {
              b.played++;
              b.point_diff += r.score_b - r.score_a;
              if (r.winner_member_id === b.member_id) b.wins++;
              else b.losses++;
            }
          }
          coachRankings.push(
            ...[...s.values()]
              .sort(
                (x, y) =>
                  y.wins - x.wins ||
                  y.point_diff - x.point_diff ||
                  x.student.localeCompare(y.student),
              )
              .map((row, idx) => ({ ...row, rank: idx + 1 })),
          );
        }
      } catch {}
    }
    return {
      batches,
      members: pupils,
      branch_members: branchMembers,
      match_results: coachMatchResults,
      rankings: coachRankings,
      classes: scopedClasses,
      leave: all("SELECT * FROM academy_leave ORDER BY created DESC").filter(
        (l) =>
          scopedClasses.some(
            (c) =>
              c.id === l.class_id &&
              (mids.has(l.member_id) ||
                c.roster.some((r) => r.member_id === l.member_id)),
          ),
      ),
      assessments: all(
        "SELECT * FROM academy_assessments ORDER BY created DESC",
      ).filter((a) => mids.has(a.member_id)),
      coaches: isAdmin
        ? publicCatalog().coaches.filter(
            (c) => c.venue_id === "*" || manager(user, c.venue_id),
          )
        : [],
    };
  }
  function schedule(user, body) {
    const b = record("academy_batches", string(body.batch_id));
    if (!manager(user,b.venue_id) && !has(user.id,"chief_coach",b.venue_id) && !(coachRank(user,b.venue_id) && has(user.id,"head_schedule",b.venue_id))) fail(403,"Scheduling access required for this branch.");
    if (!has(b.coach_id, "coach", b.venue_id))
      fail(409, "Assign an authorised coach before scheduling.");
    const c = {
      id: id(),
      batch_id: b.id,
      date: date(body.date, true, integer(body.hour, 6, 21)),
      hour: body.hour,
      court: integer(body.court, 1, record("venues", b.venue_id).courts),
    };
    const topic = string(body.topic, 3, 180);
    return transaction(() => {
      if (
        get(
          "SELECT id FROM allocations WHERE venue_id=? AND court=? AND date=? AND hour=?",
          b.venue_id,
          c.court,
          c.date,
          c.hour,
        )
      )
        fail(409, "That court is already allocated.");
      if (
        get(
          `SELECT c.id FROM academy_classes c JOIN academy_batches b ON b.id=c.batch_id WHERE (b.coach_id=? OR b.id=?) AND c.date=? AND c.hour=? AND c.status!='cancelled'`,
          b.coach_id,
          b.id,
          c.date,
          c.hour,
        )
      )
        fail(409, "The coach or batch already has a class at this time.");
      if (
        get(
          `SELECT r.class_id FROM academy_roster r JOIN academy_members m ON m.id=r.member_id JOIN academy_classes c ON c.id=r.class_id WHERE c.date=? AND c.hour=? AND c.status!='cancelled' AND m.user_id IN (SELECT user_id FROM academy_members WHERE batch_id=? AND status='active')`,
          c.date,
          c.hour,
          b.id,
        )
      )
        fail(409, "A learner already has another class at this time.");
      run(
        "INSERT INTO academy_classes VALUES(?,?,?,?,?,?,?,1,?)",
        c.id,
        b.id,
        c.date,
        c.hour,
        c.court,
        topic,
        "scheduled",
        now(),
      );
      run(
        "INSERT INTO allocations VALUES(?,?,?,?,?,?,?)",
        id(),
        b.venue_id,
        c.court,
        c.date,
        c.hour,
        "academy",
        c.id,
      );
      for (const m of all(
        "SELECT * FROM academy_members WHERE batch_id=? AND status='active'",
        b.id,
      )) {
        run(
          "INSERT INTO academy_roster(class_id,member_id) VALUES(?,?)",
          c.id,
          m.id,
        );
        notify(
          m.user_id,
          "New academy class",
          `${b.name} · ${c.date} · ${c.hour}:00 IST`,
        );
      }
      audit(user.id, "academy.class.scheduled", c.id, c);
      return c;
    });
  }
  function decideMember(user, m, b, decision) {
        if (m.status === decision) return { ok: true };
        if (m.status !== "requested")
          fail(409, "This request has already been decided.");
        if (decision === "active") {
          if (
            get(
              "SELECT count(*) n FROM academy_members WHERE batch_id=? AND status='active'",
              b.id,
            ).n >= b.capacity
          )
            fail(409, "This batch is full. No seat was assigned.");
          const future = classes().filter(
            (c) =>
              c.batch_id === b.id &&
              c.status === "scheduled" &&
              start(c) > Date.now(),
          );
          for (const c of future) {
            if (
              get(
                "SELECT count(*) n FROM academy_roster WHERE class_id=?",
                c.id,
              ).n >= b.capacity
            )
              fail(
                409,
                "An upcoming class is full, including guest switches. Choose another batch.",
              );
          }
          for (const c of future)
            if (
              get(
                `SELECT r.class_id FROM academy_roster r JOIN academy_members m ON m.id=r.member_id JOIN academy_classes c ON c.id=r.class_id WHERE m.user_id=? AND c.date=? AND c.hour=? AND c.status!='cancelled'`,
                m.user_id,
                c.date,
                c.hour,
              )
            )
              fail(409, "This learner has an overlapping academy class.");
          for (const c of future)
            run(
              "INSERT OR IGNORE INTO academy_roster(class_id,member_id) VALUES(?,?)",
              c.id,
              m.id,
            );
        }
        run("UPDATE academy_members SET status=? WHERE id=?", decision, m.id);
        if (decision === 'active') h.onAdmission(user,m.id);
        audit(user.id, "academy.member.decided", m.id, { status: decision });
        notify(
          m.user_id,
          "Batch request updated",
          `${b.name}: ${decision === "active" ? "demo seat approved" : decision}. No payment collected.`,
        );
    return {ok: true};
  }
  function handle(req, path, body) {
    const isAdmin = path.startsWith("/api/admin/academy");
    if (!isAdmin && !path.startsWith("/api/academy/")) return undefined;
    const user = isAdmin ? admin(req) : session(req);
    const method = req.method;
    const switchRoute = path.match(
      /^\/api\/academy\/classes\/([^/]+)\/(switch-options|switch)$/,
    );
    if (switchRoute && method === "GET" && switchRoute[2] === "switch-options")
      return switches.options(user.id, switchRoute[1]);
    if (switchRoute && method === "POST" && switchRoute[2] === "switch")
      return switches.move(req, user, switchRoute[1], body);

    if (path === "/api/academy/teaching" && method === "GET")
      return workspace(user);
    if (path === "/api/admin/academy" && method === "GET")
      return workspace(user, true);
    if (path === "/api/admin/academy/batches" && method === "POST") {
      const venue = record("venues", string(body.venue_id));
      requireChief(user, venue.id);
      const coach = record("users", string(body.coach_id));
      if (!has(coach.id, "coach", venue.id))
        fail(400, "Choose a coach assigned to this branch.");
      const key = id();
      return transaction(() => {
        run(
          "INSERT INTO academy_batches VALUES(?,?,?,?,?,?,?,?,?)",
          key,
          venue.id,
          coach.id,
          string(body.name, 3, 80),
          pick(body.level, ["Beginner", "Intermediate", "Advanced"]),
          integer(body.capacity, 1, 30),
          string(body.focus, 5, 500),
          pick(body.plan, ["Monthly programme", "Session package"]),
          now(),
        );
        audit(user.id, "academy.batch.created", key);
        return { id: key };
      });
    }
    if (path === "/api/admin/academy/classes" && method === "POST")
      return schedule(user, body);
    let match = path.match(/^\/api\/academy\/batches\/([^/]+)\/request$/);
    if (match && method === "POST") {
      const b = record("academy_batches", match[1]);
      return transaction(() => {
        const old = get(
          "SELECT * FROM academy_members WHERE user_id=? AND batch_id=?",
          user.id,
          b.id,
        );
        if (old) return old;
        const key = id();
        run(
          "INSERT INTO academy_members VALUES(?,?,?,?,?)",
          key,
          b.id,
          user.id,
          "requested",
          now(),
        );
        audit(user.id, "academy.batch.requested", key);
        return record("academy_members", key);
      });
    }
    match = path.match(/^\/api\/admin\/academy\/members\/([^/]+)\/decision$/);
    if (match && method === "POST") {
      const m = record("academy_members", match[1]);
      const b = record("academy_batches", m.batch_id);
      if (!has(user.id,"admission_staff",b.venue_id) || !has(user.id,"staff_admit",b.venue_id)) fail(403,"Admissions staff privilege required.");
      const decision = pick(body.status, ["active", "declined"]);
      return transaction(() => {
        if (decision === 'active' && m.status !== 'active') {
          const pub = get('SELECT hour FROM academy_publications WHERE batch_id=?', b.id);
          if (!pub || !has(b.coach_id,'coach',b.venue_id) || !classes().some(c => c.batch_id === b.id && c.status === 'scheduled' && c.hour === pub.hour && start(c) > Date.now())) fail(409,'Ask the chief coach for a published batch with an upcoming class.');
        }
        return decideMember(user, m, b, decision);
      });
    }
    match = path.match(/^\/api\/admin\/academy\/classes\/([^/]+)\/cancel$/);
    if (match && method === "POST") {
      const c = record("academy_classes", match[1]);
      const b = record("academy_batches", c.batch_id);
      checkManager(user, b.venue_id);
      return transaction(() => {
        if (c.status === "cancelled") return { ok: true };
        if (c.status === "completed")
          fail(409, "Completed classes cannot be cancelled.");
        run(
          "UPDATE academy_classes SET status='cancelled',version=version+1 WHERE id=?",
          c.id,
        );
        run(
          "DELETE FROM allocations WHERE source_id=? AND kind='academy'",
          c.id,
        );
        for (const m of all(
          "SELECT m.user_id FROM academy_roster r JOIN academy_members m ON m.id=r.member_id WHERE r.class_id=?",
          c.id,
        ))
          notify(
            m.user_id,
            "Class cancelled",
            `${b.name} · ${c.date}. No absence recorded.`,
          );
        audit(user.id, "academy.class.cancelled", c.id);
        return { ok: true };
      });
    }
    match = path.match(/^\/api\/academy\/classes\/([^/]+)\/leave$/);
    if (match && method === "POST") {
      const c = record("academy_classes", match[1]);
      if (c.status !== "scheduled" || start(c) <= Date.now())
        fail(409, "Request leave before your scheduled class starts.");
      const m = get(
        `SELECT m.* FROM academy_members m JOIN academy_roster r ON r.member_id=m.id WHERE r.class_id=? AND m.user_id=? AND m.status='active'`,
        c.id,
        user.id,
      );
      if (!m) fail(403, "This class is not on your timetable.");
      return transaction(() => {
        const old = get(
          "SELECT * FROM academy_leave WHERE class_id=? AND member_id=?",
          c.id,
          m.id,
        );
        if (old?.status === "superseded") {
          run(
            "UPDATE academy_leave SET reason=?,status='requested',created=? WHERE id=?",
            string(body.reason, 3, 500),
            now(),
            old.id,
          );
          audit(user.id, "academy.leave.requested_again", old.id);
          return record("academy_leave", old.id);
        }
        if (old) return old;
        const key = id();
        run(
          "INSERT INTO academy_leave VALUES(?,?,?,?,?,?)",
          key,
          c.id,
          m.id,
          string(body.reason, 3, 500),
          "requested",
          now(),
        );
        audit(user.id, "academy.leave.requested", key);
        return record("academy_leave", key);
      });
    }
    match = path.match(/^\/api\/academy\/teaching\/leave\/([^/]+)$/);
    if (match && method === "POST") {
      const l = record("academy_leave", match[1]),
        c = record("academy_classes", l.class_id),
        b = record("academy_batches", c.batch_id);
      if (!has(user.id,"chief_coach",b.venue_id) && !(assigned(user,b) && coachRank(user,b.venue_id) && has(user.id,"head_leave",b.venue_id))) fail(403,"Leave review requires chief coach or delegated coach access.");
      const status = pick(body.status, ["approved", "declined"]);
      return transaction(() => {
        if (l.status === status) return { ok: true };
        if (l.status !== "requested" || c.status !== "scheduled")
          fail(409, "This request or class is already closed.");
        run("UPDATE academy_leave SET status=? WHERE id=?", status, l.id);
        audit(user.id, "academy.leave.decided", l.id, { status });
        notify(
          record("academy_members", l.member_id).user_id,
          "Leave request updated",
          `Your coach marked your request ${status}.`,
        );
        return { ok: true };
      });
    }
    match = path.match(
      /^\/api\/academy\/teaching\/classes\/([^/]+)\/attendance$/,
    );
    if (match && method === "POST") {
      const c = record("academy_classes", match[1]),
        b = record("academy_batches", c.batch_id);
      const leader =
        has(user.id, "chief_coach", b.venue_id) ||
        has(user.id, "head_coach", b.venue_id);
      if (!assigned(user, b) && !leader)
        fail(403, "Only the assigned coach can mark this class.");
      const nowMs = clock(),
        s = start(c),
        e = s + 3600000;
      if (c.status === "cancelled")
        fail(409, "Cancelled classes cannot have attendance recorded.");
      if (nowMs < s)
        fail(409, "Attendance opens when the class starts.");
      if (!leader && nowMs > e)
        fail(
          409,
          "Batch timing has ended. Contact the Head Coach or Chief Coach to edit attendance.",
        );
      const roster = all("SELECT * FROM academy_roster WHERE class_id=?", c.id);
      if (
        !Array.isArray(body.entries) ||
        body.entries.some(
          (e) => !e || typeof e !== "object" || typeof e.member_id !== "string",
        ) ||
        body.entries.length !== roster.length ||
        new Set(body.entries.map((e) => e.member_id)).size !== roster.length
      )
        fail(400, "Mark every learner exactly once.");
      for (const r of roster) {
        const entry = body.entries.find((e) => e.member_id === r.member_id);
        if (!entry) fail(400, "The class roster changed. Refresh it.");
        pick(entry.status, ["present", "late", "absent", "approved_leave"]);
        const leave = get(
          "SELECT id FROM academy_leave WHERE class_id=? AND member_id=? AND status='approved'",
          c.id,
          r.member_id,
        );
        if ((entry.status === "approved_leave") !== !!leave)
          fail(409, "Approved leave must match the reviewed leave request.");
      }
      return transaction(() => {
        if (c.version !== body.version)
          fail(409, "Attendance changed. Refresh before saving.");
        for (const entry of body.entries)
          run(
            "UPDATE academy_roster SET status=? WHERE class_id=? AND member_id=?",
            entry.status,
            c.id,
            entry.member_id,
          );
        const nextStatus = nowMs >= e ? "completed" : "scheduled";
        run(
          "UPDATE academy_classes SET status=?,version=version+1 WHERE id=?",
          nextStatus,
          c.id,
        );
        audit(user.id, "academy.attendance.saved", c.id, {
          previous: roster,
          entries: body.entries,
          escalated: leader && nowMs > e,
        });
        return { ok: true, version: c.version + 1, status: nextStatus };
      });
    }
    if (path === "/api/academy/teaching/match-result" && method === "POST") {
      const mA = get(
          "SELECT m.id,m.user_id,m.batch_id,m.status,b.venue_id,u.name student_name FROM academy_members m JOIN academy_batches b ON b.id=m.batch_id JOIN users u ON u.id=m.user_id WHERE m.id=?",
          string(body.player_a_member_id),
        ) || fail(404, "Student not found."),
        mB = get(
          "SELECT m.id,m.user_id,m.batch_id,m.status,b.venue_id,u.name student_name FROM academy_members m JOIN academy_batches b ON b.id=m.batch_id JOIN users u ON u.id=m.user_id WHERE m.id=?",
          string(body.player_b_member_id),
        ) || fail(404, "Opponent student not found.");
      const v = mA.venue_id;
      if (mB.venue_id !== v || mA.status !== "active" || mB.status !== "active")
        fail(403, "Choose two active students from the same branch.");
      if (
        !has(user.id, "chief_coach", v) &&
        !(coachRank(user, v) && has(user.id, "head_matches", v))
      )
        fail(403, "Match result permission required for this branch.");
      if (mA.id === mB.id)
        fail(400, "Choose two different students for a match result.");
      const scoreA = integer(body.score_a, 0, 100),
        scoreB = integer(body.score_b, 0, 100);
      if (scoreA === scoreB)
        fail(400, "Enter decisive scores with one match winner.");
      const matchDate = date(body.match_date);
      const todayIst = new Date(Date.now() + 19800000).toISOString().slice(0, 10);
      if (matchDate > todayIst)
        fail(400, "Match date cannot be in the future.");
      const kind = body.kind
          ? pick(body.kind, ["Batch match", "Weekly test match", "Assessment match"])
          : "Batch match",
        notes = String(body.notes ?? "").trim().slice(0, 240);
      const winner = scoreA > scoreB ? mA.id : mB.id;
      const key = id();
      transaction(() => {
        run(
          "INSERT INTO academy_match_results VALUES(?,?,?,?,?,?,?,?,?,?,?,?,?,?)",
          key,
          v,
          mA.batch_id,
          mB.batch_id,
          mA.id,
          mB.id,
          scoreA,
          scoreB,
          winner,
          matchDate,
          kind,
          notes,
          user.id,
          now(),
        );
        const winnerName =
          winner === mA.id ? mA.student_name : mB.student_name;
        const summary = `${mA.student_name} ${scoreA}–${scoreB} ${mB.student_name} (${kind} · ${matchDate}). Winner: ${winnerName}.`;
        notify(mA.user_id, "Batch match score updated", summary);
        notify(mB.user_id, "Batch match score updated", summary);
        audit(user.id, "academy.match.recorded", key, {
          venue: v,
          scoreA,
          scoreB,
        });
      });
      return { id: key };
    }
    if (path === "/api/academy/teaching/assessments" && method === "POST") {
      const m = record("academy_members", string(body.member_id)),
        b = record("academy_batches", m.batch_id);
      if (!assigned(user, b) || m.status !== "active")
        fail(403, "Assigned coach access in this batch required.");
      const photos = parseAssessmentPhotos(body.photos);
      const key = id();
      return transaction(() => {
        run(
          "INSERT INTO academy_assessments VALUES(?,?,?,?,?,?,?)",
          key,
          m.id,
          user.id,
          pick(body.skill, [
            "Coach remark",
            "Footwork",
            "Serve",
            "Control",
            "Tactics",
            "Teamwork",
          ]),
          body.skill === 'Coach remark' ? 0 : integer(body.rating, 1, 5),
          string(body.note, 5, 2000),
          now(),
        );
        for (const dataUrl of photos) {
          run(
            "INSERT INTO academy_assessment_photos VALUES(?,?,?,?)",
            id(),
            key,
            dataUrl,
            now(),
          );
        }
        audit(user.id, "academy.assessment.created", key, {
          photos: photos.length,
        });
        notify(
          m.user_id,
          "Your progress, from your coach",
          photos.length
            ? `A private coach remark with ${photos.length} photo${photos.length === 1 ? "" : "s"} is ready in your academy.`
            : "A private skill assessment is ready in your academy.",
        );
        return { id: key };
      });
    }
    fail(404, "Academy action not found.");
  }
  return { publicCatalog, own, workspace, handle, decideMember, schedule };
}
