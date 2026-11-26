import { test, before, after } from "node:test";
import assert from "node:assert/strict";
import { randomUUID } from "node:crypto";
import { mkdtempSync, rmSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { createPlatform } from "../server.mjs";
import { hash, tomorrow } from "../db.mjs";

let platform,
  base,
  alice,
  bob,
  venue,
  current = Date.now();
const dir = mkdtempSync(join(tmpdir(), "netz-hold-tests-"));
const database = join(dir, "test.sqlite");
async function start() {
  platform = createPlatform({
    database,
    credentials: null,
    bookingClock: () => current,
  });
  await new Promise((resolve) =>
    platform.server.listen(0, "127.0.0.1", resolve),
  );
  base = `http://127.0.0.1:${platform.server.address().port}`;
}
async function call(path, { actor, body, key = randomUUID() } = {}) {
  const r = await fetch(`${base}/api${path}`, {
    method: body ? "POST" : "GET",
    headers: {
      "Content-Type": "application/json",
      Origin: base,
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
const quote = (actor, hour = 7, court = 1, extra = {}) =>
  call("/booking-quotes", {
    actor,
    body: { venue_id: "b2", court, date: tomorrow(2), hour, ...extra },
  });
const hold = (actor, q, key) =>
  call("/booking-holds", { actor, key, body: { quote_id: q.data.id } });
const confirm = (actor, h, extra = {}, key) =>
  call("/bookings", {
    actor,
    key,
    body: {
      hold_id: h.data.id,
      accepted: true,
      policy_version: h.data.quote.policy.version,
      ...extra,
    },
  });
before(async () => {
  await start();
  for (const name of ["alice", "bob"]) {
    const r = await call("/auth/register", {
      body: {
        name,
        email: `${name}@test.local`,
        password: "Testing-password-2026",
        accepted: true,
        adult: true,
      },
    });
    assert.equal(r.status, 200);
    if (name === "alice") alice = r.data;
    else bob = r.data;
  }
  platform.db
    .prepare("UPDATE users SET password=? WHERE id=?")
    .run(hash("Testing-password-2026"), "venue");
  const r = await call("/admin/login", {
    body: { email: "venue@netz.local", password: "Testing-password-2026" },
  });
  venue = { cookie: r.cookie };
});
after(async () => {
  await new Promise((resolve) => platform.server.close(resolve));
  rmSync(dir, { recursive: true, force: true });
});

test("quote is non-reserving, server-priced and preserved after venue price changes", async () => {
  const q = await quote(alice, 7, 1, { amount: 1, currency: "USD" });
  assert.equal(q.status, 200);
  assert.equal(q.data.amount, 50000);
  assert.equal(q.data.currency, "INR");
  assert.equal(
    platform.db
      .prepare(
        "SELECT count(*) n FROM allocations WHERE venue_id=? AND date=? AND hour=?",
      )
      .get("b2", tomorrow(2), 7).n,
    0,
  );
  platform.db.prepare("UPDATE venues SET price=55000 WHERE id=?").run("b2");
  const h = await hold(alice, q);
  assert.equal(h.status, 200);
  const result = await confirm(alice, h, { amount: 1 });
  assert.equal(result.status, 200);
  assert.equal(result.data.amount, 50000);
  const snapshot = platform.db
    .prepare(
      "SELECT q.policy,q.amount,a.policy_version FROM booking_acceptances a JOIN booking_quotes q ON q.id=a.quote_id WHERE a.booking_id=?",
    )
    .get(result.data.id);
  assert.equal(snapshot.amount, 50000);
  assert.equal(JSON.parse(snapshot.policy).version, snapshot.policy_version);
});
test("competing holds have one winner and private checkout ownership is enforced", async () => {
  const qa = await quote(alice, 8),
    qb = await quote(bob, 8);
  const results = await Promise.all([hold(alice, qa), hold(bob, qb)]);
  assert.deepEqual(results.map((r) => r.status).sort(), [200, 409]);
  const index = results.findIndex((r) => r.status === 200),
    h = results[index];
  const winner = index === 0 ? alice : bob,
    loser = index === 0 ? bob : alice;
  assert.equal(
    (await call(`/booking-holds/${h.data.id}`, { actor: loser })).status,
    403,
  );
  assert.equal(
    (
      await call(`/booking-holds/${h.data.id}/release`, {
        actor: loser,
        body: {},
      })
    ).status,
    403,
  );
  assert.equal((await confirm(loser, h)).status, 403);
  assert.equal(
    (
      await call(`/booking-holds/${h.data.id}/release`, {
        actor: winner,
        body: {},
      })
    ).data.status,
    "released",
  );
});
test("retries reuse a hold and a single booking, with exact policy acceptance", async () => {
  const q = await quote(alice, 9),
    key = randomUUID();
  const h = await hold(alice, q, key),
    replay = await hold(alice, q, key),
    again = await hold(alice, q);
  assert.equal(h.data.id, replay.data.id);
  assert.equal(h.data.id, again.data.id);
  assert.equal(
    (await confirm(alice, h, { policy_version: "other" })).status,
    400,
  );
  assert.equal((await confirm(alice, h, { accepted: false })).status, 400);
  const results = await Promise.all([confirm(alice, h), confirm(alice, h)]);
  assert.equal(results[0].status, 200);
  assert.equal(results[1].data.id, results[0].data.id);
  assert.equal(
    platform.db
      .prepare("SELECT count(*) n FROM booking_acceptances WHERE booking_id=?")
      .get(results[0].data.id).n,
    1,
  );
  assert.equal(
    (
      await call(`/booking-holds/${h.data.id}/release`, {
        actor: alice,
        body: {},
      })
    ).status,
    409,
  );
});
test("expired holds release inventory and old retries cannot remove a new allocation", async () => {
  const q = await quote(alice, 10),
    key = randomUUID(),
    h = await hold(alice, q, key);
  current = h.data.expires;
  const fresh = await hold(bob, await quote(bob, 10));
  assert.equal(fresh.status, 200);
  assert.equal((await hold(alice, q, key)).data.status, "expired");
  assert.equal((await confirm(alice, h)).status, 409);
  assert.equal(
    (
      await call(`/booking-holds/${h.data.id}/release`, {
        actor: alice,
        body: {},
      })
    ).data.status,
    "expired",
  );
  assert.equal(
    platform.db
      .prepare(
        "SELECT source_id FROM allocations WHERE venue_id='b2' AND date=? AND hour=10 AND court=1",
      )
      .get(tomorrow(2)).source_id,
    fresh.data.id,
  );
  await confirm(bob, fresh);
});
test("expired quotes do not reserve a court and a valid hold outlives its quote", async () => {
  const expired = await quote(alice, 11);
  current = expired.data.expires;
  assert.equal((await hold(alice, expired)).status, 409);
  const q = await quote(alice, 11),
    h = await hold(alice, q);
  current = q.data.expires + 1;
  assert.ok(current < h.data.expires);
  assert.equal((await confirm(alice, h)).status, 200);
});
test("release and confirm racing cannot create a stranded or double allocation", async () => {
  const h = await hold(alice, await quote(alice, 12));
  const [released, confirmed] = await Promise.all([
    call(`/booking-holds/${h.data.id}/release`, { actor: alice, body: {} }),
    confirm(alice, h),
  ]);
  assert.deepEqual([released.status, confirmed.status].sort(), [200, 409]);
  const record = platform.db
    .prepare("SELECT * FROM booking_holds WHERE id=?")
    .get(h.data.id);
  const allocated = platform.db
    .prepare("SELECT count(*) n FROM allocations WHERE source_id IN (?,?)")
    .get(h.data.id, record.booking_id || "").n;
  assert.equal(allocated, record.status === "confirmed" ? 1 : 0);
});
test("staff see only their branch holds and maintenance cannot overwrite them", async () => {
  const hidden = await hold(alice, await quote(alice, 13));
  const q = await call("/booking-quotes", {
      actor: alice,
      body: { venue_id: "b1", court: 2, date: tomorrow(2), hour: 13 },
    }),
    h = await hold(alice, q);
  const overview = await call("/admin/overview", { actor: venue });
  assert.equal(overview.status, 200);
  assert.ok(overview.data.holds.some((x) => x.id === h.data.id));
  assert.ok(!overview.data.holds.some((x) => x.id === hidden.data.id));
  assert.equal(
    (
      await call("/admin/blocks", {
        actor: venue,
        body: { venue_id: "b1", court: 2, date: tomorrow(2), hour: 13 },
      })
    ).status,
    409,
  );
  await call(`/booking-holds/${hidden.data.id}/release`, {
    actor: alice,
    body: {},
  });
  await call(`/booking-holds/${h.data.id}/release`, { actor: alice, body: {} });
});
test("active checkout and its original quote survive restart; overdue inventory expires on startup", async () => {
  const h = await hold(alice, await quote(alice, 14));
  await new Promise((resolve) => platform.server.close(resolve));
  await start();
  const resumed = await call(`/booking-holds/${h.data.id}`, { actor: alice });
  assert.equal(resumed.data.status, "active");
  assert.deepEqual(resumed.data.quote.policy, h.data.quote.policy);
  assert.ok(
    (await call("/account", { actor: alice })).data.holds.some(
      (x) => x.id === h.data.id,
    ),
  );
  current = h.data.expires + 1;
  await new Promise((resolve) => platform.server.close(resolve));
  await start();
  assert.equal(
    (await call(`/booking-holds/${h.data.id}`, { actor: alice })).data.status,
    "expired",
  );
  assert.equal(
    platform.db
      .prepare(
        "SELECT count(*) n FROM allocations WHERE kind='hold' AND source_id=?",
      )
      .get(h.data.id).n,
    0,
  );
});
