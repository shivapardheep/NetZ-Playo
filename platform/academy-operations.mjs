import { readFileSync } from "node:fs";
import { hash, id } from "./db.mjs";
import {
  documentLayoutVersion,
  documentTitles,
  renderAcademyDocument,
} from "./academy-documents.mjs";

const staffOptions = ["staff_admit", "staff_time_request"];
const headOptions = [
  "head_students",
  "head_student_edit",
  "head_batches",
  "head_schedule",
  "head_leave",
  "head_matches",
  "head_documents",
  "head_fees",
  "head_coach_attendance",
];
const coachRanks = ["head_coach", "senior_coach", "assistant_coach", "coach"];
export const academyWebRoles = [
  "branch_manager",
  "admission_staff",
  "chief_coach",
  "head_coach",
  ...headOptions,
];
export function createAcademyOperations(h, academy) {
  const {
    db,
    has,
    fail,
    string,
    integer,
    date,
    admin,
    session,
    transaction,
    audit,
    notify,
  } = h;
  const all = (q, ...p) => db.prepare(q).all(...p);
  const get = (q, ...p) => db.prepare(q).get(...p);
  const run = (q, ...p) => db.prepare(q).run(...p);
  const now = () => new Date().toISOString();
  const day = () => new Date(Date.now() + 19800000).toISOString().slice(0, 10);
  const oneOf = (v, list) =>
    list.includes(v) ? v : fail(400, "Choose an available option.");
  const permission = (u, v, base, extra) =>
    has(u.id, base, v) && (!extra || has(u.id, extra, v));
  const requireAccess = (ok) => {
    if (!ok) fail(403, "This action needs an assigned branch privilege.");
  };
  const grant = (u, r, v) =>
    run("INSERT OR IGNORE INTO grants VALUES(?,?,?,?)", id(), u, r, v);
  db.exec(`
    CREATE TABLE IF NOT EXISTS academy_publications(batch_id TEXT PRIMARY KEY REFERENCES academy_batches(id), publisher TEXT NOT NULL REFERENCES users(id), hour INTEGER NOT NULL, created TEXT NOT NULL);
    CREATE TABLE IF NOT EXISTS academy_time_requests(id TEXT PRIMARY KEY, venue_id TEXT NOT NULL REFERENCES venues(id), actor TEXT NOT NULL REFERENCES users(id), hour INTEGER NOT NULL, note TEXT NOT NULL, batch_id TEXT REFERENCES academy_batches(id), created TEXT NOT NULL);
    CREATE TABLE IF NOT EXISTS academy_contacts(user_id TEXT NOT NULL REFERENCES users(id), venue_id TEXT NOT NULL REFERENCES venues(id), phone TEXT NOT NULL, PRIMARY KEY(user_id,venue_id));
    CREATE TABLE IF NOT EXISTS academy_student_contacts(member_id TEXT PRIMARY KEY REFERENCES academy_members(id), phone TEXT NOT NULL, emergency_name TEXT NOT NULL, emergency_phone TEXT NOT NULL);
    CREATE TABLE IF NOT EXISTS academy_student_numbers(serial INTEGER PRIMARY KEY AUTOINCREMENT, user_id TEXT NOT NULL UNIQUE REFERENCES users(id));
    CREATE TABLE IF NOT EXISTS academy_payments(id TEXT PRIMARY KEY, member_id TEXT NOT NULL REFERENCES academy_members(id), amount INTEGER NOT NULL, method TEXT NOT NULL, reference TEXT NOT NULL, paid_on TEXT NOT NULL, actor TEXT NOT NULL REFERENCES users(id), UNIQUE(member_id,reference));
    CREATE TABLE IF NOT EXISTS academy_branch_fees(venue_id TEXT NOT NULL REFERENCES venues(id), plan TEXT NOT NULL, amount INTEGER NOT NULL, frequency TEXT NOT NULL, notes TEXT NOT NULL DEFAULT '', actor TEXT NOT NULL REFERENCES users(id), updated TEXT NOT NULL, PRIMARY KEY(venue_id,plan));
    CREATE TABLE IF NOT EXISTS academy_fee_structures(member_id TEXT PRIMARY KEY REFERENCES academy_members(id), plan_name TEXT NOT NULL, amount INTEGER NOT NULL, frequency TEXT NOT NULL, due_on TEXT NOT NULL, status TEXT NOT NULL, notes TEXT NOT NULL, is_custom INTEGER NOT NULL DEFAULT 1, actor TEXT NOT NULL REFERENCES users(id), updated TEXT NOT NULL);
    CREATE TABLE IF NOT EXISTS academy_fee_requests(id TEXT PRIMARY KEY, venue_id TEXT NOT NULL REFERENCES venues(id), member_id TEXT NOT NULL REFERENCES academy_members(id), actor TEXT NOT NULL REFERENCES users(id), requested_amount INTEGER NOT NULL, reason TEXT NOT NULL, status TEXT NOT NULL CHECK(status IN ('requested','approved','declined')) DEFAULT 'requested', decided_by TEXT REFERENCES users(id), created TEXT NOT NULL, decided TEXT);
    CREATE TABLE IF NOT EXISTS academy_coach_attendance(class_id TEXT PRIMARY KEY REFERENCES academy_classes(id), coach_id TEXT NOT NULL REFERENCES users(id), status TEXT NOT NULL CHECK(status IN ('unmarked','present','late','absent','substituted')), substitute_coach_id TEXT REFERENCES users(id), note TEXT NOT NULL DEFAULT '', actor TEXT NOT NULL REFERENCES users(id), updated TEXT NOT NULL);
    CREATE TABLE IF NOT EXISTS academy_match_results(id TEXT PRIMARY KEY, venue_id TEXT NOT NULL REFERENCES venues(id), batch_a_id TEXT REFERENCES academy_batches(id), batch_b_id TEXT REFERENCES academy_batches(id), player_a_member_id TEXT NOT NULL REFERENCES academy_members(id), player_b_member_id TEXT NOT NULL REFERENCES academy_members(id), score_a INTEGER NOT NULL, score_b INTEGER NOT NULL, winner_member_id TEXT NOT NULL REFERENCES academy_members(id), match_date TEXT NOT NULL, kind TEXT NOT NULL DEFAULT 'Batch match', notes TEXT NOT NULL DEFAULT '', actor TEXT NOT NULL REFERENCES users(id), created TEXT NOT NULL);
    CREATE TABLE IF NOT EXISTS academy_announcements(id TEXT PRIMARY KEY, venue_id TEXT NOT NULL REFERENCES venues(id), batch_id TEXT REFERENCES academy_batches(id), kind TEXT NOT NULL, title TEXT NOT NULL, message TEXT NOT NULL, actor TEXT NOT NULL REFERENCES users(id), created TEXT NOT NULL);
    CREATE TABLE IF NOT EXISTS academy_documents(id TEXT PRIMARY KEY,member_id TEXT NOT NULL REFERENCES academy_members(id),student_id TEXT NOT NULL REFERENCES users(id),actor TEXT NOT NULL REFERENCES users(id),kind TEXT NOT NULL,title TEXT NOT NULL,created TEXT NOT NULL, request_key TEXT NOT NULL, payload TEXT NOT NULL, pdf BLOB NOT NULL, UNIQUE(actor,request_key));
    CREATE UNIQUE INDEX IF NOT EXISTS academy_payment_document ON academy_documents(member_id,json_extract(payload,'$.payment.id')) WHERE kind='payment';
  `);
  if (
    !all("PRAGMA table_info(academy_student_contacts)").some(
      (column) => column.name === "school_name",
    )
  ) {
    db.exec(
      "ALTER TABLE academy_student_contacts ADD COLUMN school_name TEXT NOT NULL DEFAULT ''",
    );
  }
  if (
    !all("PRAGMA table_info(academy_fee_structures)").some(
      (column) => column.name === "is_custom",
    )
  ) {
    db.exec(
      "ALTER TABLE academy_fee_structures ADD COLUMN is_custom INTEGER NOT NULL DEFAULT 1",
    );
  }
  function assignStudentNumber(userId) {
    run(
      "INSERT INTO academy_student_numbers(user_id) SELECT ? WHERE NOT EXISTS(SELECT 1 FROM academy_student_numbers WHERE user_id=?)",
      userId,
      userId,
    );
  }
  const coachPerm = (u, v, priv) => permission(u, v, "head_coach", priv);
  function access(u, v) {
    const chief = permission(u, v, "chief_coach"),
      manager = permission(u, v, "branch_manager"),
      tierLead =
        has(u.id, "super_admin") || has(u.id, "academy_admin");
    return {
      chief,
      manager: manager || tierLead,
      tierLead,
      admit: permission(u, v, "admission_staff", "staff_admit"),
      request: permission(u, v, "admission_staff", "staff_time_request"),
      documents:
        chief ||
        manager ||
        tierLead ||
        permission(u, v, "head_coach") ||
        coachPerm(u, v, "head_documents"),
      students: chief || manager || tierLead || coachPerm(u, v, "head_students"),
      student_edit: chief || coachPerm(u, v, "head_student_edit"),
      batches_edit: chief || coachPerm(u, v, "head_batches"),
      schedule: chief || coachPerm(u, v, "head_schedule"),
      leave: chief || coachPerm(u, v, "head_leave"),
      matches: chief || manager || tierLead || coachPerm(u, v, "head_matches"),
      fees: chief || manager || tierLead || coachPerm(u, v, "head_fees"),
      fee_request:
        chief ||
        manager ||
        permission(u, v, "admission_staff") ||
        permission(u, v, "head_coach"),
      coach_attendance:
        chief || manager || tierLead || coachPerm(u, v, "head_coach_attendance"),
    };
  }
  function effectiveFee(memberRow) {
    const custom = get(
      "SELECT plan_name,amount,frequency,due_on,status,notes,is_custom,updated FROM academy_fee_structures WHERE member_id=? AND is_custom=1",
      memberRow.member_id,
    );
    if (custom) return { ...custom, is_custom: true };
    const fixed = get(
      "SELECT plan,amount,frequency,notes,updated FROM academy_branch_fees WHERE venue_id=? AND plan=?",
      memberRow.venue_id,
      memberRow.plan,
    );
    if (!fixed) return null;
    return {
      plan_name: `${fixed.plan} · Fixed`,
      amount: fixed.amount,
      frequency: fixed.frequency,
      due_on: "",
      status: "fixed",
      notes: fixed.notes,
      is_custom: false,
      updated: fixed.updated,
    };
  }
  const inrLabel = (paise) => `₹${((paise || 0) / 100).toFixed(2)}`;
  function feeState(m) {
    const fee = effectiveFee(m);
    if (!fee) return null;
    const paidTotal =
      get(
        "SELECT coalesce(sum(amount),0) total FROM academy_payments WHERE member_id=?",
        m.member_id,
      )?.total || 0;
    const balance = Math.max(0, fee.amount - paidTotal);
    const paid =
      fee.status === "paid" || fee.status === "waived" || balance === 0;
    return { ...fee, paid_total: paidTotal, balance, paid };
  }
  function notifyFeeStatus(m, trigger = "Fee update") {
    const st = feeState(m);
    if (!st) return null;
    const statusText = st.paid
      ? `Paid (${st.plan_name} · ${inrLabel(st.amount)} / Monthly)`
      : `Unpaid — ${inrLabel(st.balance)} due (${st.plan_name} · ${inrLabel(st.amount)} / Monthly${st.due_on ? ` · Due ${st.due_on}` : ""})`;
    notify(m.user_id, trigger, `Fee status: ${statusText}`);
    return st;
  }
  function published(v) {
    return all(
      `SELECT b.id,b.name,b.level,b.capacity,b.focus,b.plan,b.coach_id,p.hour,u.name coach,
      (SELECT min(c.date) FROM academy_classes c WHERE c.batch_id=b.id AND c.hour=p.hour AND c.status=\'scheduled\' AND datetime(c.date || printf(\'T%02d:00:00+05:30\',c.hour))>datetime(\'now\')) next_date,
      b.capacity-(SELECT count(*) FROM academy_members m WHERE m.batch_id=b.id AND m.status='active') AS seats,
      (SELECT max((SELECT count(*) FROM academy_roster r WHERE r.class_id=c.id)) FROM academy_classes c WHERE c.batch_id=b.id AND c.status='scheduled' AND datetime(c.date || printf('T%02d:00:00+05:30',c.hour))>datetime('now')) AS max_roster
      FROM academy_batches b JOIN academy_publications p ON p.batch_id=b.id JOIN users u ON u.id=b.coach_id
      WHERE b.venue_id=? AND EXISTS(SELECT 1 FROM grants g WHERE g.user_id=b.coach_id AND g.role='coach' AND g.scope IN (b.venue_id,'*'))
      ORDER BY p.hour,b.name`,
      v,
    ).map((b) => ({
      ...b,
      seats: b.next_date
        ? Math.min(b.seats, b.capacity - (b.max_roster || 0))
        : 0,
    }));
  }
  function student(memberId) {
    return (
      get(
        `SELECT m.id member_id,m.user_id,m.status,m.created admitted,u.name student,u.email,(SELECT 'NETZ'||(serial+5020) FROM academy_student_numbers WHERE user_id=u.id) student_number,b.venue_id,v.name venue,b.name batch,b.level,b.plan FROM academy_members m JOIN users u ON u.id=m.user_id JOIN academy_batches b ON b.id=m.batch_id JOIN venues v ON v.id=b.venue_id WHERE m.id=?`,
        memberId,
      ) || fail(404, "Student membership not found.")
    );
  }
  const docsFor = (u) =>
    all(
      `SELECT d.id,d.title,d.kind,d.created,json_extract(d.payload,'$.batch') batch,'NETZ'||(n.serial+5020) student_number,c.school_name FROM academy_documents d JOIN academy_student_numbers n ON n.user_id=d.student_id LEFT JOIN academy_student_contacts c ON c.member_id=d.member_id WHERE d.student_id=?
      AND (d.kind!='identity' OR d.id=(SELECT x.id FROM academy_documents x WHERE x.member_id=d.member_id AND x.kind='identity' ORDER BY x.created DESC,x.id DESC LIMIT 1))
      ORDER BY d.created DESC, d.title`,
      u,
    );
  function branchDocuments(v) {
    return all(
      "SELECT d.id,d.title,d.kind,d.member_id,d.created,u.name student,b.name batch FROM academy_documents d JOIN academy_members m ON m.id=d.member_id JOIN users u ON u.id=d.student_id JOIN academy_batches b ON b.id=m.batch_id WHERE b.venue_id=? AND (d.kind!='identity' OR d.id=(SELECT x.id FROM academy_documents x WHERE x.member_id=d.member_id AND x.kind='identity' ORDER BY x.created DESC,x.id DESC LIMIT 1)) ORDER BY d.created DESC,d.title",
      v,
    );
  }
  function branchRankings(v) {
    const members = all(
      `SELECT m.id member_id,u.name student,b.id batch_id,b.name batch
      FROM academy_members m JOIN users u ON u.id=m.user_id JOIN academy_batches b ON b.id=m.batch_id
      WHERE b.venue_id=? AND m.status='active' ORDER BY u.name`,
      v,
    );
    const stats = new Map(
      members.map((m) => [
        m.member_id,
        {
          ...m,
          played: 0,
          wins: 0,
          losses: 0,
          points_for: 0,
          points_against: 0,
          point_diff: 0,
        },
      ]),
    );
    for (const r of all(
      "SELECT player_a_member_id,player_b_member_id,score_a,score_b,winner_member_id FROM academy_match_results WHERE venue_id=?",
      v,
    )) {
      const a = stats.get(r.player_a_member_id),
        b = stats.get(r.player_b_member_id);
      if (a) {
        a.played++;
        a.points_for += r.score_a;
        a.points_against += r.score_b;
        if (r.winner_member_id === a.member_id) a.wins++;
        else a.losses++;
      }
      if (b) {
        b.played++;
        b.points_for += r.score_b;
        b.points_against += r.score_a;
        if (r.winner_member_id === b.member_id) b.wins++;
        else b.losses++;
      }
    }
    return [...stats.values()]
      .map((s) => ({ ...s, point_diff: s.points_for - s.points_against }))
      .sort(
        (x, y) =>
          y.wins - x.wins ||
          y.point_diff - x.point_diff ||
          y.points_for - x.points_for ||
          y.played - x.played ||
          x.student.localeCompare(y.student),
      )
      .map((s, idx) => ({ ...s, rank: idx + 1 }));
  }
  function workspace(u) {
    const branches = all("SELECT id,name,courts FROM venues ORDER BY name")
      .map((v) => ({ ...v, access: access(u, v.id) }))
      .filter(
        (v) =>
          Object.values(v.access).some(Boolean) ||
          permission(u, v.id, "admission_staff") ||
          permission(u, v.id, "head_coach"),
      );
    return branches.map((v) => {
      const a = v.access;
      const directory = all(
        `SELECT u.id,u.name,u.email,g.role FROM users u JOIN grants g ON u.id=g.user_id WHERE g.scope=? ORDER BY u.name`,
        v.id,
      );
      const team = directory
        .filter(
          (g) =>
            (a.manager &&
              (g.role === "admission_staff" || g.role === "chief_coach")) ||
            (a.chief &&
              coachRanks.includes(g.role) &&
              !(
                g.role === "coach" &&
                directory.some(
                  (x) =>
                    x.id === g.id && coachRanks.slice(0, -1).includes(x.role),
                )
              )),
        )
        .map((g) => ({
          ...g,
          privileges: directory
            .filter(
              (x) =>
                x.id === g.id &&
                [...staffOptions, ...headOptions].includes(x.role),
            )
            .map((x) => x.role),
        }));
      const rankings =
        a.students || a.matches || a.fees ? branchRankings(v.id) : [];
      const rankMap = new Map(rankings.map((r) => [r.member_id, r]));
      return {
        ...v,
        team,
        coaches:
          a.batches_edit || a.schedule || a.coach_attendance || a.chief
            ? all(
                "SELECT DISTINCT u.id,u.name,u.email FROM users u JOIN grants g ON u.id=g.user_id WHERE g.role='coach' AND g.scope=? ORDER BY u.name",
                v.id,
              )
            : [],
        applications: a.admit
          ? all(
              "SELECT m.id,m.batch_id,u.name,u.email,b.name batch FROM academy_members m JOIN users u ON u.id=m.user_id JOIN academy_batches b ON b.id=m.batch_id WHERE b.venue_id=? AND m.status='requested' ORDER BY m.created",
              v.id,
            )
          : [],
        batches:
          a.admit || a.request || a.schedule || a.batches_edit || a.matches || a.chief
            ? published(v.id)
            : [],
        contacts:
          a.admit || a.request || a.batches_edit || a.chief
            ? all(
                `SELECT u.name,u.email,c.phone,g.role FROM grants g JOIN users u ON u.id=g.user_id LEFT JOIN academy_contacts c ON c.user_id=u.id AND c.venue_id=? WHERE (g.role='chief_coach' OR (g.role='head_coach' AND c.phone IS NOT NULL)) AND g.scope=? ORDER BY CASE g.role WHEN 'chief_coach' THEN 0 ELSE 1 END, u.name`,
                v.id,
                v.id,
              )
            : [],
        leaves: a.leave
          ? all(
              "SELECT l.id,l.reason,u.name,c.date,b.name batch FROM academy_leave l JOIN academy_classes c ON c.id=l.class_id JOIN academy_batches b ON b.id=c.batch_id JOIN academy_members m ON m.id=l.member_id JOIN users u ON u.id=m.user_id WHERE b.venue_id=? AND l.status='requested'",
              v.id,
            )
          : [],
        drafts: a.batches_edit
          ? all(
              "SELECT id,name,coach_id,level,capacity,focus,plan FROM academy_batches WHERE venue_id=? AND id NOT IN (SELECT batch_id FROM academy_publications)",
              v.id,
            )
          : [],
        all_batches: a.batches_edit
          ? all(
              `SELECT b.id,b.name,b.coach_id,b.level,b.capacity,b.focus,b.plan,u.name coach,
              (SELECT count(*) FROM academy_members m WHERE m.batch_id=b.id AND m.status='active') enrolled
              FROM academy_batches b JOIN users u ON u.id=b.coach_id WHERE b.venue_id=? ORDER BY b.name`,
              v.id,
            )
          : [],
        requests:
          a.batches_edit || a.request
            ? all(
                "SELECT r.*,u.name staff FROM academy_time_requests r JOIN users u ON u.id=r.actor WHERE r.venue_id=? AND (?=1 OR r.actor=?) ORDER BY r.created DESC",
                v.id,
                +a.batches_edit,
                u.id,
              )
            : [],
        calendar:
          a.chief || a.schedule || a.coach_attendance || a.leave
            ? all(
                `SELECT c.id,c.batch_id,c.date,c.hour,c.court,c.topic,c.status,b.name batch,b.coach_id,u.name coach,
                (SELECT count(*) FROM academy_roster r WHERE r.class_id=c.id) roster_count,
                coalesce(ca.status,'unmarked') coach_status,ca.substitute_coach_id,sub.name substitute_coach,coalesce(ca.note,'') attendance_note
                FROM academy_classes c JOIN academy_batches b ON b.id=c.batch_id JOIN users u ON u.id=b.coach_id
                LEFT JOIN academy_coach_attendance ca ON ca.class_id=c.id
                LEFT JOIN users sub ON sub.id=ca.substitute_coach_id
                WHERE b.venue_id=? ORDER BY c.date,c.hour`,
                v.id,
              )
            : [],
        matches:
          a.matches || a.students
            ? all(
                `SELECT r.*,ua.name player_a,ub.name player_b,ba.name batch_a,bb.name batch_b,uw.name winner,uc.name recorded_by
                FROM academy_match_results r
                JOIN academy_members ma ON ma.id=r.player_a_member_id JOIN users ua ON ua.id=ma.user_id
                JOIN academy_members mb ON mb.id=r.player_b_member_id JOIN users ub ON ub.id=mb.user_id
                JOIN academy_members mw ON mw.id=r.winner_member_id JOIN users uw ON uw.id=mw.user_id
                JOIN users uc ON uc.id=r.actor
                LEFT JOIN academy_batches ba ON ba.id=r.batch_a_id
                LEFT JOIN academy_batches bb ON bb.id=r.batch_b_id
                WHERE r.venue_id=? ORDER BY r.match_date DESC, r.created DESC`,
                v.id,
              )
            : [],
        rankings,
        students:
          a.students || a.fees || a.matches
            ? all(
                "SELECT m.id FROM academy_members m JOIN academy_batches b ON b.id=m.batch_id WHERE m.status='active' AND b.venue_id=? ORDER BY m.created DESC",
                v.id,
              ).map((m) => ({
                ...student(m.id),
                ...get(
                  `SELECT c.name coach,u.avatar,(u.photo IS NOT NULL OR u.avatar IS NOT NULL) has_portrait,
                  coalesce((SELECT a.created FROM audit a WHERE a.resource=m.id AND a.action='academy.member.decided' AND json_extract(a.detail,'$.status')='active' ORDER BY a.created DESC LIMIT 1),m.created) enrolled_on
                  FROM academy_members m JOIN users u ON u.id=m.user_id JOIN academy_batches b ON b.id=m.batch_id JOIN users c ON c.id=b.coach_id WHERE m.id=?`,
                  m.id,
                ),
                contact:
                  get(
                    "SELECT phone,emergency_name,emergency_phone,school_name FROM academy_student_contacts WHERE member_id=?",
                    m.id,
                  ) || {},
                fee_structure: effectiveFee(student(m.id)),
                paid_total:
                  get(
                    "SELECT coalesce(sum(amount),0) total FROM academy_payments WHERE member_id=?",
                    m.id,
                  )?.total || 0,
                ranking: rankMap.get(m.id) || null,
                next_class: get(
                  "SELECT c.date,c.hour,c.court FROM academy_roster r JOIN academy_classes c ON c.id=r.class_id WHERE r.member_id=? AND c.status='scheduled' AND datetime(c.date||printf('T%02d:00:00+05:30',c.hour))>datetime('now') ORDER BY c.date,c.hour LIMIT 1",
                  m.id,
                ),
                attendance: all(
                  "SELECT status,count(*) total FROM academy_roster WHERE member_id=? AND status!='unmarked' GROUP BY status",
                  m.id,
                ),
                remarks: all(
                  "SELECT a.skill,a.note,u.name coach FROM academy_assessments a JOIN users u ON u.id=a.actor_id WHERE a.member_id=? ORDER BY a.created DESC LIMIT 3",
                  m.id,
                ),
              }))
            : [],
        branch_fees:
          a.fees || a.admit || a.request || a.students
            ? all(
                "SELECT * FROM academy_branch_fees WHERE venue_id=? ORDER BY plan",
                v.id,
              )
            : [],
        fee_requests:
          a.fees || a.admit || a.students
            ? all(
                `SELECT fr.*,u.name student,b.name batch,req.name requested_by
                FROM academy_fee_requests fr
                JOIN academy_members m ON m.id=fr.member_id
                JOIN users u ON u.id=m.user_id
                JOIN academy_batches b ON b.id=m.batch_id
                JOIN users req ON req.id=fr.actor
                WHERE fr.venue_id=? AND (?=1 OR fr.actor=?) ORDER BY fr.created DESC`,
                v.id,
                +a.fees,
                u.id,
              )
            : [],
        fee_roster:
          a.fee_request && !a.students && !a.fees
            ? all(
                "SELECT m.id member_id,u.name student,b.name batch,b.plan FROM academy_members m JOIN users u ON u.id=m.user_id JOIN academy_batches b ON b.id=m.batch_id WHERE b.venue_id=? AND m.status='active' ORDER BY u.name",
                v.id,
              )
            : [],
        payments:
          a.chief || a.fees
            ? all(
                "SELECT p.* FROM academy_payments p JOIN academy_members m ON m.id=p.member_id JOIN academy_batches b ON b.id=m.batch_id WHERE b.venue_id=?",
                v.id,
              )
            : [],
        issued: a.documents ? branchDocuments(v.id) : [],
        announcements:
          a.chief || a.manager || a.schedule || a.batches_edit
            ? all(
                `SELECT an.*,coalesce(b.name,'All branch batches') batch,u.name sender
                FROM academy_announcements an
                LEFT JOIN academy_batches b ON b.id=an.batch_id
                JOIN users u ON u.id=an.actor
                WHERE an.venue_id=? ORDER BY an.created DESC LIMIT 20`,
                v.id,
              )
            : [],
      };
    });
  }
  function createAccount(body) {
    const email = string(body.email, 5, 254).toLowerCase();
    if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email))
      fail(400, "Enter a valid account email.");
    if (get("SELECT id FROM users WHERE email=?", email))
      fail(
        409,
        "This email already has an account. Use its existing student login or an owner-assigned team role.",
      );
    const key = id();
    run(
      "INSERT INTO users(id,name,email,password,created) VALUES(?,?,?,?,?)",
      key,
      string(body.name, 2, 60),
      email,
      hash(string(body.password, 10, 128)),
      now(),
    );
    return key;
  }
  function teamAccount(u, v, body) {
    const role = oneOf(body.role, ["admission_staff", ...coachRanks, "chief_coach"]);
    if (role === "admission_staff" || role === "chief_coach") {
      requireAccess(
        permission(u, v, "branch_manager") ||
          has(u.id, "super_admin") ||
          has(u.id, "academy_admin"),
      );
    } else {
      requireAccess(permission(u, v, "chief_coach"));
    }
    const options =
      role === "admission_staff"
        ? staffOptions
        : role === "head_coach"
          ? headOptions
          : [];
    if (
      !Array.isArray(body.privileges) ||
      body.privileges.some((p) => !options.includes(p))
    )
      fail(400, "Choose privileges allowed for this role.");
    return transaction(() => {
      let key = body.user_id;
      if (key) requireAccess(has(key, role, v));
      else {
        key = createAccount(body);
        if (role === "chief_coach") {
          const existingChief = get(
            "SELECT user_id FROM grants WHERE role='chief_coach' AND scope=? AND user_id!=?",
            v,
            key,
          );
          if (existingChief)
            fail(
              409,
              "This branch already has a chief coach. Revoke the current assignment first.",
            );
        }
        grant(key, role, v);
        if (coachRanks.includes(role) || role === "chief_coach")
          grant(key, "coach", v);
      }
      // Replace only the delegated privilege family for this branch and role.
      for (const p of options)
        run(
          "DELETE FROM grants WHERE user_id=? AND role=? AND scope=?",
          key,
          p,
          v,
        );
      for (const p of new Set(body.privileges)) grant(key, p, v);
      audit(u.id, "academy.team.saved", key, {
        venue: v,
        role,
        privileges: body.privileges,
      });
      return { id: key };
    });
  }
  function publish(u, v, b) {
    requireAccess(access(u, v).batches_edit);
    const hour = integer(b.hour, 6, 21);
    return transaction(() => {
      const request =
        b.request_id &&
        get(
          "SELECT * FROM academy_time_requests WHERE id=? AND venue_id=? AND batch_id IS NULL",
          b.request_id,
          v,
        );
      if (b.request_id && (!request || request.hour !== hour))
        fail(409, "Choose the requested time and its branch.");
      let batch = b.batch_id;
      if (batch) {
        if (
          !get(
            "SELECT id FROM academy_batches WHERE id=? AND venue_id=?",
            batch,
            v,
          )
        )
          fail(404, "Batch not found in this branch.");
      } else {
        if (!has(string(b.coach_id), "coach", v))
          fail(400, "Choose a coach with access to this branch.");
        batch = id();
        run(
          "INSERT INTO academy_batches VALUES(?,?,?,?,?,?,?,?,?)",
          batch,
          v,
          b.coach_id,
          string(b.name, 3, 80),
          oneOf(b.level, ["Beginner", "Intermediate", "Advanced"]),
          integer(b.capacity, 1, 30),
          string(b.focus, 5, 500),
          oneOf(b.plan, ["Monthly programme", "Session package"]),
          now(),
        );
      }
      if (
        get("SELECT batch_id FROM academy_publications WHERE batch_id=?", batch)
      )
        fail(409, "This batch is already published.");
      academy.schedule(u, {
        ...b,
        batch_id: batch,
        hour,
        topic: b.topic || "Academy training",
      });
      run(
        "INSERT INTO academy_publications VALUES(?,?,?,?)",
        batch,
        u.id,
        hour,
        now(),
      );
      if (request) {
        run(
          "UPDATE academy_time_requests SET batch_id=? WHERE id=?",
          batch,
          request.id,
        );
        notify(
          request.actor,
          "Requested batch available",
          "The chief coach has published a batch at your requested time.",
        );
      }
      audit(u.id, "academy.batch.published", batch, { hour, venue: v });
      return { id: batch };
    });
  }
  function saveContact(memberId, body) {
    const previous = get(
      "SELECT * FROM academy_student_contacts WHERE member_id=?",
      memberId,
    );
    body = { ...previous, ...body };
    const phone = (key) => {
      const value = body[key] ? string(body[key], 5, 25) : "";
      if (value && !/^\+?[\d ()-]+$/.test(value))
        fail(400, "Enter a valid telephone number.");
      return value;
    };
    run(
      "INSERT INTO academy_student_contacts(member_id,phone,emergency_name,emergency_phone,school_name) VALUES(?,?,?,?,?) ON CONFLICT(member_id) DO UPDATE SET phone=excluded.phone,emergency_name=excluded.emergency_name,emergency_phone=excluded.emergency_phone,school_name=excluded.school_name",
      memberId,
      phone("phone"),
      body.emergency_name ? string(body.emergency_name, 1, 80) : "",
      phone("emergency_phone"),
      body.school_name ? string(body.school_name, 1, 100) : "",
    );
    run(
      "UPDATE academy_documents SET pdf=zeroblob(0) WHERE member_id=? AND kind IN ('identity','admission')",
      memberId,
    );
  }
  function admit(u, v, b) {
    requireAccess(permission(u, v, "admission_staff", "staff_admit"));
    return transaction(() => {
      const batch = published(v).find((x) => x.id === b.batch_id);
      if (!batch)
        fail(409, "Select a batch published by the branch chief coach.");
      const email = string(b.email, 5, 254).toLowerCase();
      let uid = get("SELECT id FROM users WHERE email=?", email)?.id;
      if (b.new_student) {
        if (b.adult !== true)
          fail(400, "Confirm an adult demo student for this account.");
        uid = createAccount(b);
      }
      if (!uid)
        fail(
          404,
          "Student account not found. Choose new student to create a login.",
        );
      let member = get(
        "SELECT * FROM academy_members WHERE batch_id=? AND user_id=?",
        batch.id,
        uid,
      );
      if (member?.status === "active") return { id: member.id };
      if (batch.seats < 1) fail(409, "This batch has no available seats.");
      if (!member) {
        const key = id();
        run(
          "INSERT INTO academy_members VALUES(?,?,?,?,?)",
          key,
          batch.id,
          uid,
          "requested",
          now(),
        );
        member = get("SELECT * FROM academy_members WHERE id=?", key);
      } else if (member.status !== "requested") {
        fail(
          409,
          "This membership has a previous decision. Select another batch.",
        );
      }
      academy.decideMember(u, member, batch, "active");
      if (b.phone || b.emergency_name || b.emergency_phone || b.school_name)
        saveContact(member.id, b);
      audit(u.id, "academy.staff.admitted", member.id, { venue: v });
      return { id: member.id };
    });
  }
  // Reserve each entitlement in the same transaction as its source event. An
  // empty PDF is a durable render job, including across process restarts.
  function createDocument(m, actor, kind, key, extra = {}, created = now()) {
    const previous = get(
      "SELECT id,payload FROM academy_documents WHERE actor=? AND request_key=?",
      actor.id,
      key,
    );
    if (previous) {
      const old = JSON.parse(previous.payload);
      if (
        old.member_id !== m.member_id ||
        old.kind !== kind ||
        old.title !== (extra.title || documentTitles[kind]) ||
        old.message !== extra.message ||
        old.payment?.id !== extra.payment?.id
      )
        fail(409, "This request was already used for another document.");
      return previous.id;
    }
    const record = {
      id: id(),
      kind,
      member_id: m.member_id,
      student: m.student,
      venue: m.venue,
      batch: m.batch,
      level: m.level,
      plan: m.plan,
      issuer: actor.name,
      day: created.slice(0, 10),
      title: documentTitles[kind],
      ...extra,
    };
    run(
      "INSERT INTO academy_documents VALUES(?,?,?,?,?,?,?,?,?,zeroblob(0))",
      record.id,
      m.member_id,
      m.user_id,
      actor.id,
      kind,
      record.title,
      created,
      key,
      JSON.stringify(record),
    );
    return record.id;
  }
  function admissionDocuments(actor, memberId, created = now()) {
    const m = student(memberId);
    assignStudentNumber(m.user_id);
    for (const kind of ["identity", "admission", "certificate"]) {
      const key = "enrolment/" + memberId + "/" + kind;
      const prior =
        kind === "certificate"
          ? get(
              "SELECT id FROM academy_documents WHERE member_id=? AND request_key=?",
              memberId,
              key,
            )
          : get(
              "SELECT id FROM academy_documents WHERE member_id=? AND kind=?",
              memberId,
              kind,
            );
      if (prior) continue;
      const extra =
        kind === "certificate"
          ? {
              title: "Certificate of enrolment",
              message:
                "This certifies that " +
                m.student +
                " is enrolled in " +
                m.batch +
                " at " +
                m.venue +
                " for " +
                m.level.toLowerCase() +
                " badminton training.",
            }
          : {};
      createDocument(m, actor, kind, key, extra, created);
    }
  }
  function paymentReceipt(actor, m, paymentId, created = now()) {
    const prior = get(
      "SELECT id FROM academy_documents WHERE member_id=? AND kind='payment' AND json_extract(payload,'$.payment.id')=?",
      m.member_id,
      paymentId,
    );
    if (prior) return prior.id;
    const payment =
      get(
        "SELECT id,amount,method,reference,paid_on FROM academy_payments WHERE member_id=? AND id=?",
        m.member_id,
        paymentId,
      ) || fail(400, "Choose a recorded payment for this student.");
    return createDocument(
      m,
      actor,
      "payment",
      "payment/" + payment.id,
      { payment },
      created,
    );
  }
  function issue(u, v, b) {
    requireAccess(permission(u, v, "chief_coach"));
    const m = student(string(b.member_id));
    requireAccess(m.venue_id === v);
    if (m.status !== "active") fail(409, "Choose an admitted student.");
    const kind = oneOf(b.kind, Object.keys(documentTitles));
    return transaction(() => {
      if (kind === "payment")
        return { id: paymentReceipt(u, m, string(b.payment_id)) };
      if (kind !== "certificate") {
        admissionDocuments(u, m.member_id);
        return get(
          "SELECT id FROM academy_documents WHERE member_id=? AND kind=? ORDER BY created LIMIT 1",
          m.member_id,
          kind,
        );
      }
      const key = string(b.request_key, 8, 100);
      const extra = {
        title: string(b.title, 2, 70),
        message: string(b.message, 3, 450).replace(/\s+/g, " "),
      };
      const existing = get(
        "SELECT id FROM academy_documents WHERE actor=? AND request_key=?",
        u.id,
        key,
      );
      const doc = createDocument(m, u, kind, key, extra);
      if (!existing) {
        audit(u.id, "academy.certificate.awarded", doc, {
          member: m.member_id,
        });
        notify(
          m.user_id,
          "Academy certificate ready",
          extra.title + " is in your profile.",
        );
      }
      return { id: doc };
    });
  }

  const rendering = new Map();
  function renderPending(key) {
    if (rendering.has(key)) return rendering.get(key);
    const work = (async () => {
      const pending = () =>
        get(
          "SELECT d.payload,d.student_id,u.photo,u.avatar, 'NETZ'||(n.serial+5020) student_number,c.school_name,c.emergency_name,c.emergency_phone FROM academy_documents d JOIN users u ON u.id=d.student_id JOIN academy_student_numbers n ON n.user_id=u.id LEFT JOIN academy_student_contacts c ON c.member_id=d.member_id WHERE d.id=? AND length(d.pdf)=0",
          key,
        );
      while (true) {
        const row = pending();
        if (!row) return;
        const bytes = await renderAcademyDocument(JSON.parse(row.payload), row);
        // Compare and store under one writer lock, including contact edits while rendering.
        if (
          transaction(() => {
            const current = pending();
            if (!current) return true;
            if (Object.keys(row).some((field) => current[field] !== row[field]))
              return false;
            run("UPDATE academy_documents SET pdf=? WHERE id=?", bytes, key);
            return true;
          })
        )
          return;
      }
    })();
    rendering.set(key, work);
    return work.finally(() => rendering.delete(key));
  }
  async function finishDocuments(studentId) {
    const pending = studentId
      ? all(
          "SELECT id FROM academy_documents WHERE student_id=? AND length(pdf)=0",
          studentId,
        )
      : all("SELECT id FROM academy_documents WHERE length(pdf)=0");
    for (const row of pending) await renderPending(row.id);
  }
  function backfill() {
    db.exec(
      "CREATE TABLE IF NOT EXISTS academy_document_layout(version INTEGER PRIMARY KEY)",
    );
    transaction(() => {
      if (
        !get(
          "SELECT version FROM academy_document_layout WHERE version=?",
          documentLayoutVersion,
        )
      ) {
        if (
          documentLayoutVersion === 8 &&
          get("SELECT version FROM academy_document_layout WHERE version=7")
        ) {
          run(
            "UPDATE academy_documents SET pdf=zeroblob(0) WHERE kind='certificate'",
          );
        } else {
          run("UPDATE academy_documents SET pdf=zeroblob(0)");
        }
        run(
          "INSERT INTO academy_document_layout VALUES(?)",
          documentLayoutVersion,
        );
      }
      for (const row of all(
        "SELECT user_id FROM (SELECT user_id,created FROM academy_members WHERE status='active' UNION ALL SELECT student_id,created FROM academy_documents) GROUP BY user_id ORDER BY min(created),user_id",
      ))
        assignStudentNumber(row.user_id);
      for (const m of all(
        "SELECT id,user_id,created FROM academy_members WHERE status='active'",
      )) {
        admissionDocuments(
          { id: m.user_id, name: "Net Z Academy" },
          m.id,
          m.created,
        );
      }
      for (const p of all(
        "SELECT id,member_id,paid_on,actor FROM academy_payments",
      )) {
        paymentReceipt(
          { id: p.actor, name: "Net Z Academy" },
          student(p.member_id),
          p.id,
          p.paid_on,
        );
      }
    });
  }
  backfill();
  async function staffDocument(req, key, getUser = admin) {
    const scoped = () => {
      const actor = getUser(req);
      const doc = get(
        "SELECT d.id,d.kind,b.venue_id FROM academy_documents d JOIN academy_members m ON m.id=d.member_id JOIN academy_batches b ON b.id=m.batch_id WHERE d.id=?",
        key,
      );
      if (!doc || !access(actor, doc.venue_id).documents)
        fail(404, "Document not found in your branches.");
      return doc;
    };
    scoped();
    await renderPending(key);
    const doc = scoped();
    return {
      filename: "Net-Z-" + doc.kind + "-" + doc.id + ".pdf",
      bytes: Buffer.from(
        get("SELECT pdf FROM academy_documents WHERE id=?", key).pdf,
      ),
    };
  }
  function staffPortrait(req, key) {
    const actor = admin(req),
      m = student(key);
    requireAccess(access(actor, m.venue_id).students);
    const user = get("SELECT photo,avatar FROM users WHERE id=?", m.user_id);
    if (user.photo) return Buffer.from(user.photo.split(",")[1], "base64");
    if (Number.isInteger(user.avatar) && user.avatar >= 0 && user.avatar < 6)
      return readFileSync(
        new URL(
          "./document-assets/avatar-" + user.avatar + ".png",
          import.meta.url,
        ),
      );
    fail(404, "No profile picture.");
  }
  async function handle(req, path, body) {
    if (
      path.startsWith("/api/academy/teaching/documents") &&
      req.method === "GET"
    ) {
      const actor = session(req);
      if (path === "/api/academy/teaching/documents") {
        const scopes = all("SELECT id,name FROM venues ORDER BY name").filter(
          (v) => access(actor, v.id).documents,
        );
        if (!scopes.length) fail(403, "Branch head coach access required.");
        return {
          documents: scopes.flatMap((v) =>
            branchDocuments(v.id).map((d) => ({
              ...d,
              venue_id: v.id,
              venue: v.name,
            })),
          ),
        };
      }
      const key = path.match(
        /^\/api\/academy\/teaching\/documents\/([^/]+)$/,
      )?.[1];
      if (!key) fail(404, "Document not found.");
      const file = await staffDocument(req, key, session);
      return { filename: file.filename, base64: file.bytes.toString("base64") };
    }
    if (path.startsWith("/api/academy/documents/") && req.method === "GET") {
      const u = session(req),
        key = path.slice("/api/academy/documents/".length);
      const doc = get(
        "SELECT id,kind FROM academy_documents WHERE id=? AND student_id=?",
        key,
        u.id,
      );
      if (!doc) fail(404, "Document not found.");
      await renderPending(key);
      const bytes = get(
        "SELECT pdf FROM academy_documents WHERE id=? AND student_id=?",
        key,
        u.id,
      ).pdf;
      return {
        filename: "Net-Z-" + doc.kind + "-" + doc.id + ".pdf",
        base64: Buffer.from(bytes).toString("base64"),
      };
    }
    const u = admin(req);
    if (path === "/api/admin/academy-operations" && req.method === "GET")
      return { branches: workspace(u) };
    if (req.method !== "POST") fail(405, "Choose an available action.");
    const v = string(body.venue_id);
    if (!get("SELECT id FROM venues WHERE id=?", v))
      fail(404, "Branch not found.");
    switch (path) {
      case "/api/admin/academy-operations/student-contact": {
        requireAccess(access(u, v).student_edit);
        const m = student(string(body.member_id));
        requireAccess(m.venue_id === v);
        const nextName =
          typeof body.name === "string" && body.name.trim()
            ? string(body.name, 2, 60)
            : null;
        transaction(() => {
          if (nextName && nextName !== m.student) {
            run("UPDATE users SET name=? WHERE id=?", nextName, m.user_id);
            run(
              "UPDATE academy_documents SET payload=json_set(payload,'$.student',?),pdf=zeroblob(0) WHERE student_id=?",
              nextName,
              m.user_id,
            );
            audit(u.id, "academy.student.name.updated", m.member_id, {
              name: nextName,
            });
          }
          saveContact(m.member_id, body);
          audit(u.id, "academy.student.contact.updated", m.member_id);
        });
        await finishDocuments(m.user_id);
        return { ok: true };
      }
      case "/api/admin/academy-operations/branch-fee": {
        requireAccess(access(u, v).fees);
        const plan = oneOf(body.plan, ["Monthly programme", "Session package"]),
          amount = integer(body.amount, 0, 100000000),
          frequency = body.frequency ? oneOf(body.frequency, ["Monthly"]) : "Monthly",
          notes = String(body.notes ?? "").trim().slice(0, 240);
        transaction(() => {
          run(
            `INSERT INTO academy_branch_fees VALUES(?,?,?,?,?,?,?)
            ON CONFLICT(venue_id,plan) DO UPDATE SET amount=excluded.amount,frequency=excluded.frequency,notes=excluded.notes,actor=excluded.actor,updated=excluded.updated`,
            v,
            plan,
            amount,
            frequency,
            notes,
            u.id,
            now(),
          );
          for (const row of all(
            `SELECT m.id FROM academy_members m JOIN academy_batches b ON b.id=m.batch_id
            WHERE b.venue_id=? AND b.plan=? AND m.status='active'
            AND NOT EXISTS(SELECT 1 FROM academy_fee_structures fs WHERE fs.member_id=m.id AND fs.is_custom=1)`,
            v,
            plan,
          )) {
            notifyFeeStatus(student(row.id), "Monthly fee schedule updated");
          }
          audit(u.id, "academy.branch.fee.updated", v, { plan, amount });
        });
        return { ok: true };
      }
      case "/api/admin/academy-operations/fee-request": {
        requireAccess(access(u, v).fee_request);
        const m = student(string(body.member_id));
        requireAccess(m.venue_id === v && m.status === "active");
        const requestedAmount = integer(body.requested_amount, 0, 100000000),
          reason = string(body.reason, 4, 240);
        const key = id();
        transaction(() => {
          run(
            "INSERT INTO academy_fee_requests VALUES(?,?,?,?,?,?,?,NULL,?,NULL)",
            key,
            v,
            m.member_id,
            u.id,
            requestedAmount,
            reason,
            "requested",
            now(),
          );
          for (const adminUser of all(
            "SELECT DISTINCT user_id FROM grants WHERE role IN ('branch_manager','chief_coach') AND scope=?",
            v,
          ))
            notify(
              adminUser.user_id,
              "Custom fee exception requested",
              `${m.student} (${m.batch}) · ${reason}`,
            );
          audit(u.id, "academy.fee.requested", key, {
            venue: v,
            member: m.member_id,
            requestedAmount,
          });
        });
        return { id: key };
      }
      case "/api/admin/academy-operations/student-fee": {
        requireAccess(access(u, v).fees);
        const m = student(string(body.member_id));
        requireAccess(m.venue_id === v && m.status === "active");
        const requestId =
          typeof body.request_id === "string" && body.request_id.trim()
            ? string(body.request_id)
            : null;
        if (body.decision === "declined" && requestId) {
          transaction(() => {
            run(
              "UPDATE academy_fee_requests SET status='declined',decided_by=?,decided=? WHERE id=? AND venue_id=? AND status='requested'",
              u.id,
              now(),
              requestId,
              v,
            );
            audit(u.id, "academy.fee.request.declined", requestId, { venue: v });
          });
          return { ok: true };
        }
        if (body.mode === "fixed") {
          transaction(() => {
            run(
              "DELETE FROM academy_fee_structures WHERE member_id=?",
              m.member_id,
            );
            notifyFeeStatus(m, "Monthly fee set to branch rate");
            audit(u.id, "academy.student.fee.reverted", m.member_id, {
              venue: v,
            });
          });
          return { ok: true };
        }
        const planName = string(body.plan_name, 2, 80),
          amount = integer(body.amount, 0, 100000000),
          frequency = body.frequency ? oneOf(body.frequency, ["Monthly"]) : "Monthly",
          dueOn = body.due_on ? date(body.due_on) : "",
          status = oneOf(body.status, ["pending", "partial", "paid", "waived"]),
          notes = String(body.notes ?? "").trim().slice(0, 240);
        transaction(() => {
          run(
            `INSERT INTO academy_fee_structures VALUES(?,?,?,?,?,?,?,?,?,?)
            ON CONFLICT(member_id) DO UPDATE SET plan_name=excluded.plan_name,amount=excluded.amount,frequency=excluded.frequency,due_on=excluded.due_on,status=excluded.status,notes=excluded.notes,is_custom=1,actor=excluded.actor,updated=excluded.updated`,
            m.member_id,
            planName,
            amount,
            frequency,
            dueOn,
            status,
            notes,
            1,
            u.id,
            now(),
          );
          if (requestId) {
            run(
              "UPDATE academy_fee_requests SET status='approved',decided_by=?,decided=? WHERE id=? AND venue_id=? AND status='requested'",
              u.id,
              now(),
              requestId,
              v,
            );
          } else {
            run(
              "UPDATE academy_fee_requests SET status='approved',decided_by=?,decided=? WHERE member_id=? AND venue_id=? AND status='requested'",
              u.id,
              now(),
              m.member_id,
              v,
            );
          }
          notifyFeeStatus(m, "Custom monthly fee updated");
          audit(u.id, "academy.student.fee.updated", m.member_id, {
            amount,
            frequency,
            status,
            custom: true,
          });
        });
        return { ok: true };
      }
      case "/api/admin/academy-operations/fee-reminder": {
        requireAccess(access(u, v).fees);
        let sent = 0;
        transaction(() => {
          for (const row of all(
            "SELECT m.id FROM academy_members m JOIN academy_batches b ON b.id=m.batch_id WHERE b.venue_id=? AND m.status='active'",
            v,
          )) {
            const st = feeState(student(row.id));
            if (st && !st.paid) {
              notifyFeeStatus(student(row.id), "Monthly fee payment pending");
              sent++;
            }
          }
          audit(u.id, "academy.fee.reminders.sent", v, { sent });
        });
        return { sent };
      }
      case "/api/admin/academy-operations/batch-update": {
        requireAccess(access(u, v).batches_edit);
        const batchId = string(body.batch_id);
        const existing = get(
          "SELECT * FROM academy_batches WHERE id=? AND venue_id=?",
          batchId,
          v,
        );
        if (!existing) fail(404, "Batch not found in this branch.");
        const coachId = string(body.coach_id);
        if (!has(coachId, "coach", v))
          fail(400, "Choose a coach with access to this branch.");
        const enrolled =
          get(
            "SELECT count(*) n FROM academy_members WHERE batch_id=? AND status='active'",
            batchId,
          )?.n || 0;
        const capacity = integer(body.capacity, 1, 30);
        if (capacity < enrolled)
          fail(409, "Seat capacity cannot be less than enrolled students.");
        const name = string(body.name, 3, 80),
          level = oneOf(body.level, ["Beginner", "Intermediate", "Advanced"]),
          focus = string(body.focus, 5, 500),
          plan = oneOf(body.plan, ["Monthly programme", "Session package"]);
        transaction(() => {
          run(
            "UPDATE academy_batches SET coach_id=?,name=?,level=?,capacity=?,focus=?,plan=? WHERE id=? AND venue_id=?",
            coachId,
            name,
            level,
            capacity,
            focus,
            plan,
            batchId,
            v,
          );
          audit(u.id, "academy.batch.updated", batchId, { venue: v, name });
        });
        return { id: batchId };
      }
      case "/api/admin/academy-operations/coach-attendance": {
        requireAccess(access(u, v).coach_attendance);
        const classId = string(body.class_id);
        const cls = get(
          "SELECT c.id,b.coach_id,b.venue_id FROM academy_classes c JOIN academy_batches b ON b.id=c.batch_id WHERE c.id=? AND b.venue_id=?",
          classId,
          v,
        );
        if (!cls) fail(404, "Scheduled class not found in this branch.");
        const status = oneOf(body.status, [
          "present",
          "late",
          "absent",
          "substituted",
          "unmarked",
        ]);
        const subId =
          typeof body.substitute_coach_id === "string" &&
          body.substitute_coach_id.trim()
            ? string(body.substitute_coach_id)
            : null;
        if (subId && !has(subId, "coach", v))
          fail(400, "Choose a substitute coach assigned to this branch.");
        if (status === "substituted" && !subId)
          fail(400, "Choose a substitute coach for substituted sessions.");
        const note = String(body.note ?? "").trim().slice(0, 200);
        transaction(() => {
          run(
            `INSERT INTO academy_coach_attendance VALUES(?,?,?,?,?,?,?)
            ON CONFLICT(class_id) DO UPDATE SET coach_id=excluded.coach_id,status=excluded.status,substitute_coach_id=excluded.substitute_coach_id,note=excluded.note,actor=excluded.actor,updated=excluded.updated`,
            cls.id,
            cls.coach_id,
            status,
            status === "substituted" ? subId : null,
            note,
            u.id,
            now(),
          );
          audit(u.id, "academy.coach.attendance", cls.id, {
            venue: v,
            status,
            substitute_coach_id: status === "substituted" ? subId : null,
          });
        });
        return { ok: true };
      }
      case "/api/admin/academy-operations/match-result": {
        requireAccess(access(u, v).matches);
        const playerA = student(string(body.player_a_member_id)),
          playerB = student(string(body.player_b_member_id));
        requireAccess(
          playerA.venue_id === v &&
            playerB.venue_id === v &&
            playerA.status === "active" &&
            playerB.status === "active",
        );
        if (playerA.member_id === playerB.member_id)
          fail(400, "Choose two different students for a match result.");
        const scoreA = integer(body.score_a, 0, 100),
          scoreB = integer(body.score_b, 0, 100);
        if (scoreA === scoreB)
          fail(400, "Enter decisive scores with one match winner.");
        const matchDate = date(body.match_date);
        if (matchDate > day())
          fail(400, "Match date cannot be in the future.");
        const kind = body.kind
            ? oneOf(body.kind, ["Batch match", "Weekly test match", "Assessment match"])
            : "Batch match",
          notes = String(body.notes ?? "").trim().slice(0, 240);
        const batchA = get(
            "SELECT batch_id FROM academy_members WHERE id=?",
            playerA.member_id,
          )?.batch_id,
          batchB = get(
            "SELECT batch_id FROM academy_members WHERE id=?",
            playerB.member_id,
          )?.batch_id;
        const winner = scoreA > scoreB ? playerA.member_id : playerB.member_id;
        const matchId =
          typeof body.match_id === "string" && body.match_id.trim()
            ? string(body.match_id)
            : id();
        const existingMatch = get(
          "SELECT id FROM academy_match_results WHERE id=? AND venue_id=?",
          matchId,
          v,
        );
        transaction(() => {
          if (existingMatch) {
            run(
              `UPDATE academy_match_results SET batch_a_id=?,batch_b_id=?,player_a_member_id=?,player_b_member_id=?,score_a=?,score_b=?,winner_member_id=?,match_date=?,kind=?,notes=?,actor=? WHERE id=? AND venue_id=?`,
              batchA,
              batchB,
              playerA.member_id,
              playerB.member_id,
              scoreA,
              scoreB,
              winner,
              matchDate,
              kind,
              notes,
              u.id,
              matchId,
              v,
            );
            audit(u.id, "academy.match.updated", matchId, {
              venue: v,
              scoreA,
              scoreB,
            });
          } else {
            run(
              "INSERT INTO academy_match_results VALUES(?,?,?,?,?,?,?,?,?,?,?,?,?,?)",
              matchId,
              v,
              batchA,
              batchB,
              playerA.member_id,
              playerB.member_id,
              scoreA,
              scoreB,
              winner,
              matchDate,
              kind,
              notes,
              u.id,
              now(),
            );
            audit(u.id, "academy.match.recorded", matchId, {
              venue: v,
              scoreA,
              scoreB,
            });
          }
          const winnerName =
            winner === playerA.member_id ? playerA.name : playerB.name;
          const summary = `${playerA.name} ${scoreA}–${scoreB} ${playerB.name} (${kind} · ${matchDate}). Winner: ${winnerName}.`;
          notify(
            playerA.user_id,
            existingMatch
              ? "Batch match score corrected"
              : "Batch match score updated",
            summary,
          );
          notify(
            playerB.user_id,
            existingMatch
              ? "Batch match score corrected"
              : "Batch match score updated",
            summary,
          );
        });
        return { id: matchId };
      }
      case "/api/admin/academy-operations/announcement": {
        const a = access(u, v);
        requireAccess(a.chief || a.manager || a.schedule || a.batches_edit);
        const batchId =
          typeof body.batch_id === "string" && body.batch_id.trim()
            ? string(body.batch_id)
            : null;
        if (
          batchId &&
          !get(
            "SELECT id FROM academy_batches WHERE id=? AND venue_id=?",
            batchId,
            v,
          )
        )
          fail(404, "Batch not found in this branch.");
        const kind = oneOf(body.kind || "Academy reminder", [
          "Academy reminder",
          "Match & tournament alert",
          "Schedule notice",
        ]);
        const title = string(body.title, 3, 90);
        const message = string(body.message, 5, 500);
        const recipients = all(
          `SELECT DISTINCT m.user_id FROM academy_members m JOIN academy_batches b ON b.id=m.batch_id WHERE b.venue_id=? AND m.status='active'${batchId ? " AND m.batch_id=?" : ""}`,
          ...(batchId ? [v, batchId] : [v]),
        );
        const key = id();
        transaction(() => {
          run(
            "INSERT INTO academy_announcements VALUES(?,?,?,?,?,?,?,?)",
            key,
            v,
            batchId,
            kind,
            title,
            message,
            u.id,
            now(),
          );
          for (const r of recipients)
            notify(r.user_id, `${kind}: ${title}`, message);
          audit(u.id, "academy.announcement.sent", key, {
            venue: v,
            batch_id: batchId,
            kind,
            notified: recipients.length,
          });
        });
        return { id: key, notified: recipients.length };
      }
      case "/api/admin/academy-operations/team":
        return teamAccount(u, v, body);
      case "/api/admin/academy-operations/publish":
        return publish(u, v, body);
      case "/api/admin/academy-operations/admit": {
        const result = admit(u, v, body);
        const admittedStudent = student(result.id);
        notifyFeeStatus(admittedStudent, "Admission & monthly fee status");
        await finishDocuments(admittedStudent.user_id);
        return result;
      }
      case "/api/admin/academy-operations/issue": {
        const result = issue(u, v, body);
        await renderPending(result.id);
        return result;
      }
      case "/api/admin/academy-operations/leave": {
        requireAccess(access(u, v).leave);
        requireAccess(
          !!get(
            "SELECT l.id FROM academy_leave l JOIN academy_classes c ON c.id=l.class_id JOIN academy_batches b ON b.id=c.batch_id WHERE l.id=? AND b.venue_id=?",
            string(body.leave_id),
            v,
          ),
        );
        return academy.handle(
          req,
          "/api/academy/teaching/leave/" + body.leave_id,
          body,
        );
      }
      case "/api/admin/academy-operations/contact": {
        requireAccess(
          permission(u, v, "chief_coach") || coachPerm(u, v, "head_batches"),
        );
        const phone = string(body.phone, 7, 24);
        if (!/^\+?[\d ()-]{7,23}$/.test(phone))
          fail(400, "Enter a telephone number.");
        run(
          "INSERT INTO academy_contacts VALUES(?,?,?) ON CONFLICT(user_id,venue_id) DO UPDATE SET phone=excluded.phone",
          u.id,
          v,
          phone,
        );
        return { ok: true };
      }
      case "/api/admin/academy-operations/time": {
        requireAccess(
          permission(u, v, "admission_staff", "staff_time_request"),
        );
        const key = id(),
          hour = integer(body.hour, 6, 21),
          note = string(body.note, 2, 180);
        return transaction(() => {
          run(
            "INSERT INTO academy_time_requests VALUES(?,?,?,?,?,NULL,?)",
            key,
            v,
            u.id,
            hour,
            note,
            now(),
          );
          for (const c of all(
            "SELECT DISTINCT user_id FROM grants WHERE role IN ('chief_coach','head_batches') AND scope=?",
            v,
          ))
            notify(
              c.user_id,
              "Batch time requested",
              hour + ":00 IST · " + note,
            );
          audit(u.id, "academy.time.requested", key, { venue: v, hour });
          return { id: key };
        });
      }
      case "/api/admin/academy-operations/payment": {
        requireAccess(access(u, v).chief || access(u, v).fees);
        const m = student(string(body.member_id));
        requireAccess(m.venue_id === v && m.status === "active");
        const ref = string(body.reference, 2, 80),
          amount = integer(body.amount, 1, 100000000),
          paid = date(body.paid_on),
          method = oneOf(body.method, ["Cash", "UPI", "Bank transfer", "Card"]);
        if (paid > day()) fail(400, "Payment date cannot be in the future.");
        const result = transaction(() => {
          const previous = get(
            "SELECT * FROM academy_payments WHERE member_id=? AND reference=?",
            m.member_id,
            ref,
          );
          if (previous) {
            if (
              previous.amount !== amount ||
              previous.paid_on !== paid ||
              previous.method !== method
            )
              fail(409, "This reference already records a different payment.");
            paymentReceipt(u, m, previous.id);
            return { id: previous.id };
          }
          const key = id();
          run(
            "INSERT INTO academy_payments VALUES(?,?,?,?,?,?,?)",
            key,
            m.member_id,
            amount,
            method,
            ref,
            paid,
            u.id,
          );
          paymentReceipt(u, m, key);
          notifyFeeStatus(m, "Payment recorded");
          audit(u.id, "academy.payment.recorded", key, {
            member: m.member_id,
            amount,
          });
          return { id: key };
        });
        await finishDocuments(m.user_id);
        return result;
      }
      default:
        fail(404, "Academy action not found.");
    }
  }
  return {
    handle,
    workspace,
    docsFor,
    admissionDocuments,
    finishDocuments,
    staffDocument,
    staffPortrait,
  };
}
