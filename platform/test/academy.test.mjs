import { test } from "node:test";
import assert from "node:assert/strict";
import { createPlatform } from "../server.mjs";
import { hash, tomorrow } from "../db.mjs";

async function fixture(t) {
  const p = createPlatform({ database: ":memory:", credentials: null });
  await new Promise((r) => p.server.listen(0, "127.0.0.1", r));
  t.after(() => new Promise((r) => p.server.close(r)));
  const base = `http://127.0.0.1:${p.server.address().port}`;
  const call = async (path, actor, body) => {
    const r = await fetch(`${base}/api${path}`, {
      method: body ? "POST" : "GET",
      headers: {
        Origin: base,
        "Content-Type": "application/json",
        ...(actor?.token
          ? { Authorization: `Bearer ${actor.token}` }
          : { Cookie: actor?.cookie || "" }),
      },
      body: body ? JSON.stringify(body) : undefined,
    });
    return {
      status: r.status,
      data: await r.json(),
      cookie: r.headers.get("set-cookie")?.split(";")[0],
    };
  };
  const login = async (slug, admin = false) => {
    p.db
      .prepare("UPDATE users SET password=? WHERE id=?")
      .run(hash("Academy-test-password"), slug);
    const r = await call(admin ? "/admin/login" : "/auth/login", null, {
      email: `${slug}@netz.local`,
      password: "Academy-test-password",
    });
    assert.equal(r.status, 200);
    return admin ? { cookie: r.cookie } : r.data;
  };
  for(const [uid,role] of [["academy","chief_coach"],["academy","admission_staff"],["academy","staff_admit"],["coach","head_coach"],["coach","head_leave"]]) p.db.prepare("INSERT INTO grants VALUES(?,?,?,?)").run("test-"+role,uid,role,"b1");
  const manager = await login("academy", true),
    coach = await login("coach"),
    owner = await login("owner", true);
  const register = async (name) =>
    (
      await call("/auth/register", null, {
        name,
        email: `${name}@academy.test`,
        password: "Academy-test-password",
        accepted: true,
        adult: true,
      })
    ).data;
  const alice = await register("Alice"),
    bob = await register("Bobby");
  const request = async (user, batch = "foundation") =>
    call(`/academy/batches/${batch}/request`, user, {});
  const approve = async (m) => {
    const batch = m.data.batch_id;
    if (!p.db.prepare("SELECT batch_id FROM academy_publications WHERE batch_id=?").get(batch)) {
      const existing=p.db.prepare("SELECT hour FROM academy_classes WHERE batch_id=? AND status='scheduled'").get(batch);
      const hour=existing?.hour ?? (batch==="foundation"?17:18);
      if(!existing) {
        const result=await schedule({batch_id:batch,date:tomorrow(7),hour,court:batch==="foundation"?1:2});
        assert.equal(result.status,200);
      }
      p.db.prepare("INSERT INTO academy_publications VALUES(?,?,?,?)").run(batch,"academy",hour,new Date().toISOString());
    }
    return call(`/admin/academy/members/${m.data.id}/decision`, manager, {
      status: "active",
    });
  };
  const schedule = async (extra = {}) =>
    call("/admin/academy/classes", manager, {
      batch_id: "foundation",
      date: tomorrow(2),
      hour: 10,
      court: 2,
      topic: "Footwork and recovery",
      ...extra,
    });
  return {
    p,
    call,
    login,
    register,
    manager,
    coach,
    owner,
    alice,
    bob,
    request,
    approve,
    schedule,
  };
}

test("batch requests are idempotent; last seat and web administration authority are enforced", async (t) => {
  const f = await fixture(t);
  const a = await f.request(f.alice),
    b = await f.request(f.bob);
  assert.equal((await f.request(f.alice)).data.id, a.data.id);
  f.p.db
    .prepare("UPDATE academy_batches SET capacity=1 WHERE id='foundation'")
    .run();
  const published = await f.call("/admin/academy-operations/publish", f.manager, {venue_id:"b1",batch_id:"foundation",date:tomorrow(7),hour:17,court:1});
  assert.equal(published.status,200);
  const results = await Promise.all([f.approve(a), f.approve(b)]);
  assert.deepEqual(results.map((r) => r.status).sort(), [200, 409]);
  assert.equal(
    (
      await f.call(`/admin/academy/members/${b.data.id}/decision`, f.coach, {
        status: "active",
      })
    ).status,
    403,
  );
  assert.equal((await f.call("/admin/academy", f.alice)).status, 403);
  const mine = (await f.call("/account", f.alice)).data.academy;
  assert.equal(mine.memberships.length, 1);
  assert.equal(mine.memberships[0].user_id, f.alice.user.id);
  const pub = await f.call("/catalog");
  assert.ok(pub.data.academy.batches.length >= 3);
  assert.ok(!JSON.stringify(pub.data.academy).includes("academy.test"));
});

