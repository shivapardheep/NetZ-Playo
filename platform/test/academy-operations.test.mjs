import { test } from "node:test";
import assert from "node:assert/strict";
import { createPlatform } from "../server.mjs";
import { id, hash, tomorrow } from "../db.mjs";

test("branch handoff, scoped delegation, private coach remarks and chief-issued PDF downloads", async (t) => {
  const p = createPlatform({ database: ":memory:", credentials: null });
  await new Promise((r) => p.server.listen(0, "127.0.0.1", r));
  t.after(async () => {
    await new Promise((r) => p.server.close(r));
  });
  const origin = "http://127.0.0.1:" + p.server.address().port;
  const password = "Academy-fixture-password";
  const run = (q, ...args) => p.db.prepare(q).run(...args);
  async function call(path, who = {}, body, method = body ? "POST" : "GET") {
    const res = await fetch(origin + "/api" + path, {
      method,
      headers: { Origin: origin, "Content-Type": "application/json", ...who },
      body: body ? JSON.stringify(body) : undefined,
    });
    return {
      code: res.status,
      data: await res.json(),
      cookie: res.headers.get("set-cookie")?.split(";")[0],
    };
  }
  async function login(email, web = true) {
    const r = await call(
      web ? "/admin/login" : "/auth/login",
      {},
      { email, password },
    );
    assert.equal(r.code, 200, JSON.stringify(r.data));
    return web
      ? { Cookie: r.cookie }
      : { Authorization: "Bearer " + r.data.token };
  }
  for (const [uid, role] of [
    ["venue", "branch_manager"],
    ["academy", "chief_coach"],
  ]) {
    run("UPDATE users SET password=? WHERE id=?", hash(password), uid);
    run("INSERT INTO grants VALUES(?,?,?,?)", id(), uid, role, "b1");
  }
  const chief = await login("academy@netz.local"),
    manager = await login("venue@netz.local");
  const ops = "/admin/academy-operations";
  const post = (who, op, b) =>
    call(ops + "/" + op, who, { venue_id: "b1", ...b });
  const ok = async (task) => {
    const r = await task;
    assert.equal(r.code, 200, JSON.stringify(r.data));
    return r.data;
  };
  const denied = async (task, code = 403) =>
    assert.equal((await task).code, code);
  const account = (role, privileges) => ({
    role,
    privileges,
    name: role.replaceAll("_", " "),
    email: role + "@test.local",
    password,
  });
  const staffForm = account("admission_staff", [
    "staff_admit",
    "staff_time_request",
  ]);
  const staffId = (await ok(post(manager, "team", staffForm))).id;
  const staff = await login(staffForm.email);
  await denied(post(manager, "team", account("head_coach", [])));
  await denied(post(manager, "team", { ...staffForm, venue_id: "b2" }));
  await denied(post(staff, "team", account("coach", [])));
  const coachIds = {};
  for (const role of [
    "assistant_coach",
    "senior_coach",
    "coach",
    "head_coach",
  ]) {
    coachIds[role] = (
      await ok(
        post(
          chief,
          "team",
          account(
            role,
            role === "head_coach" ? ["head_students", "head_schedule"] : [],
          ),
        ),
      )
    ).id;
  }
  const head = await login("head_coach@test.local");
  const batchForm = {
    name: "Evening foundations",
    hour: 19,
    court: 1,
    date: tomorrow(3),
    capacity: 1,
    coach_id: coachIds.assistant_coach,
    level: "Beginner",
    focus: "Grip and recovery",
    plan: "Monthly programme",
  };
  const list = async (actor) => (await ok(call(ops, actor))).branches[0];
  assert.equal((await list(staff)).batches.length, 0);
  await denied(
    post(staff, "admit", {
      batch_id: "foundation",
      email: "player@test.local",
    }),
    409,
  );
  const request = (
    await ok(
      post(staff, "time", {
        hour: 19,
        note: "Adult learner seeks evening classes",
      }),
    )
  ).id;
  await ok(post(chief, "contact", { phone: "+91 00000 00000" }));
  assert.equal((await list(staff)).contacts[0].phone, "+91 00000 00000");
  await denied(post(staff, "publish", batchForm));
  await denied(post(head, "publish", batchForm));
  const batch = (
    await ok(post(chief, "publish", { ...batchForm, request_id: request }))
  ).id;
  const before = await list(staff);
  assert.equal(before.requests[0].batch_id, batch);
  assert.equal(before.batches[0].seats, 1);
  await denied(
    post(chief, "publish", { ...batchForm, name: "Conflicting batch" }),
    409,
  );
  assert.equal(
    p.db
      .prepare(
        "SELECT count(*) n FROM academy_batches WHERE name='Conflicting batch'",
      )
      .get().n,
    0,
  );
  const newStudent = {
    batch_id: batch,
    new_student: true,
    name: "Demo Student",
    phone: "+91 90000 11111",
    school_name: "Academy Test School",
    emergency_name: "Demo Contact",
    emergency_phone: "+91 90000 22222",
    email: "student@test.local",
    adult: true,
    password,
  };
  const m = (await ok(post(staff, "admit", newStudent))).id;
  await denied(
    post(staff, "admit", {
      ...newStudent,
      name: "No seat",
      email: "noseat@test.local",
    }),
    409,
  );
  assert.equal(
    p.db.prepare("SELECT id FROM users WHERE email='noseat@test.local'").get(),
    undefined,
  );
  assert.equal((await list(staff)).batches[0].seats, 0);
  const student = await login(newStudent.email, false),
    assistant = await login("assistant_coach@test.local", false);
  const reports = async () => (await ok(call("/account", student))).academy;
  const admittedDocs = (await reports()).documents;
  assert.deepEqual(admittedDocs.map((d) => d.kind).sort(), [
    "admission",
    "certificate",
    "identity",
  ]);
  assert.ok(
    admittedDocs.every(
      (d) =>
        p.db
          .prepare("SELECT length(pdf) n FROM academy_documents WHERE id=?")
          .get(d.id).n > 0,
    ),
  );
  const learner = (await list(head)).students[0];
  assert.equal(learner.contact.emergency_name, "Demo Contact");
  assert.match(learner.student_number, /^NETZ[0-9]{4,}$/);
  assert.ok(
    admittedDocs.every((d) => d.student_number === learner.student_number),
  );
  assert.equal(learner.contact.school_name, "Academy Test School");
  const readId = async () =>
    (
      await ok(
        call(
          "/academy/documents/" +
            admittedDocs.find((d) => d.kind === "identity").id,
          student,
        ),
      )
    ).base64;
  const initialID = await readId();
  assert.ok(learner.coach && learner.next_class);
  await denied(
    post(head, "student-contact", { member_id: m, phone: "11111111" }),
  );
  await ok(
    post(chief, "student-contact", {
      member_id: m,
      phone: "+91 90000 33333",
      school_name: "Updated School",
    }),
  );
  assert.equal((await list(head)).students[0].contact.phone, "+91 90000 33333");
  assert.notEqual(await readId(), initialID);
  assert.equal(
    (await reports()).documents[0].student_number,
    learner.student_number,
  );
  assert.equal((await reports()).documents[0].school_name, "Updated School");
  assert.equal(
    (await list(head)).students[0].contact.emergency_phone,
    "+91 90000 22222",
  );
  assert.equal((await list(head)).students.length, 1);
  await ok(
    post(chief, "team", {
      user_id: coachIds.head_coach,
      role: "head_coach",
      privileges: [],
    }),
  );
  assert.equal((await list(head)).students.length, 0);
  await denied(
    call("/admin/academy/classes", head, {
      batch_id: batch,
      topic: "Additional practice",
      hour: 8,
      court: 1,
      date: tomorrow(6),
    }),
  );
  for (const role of ["assistant_coach", "senior_coach", "coach"]) {
    const actor =
      role === "assistant_coach"
        ? assistant
        : await login(role + "@test.local", false);
    await denied(
      call("/competition/teaching/events", actor, {
        venue_id: "b1",
        kind: "trial",
        discipline: "singles",
      }),
    );
    await denied(post(actor, "publish", batchForm));
  }
  // Assigned assistant coach can send remarks with multi-photo evidence, while remaining attendance-only for leave/admin.
  const tinyPng =
    "data:image/png;base64," +
    "iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAYAAAAfFcSJAAAADUlEQVR42mP8z8BQDwAEhQGAhKmMIQAAAABJRU5ErkJggg==";
  await ok(
    call("/academy/teaching/assessments", assistant, {
      member_id: m,
      skill: "Coach remark",
      note: "Keep a relaxed grip during service.",
      photos: [tinyPng, tinyPng],
    }),
  );
  const studentReport = (await reports()).assessments[0];
  assert.equal(studentReport.rating, null);
  assert.equal(studentReport.photos.length, 2);
  const session = (await reports()).classes[0];
  const leave = (
    await ok(
      call("/academy/classes/" + session.id + "/leave", student, {
        reason: "Family commitment",
      }),
    )
  ).id;
  await denied(
    call("/academy/teaching/leave/" + leave, assistant, { status: "approved" }),
  );
  await ok(post(chief, "leave", { leave_id: leave, status: "declined" }));
  const istNow = new Date(Date.now() + 19800000);
  run(
    "UPDATE academy_classes SET date=?,hour=? WHERE id=?",
    istNow.toISOString().slice(0, 10),
    istNow.getUTCHours(),
    session.id,
  );
  await ok(
    call("/academy/teaching/classes/" + session.id + "/attendance", assistant, {
      version: 1,
      entries: [{ member_id: m, status: "present" }],
    }),
  );
  // After batch timing ends, assistant coach cannot edit attendance (must contact Head/Chief Coach).
  run("UPDATE academy_classes SET date='2020-01-01',hour=10 WHERE id=?", session.id);
  await denied(
    call("/academy/teaching/classes/" + session.id + "/attendance", assistant, {
      version: 2,
      entries: [{ member_id: m, status: "late" }],
    }),
    409,
  );
  assert.equal((await reports()).classes[0].attendance, "present");
  await denied(
    post(staff, "issue", { member_id: m, kind: "identity", request_key: id() }),
  );
  const pay = (
    await ok(
      post(chief, "payment", {
        member_id: m,
        amount: 250000,
        paid_on: tomorrow(-1),
        reference: "PR-001",
        method: "Cash",
      }),
    )
  ).id;
  assert.equal((await reports()).documents.length, 4);
  for (const kind of ["admission", "identity", "payment", "certificate"]) {
    const payload = {
      member_id: m,
      kind,
      title: "Doubles progress",
      message: "Awarded for strong teamwork.",
      payment_id: pay,
      request_key: id(),
    };
    const doc = (await ok(post(chief, "issue", payload))).id;
    assert.equal((await ok(post(chief, "issue", payload))).id, doc);
    const file = await ok(call("/academy/documents/" + doc, student));
    assert.ok(
      Buffer.from(file.base64, "base64")
        .subarray(0, 5)
        .equals(Buffer.from("%PDF-")),
    );
    await denied(call("/academy/documents/" + doc, assistant), 404);
    await denied(call("/academy/documents/" + doc), 401);
  }
  assert.equal((await reports()).documents.length, 5);
  const identity = admittedDocs.find((d) => d.kind === "identity");
  const oldPDF = (await ok(call("/academy/documents/" + identity.id, student)))
    .base64;
  const photo =
    "data:image/png;base64," +
    (await import("node:fs"))
      .readFileSync(new URL("../document-assets/avatar-2.png", import.meta.url))
      .toString("base64");
  await ok(
    call(
      "/me",
      student,
      { name: "Demo Student", avatar: null, photo },
      "PATCH",
    ),
  );
  const after = (await ok(call("/academy/documents/" + identity.id, student)))
    .base64;
  assert.notEqual(oldPDF, after);
  assert.equal((await reports()).documents.length, 5);
  await ok(
    post(manager, "team", {
      user_id: staffId,
      role: "admission_staff",
      privileges: ["staff_time_request"],
    }),
  );
  await denied(
    post(staff, "admit", { batch_id: batch, email: newStudent.email }),
  );
  assert.equal((await list(staff)).access.admit, false);
  const headMobile = await login("head_coach@test.local", false);
  const docPath = "/academy/teaching/documents";
  const listed = (await ok(call(docPath, headMobile))).documents;
  assert.equal(listed.length, 5);
  assert.equal((await list(head)).issued.length, 5);
  const pdf = (doc, actor) =>
    fetch(origin + "/api" + ops + "/documents/" + doc, { headers: actor });
  for (const item of listed) {
    const file = await pdf(item.id, head);
    assert.equal(file.status, 200);
    assert.equal(file.headers.get("content-type"), "application/pdf");
    const data = Buffer.from(await file.arrayBuffer());
    assert.equal(data.subarray(0, 5).toString(), "%PDF-");
    assert.deepEqual(
      data,
      Buffer.from(
        (await ok(call(docPath + "/" + item.id, headMobile))).base64,
        "base64",
      ),
    );
  }
  const key = listed[0].id;
  assert.equal((await pdf(key, staff)).status, 404);
  assert.equal((await pdf(key, headMobile)).status, 403);
  await denied(call(docPath, assistant));
  await denied(call(docPath + "/" + key, student), 404);
  await denied(post(head, "payment", { member_id: m }));
  await denied(post(head, "issue", { member_id: m, kind: "certificate" }));
  run(
    "UPDATE grants SET scope='b2' WHERE user_id=? AND role='head_coach'",
    coachIds.head_coach,
  );
  assert.equal((await ok(call(docPath, headMobile))).documents.length, 0);
  assert.equal((await pdf(key, head)).status, 404);
  await denied(call(docPath + "/" + key, headMobile), 404);
  run(
    "DELETE FROM grants WHERE user_id=? AND role='head_coach'",
    coachIds.head_coach,
  );
  await denied(call(docPath, headMobile));
  assert.equal((await pdf(key, head)).status, 403);
});

