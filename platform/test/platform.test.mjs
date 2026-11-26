import { test, before, after } from "node:test";
import assert from "node:assert/strict";
import { randomUUID } from "node:crypto";
import { mkdtempSync, rmSync } from "node:fs";
import { tmpdir } from "node:os";
import { join } from "node:path";
import { PNG } from "pngjs";
import { createPlatform } from "../server.mjs";
import { hash, tomorrow, openDatabase } from "../db.mjs";

let platform, base, alice, bob, owner, commerce, venue, academy, umpire;
const password = "Local-testing-password-42";
async function request(
  path,
  {
    actor,
    body,
    method = body ? "POST" : "GET",
    key = randomUUID(),
    origin = base,
  } = {},
) {
  const response = await fetch(`${base}/api${path}`, {
    method,
    headers: {
      "Content-Type": "application/json",
      ...(origin ? { Origin: origin } : {}),
      "Idempotency-Key": key,
      ...(actor?.token
        ? { Authorization: `Bearer ${actor.token}` }
        : actor?.cookie
          ? { Cookie: actor.cookie }
          : {}),
    },
    body: body ? JSON.stringify(body) : method === "DELETE" ? "{}" : undefined,
  });
  return {
    status: response.status,
    data: await response.json(),
    cookie: response.headers.get("set-cookie")?.split(";")[0],
  };
}
async function login(name, admin = false) {
  const result = await request(admin ? "/admin/login" : "/auth/login", {
    body: { email: `${name}@netz.local`, password },
  });
  assert.equal(result.status, 200, JSON.stringify(result.data));
  return admin
    ? { cookie: result.cookie, id: result.data.user.id }
    : { token: result.data.token, id: result.data.user.id };
}
before(async () => {
  platform = createPlatform({ database: ":memory:", credentials: null });
  platform.db.prepare("UPDATE users SET password=?").run(hash(password));
  await new Promise((resolve) =>
    platform.server.listen(0, "127.0.0.1", resolve),
  );
  base = `http://127.0.0.1:${platform.server.address().port}`;
  for (const name of ["Alice", "Bob"]) {
    const result = await request("/auth/register", {
      body: {
        name,
        email: `${name.toLowerCase()}@example.test`,
        password,
        adult: true,
        accepted: true,
      },
    });
    assert.equal(result.status, 200);
    if (name === "Alice")
      alice = { token: result.data.token, id: result.data.user.id };
    else bob = { token: result.data.token, id: result.data.user.id };
  }
  owner = await login("owner", true);
  commerce = await login("commerce", true);
  venue = await login("venue", true);
  academy = await login("academy", true);
  umpire = await login("umpire");
});
after(async () => {
  await new Promise((resolve) => platform.server.close(resolve));
});