test("class schedule reserves shared inventory and rejects court, coach and learner overlaps", async (t) => {
  const f = await fixture(t);
  const a = await f.request(f.alice);
  await f.approve(a);
  const c = await f.schedule();
  assert.equal(c.status, 200);
  assert.equal(
    f.p.db
      .prepare("SELECT kind FROM allocations WHERE source_id=?")
      .get(c.data.id).kind,
    "academy",
  );
  assert.equal((await f.schedule({ batch_id: "rally", court: 3 })).status, 409);
  const slots = await f.call(`/availability?venue=b1&date=${tomorrow(2)}`);
  assert.ok(slots.data.blocked.some((s) => s.court === 2 && s.hour === 10));
  assert.equal(
    (await f.call("/account", f.alice)).data.academy.classes[0].member_id,
    a.data.id,
  );
  assert.equal(
    (await f.call("/account", f.bob)).data.academy.classes.length,
    0,
  );
  assert.equal(
    (await f.call(`/admin/academy/classes/${c.data.id}/cancel`, f.manager, {}))
      .status,
    200,
  );
  assert.equal(
    f.p.db
      .prepare("SELECT id FROM allocations WHERE source_id=?")
      .get(c.data.id),
    undefined,
  );
  assert.equal(
    (await f.call("/account", f.alice)).data.academy.classes[0].attendance,
    "unmarked",
  );
});

test("approved leave and explicit final attendance are private, versioned and respect class time", async (t) => {
  const f = await fixture(t);
  const a = await f.request(f.alice);
  await f.approve(a);
  const c = await f.schedule();
  assert.equal(
    (
      await f.call(`/academy/classes/${c.data.id}/leave`, f.bob, {
        reason: "Away",
      })
    ).status,
    403,
  );
  const l = await f.call(`/academy/classes/${c.data.id}/leave`, f.alice, {
    reason: "Family commitment",
  });
  assert.equal(l.status, 200);
  assert.equal(
    (
      await f.call(`/academy/teaching/leave/${l.data.id}`, f.coach, {
        status: "approved",
      })
    ).status,
    200,
  );
  const path = `/academy/teaching/classes/${c.data.id}/attendance`;
  const entries = [{ member_id: a.data.id, status: "approved_leave" }];
  // Before class starts: rejected.
  assert.equal(
    (await f.call(path, f.coach, { version: 1, entries })).status,
    409,
  );
  // Move class to current hour so coach can mark and re-edit attendance during the batch window.
  const nowIso = new Date().toISOString();
  const istNow = new Date(Date.now() + 19800000);
  const currentDay = istNow.toISOString().slice(0, 10);
  const currentHour = istNow.getUTCHours();
  f.p.db
    .prepare("UPDATE academy_classes SET date=?,hour=? WHERE id=?")
    .run(currentDay, currentHour, c.data.id);
  assert.equal((await f.call(path,f.coach,{version:1,entries:[null]})).status,400);
  assert.equal(
    (
      await f.call(path, f.coach, {
        version: 1,
        entries: [{ member_id: a.data.id, status: "absent" }],
      })
    ).status,
    409,
  );
  // First mark succeeds during batch window.
  assert.equal(
    (await f.call(path, f.coach, { version: 1, entries })).status,
    200,
  );
  // Re-editing during the active batch window with updated version also succeeds.
  assert.equal(
    (await f.call(path, f.coach, { version: 2, entries })).status,
    200,
  );
  // Once batch timing ends: non-leader coach is locked out (must contact Head/Chief Coach), while Head Coach/Chief Coach can still update.
  f.p.db
    .prepare("UPDATE academy_classes SET date='2020-01-01',hour=10 WHERE id=?")
    .run(c.data.id);
  f.p.db
    .prepare("DELETE FROM grants WHERE user_id='coach' AND role='head_coach'")
    .run();
  assert.equal(
    (await f.call(path, f.coach, { version: 3, entries })).status,
    409,
  );
  f.p.db
    .prepare("INSERT INTO grants VALUES(?,?,?,?)")
    .run("restore-head-coach", "coach", "head_coach", "b1");
  assert.equal(
    (await f.call(path, f.coach, { version: 3, entries })).status,
    200,
  );
  assert.equal(
    (await f.call("/account", f.alice)).data.academy.classes[0].attendance,
    "approved_leave",
  );
  assert.equal((await f.call("/account", f.bob)).data.academy.leave.length, 0);
  assert.equal(
    (await f.call(`/admin/academy/classes/${c.data.id}/cancel`, f.manager, {}))
      .status,
    409,
  );
  assert.ok(nowIso);
});

