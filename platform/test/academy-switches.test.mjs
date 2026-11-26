import { test } from "node:test";
import assert from "node:assert/strict";
import { randomUUID } from "node:crypto";
import { mkdtempSync, rmSync, realpathSync } from "node:fs";
import { tmpdir } from "node:os";
import { join, dirname } from "node:path";
import { createPlatform } from "../server.mjs";
import { hash } from "../db.mjs";

async function fixture(t, database = ":memory:") {
  let current = Date.parse("2030-01-31T18:29:50Z");
  const p = createPlatform({
    database,
    credentials: null,
    academyClock: () => current,
  });
  await new Promise((r) => p.server.listen(0, "127.0.0.1", r));
  t.after(() => p.server.listening ? new Promise((r) => p.server.close(r)) : undefined);
  const base = `http://127.0.0.1:${p.server.address().port}`;
  async function call(path, actor, body, key = randomUUID()) {
    const r = await fetch(`${base}/api${path}`, {
      method: body ? "POST" : "GET",
      headers: {
        Origin: base,
        "Content-Type": "application/json",
        "Idempotency-Key": key,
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
  }
  const user = async (name) =>
    (
      await call("/auth/register", null, {
        name,
        email: `${name}@switch.test`,
        password: "Testing-class-switch",
        accepted: true,
        adult: true,
      })
    ).data;
  const alice = await user("Alice"),
    bob = await user("Bobby"),
    coach = await user("Coach");
  const run = (q, ...a) => p.db.prepare(q).run(...a);
  run(
    "INSERT INTO grants VALUES(?,?,?,?)",
    "switch-coach",
    coach.user.id,
    "coach",
    "b1",
  );
  run(
    "INSERT INTO academy_batches VALUES(?,?,?,?,?,?,?,?,?)",
    "flex",
    "b1",
    coach.user.id,
    "Evening flexibility",
    "Beginner",
    8,
    "Same level, later time",
    "Monthly programme",
    "2030-01-01",
  );
  for (const u of [alice, bob])
    run(
      "INSERT INTO academy_members VALUES(?,?,?,?,?)",
      u.user.id,
      "foundation",
      u.user.id,
      "active",
      "2030-01-01",
    );
  for (let n = 1; n <= 4; n++) {
    for (const [prefix, batch, hour] of [
      ["a", "foundation", 7],
      ["b", "flex", 18],
    ]) {
      run(
        "INSERT INTO academy_classes VALUES(?,?,?,?,?,?,?,1,?)",
        `${prefix}${n}`,
        batch,
        `2030-02-0${n + 1}`,
        hour,
        1,
        "Training session",
        "scheduled",
        "2030-01-01",
      );
      run(
        "INSERT INTO allocations VALUES(?,?,?,?,?,?,?)",
        `${prefix}${n}`,
        "b1",
        1,
        `2030-02-0${n + 1}`,
        hour,
        "academy",
        `${prefix}${n}`,
      );
    }
    for (const u of [alice, bob])
      run(
        "INSERT INTO academy_roster VALUES(?,?,?)",
        `a${n}`,
        u.user.id,
        "unmarked",
      );
  }
  p.db
    .prepare("UPDATE users SET password=? WHERE id='academy'")
    .run(hash("Testing-class-switch"));
  const login = await call("/admin/login", null, {
    email: "academy@netz.local",
    password: "Testing-class-switch",
  });
  for(const [uid,role] of [["academy","admission_staff"],["academy","staff_admit"],[coach.user.id,"head_coach"],[coach.user.id,"head_leave"]]) run("INSERT INTO grants VALUES(?,?,?,?)","role-"+role,uid,role,"b1");
  run("INSERT INTO academy_publications VALUES(?,?,?,?)","flex","academy",18,"2030-01-01");
  const admin = { cookie: login.cookie };
  const move = (who, n, key) =>
    call(
      `/academy/classes/a${n}/switch`,
      who,
      { target_class_id: `b${n}` },
      key,
    );
  return {
    p,
    call,
    run,
    alice,
    bob,
    coach,
    admin,
    move,
    user,
    setClock: (value) => (current = Date.parse(value)),
  };
}

test("one-class switch preserves regular batch, other classes, history and original private assessments", async (t) => {
  const f = await fixture(t);
  const options = await f.call("/academy/classes/a1/switch-options", f.alice);
  assert.equal(options.status, 200);
  assert.ok(options.data.options.some((c) => c.id === "b1"));
  assert.equal(options.data.allowance.remaining, 3);
  f.run(
    "INSERT INTO academy_assessments VALUES(?,?,?,?,?,?,?)",
    "note",
    f.alice.user.id,
    "coach",
    "Serve",
    4,
    "Private original coach note",
    "2030-01-01",
  );
  const key = randomUUID(),
    r = await f.move(f.alice, 1, key);
  assert.equal(r.status, 200);
  assert.equal(r.data.allowance.remaining, 2);
  const retry = await f.move(f.alice, 1, key);
  assert.equal(retry.status, 200);
  assert.equal(retry.data.id, r.data.id);
  assert.equal(
    (
      await f.call(
        "/academy/classes/a2/switch",
        f.alice,
        { target_class_id: "b2" },
        key,
      )
    ).status,
    409,
  );
  const own = (await f.call("/account", f.alice)).data.academy;
  assert.equal(own.memberships.length, 1);
  assert.equal(own.memberships[0].batch_id, "foundation");
  assert.equal(own.memberships[0].status, "active");
  assert.deepEqual(own.classes.map((c) => c.id).sort(), [
    "a2",
    "a3",
    "a4",
    "b1",
  ]);
  assert.equal(own.switches.length, 1);
  assert.equal(own.assessments.length, 1);
  const studio = (await f.call("/academy/teaching", f.coach)).data;
  assert.equal(studio.classes.find((c) => c.id === "b1").roster[0].is_guest, 1);
  assert.equal(studio.members[0].is_guest, true);
  assert.equal(studio.assessments.length, 0);
  // Every branch coach (even one not assigned to the source/target batch) receives the class-switch alert.
  const otherBranchCoachNotes = (await f.call("/account", f.coach)).data.notifications;
  const seededCoachNoteCount = f.p.db
    .prepare("SELECT count(*) n FROM notifications WHERE user_id='coach' AND title='Class roster updated'")
    .get().n;
  assert.ok(seededCoachNoteCount >= 1);
  assert.ok(otherBranchCoachNotes.some((n) => n.title === "Class roster updated"));
  assert.equal(
    (
      await f.call("/academy/teaching/assessments", f.coach, {
        member_id: f.alice.user.id,
        skill: "Serve",
        rating: 5,
        note: "Not authorised",
      })
    ).status,
    403,
  );
  f.run("UPDATE academy_classes SET date='2020-01-01' WHERE id='b1'");
  assert.equal((await f.call('/academy/teaching/classes/b1/attendance',f.coach,{version:2,entries:[{member_id:f.alice.user.id,status:'present'}]})).status,200);
  assert.equal((await f.call('/account',f.alice)).data.academy.classes.find(c=>c.id==='b1').attendance,'present');

});

test("three per student per IST calendar month; fourth blocked, month resets without rollover", async (t) => {
  const f = await fixture(t);
  for (const n of [1, 2, 3])
    assert.equal((await f.move(f.alice, n)).status, 200);
  assert.equal((await f.move(f.alice, 4)).status, 409);
  let quota = (await f.call("/account", f.alice)).data.academy.switch_allowance;
  assert.equal(quota.month, "2030-01");
  assert.equal(quota.remaining, 0);
  assert.equal(quota.resets_at, "2030-01-31T18:30:00.000Z");
  // Bob uses one; his other two may not accumulate in February.
  await f.move(f.bob, 1);
  f.setClock("2030-01-31T18:30:00Z");
  quota = (await f.call("/account", f.alice)).data.academy.switch_allowance;
  assert.equal(quota.month, "2030-02");
  assert.equal(quota.remaining, 3);
  assert.equal(
    (await f.call("/account", f.bob)).data.academy.switch_allowance.remaining,
    3,
  );
  assert.equal((await f.move(f.alice, 4)).status, 200);
  assert.equal(
    (await f.call("/account", f.alice)).data.academy.switch_allowance.used,
    1,
  );
});

test("simultaneous switches cannot overspend the monthly limit", async (t) => {
  const f = await fixture(t);
  await f.move(f.alice, 1);
  await f.move(f.alice, 2);
  const results = await Promise.all([f.move(f.alice, 3), f.move(f.alice, 4)]);
  assert.deepEqual(results.map((r) => r.status).sort(), [200, 409]);
  assert.equal(
    (await f.call("/account", f.alice)).data.academy.switches.length,
    3,
  );
});

test("last class seat is atomic and approval cannot displace a switched guest", async (t) => {
  const f = await fixture(t);
  f.run("UPDATE academy_batches SET capacity=1 WHERE id='flex'");
  const results = await Promise.all([f.move(f.alice, 1), f.move(f.bob, 1)]);
  assert.deepEqual(results.map((r) => r.status).sort(), [200, 409]);
  const loser = results[0].status === 409 ? f.alice : f.bob;
  assert.equal(
    (await f.call("/account", loser)).data.academy.switch_allowance.used,
    0,
  );
  const request = await f.call("/academy/batches/flex/request", loser, {});
  assert.equal(
    (
      await f.call(
        `/admin/academy/members/${request.data.id}/decision`,
        f.admin,
        { status: "active" },
      )
    ).status,
    409,
  );
  assert.equal(
    f.p.db
      .prepare("SELECT count(*) n FROM academy_roster WHERE class_id='b1'")
      .get().n,
    1,
  );
});

test("ownership, time, level, branch, cancelled classes and timetable conflicts are enforced without spending quota", async (t) => {
  const f = await fixture(t);
  assert.equal((await f.move(f.coach, 1)).status, 403);
  f.run("UPDATE academy_batches SET level='Advanced' WHERE id='flex'");
  assert.equal((await f.move(f.alice, 1)).status, 409);
  f.run(
    "UPDATE academy_batches SET level='Beginner',venue_id='b2' WHERE id='flex'",
  );
  assert.equal((await f.move(f.alice, 1)).status, 409);
  f.run("UPDATE academy_batches SET venue_id='b1' WHERE id='flex'");
  f.run("UPDATE academy_classes SET status='cancelled' WHERE id='b1'");
  assert.equal((await f.move(f.alice, 1)).status, 409);
  f.run("UPDATE academy_classes SET status='scheduled' WHERE id='b1'");
  f.run(
    "INSERT INTO academy_roster VALUES('b1',?,'unmarked')",
    f.alice.user.id,
  );
  assert.equal((await f.move(f.alice, 1)).status, 409);
  f.run(
    "DELETE FROM academy_roster WHERE class_id='b1' AND member_id=?",
    f.alice.user.id,
  );
  f.setClock("2030-02-02T01:26:00Z");
  assert.equal((await f.move(f.alice, 1)).status, 409); // 4 minutes before 07:00 IST start
  f.setClock("2030-02-02T01:30:00Z");
  assert.equal((await f.move(f.alice, 1)).status, 409); // 07:00 IST source start
  f.setClock("2030-02-02T01:24:00Z");
  assert.equal((await f.move(f.alice, 1)).status, 200); // 6 minutes before 07:00 IST start
  assert.equal(
    (await f.call("/account", f.alice)).data.academy.switch_allowance.used,
    1,
  );
});

test("guest leave reaches destination coach, old leave is superseded and returning uses another switch", async (t) => {
  const f = await fixture(t);
  f.run(
    "INSERT INTO academy_leave VALUES(?,?,?,?,?,?)",
    "old-leave",
    "a1",
    f.alice.user.id,
    "Away",
    "approved",
    "2030-01-01",
  );
  await f.move(f.alice, 1);
  assert.equal(
    f.p.db
      .prepare("SELECT status FROM academy_leave WHERE id='old-leave'")
      .get().status,
    "superseded",
  );
  const leave = await f.call("/academy/classes/b1/leave", f.alice, {
    reason: "Demo change of plans",
  });
  assert.equal(leave.status, 200);
  const studio = (await f.call("/academy/teaching", f.coach)).data;
  assert.equal(studio.leave[0].id, leave.data.id);
  assert.equal(
    (
      await f.call(`/academy/teaching/leave/${leave.data.id}`, f.coach, {
        status: "approved",
      })
    ).status,
    200,
  );
  assert.equal(
    (
      await f.call("/academy/classes/b1/switch", f.alice, {
        target_class_id: "a1",
      })
    ).status,
    200,
  );
  assert.equal(
    (await f.call("/account", f.alice)).data.academy.switch_allowance.used,
    2,
  );
  assert.equal(
    (await f.call("/academy/teaching", f.coach)).data.leave.length,
    0,
  );
  const again = await f.call("/academy/classes/a1/leave", f.alice, {
    reason: "New request after returning",
  });
  assert.equal(again.data.status, "requested");
});


test('monthly use and retry receipts survive a server restart', async t=>{
  const root=realpathSync(tmpdir()),dir=mkdtempSync(join(root,'netz-switch-persist-'));
  assert.equal(dirname(dir),root);
  const database=join(dir,'test.sqlite');
  let second;
  try {
    const f=await fixture(t,database),key=randomUUID();
    const first=await f.move(f.alice,1,key);assert.equal(first.status,200);
    await new Promise(r=>f.p.server.close(r));
    second=createPlatform({database,credentials:null,academyClock:()=>Date.parse('2030-01-31T18:29:55Z')});
    await new Promise(r=>second.server.listen(0,'127.0.0.1',r));
    const base=`http://127.0.0.1:${second.server.address().port}/api`;
    const headers={Authorization:`Bearer ${f.alice.token}`,'Content-Type':'application/json','Idempotency-Key':key};
    const own=await(await fetch(base+'/account',{headers})).json();assert.equal(own.academy.switch_allowance.used,1);
    const retry=await fetch(base+'/academy/classes/a1/switch',{method:'POST',headers,body:JSON.stringify({target_class_id:'b1'})});assert.equal(retry.status,200);assert.equal((await retry.json()).id,first.data.id);
    assert.equal(second.db.prepare('SELECT count(*) n FROM academy_switches').get().n,1);
  } finally {
    if(second?.server.listening)await new Promise(r=>second.server.close(r));
    assert.equal(dirname(realpathSync(dir)),root);
    rmSync(dir,{recursive:true});
  }
});
