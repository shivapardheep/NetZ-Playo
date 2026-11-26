import { test } from "node:test";
import assert from "node:assert/strict";
import { createPlatform } from "../server.mjs";
import { hash, tomorrow } from "../db.mjs";
async function fixture(t, database = ":memory:") {
  const p = createPlatform({ database, credentials: null });
  await new Promise((r) => p.server.listen(0, "127.0.0.1", r));
  t.after(() =>
    p.server.listening
      ? new Promise((r) => p.server.close(r))
      : Promise.resolve(),
  );
  const base = `http://127.0.0.1:${p.server.address().port}`;
  const call = async (path, actor, body) => {
    const r = await fetch(base + "/api" + path, {
      method: body ? "POST" : "GET",
      headers: {
        Origin: base,
        "Content-Type": "application/json",
        ...(actor?.token
          ? { Authorization: "Bearer " + actor.token }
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
      .run(hash("Competition-test-pass"), slug);
    const r = await call(admin ? "/admin/login" : "/auth/login", null, {
      email: slug + "@netz.local",
      password: "Competition-test-pass",
    });
    assert.equal(r.status, 200);
    return admin ? { cookie: r.cookie } : r.data;
  };
  for(const role of ["head_coach","head_matches"]) p.db.prepare("INSERT INTO grants VALUES(?,?,?,?)").run("test-"+role,"coach",role,"b1");
  const owner = await login("owner", true),
    coach = await login("coach"),
    manager = await login("academy", true),
    players = [];
  for (let i = 0; i < 4; i++) {
    const r = await call("/auth/register", null, {
      name: "Player " + i,
      email: `player${i}@competition.test`,
      password: "Competition-test-pass",
      accepted: true,
      adult: true,
    });
    players.push(r.data);
    p.db
      .prepare("INSERT INTO academy_members VALUES(?,?,?,'active',?)")
      .run("cp" + i, "foundation", r.data.user.id, new Date().toISOString());
  }
  const create = async (
    extra = {},
    actor = owner,
    prefix = "/admin/competition",
  ) => {
    const r = await call(prefix + "/events", actor, {
      name: "Demo knockout",
      date: tomorrow(),
      venue_id: "b1",
      kind: "tournament",
      discipline: "singles",
      ranked: true,
      best_of: 1,
      ...extra,
    });
    assert.equal(r.status, 200, JSON.stringify(r.data));
    return r.data;
  };
  const add = async (
    e,
    users,
    actor = owner,
    prefix = "/admin/competition",
  ) => {
    for (const group of users) {
      const r = await call(`${prefix}/events/${e.id}/entries`, actor, {
        players: group.map((u) =>
          typeof u === "string" ? { name: u } : { user_id: u.user.id },
        ),
      });
      assert.equal(r.status, 200, JSON.stringify(r.data));
    }
  };
  const act = (
    e,
    action,
    body = {},
    actor = owner,
    prefix = "/admin/competition",
  ) => call(`${prefix}/events/${e.id}/${action}`, actor, body);
  const link = async (e, m, actor = owner, prefix = "/admin/competition") => {
    const r = await act(e, "link", { match_id: m.id }, actor, prefix);
    assert.equal(r.status, 200);
    return r.data.token;
  };
  const point = async (
    token,
    m,
    action = "a",
    request_id = crypto.randomUUID(),
  ) =>
    call("/competition/umpire/score", null, {
      token,
      version: m.version,
      action,
      request_id,
    });
  const win = async (
    e,
    m,
    side = "a",
    actor = owner,
    prefix = "/admin/competition",
  ) => {
    const token = await link(e, m, actor, prefix);
    let state = m;
    for (let i = 0; i < 21; i++) {
      const r = await point(token, state, side);
      assert.equal(r.status, 200, JSON.stringify(r.data));
      state = r.data;
    }
    assert.equal(state.state, "submitted");
    const approved = await act(
      e,
      "approve",
      { match_id: m.id, version: state.version },
      actor,
      prefix,
    );
    assert.equal(approved.status, 200);
    return approved.data;
  };
  return {
    p,
    call,
    owner,
    coach,
    manager,
    players,
    create,
    add,
    act,
    link,
    point,
    win,
  };
}
test("singles tournament advances through final; approved results alone produce separate student records and ranking", async (t) => {
  const f = await fixture(t),
    e = await f.create();
  await f.add(
    e,
    f.players.map((p) => [p]),
  );
  let draw = (await f.act(e, "draw")).data;
  assert.equal(draw.matches.length, 3);
  assert.equal((await f.act(e, "draw")).data.matches.length, 3);
  assert.equal(
    (await f.call("/account", f.players[0])).data.competition.rankings.length,
    0,
  );
  for (const m of draw.matches.filter((m) => m.round === 1)) await f.win(e, m);
  draw = (await f.call("/admin/competition", f.owner)).data.events[0];
  assert.equal(draw.matches[2].state, "ready");
  await f.win(e, draw.matches[2]);
  const pub = (await f.call("/competition/public")).data;
  assert.equal(pub.events[0].status, "completed");
  assert.equal(pub.standings.rows.length, 4);
  assert.equal(pub.standings.rows[0].points, 100);
  assert.deepEqual(
    pub.standings.rows.map((r) => r.rank),
    [1, 2, 3, 3],
  );
  const account = (await f.call("/account", f.players[0])).data.competition;
  assert.equal(account.matches.filter((m) => m.state === "final").length, 2);
  assert.equal(account.rankings[0].points, 100);
  assert.ok(!JSON.stringify(pub.events).includes("player0@"));
  assert.ok(!JSON.stringify(pub.events).includes(f.players[0].user.id));
  assert.deepEqual(
    (await f.call("/competition/public")).data.standings,
    pub.standings,
  );
});
test("doubles rejects duplicate partners; byes advance without played scores and no duplicate awards", async (t) => {
  const f = await fixture(t),
    e = await f.create({ discipline: "doubles", ranked: false });
  assert.equal(
    (
      await f.act(e, "entries", {
        players: [
          { user_id: f.players[0].user.id },
          { user_id: f.players[0].user.id },
        ],
      })
    ).status,
    409,
  );
  await f.add(e, [
    [f.players[0], f.players[1]],
    [f.players[2], f.players[3]],
    ["Guest one", "Guest two"],
  ]);
  const draw = (await f.act(e, "draw")).data;
  assert.equal(draw.matches.filter((m) => m.state === "bye").length, 1);
  const played = draw.matches.find((m) => m.state === "ready");
  await f.win(e, played);
  const final = (
    await f.call("/admin/competition", f.owner)
  ).data.events[0].matches.at(-1);
  assert.equal(final.state, "ready");
  await f.win(e, final);
  const mine = (await f.call("/account", f.players[0])).data.competition;
  assert.equal(mine.matches.filter((m) => m.result === "Bye").length, 1);
  assert.equal(mine.matches.filter((m) => m.state === "final").length, 1);
  assert.equal(mine.rankings.length, 0);
});
test("scoring links are match-specific, revocable, expiring, and invalid after issuer role revocation", async (t) => {
  const f = await fixture(t),
    prefix = "/competition/teaching",
    e = await f.create({ kind: "test", ranked: false }, f.coach, prefix);
  await f.add(e, [[f.players[0]], [f.players[1]]], f.coach, prefix);
  const m = (await f.act(e, "draw", {}, f.coach, prefix)).data.matches[0];
  const token = await f.link(e, m, f.coach, prefix),
    newToken = await f.link(e, m, f.coach, prefix);
  assert.notEqual(token, newToken);
  assert.equal(
    (await f.call("/competition/umpire/view", null, { token })).status,
    403,
  );
  assert.equal(
    (await f.call("/competition/umpire/view", null, { token: newToken })).data
      .id,
    m.id,
  );
  f.p.db
    .prepare("DELETE FROM grants WHERE user_id='coach' AND role='coach'")
    .run();
  assert.equal(
    (await f.call("/competition/umpire/view", null, { token: newToken }))
      .status,
    403,
  );
  const ownerToken = await f.link(e, m);
  f.p.db
    .prepare("UPDATE competition_links SET expires=0 WHERE revoked=0")
    .run();
  assert.equal(
    (await f.call("/competition/umpire/view", null, { token: ownerToken }))
      .status,
    403,
  );
});
test("score retries deduplicate; concurrent stale versions fail; undo, deuce and cap are enforced", async (t) => {
  const f = await fixture(t),
    e = await f.create({ ranked: false });
  await f.add(e, [[f.players[0]], [f.players[1]]]);
  let m = (await f.act(e, "draw")).data.matches[0];
  const token = await f.link(e, m),
    request_id = crypto.randomUUID();
  const a = await f.point(token, m, "a", request_id);
  assert.equal(a.status, 200);
  assert.deepEqual((await f.point(token, m, "a", request_id)).data, a.data);
  assert.equal((await f.point(token, m, "b", request_id)).status, 409);
  assert.equal((await f.point(token, m, "b")).status, 409);
  m = (await f.point(token, a.data, "undo")).data;
  assert.deepEqual(m.score.games, [[0, 0]]);
  for (let i = 0; i < 29; i++)
    for (const side of ["a", "b"]) {
      m = (await f.point(token, m, side)).data;
      if (i >= 20) assert.equal(m.state, "live");
    }
  m = (await f.point(token, m, "b")).data;
  assert.equal(m.state, "submitted");
  assert.deepEqual(m.score.games, [[29, 30]]);
  assert.equal((await f.point(token, m, "a")).status, 409);
  const approved = await f.act(e, "approve", {
    match_id: m.id,
    version: m.version,
  });
  assert.equal(approved.status, 200);
  assert.equal((await f.point(token, m, "undo")).status, 403);
});
test("best of three transitions and undo restore the preceding game", async (t) => {
  const f = await fixture(t),
    e = await f.create({ ranked: false, best_of: 3 });
  await f.add(e, [[f.players[0]], [f.players[1]]]);
  let m = (await f.act(e, "draw")).data.matches[0];
  const token = await f.link(e, m);
  for (let i = 0; i < 21; i++) m = (await f.point(token, m)).data;
  assert.deepEqual(m.score.games, [
    [21, 0],
    [0, 0],
  ]);
  assert.equal(m.state, "live");
  m = (await f.point(token, m, "undo")).data;
  assert.deepEqual(m.score.games, [[20, 0]]);
  m = (await f.point(token, m)).data;
  for (let i = 0; i < 21; i++) m = (await f.point(token, m)).data;
  assert.equal(m.state, "submitted");
  assert.equal(m.score.games.length, 2);
});
test("coach training records are private, never ranked, and organiser access is branch/channel scoped", async (t) => {
  const f = await fixture(t),
    prefix = "/competition/teaching",
    e = await f.create({ kind: "trial", ranked: true }, f.coach, prefix);
  assert.equal(e.ranked, 0);
  await f.add(e, [[f.players[0]], [f.players[1]]], f.coach, prefix);
  const m = (await f.act(e, "draw", {}, f.coach, prefix)).data.matches[0];
  await f.win(e, m, "b", f.coach, prefix);
  assert.equal((await f.call("/competition/public")).data.events.length, 0);
  assert.equal(
    (await f.call("/account", f.players[0])).data.competition.matches[0].result,
    "Lost",
  );
  assert.equal(
    (await f.call("/account", f.players[2])).data.competition.matches.length,
    0,
  );
  assert.equal((await f.call("/admin/competition", f.coach)).status, 403);
  assert.equal(
    (await f.call("/competition/teaching", f.players[0])).data.events.length,
    0,
  );
  const other = await f.create({ venue_id: "b2", ranked: false });
  assert.equal((await f.act(other, "draw", {}, f.manager)).status, 403);
  assert.equal(
    (
      await f.call(prefix + "/events", f.coach, {
        name: "Forbidden tournament",
        date: tomorrow(),
        venue_id: "b1",
        kind: "tournament",
        discipline: "singles",
        best_of: 1,
      })
    ).status,
    403,
  );
});
test("match court scheduling shares inventory and protects learner class/booking conflicts", async (t) => {
  const f = await fixture(t),
    e = await f.create({ ranked: false });
  await f.add(e, [[f.players[0]], [f.players[1]]]);
  const m = (await f.act(e, "draw")).data.matches[0];
  assert.equal(
    (
      await f.act(e, "schedule", {
        match_id: m.id,
        date: tomorrow(),
        hour: 18,
        court: 1,
      })
    ).status,
    409,
  );
  assert.equal(
    (
      await f.act(e, "schedule", {
        match_id: m.id,
        date: tomorrow(2),
        hour: 10,
        court: 2,
      })
    ).status,
    200,
  );
  assert.equal(
    f.p.db.prepare("SELECT kind FROM allocations WHERE source_id=?").get(m.id)
      .kind,
    "tournament",
  );
  const another = await f.create({ ranked: false });
  await f.add(another, [[f.players[0]], [f.players[2]]]);
  const n = (await f.act(another, "draw")).data.matches[0];
  assert.equal(
    (
      await f.act(another, "schedule", {
        match_id: n.id,
        date: tomorrow(2),
        hour: 10,
        court: 3,
      })
    ).status,
    409,
  );
});

test("doubles awards both registered partners equally and season is based on event date", async (t) => {
  const f = await fixture(t),
    e = await f.create({ discipline: "doubles" });
  await f.add(e, [
    [f.players[0], f.players[1]],
    [f.players[2], f.players[3]],
    ["Guest A", "Guest B"],
    ["Guest C", "Guest D"],
  ]);
  const draw = (await f.act(e, "draw")).data;
  for (const m of draw.matches.filter((m) => m.round === 1)) await f.win(e, m);
  let final = (
    await f.call("/admin/competition", f.owner)
  ).data.events[0].matches.at(-1);
  await f.win(e, final);
  const rows = (await f.call("/competition/public")).data.standings.rows;
  assert.deepEqual(
    rows.map((r) => r.points),
    [100, 100, 60, 60],
  );
  assert.deepEqual(
    rows.map((r) => r.rank),
    [1, 1, 3, 3],
  );
  f.p.db
    .prepare("UPDATE competition_events SET date='2020-12-31' WHERE id=?")
    .run(e.id);
  assert.equal(
    (await f.call("/competition/public")).data.standings.rows.length,
    0,
  );
});
test("draft entries can be corrected; published entries lock; approved parents advance exactly once", async (t) => {
  const f = await fixture(t),
    e = await f.create({ ranked: false });
  await f.add(e, [[f.players[0]], [f.players[1]]]);
  let entries = (await f.call("/admin/competition", f.owner)).data.events[0]
    .entries;
  assert.equal(
    (await f.act(e, "remove-entry", { entry_id: entries[0].id })).status,
    200,
  );
  entries = (await f.call("/admin/competition", f.owner)).data.events[0]
    .entries;
  assert.equal(entries[0].seed, 1);
  await f.add(e, [[f.players[0]]]);
  const draw = (await f.act(e, "draw")).data;
  assert.equal(
    (await f.act(e, "remove-entry", { entry_id: entries[0].id })).status,
    409,
  );
  const result = await f.win(e, draw.matches[0]);
  assert.deepEqual(
    (await f.act(e, "approve", { match_id: result.id, version: 1 })).data,
    result,
  );
});
test("explicit synthetic demo import preserves existing records and populates Arjun without fabricating real student history", async (t) => {
  const f = await fixture(t);
  const { seedAcademyDemo } = await import("../seed-academy-demo.mjs");
  const { seedCompetitionDemo } = await import("../seed-competition-demo.mjs");
  seedAcademyDemo(f.p.db, { credentialsPath: null });
  assert.equal(seedCompetitionDemo(f.p.db).events, 4);
  assert.equal(seedCompetitionDemo(f.p.db).skipped, true);
  const uid = "demo-learner-demo-batch-b4-1";
  f.p.db
    .prepare("UPDATE users SET password=? WHERE id=?")
    .run(hash("Competition-test-pass"), uid);
  const auth = (
    await f.call("/auth/login", null, {
      email: uid + "@netz.local",
      password: "Competition-test-pass",
    })
  ).data;
  const own = (await f.call("/account", auth)).data.competition;
  assert.equal(own.matches.filter((m) => m.state === "final").length, 4);
  assert.equal(own.rankings[0].points, 100);
  assert.equal(own.matches.filter((m) => m.kind === "trial").length, 1);
  assert.equal(
    (await f.call("/account", f.players[0])).data.competition.matches.length,
    0,
  );
});

test("score receipts and match-specific links survive a server restart", async (t) => {
  const { mkdtempSync, rmSync, rmdirSync } = await import("node:fs");
  const { tmpdir } = await import("node:os");
  const { join } = await import("node:path");
  const dir = mkdtempSync(join(tmpdir(), "netz-competition-")),
    database = join(dir, "data.sqlite");
  const f = await fixture(t, database),
    e = await f.create({ ranked: false });
  await f.add(e, [[f.players[0]], [f.players[1]]]);
  const m = (await f.act(e, "draw")).data.matches[0],
    token = await f.link(e, m),
    request_id = crypto.randomUUID();
  const scored = await f.point(token, m, "a", request_id);
  await new Promise((r) => f.p.server.close(r));
  const reopened = createPlatform({ database, credentials: null });
  await new Promise((r) => reopened.server.listen(0, "127.0.0.1", r));
  t.after(async () => {
    await new Promise((r) => reopened.server.close(r));
    for (const suffix of ["", "-wal", "-shm"])
      rmSync(database + suffix, { force: true });
    rmdirSync(dir);
  });
  const url = `http://127.0.0.1:${reopened.server.address().port}/api/competition/umpire/score`;
  const res = await fetch(url, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({
      token,
      version: m.version,
      action: "a",
      request_id,
    }),
  });
  assert.equal(res.status, 200);
  assert.deepEqual(await res.json(), scored.data);
  assert.equal(
    reopened.db.prepare("SELECT count(*) n FROM competition_actions").get().n,
    1,
  );
});