test("coach assessments require exact batch assignment and revocation removes private access", async (t) => {
  const f = await fixture(t);
  const a = await f.request(f.alice);
  await f.approve(a);
  const payload = {
    member_id: a.data.id,
    skill: "Footwork",
    rating: 4,
    note: "Recover to centre after the shot.",
  };
  f.p.db
    .prepare("INSERT INTO grants VALUES(?,?,?,?)")
    .run("other-coach", f.bob.user.id, "coach", "b1");
  assert.equal(
    (await f.call("/academy/teaching", f.bob)).data.members.length,
    0,
  );
  assert.equal(
    (await f.call("/academy/teaching/assessments", f.bob, payload)).status,
    403,
  );
  assert.equal(
    (await f.call("/academy/teaching/assessments", f.coach, payload)).status,
    200,
  );
  assert.equal(
    (await f.call("/account", f.alice)).data.academy.assessments.length,
    1,
  );
  assert.equal(
    (await f.call("/account", f.bob)).data.academy.assessments.length,
    0,
  );
  f.p.db
    .prepare("DELETE FROM grants WHERE user_id='coach' AND role='coach'")
    .run();
  assert.equal(
    (await f.call("/academy/teaching", f.coach)).data.members.length,
    0,
  );
  assert.equal(
    (await f.call("/academy/teaching/assessments", f.coach, payload)).status,
    403,
  );
  assert.equal((await f.schedule()).status, 409);
});

test("new batches enforce branch scope and coach grants; roster includes only approved learners", async (t) => {
  const f = await fixture(t);
  const fields = {
    name: "New foundations",
    venue_id: "b2",
    coach_id: "coach",
    level: "Beginner",
    capacity: 2,
    focus: "Grip and ready position",
    plan: "Session package",
  };
  assert.equal(
    (await f.call("/admin/academy/batches", f.manager, fields)).status,
    403,
  );
  assert.equal(
    (await f.call("/admin/academy/batches", f.owner, fields)).status,
    403,
  );
  const b = await f.call("/admin/academy/batches", f.manager, {
    ...fields,
    venue_id: "b1",
  });
  assert.equal(b.status, 200);
  const a = await f.request(f.alice, b.data.id);
  const c = await f.schedule({ batch_id: b.data.id });
  assert.equal(
    (await f.call("/account", f.alice)).data.academy.classes.length,
    0,
  );
  await f.approve(a);
  assert.equal(
    (await f.call("/account", f.alice)).data.academy.classes[0].id,
    c.data.id,
  );
  const studio = (await f.call("/academy/teaching", f.coach)).data;
  assert.ok(studio.members.some((m) => m.id === a.data.id));
});

test("learner overlap is rejected across different coaches and batches without partial allocation", async (t) => {
  const f = await fixture(t);
  const a = await f.request(f.alice);
  await f.approve(a);
  f.p.db
    .prepare("INSERT INTO grants VALUES(?,?,?,?)")
    .run("second-coach", f.bob.user.id, "coach", "b1");
  const b = await f.call("/admin/academy/batches", f.manager, {
    name: "Other coach batch",
    venue_id: "b1",
    coach_id: f.bob.user.id,
    level: "Intermediate",
    capacity: 4,
    focus: "Control and consistency",
    plan: "Session package",
  });
  const second = await f.request(f.alice, b.data.id);
  await f.approve(second);
  assert.equal((await f.schedule()).status, 200);
  const collision = await f.schedule({ batch_id: b.data.id, court: 3 });
  assert.equal(collision.status, 409);
  assert.equal(
    f.p.db
      .prepare(
        "SELECT count(*) n FROM allocations WHERE court=3 AND date=? AND hour=10",
      )
      .get(tomorrow(2)).n,
    0,
  );
});