test("registration cannot self-grant roles; private endpoints require login", async () => {
  assert.equal((await request("/account")).status, 401);
  assert.deepEqual((await request("/me", { actor: alice })).data.grants, []);
  assert.equal(
    (await request("/admin/overview", { actor: alice })).status,
    403,
  );
  const user = (await request("/me", { actor: alice })).data;
  assert.equal(user.password, undefined);
  const catalog = (await request("/catalog")).data;
  assert.equal(catalog.venues.length, 4);
  assert.equal(JSON.stringify(catalog).includes("@example.test"), false);
});
async function reserve({ actor, body, key }) {
  const quote = await request("/booking-quotes", { actor, body });
  if (quote.status !== 200) return quote;
  const held = await request("/booking-holds", {
    actor,
    body: { quote_id: quote.data.id },
  });
  if (held.status !== 200) return held;
  return request("/bookings", {
    actor,
    key,
    body: {
      hold_id: held.data.id,
      accepted: body.accepted,
      policy_version: held.data.quote.policy.version,
    },
  });
}
test("shared inventory blocks academy time and serializes competing reservations", async () => {
  const body = {
    venue_id: "b1",
    court: 1,
    date: tomorrow(),
    hour: 18,
    accepted: true,
  };
  assert.equal((await reserve({ actor: alice, body })).status, 409);
  const results = await Promise.all(
    [alice, bob].map((actor) =>
      reserve({ actor, body: { ...body, hour: 19 } }),
    ),
  );
  assert.deepEqual(results.map((r) => r.status).sort(), [200, 409]);
  const booking = results.find((r) => r.status === 200).data;
  const winner = booking.user_id === alice.id ? alice : bob,
    loser = winner === alice ? bob : alice;
  assert.equal(
    (
      await request(`/bookings/${booking.id}/cancel`, {
        actor: loser,
        body: {},
      })
    ).status,
    403,
  );
  assert.equal(
    (
      await request(`/bookings/${booking.id}/cancel`, {
        actor: winner,
        body: {},
      })
    ).status,
    200,
  );
  assert.equal(
    (await reserve({ actor: loser, body: { ...body, hour: 19 } })).status,
    200,
  );
});
test("idempotency returns one reservation and rejects changed input", async () => {
  const quote = await request("/booking-quotes", {
    actor: alice,
    body: { venue_id: "b1", court: 2, date: tomorrow(), hour: 10 },
  });
  const held = await request("/booking-holds", {
    actor: alice,
    body: { quote_id: quote.data.id },
  });
  const body = {
    hold_id: held.data.id,
    accepted: true,
    policy_version: held.data.quote.policy.version,
  };
  const key = randomUUID();
  const first = await request("/bookings", { actor: alice, body, key });
  const second = await request("/bookings", { actor: alice, body, key });
  assert.equal(first.status, 200);
  assert.equal(second.data.id, first.data.id);
  assert.equal(
    (
      await request("/bookings", {
        actor: alice,
        body: { ...body, accepted: false },
        key,
      })
    ).status,
    409,
  );
  assert.equal(
    platform.db
      .prepare("SELECT count(*) n FROM allocations WHERE source_id=?")
      .get(first.data.id).n,
    1,
  );
});
test("web staff session and branch scope are enforced; maintenance cannot overwrite booking", async () => {
  const personal = await login("venue");
  assert.equal(
    (await request("/admin/overview", { actor: personal })).status,
    403,
  );
  assert.equal(
    (
      await request("/admin/blocks", {
        actor: venue,
        body: { venue_id: "b2", court: 1, date: tomorrow(), hour: 10 },
      })
    ).status,
    403,
  );
  assert.equal(
    (
      await request("/admin/blocks", {
        actor: venue,
        body: { venue_id: "b1", court: 2, date: tomorrow(), hour: 10 },
      })
    ).status,
    409,
  );
  assert.equal(
    (
      await request("/admin/blocks", {
        actor: venue,
        body: { venue_id: "b1", court: 3, date: tomorrow(), hour: 10 },
      })
    ).status,
    200,
  );
  assert.equal(
    (
      await reserve({
        actor: alice,
        body: {
          venue_id: "b1",
          court: 3,
          date: tomorrow(),
          hour: 10,
          accepted: true,
        },
      })
    ).status,
    409,
  );
  assert.equal(
    (await request("/admin/overview", { actor: venue })).data.venues.every(
      (v) => v.id === "b1",
    ),
    true,
  );
});
test("only commerce edits retail; owner has no implicit bypass; stock is atomic", async () => {
  let p = (await request("/catalog")).data.products[0];
  const update = { name: p.name, price: p.price, stock: 1, version: p.version };
  assert.equal(
    (
      await request(`/admin/products/${p.id}`, {
        actor: owner,
        body: update,
        method: "PATCH",
      })
    ).status,
    403,
  );
  assert.equal(
    (
      await request(`/admin/products/${p.id}`, {
        actor: venue,
        body: update,
        method: "PATCH",
      })
    ).status,
    403,
  );
  assert.equal(
    (
      await request(`/admin/products/${p.id}`, {
        actor: commerce,
        body: update,
        method: "PATCH",
      })
    ).status,
    200,
  );
  const order = {
    venue_id: "b1",
    fulfilment: "collection",
    items: [{ product_id: p.id, quantity: 1 }],
  };
  const results = await Promise.all(
    [alice, bob].map((actor) => request("/orders", { actor, body: order })),
  );
  assert.deepEqual(results.map((r) => r.status).sort(), [200, 409]);
  assert.equal(
    (await request("/catalog")).data.products.find((v) => v.id === p.id).stock,
    0,
  );
  const saved = results.find((r) => r.status === 200).data;
  assert.equal(
    (
      await request(`/admin/orders/${saved.id}/fulfil`, {
        actor: commerce,
        body: {},
      })
    ).status,
    200,
  );
  assert.equal(
    (
      await request(`/admin/products/${p.id}`, {
        actor: commerce,
        body: update,
        method: "PATCH",
      })
    ).status,
    409,
  );
});
test("delivery needs address, prices are server computed, retry does not duplicate order", async () => {
  const body = {
    venue_id: "b1",
    fulfilment: "delivery",
    address: "",
    items: [{ product_id: "p2", quantity: 1 }],
    amount: 1,
  };
  assert.equal((await request("/orders", { actor: alice, body })).status, 400);
  body.address = "Synthetic test address, Bengaluru 560001";
  const key = randomUUID();
  const first = await request("/orders", { actor: alice, body, key }),
    again = await request("/orders", { actor: alice, body, key });
  assert.equal(first.status, 200);
  assert.equal(first.data.amount, 89900);
  assert.equal(first.data.id, again.data.id);
});
test("join requests do not consume a seat; host approval controls private conversation", async () => {
  const created = await request("/games", {
    actor: alice,
    body: {
      title: "Synthetic doubles",
      venue_id: "b1",
      date: tomorrow(),
      hour: 20,
      capacity: 2,
      skill: "All levels",
    },
  });
  assert.equal(created.status, 200);
  const game = created.data.id;
  assert.equal(
    (await request(`/games/${game}/messages`, { actor: bob })).status,
    403,
  );
  assert.equal(
    (await request(`/games/${game}/join`, { actor: bob, body: {} })).status,
    200,
  );
  assert.equal(
    (await request("/catalog", { actor: bob })).data.games.find(
      (g) => g.id === game,
    ).players,
    1,
  );
  assert.equal(
    (
      await request(`/games/${game}/accept`, {
        actor: bob,
        body: { user_id: bob.id },
      })
    ).status,
    403,
  );
  assert.equal(
    (
      await request(`/games/${game}/accept`, {
        actor: alice,
        body: { user_id: bob.id },
      })
    ).status,
    200,
  );
  assert.equal(
    (
      await request(`/games/${game}/messages`, {
        actor: bob,
        body: { text: "See you on court." },
      })
    ).status,
    200,
  );
  const messages = (await request(`/games/${game}/messages`, { actor: alice }))
    .data;
  assert.equal(messages[0].text, "See you on court.");
  assert.equal(messages[0].email, undefined);
  assert.equal(
    (await request(`/games/${game}/leave`, { actor: bob, body: {} })).status,
    200,
  );
  assert.equal(
    (await request(`/games/${game}/messages`, { actor: bob })).status,
    403,
  );
  assert.equal(
    platform.db
      .prepare("SELECT count(*) n FROM allocations WHERE source_id=?")
      .get(game).n,
    0,
  );
});
test("closed game rejects join, and concurrent host approvals cannot oversubscribe", async () => {
  const created = await request("/games", {
    actor: alice,
    body: {
      title: "Last place test",
      venue_id: "b1",
      date: tomorrow(),
      hour: 20,
      capacity: 2,
      skill: "All levels",
    },
  });
  const game = created.data.id;
  await request(`/games/${game}/close`, {
    actor: alice,
    body: { closed: true },
  });
  assert.equal(
    (await request(`/games/${game}/join`, { actor: bob, body: {} })).status,
    409,
  );
  await request(`/games/${game}/close`, {
    actor: alice,
    body: { closed: false },
  });
  await request(`/games/${game}/join`, { actor: bob, body: {} });
  await request(`/games/${game}/join`, { actor: umpire, body: {} });
  const results = await Promise.all(
    [bob.id, umpire.id].map((user_id) =>
      request(`/games/${game}/accept`, { actor: alice, body: { user_id } }),
    ),
  );
  assert.deepEqual(results.map((r) => r.status).sort(), [200, 409]);
});
test("academy application is private and approval is branch-scoped", async () => {
  const admission = (
    await request("/admissions", {
      actor: alice,
      body: { venue_id: "b1", plan: "Monthly programme" },
    })
  ).data;
  assert.equal(
    (
      await request(`/admin/admissions/${admission.id}/approve`, {
        actor: venue,
        body: {},
      })
    ).status,
    403,
  );
  assert.equal(
    (
      await request(`/admin/admissions/${admission.id}/approve`, {
        actor: academy,
        body: {},
      })
    ).status,
    200,
  );
  const own = (await request("/account", { actor: alice })).data;
  assert.equal(own.admissions[0].status, "approved");
  assert.equal(
    (await request("/account", { actor: bob })).data.admissions.length,
    0,
  );
  const other = (
    await request("/admissions", {
      actor: bob,
      body: { venue_id: "b2", plan: "Session package" },
    })
  ).data;
  assert.equal(
    (
      await request(`/admin/admissions/${other.id}/approve`, {
        actor: academy,
        body: {},
      })
    ).status,
    403,
  );
  const coach = await login("coach");
  assert.equal((await request('/teaching/feedback',{actor:coach,body:{admission_id:admission.id,text:'Before batch assignment.'}})).status,403);
  platform.db.prepare("INSERT INTO academy_members VALUES(?,?,?,'active',?)").run('feedback-fixture','foundation',alice.id,new Date().toISOString());
  assert.equal(
    (
      await request("/teaching/feedback", {
        actor: coach,
        body: { admission_id: admission.id, text: "Practise your split step." },
      })
    ).status,
    200,
  );
  assert.equal(
    (
      await request("/teaching/feedback", {
        actor: coach,
        body: { admission_id: other.id, text: "Must be rejected." },
      })
    ).status,
    403,
  );
  assert.equal(
    (await request("/account", { actor: alice })).data.feedback[0].text,
    "Practise your split step.",
  );
});
test("score version rejects stale updates and revoked umpire loses access immediately", async () => {
  let match = (await request("/catalog")).data.matches[0];
  assert.equal(
    (
      await request("/matches/m1/score", {
        actor: alice,
        body: { action: "a", version: match.version },
      })
    ).status,
    403,
  );
  const result = await request("/matches/m1/score", {
    actor: umpire,
    body: { action: "a", version: match.version },
  });
  assert.equal(result.status, 200);
  assert.equal(result.data.score_a, 19);
  assert.equal(
    (
      await request("/matches/m1/score", {
        actor: umpire,
        body: { action: "b", version: match.version },
      })
    ).status,
    409,
  );
  const undo = await request("/matches/m1/score", {
    actor: umpire,
    body: { action: "undo", version: result.data.version },
  });
  assert.equal(undo.data.score_a, 18);
  const grant = platform.db
    .prepare("SELECT id FROM grants WHERE user_id='umpire'")
    .get();
  await request(`/admin/grants/${grant.id}`, {
    actor: owner,
    method: "DELETE",
  });
  assert.equal(
    (
      await request("/matches/m1/score", {
        actor: umpire,
        body: { action: "a", version: undo.data.version },
      })
    ).status,
    403,
  );
});
test("profile persists own avatar/photo and rejects non-images and oversized dimensions", async () => {
  let result = await request("/me", {
    actor: alice,
    method: "PATCH",
    body: { name: "Alice Player", avatar: 4, photo: null },
  });
  assert.equal(result.data.avatar, 4);
  assert.equal(
    (
      await request("/me", {
        actor: alice,
        method: "PATCH",
        body: { name: "Alice", avatar: 99 },
      })
    ).status,
    400,
  );
  assert.equal(
    (
      await request("/me", {
        actor: alice,
        method: "PATCH",
        body: {
          name: "Alice",
          avatar: null,
          photo: "data:image/svg+xml;base64,PHN2Zz4=",
        },
      })
    ).status,
    400,
  );
  const png = new PNG({ width: 2, height: 2 });
  png.data.fill(255);
  const photo = `data:image/png;base64,${PNG.sync.write(png).toString("base64")}`;
  result = await request("/me", {
    actor: alice,
    method: "PATCH",
    body: { name: "Alice Player", avatar: null, photo },
  });
  assert.equal(result.status, 200);
  assert.ok(result.data.photo.startsWith("data:image/png;base64,"));
  assert.equal((await request("/me", { actor: bob })).data.photo, null);
});
test("cross-origin browser writes and unprivileged role appointments are rejected", async () => {
  assert.equal(
    (
      await request("/admin/grants", {
        actor: venue,
        body: { user_id: bob.id, role: "commerce", scope: "*" },
      })
    ).status,
    403,
  );
  assert.equal(
    (
      await request("/auth/logout", {
        actor: owner,
        body: {},
        origin: "https://untrusted.example",
      })
    ).status,
    403,
  );
  const response = await fetch(`${base}/api/admin/grants`, {
    method: "POST",
    headers: { Cookie: owner.cookie, "Content-Type": "application/json" },
    body: "{}",
  });
  assert.equal(response.status, 403);
});
test("committed records survive closing and reopening the SQLite database", () => {
  const dir = mkdtempSync(join(tmpdir(), "netz-persistence-"));
  const path = join(dir, "test.sqlite");
  try {
    let db = openDatabase(path, null);
    db.prepare("UPDATE products SET stock=7 WHERE id='p3'").run();
    db.close();
    db = openDatabase(path, null);
    assert.equal(
      db.prepare("SELECT stock FROM products WHERE id='p3'").get().stock,
      7,
    );
    db.close();
  } finally {
    rmSync(dir, { recursive: true, force: true });
  }
});