test("stage 1 rules: single chief per branch, strict branch isolation, batch update, student rename, fees, coach attendance and batch match rankings", async (t) => {
  const p = createPlatform({ database: ":memory:", credentials: null });
  await new Promise((r) => p.server.listen(0, "127.0.0.1", r));
  t.after(async () => {
    await new Promise((r) => p.server.close(r));
  });
  const origin = "http://127.0.0.1:" + p.server.address().port;
  const password = "Academy-fixture-password";
  const run = (q, ...args) => p.db.prepare(q).run(...args);
  async function call(path, who = {}, body, method = body ? "POST" : "GET") {
    const res = await fetch(origin + "/api" + path, {
      method,
      headers: { Origin: origin, "Content-Type": "application/json", ...who },
      body: body ? JSON.stringify(body) : undefined,
    });
    return {
      code: res.status,
      data: await res.json(),
      cookie: res.headers.get("set-cookie")?.split(";")[0],
    };
  }
  async function login(email, web = true) {
    const r = await call(
      web ? "/admin/login" : "/auth/login",
      {},
      { email, password },
    );
    assert.equal(r.code, 200, JSON.stringify(r.data));
    return web
      ? { Cookie: r.cookie }
      : { Authorization: "Bearer " + r.data.token };
  }
  const ok = async (task) => {
    const r = await task;
    assert.equal(r.code, 200, JSON.stringify(r.data));
    return r.data;
  };
  const denied = async (task, code = 403) =>
    assert.equal((await task).code, code);

  run("UPDATE users SET password=? WHERE id IN ('owner','academy','venue','coach')", hash(password));
  run("INSERT INTO grants VALUES(?,?,?,?)", id(), "academy", "chief_coach", "b1");
  run("INSERT INTO grants VALUES(?,?,?,?)", id(), "venue", "branch_manager", "b1");
  const superAdmin = await login("owner@netz.local"),
    chief = await login("academy@netz.local"),
    manager = await login("venue@netz.local");

  // 1. Only one Chief Coach allowed per branch; admin controls cross-branch grants.
  await denied(
    call("/admin/grants", superAdmin, {
      user_id: "coach",
      role: "chief_coach",
      scope: "b1",
    }),
    409,
  );
  await ok(
    call("/admin/grants", superAdmin, {
      user_id: "coach",
      role: "chief_coach",
      scope: "b2",
    }),
  );

  // 2. Strict branch isolation: b1 Chief Coach sees only b1, cannot post to b2.
  const ops = "/admin/academy-operations";
  const chiefBranches = (await ok(call(ops, chief))).branches;
  assert.deepEqual(
    chiefBranches.map((b) => b.id),
    ["b1"],
  );
  const headId = (
    await ok(
      call(ops + "/team", chief, {
        venue_id: "b1",
        role: "head_coach",
        name: "Branch Head Coach",
        email: "head.b1@test.local",
        password,
        privileges: [
          "head_batches",
          "head_students",
          "head_schedule",
          "head_matches",
          "head_coach_attendance",
        ],
      }),
    )
  ).id;
  await denied(
    call(ops + "/team", chief, {
      venue_id: "b1",
      role: "senior_coach",
      name: "Senior Coach B1",
      email: "senior.b1@test.local",
      password,
      privileges: ["head_matches"],
    }),
    400,
  );
  const seniorId = (
    await ok(
      call(ops + "/team", chief, {
        venue_id: "b1",
        role: "senior_coach",
        name: "Senior Coach B1",
        email: "senior.b1@test.local",
        password,
        privileges: [],
      }),
    )
  ).id;
  const staffId = (
    await ok(
      call(ops + "/team", manager, {
        venue_id: "b1",
        role: "admission_staff",
        name: "Desk Staff B1",
        email: "staff.b1@test.local",
        password,
        privileges: ["staff_admit", "staff_time_request"],
      }),
    )
  ).id;
  assert.ok(seniorId && staffId);
  const head = await login("head.b1@test.local"),
    staff = await login("staff.b1@test.local");
  await denied(
    call("/admin/login", {}, { email: "senior.b1@test.local", password }),
  );
  assert.deepEqual(
    (await ok(call(ops, head))).branches.map((b) => b.id),
    ["b1"],
  );
  await denied(
    call("/admin/grants", chief, {
      user_id: headId,
      role: "head_coach",
      scope: "b2",
    }),
  );
  await denied(
    call(ops + "/batch-update", head, {
      venue_id: "b2",
      batch_id: "foundation",
      coach_id: headId,
      name: "Cross Branch",
      level: "Beginner",
      capacity: 6,
      focus: "Footwork",
      plan: "Monthly programme",
    }),
  );

  // Admin gives Head Coach access to b2 as well -> Head Coach now sees both branches.
  await ok(
    call("/admin/grants", superAdmin, {
      user_id: headId,
      role: "head_coach",
      scope: "b2",
    }),
  );
  assert.deepEqual(
    (await ok(call(ops, head))).branches.map((b) => b.id).sort(),
    ["b1", "b2"],
  );

  // 3. Head Coach updates batches and publishes requested batch timing; staff admits only existing batch seats.
  const reqId = (
    await ok(
      call(ops + "/time", staff, {
        venue_id: "b1",
        hour: 13,
        note: "1-2 PM school batch request",
      }),
    )
  ).id;
  const batchA = (
    await ok(
      call(ops + "/publish", head, {
        venue_id: "b1",
        request_id: reqId,
        name: "Batch Alpha",
        coach_id: seniorId,
        level: "Beginner",
        capacity: 1,
        focus: "Footwork and clears",
        plan: "Monthly programme",
        date: tomorrow(2),
        hour: 13,
        court: 1,
      }),
    )
  ).id;
  const batchB = (
    await ok(
      call(ops + "/publish", head, {
        venue_id: "b1",
        name: "Batch Bravo",
        coach_id: headId,
        level: "Intermediate",
        capacity: 4,
        focus: "Net play and smashes",
        plan: "Monthly programme",
        date: tomorrow(2),
        hour: 15,
        court: 2,
      }),
    )
  ).id;
  await ok(
    call(ops + "/batch-update", head, {
      venue_id: "b1",
      batch_id: batchA,
      coach_id: seniorId,
      name: "Batch Alpha Prime",
      level: "Intermediate",
      capacity: 4,
      focus: "Updated footwork & tactical rallies",
      plan: "Session package",
    }),
  );

  const s1Id = (
    await ok(
      call(ops + "/admit", staff, {
        venue_id: "b1",
        batch_id: batchA,
        new_student: true,
        name: "Rohan Oldname",
        email: "rohan@test.local",
        password,
        adult: true,
      }),
    )
  ).id;
  const s2Id = (
    await ok(
      call(ops + "/admit", staff, {
        venue_id: "b1",
        batch_id: batchB,
        new_student: true,
        name: "Ananya Rao",
        email: "ananya@test.local",
        password,
        adult: true,
      }),
    )
  ).id;

  // 4. Chief Coach edits student name & fee structure; documents re-render with updated student name.
  await ok(
    call(ops + "/student-contact", chief, {
      venue_id: "b1",
      member_id: s1Id,
      name: "Rohan Sharma",
      school_name: "National Public School",
    }),
  );
  await denied(
    call(ops + "/student-fee", chief, {
      venue_id: "b1",
      member_id: s1Id,
      plan_name: "Quarterly Plan",
      amount: 450000,
      frequency: "Quarterly",
      status: "pending",
    }),
    400,
  );
  await ok(
    call(ops + "/student-fee", chief, {
      venue_id: "b1",
      member_id: s1Id,
      plan_name: "Monthly Coaching Plan",
      amount: 450000,
      frequency: "Monthly",
      due_on: tomorrow(10),
      status: "pending",
      notes: "Includes court lights",
    }),
  );
  const s1Row = (await ok(call(ops, chief))).branches[0].students.find(
    (x) => x.member_id === s1Id,
  );
  assert.equal(s1Row.student, "Rohan Sharma");
  assert.equal(s1Row.fee_structure.amount, 450000);
  assert.equal(s1Row.fee_structure.frequency, "Monthly");

  // 5. Branch academic calendar & Coach / Teacher attendance.
  const b1State = (await ok(call(ops, head))).branches.find((b) => b.id === "b1");
  const classRow = b1State.calendar.find((c) => c.batch_id === batchA);
  assert.ok(classRow);
  await ok(
    call(ops + "/coach-attendance", head, {
      venue_id: "b1",
      class_id: classRow.id,
      status: "substituted",
      substitute_coach_id: headId,
      note: "Senior coach on court inspection",
    }),
  );
  const updatedClass = (await ok(call(ops, chief))).branches.find((b) => b.id === "b1").calendar.find(
    (c) => c.id === classRow.id,
  );
  assert.equal(updatedClass.coach_status, "substituted");
  assert.equal(updatedClass.substitute_coach, "Branch Head Coach");

  // 6. Post-match batch vs batch scores & student rankings (branch workspace + student profile).
  const todayStr = new Date(Date.now() + 19800000).toISOString().slice(0, 10);
  await ok(
    call(ops + "/match-result", head, {
      venue_id: "b1",
      player_a_member_id: s1Id,
      player_b_member_id: s2Id,
      score_a: 21,
      score_b: 14,
      match_date: todayStr,
      kind: "Weekly test match",
      notes: "Friday batch vs batch evaluation",
    }),
  );
  const ranked = (await ok(call(ops, head))).branches.find((b) => b.id === "b1").rankings;
  assert.equal(ranked[0].member_id, s1Id);
  assert.equal(ranked[0].rank, 1);
  assert.equal(ranked[0].wins, 1);
  assert.equal(ranked[1].member_id, s2Id);
  assert.equal(ranked[1].rank, 2);

  const studentAuth = await login("rohan@test.local", false);
  const account = await ok(call("/account", studentAuth));
  assert.equal(account.academy.match_results.length, 1);
  assert.equal(account.academy.rankings[0].member_id, s1Id);
  assert.ok(
    account.notifications.some((n) => n.title.includes("Batch match score updated")),
  );

  // 6b. Branch academy announcement / reminder notifies enrolled students and appears on /account.
  const announced = await ok(
    call(ops + "/announcement", chief, {
      venue_id: "b1",
      kind: "Match & tournament alert",
      title: "Friday ladder ties at 5 PM",
      message: "Report 15 minutes early in tournament kit for ladder singles.",
    }),
  );
  assert.ok(announced.notified >= 2);
  const afterAnnouncement = await ok(call("/account", studentAuth));
  assert.equal(afterAnnouncement.academy.announcements.length, 1);
  assert.ok(
    afterAnnouncement.notifications.some((n) =>
      n.title.includes("Match & tournament alert"),
    ),
  );

  // 7. Senior coach mobile login cannot record match results; remarks allowed on own batch learner (s1Id) but denied on another coach's learner (s2Id).
  const seniorMobile = await login("senior.b1@test.local", false);
  await denied(
    call("/academy/teaching/match-result", seniorMobile, {
      player_a_member_id: s1Id,
      player_b_member_id: s2Id,
      score_a: 18,
      score_b: 21,
      match_date: todayStr,
      kind: "Batch match",
    }),
  );
  await ok(
    call("/academy/teaching/assessments", seniorMobile, {
      member_id: s1Id,
      skill: "Coach remark",
      note: "Crisp net drops in own batch.",
    }),
  );
  await denied(
    call("/academy/teaching/assessments", seniorMobile, {
      member_id: s2Id,
      skill: "Coach remark",
      note: "Attempt remark on another coach's batch",
    }),
  );
  const seniorStudio = await ok(call("/academy/teaching", seniorMobile));
  assert.equal(seniorStudio.rankings.length, 0);
  assert.deepEqual(
    seniorStudio.batches.map((b) => b.id),
    [batchA],
  );
  assert.ok(!seniorStudio.batches.some((b) => b.id === batchB));

  const coachMobile = await login("head.b1@test.local", false);
  await ok(
    call("/academy/teaching/match-result", coachMobile, {
      player_a_member_id: s1Id,
      player_b_member_id: s2Id,
      score_a: 18,
      score_b: 21,
      match_date: todayStr,
      kind: "Batch match",
      notes: "Return leg batch match",
    }),
  );
  const studioData = await ok(call("/academy/teaching", coachMobile));
  assert.equal(studioData.match_results.length, 2);
  assert.equal(studioData.rankings[0].member_id, s1Id); // 21+18=39 vs 14+21=35 (+4 diff vs -4)

  // 8. Fixed branch fee by default; staff asks branch admin, who can grant an exception override and revert to fixed.
  await ok(
    call(ops + "/branch-fee", manager, {
      venue_id: "b1",
      plan: "Monthly programme",
      amount: 350000,
      frequency: "Monthly",
      notes: "Standard Rajajinagar tuition",
    }),
  );
  const s2Default = (await ok(call(ops, chief))).branches[0].students.find(
    (x) => x.member_id === s2Id,
  );
  assert.equal(s2Default.fee_structure.amount, 350000);
  assert.equal(s2Default.fee_structure.is_custom, false);

  const feeReqId = (
    await ok(
      call(ops + "/fee-request", staff, {
        venue_id: "b1",
        member_id: s2Id,
        requested_amount: 250000,
        reason: "Sibling concession",
      }),
    )
  ).id;
  await denied(
    call(ops + "/student-fee", staff, {
      venue_id: "b1",
      member_id: s2Id,
      plan_name: "Staff attempt",
      amount: 250000,
      frequency: "Monthly",
      status: "pending",
    }),
  );
  await ok(
    call(ops + "/student-fee", manager, {
      venue_id: "b1",
      member_id: s2Id,
      request_id: feeReqId,
      mode: "custom",
      plan_name: "Sibling concession override",
      amount: 250000,
      frequency: "Monthly",
      status: "pending",
      notes: "Approved by branch admin",
    }),
  );
  const s2Custom = (await ok(call(ops, chief))).branches[0].students.find(
    (x) => x.member_id === s2Id,
  );
  assert.equal(s2Custom.fee_structure.amount, 250000);
  assert.equal(s2Custom.fee_structure.is_custom, true);

  await ok(
    call(ops + "/student-fee", manager, {
      venue_id: "b1",
      member_id: s2Id,
      mode: "fixed",
    }),
  );
  const s2Reverted = (await ok(call(ops, chief))).branches[0].students.find(
    (x) => x.member_id === s2Id,
  );
  assert.equal(s2Reverted.fee_structure.amount, 350000);
  assert.equal(s2Reverted.fee_structure.is_custom, false);

  // 9. Automated unpaid fee reminder & student fee-status notifications (Unpaid -> Paid).
  const reminderRes = await ok(call(ops + "/fee-reminder", manager, { venue_id: "b1" }));
  assert.ok(reminderRes.sent >= 1);
  const s2Auth = await login("ananya@test.local", false);
  const s2BeforePay = await ok(call("/account", s2Auth));
  assert.equal(s2BeforePay.academy.fees[0].paid, false);
  assert.equal(s2BeforePay.academy.fees[0].balance, 350000);
  assert.ok(
    s2BeforePay.notifications.some((n) => /Unpaid/i.test(n.body)),
  );
  await ok(
    call(ops + "/payment", chief, {
      venue_id: "b1",
      member_id: s2Id,
      amount: 350000,
      paid_on: todayStr,
      reference: "FEE-3500",
      method: "UPI",
    }),
  );
  const s2AfterPay = await ok(call("/account", s2Auth));
  assert.equal(s2AfterPay.academy.fees[0].paid, true);
  assert.equal(s2AfterPay.academy.fees[0].balance, 0);
  assert.ok(
    s2AfterPay.notifications.some((n) => n.title === "Payment recorded" && /Paid/.test(n.body)),
  );

  // 10. 3-tier Admin hierarchy: super_admin creates academy_admin + venue_admin; academy_admin creates branch & hands over to Branch Owner.
  await ok(
    call("/admin/accounts", superAdmin, {
      name: "Academy Head Lead",
      email: "acad.lead@test.local",
      password,
      role: "academy_admin",
    }),
  );
  await ok(
    call("/admin/accounts", superAdmin, {
      name: "Venue Head Lead",
      email: "venue.lead@test.local",
      password,
      role: "venue_admin",
    }),
  );
  const acadLead = await login("acad.lead@test.local"),
    venueLead = await login("venue.lead@test.local");

  // Domain isolation: academy_admin cannot hand off venue or commerce roles; venue_admin cannot hand off academy roles.
  await denied(
    call("/admin/branch-handoff", acadLead, {
      venue_id: "b1",
      role: "venue",
      name: "Nope",
      email: "nope.v@test.local",
      password,
    }),
  );
  await denied(
    call("/admin/branch-handoff", venueLead, {
      venue_id: "b1",
      role: "branch_manager",
      name: "Nope",
      email: "nope.a@test.local",
      password,
    }),
  );

  // academy_admin creates "Net Z Rajajinagar West" branch and hands it over to a new Branch Owner.
  const newBranch = await ok(
    call("/admin/branches", acadLead, {
      name: "Net Z Rajajinagar West",
      area: "Rajajinagar",
      courts: 6,
      price_rupees: 600,
      owner_name: "Rajajinagar Owner",
      owner_email: "raja.owner@test.local",
      owner_password: password,
    }),
  );
  const rajaOwner = await login("raja.owner@test.local");
  const ownerBranches = (await ok(call(ops, rajaOwner))).branches;
  assert.deepEqual(
    ownerBranches.map((b) => b.id),
    [newBranch.id],
  );
  // Branch Owner appoints Rajajinagar West's Chief Coach (duplicate fails 409) and sets Fixed Monthly Tuition.
  await ok(
    call(ops + "/team", rajaOwner, {
      venue_id: newBranch.id,
      role: "chief_coach",
      name: "Raja Chief Coach",
      email: "raja.chief@test.local",
      password,
      privileges: [],
    }),
  );
  await denied(
    call(ops + "/team", rajaOwner, {
      venue_id: newBranch.id,
      role: "chief_coach",
      name: "Second Chief",
      email: "raja.chief2@test.local",
      password,
      privileges: [],
    }),
    409,
  );
  await ok(
    call(ops + "/branch-fee", rajaOwner, {
      venue_id: newBranch.id,
      plan: "Monthly programme",
      amount: 400000,
      frequency: "Monthly",
      notes: "Rajajinagar West fixed fee",
    }),
  );
  // Branch Owner has full branch access on Rajajinagar West, zero access to b1.
  await denied(
    call(ops + "/branch-fee", rajaOwner, {
      venue_id: "b1",
      plan: "Monthly programme",
      amount: 400000,
      frequency: "Monthly",
    }),
  );
  const superOverview = await ok(call("/admin/overview", superAdmin));
  assert.ok(superOverview.audit.some((a) => a.actor_name && a.action === "branch.created"));
});
