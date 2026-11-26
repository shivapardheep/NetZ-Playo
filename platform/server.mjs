import http from "node:http";
import {
  randomBytes,
  createHash,
  scryptSync,
  timingSafeEqual,
} from "node:crypto";
import { readFileSync, existsSync, statSync } from "node:fs";
import { resolve, dirname, extname, sep } from "node:path";
import { fileURLToPath } from "node:url";
import { PNG } from "pngjs";
import { openDatabase, id, hash } from "./db.mjs";
import { createBookingService } from "./booking.mjs";
import { academyWebRoles, createAcademyOperations } from "./academy-operations.mjs";
import { createAcademyService } from "./academy.mjs";
import { createCompetitionService } from "./competition.mjs";

const root = dirname(fileURLToPath(import.meta.url));
const now = () => new Date().toISOString();
class Problem extends Error {
  constructor(status, message) {
    super(message);
    this.status = status;
  }
}
const fail = (status, message) => {
  throw new Problem(status, message);
};
const string = (v, min = 1, max = 200) =>
  typeof v === "string" && v.trim().length >= min && v.trim().length <= max
    ? v.trim()
    : fail(400, `Enter between ${min} and ${max} characters.`);
const integer = (v, min, max) =>
  Number.isInteger(v) && v >= min && v <= max
    ? v
    : fail(400, `Choose a number from ${min} to ${max}.`);
const choice = (v, options) =>
  options.includes(v) ? v : fail(400, "Choose a supported option.");
const digest = (v) => createHash("sha256").update(v).digest("hex");
function date(v, future = false, hour = 23) {
  if (
    typeof v !== "string" ||
    !/^\d{4}-\d{2}-\d{2}$/.test(v) ||
    !Number.isFinite(Date.parse(v)) ||
    new Date(v).toISOString().slice(0, 10) !== v
  )
    fail(400, "Choose a valid date.");
  if (
    future &&
    (Date.parse(`${v}T${String(hour).padStart(2, "0")}:00:00+05:30`) <=
      Date.now() ||
      Date.parse(v) > Date.now() + 90 * 86400000)
  )
    fail(400, "Choose a future time within 90 days.");
  return v;
}
export function createPlatform({
  database = resolve(root, "data/netz.sqlite"),
  credentials = resolve(root, "data/LOCAL_ACCOUNTS.txt"),
  bookingClock = Date.now,
  academyClock = Date.now,
} = {}) {
  const db = openDatabase(database, credentials);
  const get = (sql, ...args) => db.prepare(sql).get(...args);
  const all = (sql, ...args) => db.prepare(sql).all(...args);
  const run = (sql, ...args) => db.prepare(sql).run(...args);
  const exists = (table, key) =>
    get(`SELECT * FROM ${table} WHERE id=?`, key) ||
    fail(404, "This item could not be found.");
  const transaction = (fn) => {
    if (db.isTransaction) return fn(); // Inner service writes share the outer rollback boundary.
    db.exec("BEGIN IMMEDIATE");
    try {
      const result = fn();
      db.exec("COMMIT");
      return result;
    } catch (e) {
      db.exec("ROLLBACK");
      throw e;
    }
  };
  const audit = (actor, action, resource, detail = {}) =>
    run(
      "INSERT INTO audit VALUES(?,?,?,?,?,?)",
      id(),
      actor,
      action,
      resource,
      JSON.stringify(detail),
      now(),
    );
  const notify = (user, title, body) =>
    run(
      "INSERT INTO notifications VALUES(?,?,?,?,?)",
      id(),
      user,
      title,
      body,
      now(),
    );
  const grants = (user) =>
    all("SELECT id,role,scope FROM grants WHERE user_id=?", user);
  const has = (user, role, scope = "*") =>
    !!get(
      "SELECT id FROM grants WHERE user_id=? AND role=? AND (scope=? OR scope=?)",
      user,
      role,
      scope,
      "*",
    );
  const requireRole = (user, role, scope = "*") => {
    if (!has(user.id, role, scope))
      fail(403, "Your account does not have access to this action.");
  };
  const publicUser = (user) => ({
    id: user.id,
    name: user.name,
    email: user.email,
    avatar: user.avatar,
    photo: user.photo,
    grants: grants(user.id),
  });
  const limit = new Map();
  function throttle(key, max = 20) {
    const previous = limit.get(key);
    const current =
      previous && previous.until > Date.now()
        ? previous
        : { count: 0, until: Date.now() + 60000 };
    current.count++;
    limit.set(key, current);
    if (limit.size > 10000)
      for (const [k, v] of limit) if (v.until < Date.now()) limit.delete(k);
    if (current.count > max)
      fail(429, "Please wait a minute before trying again.");
  }
  function session(req, required = true) {
    const cookies = Object.fromEntries(
      (req.headers.cookie || "").split(";").map((c) => c.trim().split("=")),
    );
    const bearer = req.headers.authorization?.startsWith("Bearer ")
      ? req.headers.authorization.slice(7)
      : null;
    const token = bearer || cookies.netz_session;
    const record =
      token &&
      get(
        "SELECT users.*,sessions.kind FROM sessions JOIN users ON users.id=sessions.user_id WHERE token=? AND expires>?",
        digest(token),
        Date.now(),
      );
    if (!record && required) fail(401, "Sign in to continue.");
    if (record) record.viaCookie = !bearer;
    return record || null;
  }
  function admin(req) {
    const user = session(req);
    if (
      user.kind !== "admin" ||
      !user.viaCookie ||
      !grants(user.id).some((g) =>
        [
          "super_admin",
          "academy_admin",
          "venue_admin",
          "academy",
          "venue",
          "commerce",
          ...academyWebRoles,
        ].includes(g.role),
      )
    )
      fail(403, "Sign in through the web administration portal.");
    return user;
  }
  function scopeAllowed(user, role, scope) {
    if (!has(user.id, role, scope) && !has(user.id, "super_admin"))
      fail(403, "This branch is outside your access.");
  }
  const gameRows = (user) =>
    all(
      `SELECT games.*,venues.name venue,users.name host,(SELECT count(*) FROM members WHERE game_id=games.id AND status='accepted') players FROM games JOIN users ON users.id=games.host_id JOIN venues ON venues.id=games.venue_id ORDER BY games.date,games.hour`,
    ).map((g) => ({
      ...g,
      membership: user
        ? get(
            "SELECT status FROM members WHERE game_id=? AND user_id=?",
            g.id,
            user.id,
          )?.status || null
        : null,
      is_host: user?.id === g.host_id,
    }));
  const ownBookings = (user) =>
    all(
      "SELECT bookings.*,venues.name venue,q.policy accepted_policy FROM bookings JOIN venues ON venues.id=bookings.venue_id LEFT JOIN booking_acceptances a ON a.booking_id=bookings.id LEFT JOIN booking_quotes q ON q.id=a.quote_id WHERE bookings.user_id=? ORDER BY bookings.created DESC",
      user,
    ).map(({ accepted_policy, ...booking }) => ({
      ...booking,
      terms: accepted_policy ? JSON.parse(accepted_policy) : null,
    }));
  const ownOrders = (user) =>
    all("SELECT * FROM orders WHERE user_id=? ORDER BY created DESC", user).map(
      (o) => ({
        ...o,
        lines: all("SELECT * FROM order_lines WHERE order_id=?", o.id),
      }),
    );
  function member(user, game) {
    if (
      !get(
        "SELECT 1 FROM members WHERE game_id=? AND user_id=? AND status='accepted'",
        game,
        user.id,
      )
    )
      fail(403, "Only accepted participants can access this conversation.");
  }
  function once(req, user, op, body, fn) {
    const key = string(req.headers["idempotency-key"], 8, 100);
    return transaction(() => {
      const previous = get(
        "SELECT * FROM idempotency WHERE user_id=? AND operation=? AND key=?",
        user.id,
        op,
        key,
      );
      if (previous) {
        if (previous.body !== JSON.stringify(body))
          fail(409, "This request key was already used for different details.");
        return JSON.parse(previous.result);
      }
      const result = fn();
      run(
        "INSERT INTO idempotency VALUES(?,?,?,?,?)",
        user.id,
        op,
        key,
        JSON.stringify(body),
        JSON.stringify(result),
      );
      return result;
    });
  }
  const bookingService = createBookingService({
    db,
    once,
    transaction,
    exists,
    fail,
    string,
    integer,
    date,
    audit,
    notify,
    clock: bookingClock,
  });
  const academyService = createAcademyService({
    onAdmission: (actor, memberId) => academyOperations.admissionDocuments(actor, memberId),
    db,
    once,
    clock: academyClock,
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
  });
  const academyOperations = createAcademyOperations({db,has,fail,string,integer,date,admin,session,transaction,audit,notify}, academyService);
  const competitionService = createCompetitionService({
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
  });
  bookingService.expire();
  async function api(req, res, path, body, url) {
    bookingService.expire();
    const method = req.method;
    if (
      path.startsWith("/api/competition/") ||
      path.startsWith("/api/admin/competition")
    ) {
      if (path.includes("/umpire/"))
        throttle(`umpire:${req.socket.remoteAddress}`, 600);
      return competitionService.handle(req, path, body);
    }
    if (path.startsWith("/api/admin/academy-operations") || path.startsWith("/api/academy/documents/") || path.startsWith("/api/academy/teaching/documents")) return academyOperations.handle(req,path,body);
    if (
      path.startsWith("/api/academy/") ||
      path.startsWith("/api/admin/academy")
    ) {
      const result = academyService.handle(req, path, body);
      if (/^\/api\/admin\/academy\/members\/[^/]+\/decision$/.test(path) && method === "POST" && body.status === "active") {
        const member=get("SELECT user_id FROM academy_members WHERE id=?",path.split("/").at(-2));
        await academyOperations.finishDocuments(member.user_id);
      }
      return result;
    }
    if (path === "/api/health")
      return { status: "ok", mode: "local-development", payments: "disabled" };
    if (
      method === "POST" &&
      ["/api/auth/login", "/api/auth/register", "/api/admin/login"].includes(
        path,
      )
    ) {
      throttle(`auth:${req.socket.remoteAddress}`, 30);
      const email = string(body.email, 5, 254).toLowerCase();
      if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email))
        fail(400, "Enter a valid email address.");
      const password = string(body.password, 10, 128);
      let user;
      if (path === "/api/auth/register") {
        if (body.accepted !== true || body.adult !== true)
          fail(
            400,
            "Confirm you are 18 or older and accept the local preview terms. Guardian onboarding is not available yet.",
          );
        if (get("SELECT id FROM users WHERE email=?", email))
          fail(409, "An account with this email already exists.");
        const userId = id();
        const name = string(body.name, 2, 60);
        transaction(() => {
          run(
            "INSERT INTO users(id,name,email,password,created) VALUES(?,?,?,?,?)",
            userId,
            name,
            email,
            hash(password),
            now(),
          );
          run(
            "INSERT INTO acceptance VALUES(?,?,?)",
            userId,
            "local-preview-v1",
            now(),
          );
          notify(
            userId,
            "Welcome to Net Z",
            "Your local account is ready. Choose your profile picture and explore.",
          );
        });
        user = exists("users", userId);
      } else {
        user = get("SELECT * FROM users WHERE email=?", email);
        const [salt, expected] = (
          user?.password || hash("nonexistent-account")
        ).split(":");
        if (
          !timingSafeEqual(
            scryptSync(password, salt, 64),
            Buffer.from(expected, "hex"),
          ) ||
          !user
        )
          fail(401, "Email or password is incorrect.");
      }
      const isAdmin = path === "/api/admin/login";
      if (
        isAdmin &&
        !grants(user.id).some((g) =>
          [
            "super_admin",
            "academy_admin",
            "venue_admin",
            "academy",
            "venue",
            "commerce",
            ...academyWebRoles,
          ].includes(g.role),
        )
      )
        fail(403, "This account has no web administration assignment.");
      const token = randomBytes(32).toString("base64url");
      run("DELETE FROM sessions WHERE expires<=?", Date.now());
      run(
        "INSERT INTO sessions VALUES(?,?,?,?)",
        digest(token),
        user.id,
        isAdmin ? "admin" : "personal",
        Date.now() + 8 * 3600000,
      );
      res.setHeader(
        "Set-Cookie",
        `netz_session=${token}; HttpOnly; SameSite=Strict; Path=/; Max-Age=28800`,
      );
      return { user: publicUser(user), ...(isAdmin ? {} : { token }) };
    }
    if (path === "/api/auth/logout" && method === "POST") {
      const user = session(req, false);
      const token =
        req.headers.authorization?.slice(7) ||
        (req.headers.cookie || "").match(/netz_session=([^;]+)/)?.[1];
      if (user && token)
        run("DELETE FROM sessions WHERE token=?", digest(token));
      res.setHeader(
        "Set-Cookie",
        "netz_session=; HttpOnly; SameSite=Strict; Path=/; Max-Age=0",
      );
      return { ok: true };
    }
    if (path === "/api/me" && method === "GET") return publicUser(session(req));
    if (path === "/api/me" && method === "PATCH") {
      const user = session(req);
      const name = string(body.name, 2, 60);
      const avatar = body.avatar == null ? null : integer(body.avatar, 0, 5);
      let photo = user.photo;
      if (body.photo !== undefined) {
        if (body.photo === null) photo = null;
        else {
          if (
            typeof body.photo !== "string" ||
            body.photo.length > 1400000 ||
            !body.photo.startsWith("data:image/png;base64,")
          )
            fail(400, "Choose a PNG image smaller than 1 MB.");
          const data = Buffer.from(body.photo.split(",")[1], "base64");
          if (
            data.length < 24 ||
            data.subarray(0, 8).toString("hex") !== "89504e470d0a1a0a" ||
            data.readUInt32BE(16) > 768 ||
            data.readUInt32BE(20) > 768
          )
            fail(400, "Profile images must be PNG, at most 768 × 768 pixels.");
          try {
            const decoded = PNG.sync.read(data, { checkCRC: true });
            photo = `data:image/png;base64,${PNG.sync.write(decoded).toString("base64")}`;
          } catch {
            fail(400, "The image could not be decoded. Please choose another.");
          }
        }
      }
      transaction(() => {
      run(
        "UPDATE users SET name=?,avatar=?,photo=? WHERE id=?",
        name,
        avatar,
        photo,
        user.id,
      );
      if (photo !== user.photo || avatar !== user.avatar) run("UPDATE academy_documents SET pdf=zeroblob(0) WHERE student_id=?",user.id);
      });
      await academyOperations.finishDocuments(user.id);
      return publicUser(exists("users", user.id));
    }
    if (path === "/api/catalog" && method === "GET")
      return {
        academy: academyService.publicCatalog(),
        venues: all("SELECT * FROM venues"),
        products: all("SELECT * FROM products"),
        games: gameRows(session(req, false)),
        tournaments: all(
          "SELECT tournaments.*,venues.name venue FROM tournaments JOIN venues ON venues.id=tournaments.venue_id",
        ),
        matches: all(
          "SELECT id,tournament_id,team_a,team_b,score_a,score_b,version,status FROM matches",
        ),
        mode: "local-development",
      };
    if (path === "/api/availability" && method === "GET") {
      const venue = exists("venues", string(url.searchParams.get("venue")));
      const day = date(url.searchParams.get("date"));
      return {
        venue,
        date: day,
        blocked: all(
          "SELECT court,hour,kind FROM allocations WHERE venue_id=? AND date=?",
          venue.id,
          day,
        ),
      };
    }
    if (path === "/api/account" && method === "GET") {
      const user = session(req);
      return {
        academy: {...academyService.own(user), documents: academyOperations.docsFor(user.id)},
        competition: competitionService.own(user),
        bookings: ownBookings(user.id),
        holds: bookingService.active(user.id),
        orders: ownOrders(user.id),
        admissions: all(
          "SELECT admissions.*,venues.name venue FROM admissions JOIN venues ON venues.id=admissions.venue_id WHERE user_id=?",
          user.id,
        ),
        attendance: all(
          "SELECT attendance.* FROM attendance JOIN admissions ON admissions.id=attendance.admission_id WHERE admissions.user_id=?",
          user.id,
        ),
        feedback: all(
          "SELECT feedback.* FROM feedback JOIN admissions ON admissions.id=feedback.admission_id WHERE admissions.user_id=? ORDER BY feedback.created DESC",
          user.id,
        ),
        notifications: all(
          "SELECT * FROM notifications WHERE user_id=? ORDER BY created DESC LIMIT 100",
          user.id,
        ),
        support: all(
          "SELECT * FROM support WHERE user_id=? ORDER BY created DESC",
          user.id,
        ),
      };
    }
    if (path === "/api/booking-quotes" && method === "POST")
      return bookingService.quote(req, session(req), body);
    if (path === "/api/booking-holds" && method === "POST")
      return bookingService.hold(req, session(req), body);
    const holdRoute = path.match(/^\/api\/booking-holds\/([^/]+)(\/release)?$/);
    if (holdRoute && method === "GET" && !holdRoute[2])
      return bookingService.read(session(req), holdRoute[1]);
    if (holdRoute && method === "POST" && holdRoute[2])
      return bookingService.release(session(req), holdRoute[1]);
    if (path === "/api/bookings" && method === "POST")
      return bookingService.confirm(req, session(req), body);
    let match = path.match(/^\/api\/bookings\/([^/]+)\/cancel$/);
    if (match && method === "POST") {
      const user = session(req);
      return transaction(() => {
        const booking = exists("bookings", match[1]);
        if (booking.user_id !== user.id)
          fail(403, "This booking belongs to another account.");
        if (booking.status !== "cancelled") {
          run("UPDATE bookings SET status='cancelled' WHERE id=?", booking.id);
          run(
            "DELETE FROM allocations WHERE source_id=? AND kind=?",
            booking.id,
            "booking",
          );
          audit(user.id, "booking.cancelled", booking.id);
          notify(
            user.id,
            "Demo reservation cancelled",
            "No payment or refund was involved.",
          );
        }
        return { ok: true };
      });
    }
    if (path === "/api/games" && method === "POST") {
      const user = session(req);
      return once(req, user, "game", body, () => {
        const venue = exists("venues", string(body.venue_id));
        const hour = integer(body.hour, 6, 21);
        const day = date(body.date, true, hour);
        const gameId = id();
        run(
          "INSERT INTO games(id,host_id,title,venue_id,date,hour,capacity,skill,created) VALUES(?,?,?,?,?,?,?,?,?)",
          gameId,
          user.id,
          string(body.title, 3, 80),
          venue.id,
          day,
          hour,
          integer(body.capacity, 2, 20),
          choice(body.skill, [
            "All levels",
            "Beginner",
            "Intermediate",
            "Advanced",
          ]),
          now(),
        );
        run("INSERT INTO members VALUES(?,?,?)", gameId, user.id, "accepted");
        audit(user.id, "game.created", gameId);
        return { id: gameId };
      });
    }
    match = path.match(
      /^\/api\/games\/([^/]+)\/(join|members|accept|close|leave|messages)$/,
    );
    if (match) {
      const user = session(req);
      const game = exists("games", match[1]);
      const action = match[2];
      if (action === "join" && method === "POST")
        return transaction(() => {
          if (game.closed) fail(409, "The host has closed this game.");
          if (
            Date.parse(
              `${game.date}T${String(game.hour).padStart(2, "0")}:00:00+05:30`,
            ) <= Date.now()
          )
            fail(409, "This game has already started.");
          if (
            get(
              "SELECT count(*) count FROM members WHERE game_id=? AND status='accepted'",
              game.id,
            ).count >= game.capacity
          )
            fail(409, "This game is full.");
          run(
            "INSERT INTO members VALUES(?,?,?) ON CONFLICT DO NOTHING",
            game.id,
            user.id,
            "pending",
          );
          notify(
            game.host_id,
            "A player requested to join",
            `${user.name} would like to join ${game.title}.`,
          );
          return {
            status: get(
              "SELECT status FROM members WHERE game_id=? AND user_id=?",
              game.id,
              user.id,
            ).status,
          };
        });
      if (action === "members" && method === "GET") {
        member(user, game.id);
        return all(
          "SELECT users.id,users.name,users.avatar,members.status FROM members JOIN users ON users.id=members.user_id WHERE game_id=? AND (status=? OR ?=?)",
          game.id,
          "accepted",
          user.id,
          game.host_id,
        );
      }
      if (action === "accept" && method === "POST")
        return transaction(() => {
          if (game.host_id !== user.id)
            fail(403, "Only this game’s host can approve players.");
          if (game.closed)
            fail(409, "Reopen the game before accepting players.");
          const target = string(body.user_id);
          const membership = get(
            "SELECT status FROM members WHERE game_id=? AND user_id=?",
            game.id,
            target,
          );
          if (!membership) fail(404, "No join request exists.");
          if (membership.status === "accepted") return { ok: true };
          if (
            get(
              "SELECT count(*) count FROM members WHERE game_id=? AND status='accepted'",
              game.id,
            ).count >= game.capacity
          )
            fail(409, "This game is full.");
          run(
            "UPDATE members SET status='accepted' WHERE game_id=? AND user_id=?",
            game.id,
            target,
          );
          notify(
            target,
            "You’re in!",
            `Your request to join ${game.title} was accepted.`,
          );
          return { ok: true };
        });
      if (action === "close" && method === "POST") {
        if (game.host_id !== user.id)
          fail(403, "Only the host can change the game.");
        if (typeof body.closed !== "boolean")
          fail(400, "Set the closed state.");
        run(
          "UPDATE games SET closed=? WHERE id=?",
          body.closed ? 1 : 0,
          game.id,
        );
        return { ok: true };
      }
      if (action === "leave" && method === "POST") {
        if (user.id === game.host_id)
          fail(409, "The host cannot leave. Close the game instead.");
        run(
          "DELETE FROM members WHERE game_id=? AND user_id=?",
          game.id,
          user.id,
        );
        return { ok: true };
      }
      if (action === "messages") {
        member(user, game.id);
        if (method === "GET")
          return all(
            "SELECT messages.id,messages.text,messages.created,users.name FROM messages JOIN users ON users.id=messages.user_id WHERE game_id=? ORDER BY messages.created LIMIT 200",
            game.id,
          );
        if (method === "POST") {
          throttle(`chat:${user.id}`, 30);
          const text = string(body.text, 1, 1000);
          run(
            "INSERT INTO messages VALUES(?,?,?,?,?)",
            id(),
            game.id,
            user.id,
            text,
            now(),
          );
          return { ok: true };
        }
      }
    }
    if (path === "/api/orders" && method === "POST") {
      const user = session(req);
      return once(req, user, "order", body, () => {
        const fulfilment = choice(body.fulfilment, ["collection", "delivery"]);
        const venue = exists("venues", string(body.venue_id));
        const address =
          fulfilment === "delivery" ? string(body.address, 15, 500) : "";
        if (
          !Array.isArray(body.items) ||
          body.items.length < 1 ||
          body.items.length > 20
        )
          fail(400, "Add between 1 and 20 products.");
        const seen = new Set();
        let total = 0;
        const lines = body.items.map((item) => {
          const product = exists("products", string(item.product_id));
          if (seen.has(product.id))
            fail(400, "Combine duplicate product quantities.");
          seen.add(product.id);
          const quantity = integer(item.quantity, 1, 10);
          if (product.stock < quantity)
            fail(409, `${product.name} has insufficient stock.`);
          total += product.price * quantity;
          return { ...product, quantity };
        });
        const orderId = id();
        run(
          "INSERT INTO orders VALUES(?,?,?,?,?,?,?,?)",
          orderId,
          user.id,
          total,
          fulfilment,
          address,
          venue.id,
          "demo_placed",
          now(),
        );
        for (const p of lines) {
          run(
            "INSERT INTO order_lines VALUES(?,?,?,?,?)",
            orderId,
            p.id,
            p.name,
            p.quantity,
            p.price,
          );
          run(
            "UPDATE products SET stock=stock-?,version=version+1 WHERE id=?",
            p.quantity,
            p.id,
          );
        }
        audit(user.id, "order.created", orderId);
        notify(
          user.id,
          "Demo order placed",
          "Your order is visible to the store manager. No payment or shipment has been created.",
        );
        return exists("orders", orderId);
      });
    }
    if (path === "/api/admissions" && method === "POST") {
      const user = session(req);
      const venue = exists("venues", string(body.venue_id));
      const plan = choice(body.plan, ["Monthly programme", "Session package"]);
      if (
        get(
          "SELECT id FROM admissions WHERE user_id=? AND venue_id=?",
          user.id,
          venue.id,
        )
      )
        fail(409, "You already have an application at this academy.");
      const admissionId = id();
      run(
        "INSERT INTO admissions VALUES(?,?,?,?,?,?)",
        admissionId,
        user.id,
        venue.id,
        plan,
        "requested",
        now(),
      );
      return { id: admissionId, status: "requested" };
    }
    match = path.match(/^\/api\/tournaments\/([^/]+)\/entries$/);
    if (match && method === "POST") {
      const user = session(req);
      exists("tournaments", match[1]);
      run(
        "INSERT INTO entries VALUES(?,?,?) ON CONFLICT DO NOTHING",
        match[1],
        user.id,
        now(),
      );
      return { status: "interest_registered" };
    }
    match = path.match(/^\/api\/matches\/([^/]+)\/score$/);
    if (match && method === "POST") {
      const user = session(req);
      requireRole(user, "umpire", match[1]);
      return transaction(() => {
        const game = exists("matches", match[1]);
        if (body.version !== game.version)
          fail(
            409,
            "The score changed on another device. Refresh before scoring.",
          );
        const history = JSON.parse(game.history);
        let a = game.score_a,
          b = game.score_b;
        if (body.action === "undo") {
          const previous = history.pop();
          if (!previous) fail(409, "There is no point to undo.");
          [a, b] = previous;
        } else {
          choice(body.action, ["a", "b"]);
          if (game.status === "completed")
            fail(
              409,
              "This demo game has finished. Undo the last point to correct it.",
            );
          history.push([a, b]);
          if (body.action === "a") a++;
          else b++;
        }
        const completed =
          (Math.max(a, b) >= 21 && Math.abs(a - b) >= 2) ||
          Math.max(a, b) >= 30;
        run(
          "UPDATE matches SET score_a=?,score_b=?,version=version+1,status=?,history=? WHERE id=?",
          a,
          b,
          completed ? "completed" : "live",
          JSON.stringify(history),
          game.id,
        );
        audit(user.id, "score.updated", game.id, { a, b });
        return {
          id: game.id,
          score_a: a,
          score_b: b,
          version: game.version + 1,
          status: completed ? "completed" : "live",
        };
      });
    }
    if (path === "/api/support" && method === "POST") {
      const user = session(req);
      throttle(`support:${user.id}`, 5);
      const ticket = id();
      run(
        "INSERT INTO support VALUES(?,?,?,?,?)",
        ticket,
        user.id,
        string(body.text, 10, 2000),
        "open",
        now(),
      );
      return { id: ticket };
    }
    if (path === "/api/teaching" && method === "GET") {
      const user = session(req);
      return all(
        "SELECT admissions.*,users.name,venues.name venue FROM admissions JOIN users ON users.id=admissions.user_id JOIN venues ON venues.id=admissions.venue_id WHERE admissions.status='approved' AND EXISTS(SELECT 1 FROM academy_members m JOIN academy_batches b ON b.id=m.batch_id WHERE m.status='active' AND m.user_id=admissions.user_id AND b.venue_id=admissions.venue_id AND b.coach_id=?)", user.id,
      ).filter(a => has(user.id, "coach", a.venue_id));
    }
    if (path === "/api/teaching/feedback" && method === "POST") {
      const user = session(req);
      const admission = exists("admissions", string(body.admission_id));
      requireRole(user, "coach", admission.venue_id);
      if (admission.status !== "approved" || !get("SELECT 1 FROM academy_members m JOIN academy_batches b ON b.id=m.batch_id WHERE m.user_id=? AND m.status='active' AND b.coach_id=? AND b.venue_id=?",admission.user_id,user.id,admission.venue_id)) fail(403,"Choose a student in your assigned batch.");
      run(
        "INSERT INTO feedback VALUES(?,?,?,?,?)",
        id(),
        admission.id,
        user.id,
        string(body.text, 5, 2000),
        now(),
      );
      notify(
        admission.user_id,
        "New coach feedback",
        "Your coach has shared a training note.",
      );
      return { ok: true };
    }
    if (path.startsWith("/api/admin/")) {
      const user = admin(req);
      if (path === "/api/admin/overview" && method === "GET") {
        const isSuper = has(user.id, "super_admin"),
          isAcademyTier = has(user.id, "academy_admin"),
          isVenueTier = has(user.id, "venue_admin");
        const venueScope = (v) =>
          isSuper || isVenueTier || has(user.id, "venue", v);
        const academyScope = (v) =>
          isSuper || isAcademyTier || has(user.id, "academy", v);
        const branchesAdmin =
          isSuper || isAcademyTier || isVenueTier
            ? all("SELECT * FROM venues ORDER BY name").map((v) => ({
                ...v,
                owners: all(
                  "SELECT g.id grant_id,u.id,u.name,u.email,g.role FROM grants g JOIN users u ON u.id=g.user_id WHERE g.scope=? AND g.role IN ('branch_manager','chief_coach','venue','academy') ORDER BY g.role,u.name",
                  v.id,
                ),
                enrolled:
                  get(
                    "SELECT count(*) n FROM academy_members m JOIN academy_batches b ON b.id=m.batch_id WHERE b.venue_id=? AND m.status='active'",
                    v.id,
                  )?.n || 0,
                open_fee_requests:
                  get(
                    "SELECT count(*) n FROM academy_fee_requests WHERE venue_id=? AND status='requested'",
                    v.id,
                  )?.n || 0,
              }))
            : [];
        return {
          academy_operations: academyOperations.workspace(user),
          academy: academyService.workspace(user, true),
          competition: competitionService.workspace(user, true),
          user: publicUser(user),
          notifications: all(
            "SELECT * FROM notifications WHERE user_id=? ORDER BY created DESC LIMIT 40",
            user.id,
          ),
          branches_admin: branchesAdmin,
          venues: all("SELECT * FROM venues").filter(
            (v) => venueScope(v.id) || academyScope(v.id),
          ),
          bookings: all(
            "SELECT bookings.*,users.name,venues.name venue FROM bookings JOIN users ON users.id=bookings.user_id JOIN venues ON venues.id=bookings.venue_id ORDER BY created DESC",
          ).filter((b) => venueScope(b.venue_id)),
          holds: all(
            "SELECT h.id,h.expires,q.venue_id,q.court,q.date,q.hour,q.amount,v.name venue,u.name FROM booking_holds h JOIN booking_quotes q ON q.id=h.quote_id JOIN venues v ON v.id=q.venue_id JOIN users u ON u.id=h.user_id WHERE h.status='active' ORDER BY h.expires",
          ).filter((h) => venueScope(h.venue_id)),
          admissions: all(
            "SELECT admissions.*,users.name,venues.name venue FROM admissions JOIN users ON users.id=admissions.user_id JOIN venues ON venues.id=admissions.venue_id",
          ).filter((a) => academyScope(a.venue_id)),
          orders:
            has(user.id, "commerce") || isSuper
              ? all(
                  "SELECT orders.*,users.name FROM orders JOIN users ON users.id=orders.user_id ORDER BY created DESC",
                ).map((o) => ({
                  ...o,
                  lines: all(
                    "SELECT * FROM order_lines WHERE order_id=?",
                    o.id,
                  ),
                }))
              : [],
          products:
            has(user.id, "commerce") || isSuper
              ? all("SELECT * FROM products")
              : [],
          users: isSuper
            ? all("SELECT id,name,email FROM users ORDER BY name").map((u) => ({
                ...u,
                grants: grants(u.id),
              }))
            : isAcademyTier || isVenueTier
              ? all("SELECT id,name,email FROM users ORDER BY name").map((u) => ({
                  ...u,
                  grants: grants(u.id).filter((g) =>
                    isAcademyTier
                      ? ["branch_manager", "chief_coach", "academy", "head_coach", "admission_staff"].includes(g.role)
                      : g.role === "venue",
                  ),
                }))
              : [],
          audit: isSuper
            ? all(
                "SELECT a.*,coalesce(u.name,a.actor_id) actor_name FROM audit a LEFT JOIN users u ON u.id=a.actor_id ORDER BY a.created DESC LIMIT 100",
              )
            : [],
          support: isSuper
            ? all(
                "SELECT support.*,users.name FROM support JOIN users ON users.id=support.user_id ORDER BY created DESC",
              )
            : [],
        };
      }
      match = path.match(/^\/api\/admin\/admissions\/([^/]+)\/approve$/);
      if (match && method === "POST") {
        const admission = exists("admissions", match[1]);
        requireRole(user, "academy", admission.venue_id);
        return transaction(() => {
          run(
            "UPDATE admissions SET status='approved' WHERE id=?",
            admission.id,
          );
          audit(user.id, "admission.approved", admission.id);
          notify(
            admission.user_id,
            "Academy application approved",
            "Your academy workspace is available. This demo approval does not purchase training or reserve a class seat.",
          );
          return { ok: true };
        });
      }
      if (path === "/api/admin/attendance" && method === "POST") {
        const admission = exists("admissions", string(body.admission_id));
        requireRole(user, "academy", admission.venue_id);
        if (admission.status !== "approved")
          fail(409, "Approve the application first.");
        const day = date(body.date);
        const status = choice(body.status, [
          "present",
          "absent",
          "approved_leave",
        ]);
        transaction(() => {
          run(
            "INSERT INTO attendance VALUES(?,?,?,?) ON CONFLICT(admission_id,date) DO UPDATE SET status=excluded.status,actor_id=excluded.actor_id",
            admission.id,
            day,
            status,
            user.id,
          );
          audit(user.id, "attendance.recorded", admission.id, { day, status });
        });
        return { ok: true };
      }
      match = path.match(/^\/api\/admin\/products\/([^/]+)$/);
      if (match && method === "PATCH") {
        requireRole(user, "commerce");
        return transaction(() => {
          const product = exists("products", match[1]);
          if (body.version !== product.version)
            fail(409, "This product changed. Refresh before saving.");
          const name = string(body.name, 3, 80),
            price = integer(body.price, 100, 100000000),
            stock = integer(body.stock, 0, 100000);
          run(
            "UPDATE products SET name=?,price=?,stock=?,version=version+1 WHERE id=?",
            name,
            price,
            stock,
            product.id,
          );
          audit(user.id, "product.updated", product.id, { name, price, stock });
          return exists("products", product.id);
        });
      }
      match = path.match(/^\/api\/admin\/orders\/([^/]+)\/fulfil$/);
      if (match && method === "POST") {
        requireRole(user, "commerce");
        const order = exists("orders", match[1]);
        const next =
          order.fulfilment === "collection"
            ? "ready_for_collection"
            : "demo_dispatched";
        if (order.status !== "demo_placed")
          fail(409, "This order has already been processed.");
        transaction(() => {
          run("UPDATE orders SET status=? WHERE id=?", next, order.id);
          audit(user.id, "order.fulfilled", order.id);
          notify(
            order.user_id,
            "Demo order updated",
            next === "ready_for_collection"
              ? "Ready for collection in this local simulation."
              : "Delivery dispatch simulated; no courier was booked.",
          );
        });
        return { ok: true };
      }
      if (path === "/api/admin/blocks" && method === "POST") {
        const venue = exists("venues", string(body.venue_id));
        requireRole(user, "venue", venue.id);
        const court = integer(body.court, 1, venue.courts),
          hour = integer(body.hour, 6, 21),
          day = date(body.date, true, hour);
        return transaction(() => {
          if (
            get(
              "SELECT id FROM allocations WHERE venue_id=? AND court=? AND date=? AND hour=?",
              venue.id,
              court,
              day,
              hour,
            )
          )
            fail(
              409,
              "This slot is already allocated. Resolve the existing booking first.",
            );
          const block = id();
          run(
            "INSERT INTO allocations VALUES(?,?,?,?,?,?,?)",
            block,
            venue.id,
            court,
            day,
            hour,
            "maintenance",
            block,
          );
          audit(user.id, "court.blocked", block);
          return { id: block };
        });
      }
      if (path === "/api/admin/accounts" && method === "POST") {
        requireRole(user, "super_admin");
        const role = choice(body.role, [
          "academy_admin",
          "venue_admin",
          "commerce",
        ]);
        const name = string(body.name, 2, 60),
          email = string(body.email, 5, 254).toLowerCase(),
          password = string(body.password, 10, 128);
        if (!/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email))
          fail(400, "Enter a valid account email.");
        return transaction(() => {
          if (get("SELECT id FROM users WHERE email=?", email))
            fail(409, "This email already has an account.");
          const uid = id();
          run(
            "INSERT INTO users(id,name,email,password,created) VALUES(?,?,?,?,?)",
            uid,
            name,
            email,
            hash(password),
            now(),
          );
          run("INSERT INTO grants VALUES(?,?,?,?)", id(), uid, role, "*");
          audit(user.id, "admin.account.created", uid, { role, email });
          notify(
            uid,
            "Admin access granted",
            `Your ${role.replaceAll("_", " ")} workspace is ready.`,
          );
          return { id: uid, role };
        });
      }
      if (path === "/api/admin/branches" && method === "POST") {
        const isSuper = has(user.id, "super_admin"),
          isAcademyTier = has(user.id, "academy_admin"),
          isVenueTier = has(user.id, "venue_admin");
        if (!isSuper && !isAcademyTier && !isVenueTier)
          fail(403, "Academy admin, venue admin, or owner access required.");
        const name = string(body.name, 3, 80),
          area = string(body.area, 2, 80),
          courts = integer(body.courts ?? 4, 1, 24),
          priceRupees = integer(body.price_rupees ?? 500, 100, 10000),
          desc =
            typeof body.description === "string" && body.description.trim()
              ? string(body.description, 5, 240)
              : `Indoor badminton · ${courts} courts · ${area}`;
        const ownerEmail =
          typeof body.owner_email === "string" && body.owner_email.trim()
            ? string(body.owner_email, 5, 254).toLowerCase()
            : null;
        if (ownerEmail && !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(ownerEmail))
          fail(400, "Enter a valid owner email.");
        return transaction(() => {
          const branchId = id();
          run(
            "INSERT INTO venues VALUES(?,?,?,?,?,?)",
            branchId,
            name,
            area,
            courts,
            priceRupees * 100,
            desc,
          );
          let assignedOwnerId = null;
          if (ownerEmail || body.owner_user_id) {
            const ownerRole = isVenueTier && !isAcademyTier && !isSuper
              ? "venue"
              : "branch_manager";
            if (body.owner_user_id) {
              assignedOwnerId = exists("users", string(body.owner_user_id)).id;
            } else {
              const existing = get(
                "SELECT id FROM users WHERE email=?",
                ownerEmail,
              );
              if (existing) {
                assignedOwnerId = existing.id;
              } else {
                assignedOwnerId = id();
                run(
                  "INSERT INTO users(id,name,email,password,created) VALUES(?,?,?,?,?)",
                  assignedOwnerId,
                  string(body.owner_name, 2, 60),
                  ownerEmail,
                  hash(string(body.owner_password, 10, 128)),
                  now(),
                );
              }
            }
            run(
              "INSERT INTO grants VALUES(?,?,?,?) ON CONFLICT DO NOTHING",
              id(),
              assignedOwnerId,
              ownerRole,
              branchId,
            );
            notify(
              assignedOwnerId,
              "Branch handed over to you",
              `${name} (${area}) is now under your branch administration.`,
            );
          }
          audit(user.id, "branch.created", branchId, {
            name,
            area,
            courts,
            owner: assignedOwnerId,
          });
          return { id: branchId, owner_id: assignedOwnerId };
        });
      }
      if (path === "/api/admin/branch-handoff" && method === "POST") {
        const isSuper = has(user.id, "super_admin"),
          isAcademyTier = has(user.id, "academy_admin"),
          isVenueTier = has(user.id, "venue_admin");
        if (!isSuper && !isAcademyTier && !isVenueTier)
          fail(403, "Academy admin, venue admin, or owner access required.");
        const allowedRoles = isSuper
          ? [
              "branch_manager",
              "chief_coach",
              "academy",
              "venue",
              "academy_admin",
              "venue_admin",
              "commerce",
            ]
          : [
              ...(isAcademyTier ? ["branch_manager", "chief_coach", "academy"] : []),
              ...(isVenueTier ? ["venue"] : []),
            ];
        const role = choice(body.role || "branch_manager", [
          "branch_manager",
          "chief_coach",
          "academy",
          "venue",
          "academy_admin",
          "venue_admin",
          "commerce",
        ]);
        if (!allowedRoles.includes(role))
          fail(403, "Your account cannot hand over this role.");
        const scope = ["academy_admin", "venue_admin", "commerce"].includes(role)
          ? "*"
          : string(body.venue_id || body.scope);
        if (scope !== "*") exists("venues", scope);
        const email =
          typeof body.email === "string" && body.email.trim()
            ? string(body.email, 5, 254).toLowerCase()
            : null;
        if (email && !/^[^\s@]+@[^\s@]+\.[^\s@]+$/.test(email))
          fail(400, "Enter a valid owner email.");
        return transaction(() => {
          let targetId;
          if (body.user_id) {
            targetId = exists("users", string(body.user_id)).id;
          } else if (email) {
            const existing = get("SELECT id FROM users WHERE email=?", email);
            if (existing) targetId = existing.id;
            else {
              targetId = id();
              run(
                "INSERT INTO users(id,name,email,password,created) VALUES(?,?,?,?,?)",
                targetId,
                string(body.name, 2, 60),
                email,
                hash(string(body.password, 10, 128)),
                now(),
              );
            }
          } else {
            fail(400, "Choose an account or enter owner account details.");
          }
          if (role === "chief_coach") {
            const existingChief = get(
              "SELECT user_id FROM grants WHERE role='chief_coach' AND scope=? AND user_id!=?",
              scope,
              targetId,
            );
            if (existingChief)
              fail(
                409,
                "This branch already has a chief coach. Revoke the current assignment first.",
              );
          }
          run(
            "INSERT INTO grants VALUES(?,?,?,?) ON CONFLICT DO NOTHING",
            id(),
            targetId,
            role,
            scope,
          );
          if (role === "chief_coach" && scope !== "*") {
            run(
              "INSERT INTO grants VALUES(?,?,?,?) ON CONFLICT DO NOTHING",
              id(),
              targetId,
              "coach",
              scope,
            );
          }
          audit(user.id, "branch.handed_over", targetId, { role, scope });
          notify(
            targetId,
            "Branch access granted",
            `Assigned ${role.replaceAll("_", " ")} for ${scope === "*" ? "platform" : scope}.`,
          );
          return { ok: true, user_id: targetId, role, scope };
        });
      }
      if (path === "/api/admin/grants" && method === "POST") {
        requireRole(user, "super_admin");
        const target = exists("users", string(body.user_id));
        const role = choice(body.role, [
          "academy_admin",
          "venue_admin",
          "branch_manager",
          "chief_coach",
          "head_coach",
          "senior_coach",
          "assistant_coach",
          "admission_staff",
          "commerce",
          "venue",
          "academy",
          "coach",
          "umpire",
        ]);
        const scope = ["commerce", "academy_admin", "venue_admin"].includes(role)
          ? "*"
          : string(body.scope);
        if (
          [
            "venue",
            "academy",
            "coach",
            "branch_manager",
            "chief_coach",
            "head_coach",
            "senior_coach",
            "assistant_coach",
            "admission_staff",
          ].includes(role)
        )
          exists("venues", scope);
        if (role === "umpire") exists("matches", scope);
        return transaction(() => {
          if (role === "chief_coach") {
            const existingChief = get(
              "SELECT user_id FROM grants WHERE role='chief_coach' AND scope=? AND user_id!=?",
              scope,
              target.id,
            );
            if (existingChief)
              fail(
                409,
                "This branch already has a chief coach. Revoke the current assignment first.",
              );
          }
          run(
            "INSERT INTO grants VALUES(?,?,?,?) ON CONFLICT DO NOTHING",
            id(),
            target.id,
            role,
            scope,
          );
          if (["head_coach", "senior_coach", "assistant_coach"].includes(role)) {
            run(
              "INSERT INTO grants VALUES(?,?,?,?) ON CONFLICT DO NOTHING",
              id(),
              target.id,
              "coach",
              scope,
            );
          }
          audit(user.id, "grant.created", target.id, { role, scope });
          return { ok: true };
        });
      }
      match = path.match(/^\/api\/admin\/grants\/([^/]+)$/);
      if (match && method === "DELETE") {
        const grant = exists("grants", match[1]);
        if (grant.role === "super_admin")
          fail(403, "Owner recovery roles cannot be removed here.");
        const isSuper = has(user.id, "super_admin"),
          canAcademyRevoke =
            has(user.id, "academy_admin") &&
            ["branch_manager", "chief_coach", "academy"].includes(grant.role),
          canVenueRevoke =
            has(user.id, "venue_admin") && grant.role === "venue";
        if (!isSuper && !canAcademyRevoke && !canVenueRevoke)
          fail(403, "Your account does not have access to remove this role.");
        transaction(() => {
          run("DELETE FROM grants WHERE id=?", grant.id);
          audit(user.id, "grant.revoked", grant.user_id, {
            role: grant.role,
            scope: grant.scope,
          });
        });
        return { ok: true };
      }
      match = path.match(/^\/api\/admin\/support\/([^/]+)\/resolve$/);
      if (match && method === "POST") {
        requireRole(user, "super_admin");
        const ticket = exists("support", match[1]);
        transaction(() => {
          run("UPDATE support SET status='resolved' WHERE id=?", ticket.id);
          notify(
            ticket.user_id,
            "Support request resolved",
            "Your local support request has been marked resolved.",
          );
          audit(user.id, "support.resolved", ticket.id);
        });
        return { ok: true };
      }
      fail(404, "This administration action is not available.");
    }
    fail(404, "This action is not available.");
  }
  const server = http.createServer(async (req, res) => {
    res.setHeader("X-Content-Type-Options", "nosniff");
    res.setHeader("Referrer-Policy", "same-origin");
    res.setHeader("X-Frame-Options", "DENY");
    try {
      const host = req.headers.host || "localhost";
      if (!/^(localhost|127\.0\.0\.1)(:\d+)?$/.test(host))
        fail(403, "This development server only accepts localhost requests.");
      const url = new URL(req.url, `http://${host}`);
      const path = decodeURIComponent(url.pathname);
      const origin = req.headers.origin;
      const allowed = new Set([
        `http://${host}`,
        `http://localhost:${server.address()?.port}`,
        `http://127.0.0.1:${server.address()?.port}`,
      ]);
      if (origin && !allowed.has(origin))
        fail(403, "This origin is not allowed.");
      if (origin) {
        res.setHeader("Access-Control-Allow-Origin", origin);
        res.setHeader("Vary", "Origin");
        res.setHeader("Access-Control-Allow-Credentials", "true");
      }
      if (req.method === "OPTIONS") {
        res.setHeader(
          "Access-Control-Allow-Headers",
          "Content-Type, Authorization, Idempotency-Key",
        );
        res.setHeader(
          "Access-Control-Allow-Methods",
          "GET,POST,PATCH,DELETE,OPTIONS",
        );
        res.writeHead(204);
        res.end();
        return;
      }
      if (path.startsWith("/api/")) {
        res.setHeader("Cache-Control", "no-store");
        if (
          ["POST", "PATCH", "DELETE"].includes(req.method) &&
          req.headers["content-type"]?.split(";")[0] !== "application/json"
        )
          fail(415, "Use application/json.");
        if (
          ["POST", "PATCH", "DELETE"].includes(req.method) &&
          req.headers.cookie &&
          !origin &&
          !req.headers.authorization
        )
          fail(403, "Browser changes require a same-origin request.");
        let raw = "";
        for await (const chunk of req) {
          raw += chunk;
          if (Buffer.byteLength(raw) > 1500000) fail(413, "Request too large.");
        }
        let body = {};
        try {
          body = raw ? JSON.parse(raw) : {};
        } catch {
          fail(400, "Invalid JSON request.");
        }
        if (!body || Array.isArray(body) || typeof body !== "object")
          fail(400, "Use a JSON object.");
        const staffFile = path.match(/^\/api\/admin\/academy-operations\/(documents|portraits)\/([^/]+)$/);
        if (staffFile && req.method === "GET") {
          if (staffFile[1] === "portraits"){
            const portrait=academyOperations.staffPortrait(req,staffFile[2]);
            res.writeHead(200,{"Content-Type":"image/png"});res.end(portrait);
          } else {
            const pdf=await academyOperations.staffDocument(req,staffFile[2]);
            res.writeHead(200,{"Content-Type":"application/pdf","Content-Disposition":'inline; filename="'+pdf.filename+'"'});
            res.end(pdf.bytes);
          }
          return;
        }
        const result = await api(req, res, path, body, url);
        res.writeHead(200, {
          "Content-Type": "application/json; charset=utf-8",
        });
        res.end(JSON.stringify(result));
        return;
      }
      if (!["GET", "HEAD"].includes(req.method))
        fail(405, "Method not allowed.");
      let base, file;
      if (path.startsWith("/assets/")) {
        base = resolve(root, "../netz-mobile-prototype/assets");
        file = resolve(base, path.slice(8));
      } else if (path === "/app" || path.startsWith("/app/")) {
        base = resolve(root, "../netz-mobile-prototype/build/web");
        file = resolve(base, path.slice(5) || "index.html");
      } else {
        base = resolve(root, "web");
        file = resolve(
          base,
          path === "/"
            ? "index.html"
            : path === "/admin"
              ? "admin.html"
              : path.slice(1),
        );
      }
      if (file !== base && !file.startsWith(base + sep))
        fail(403, "Invalid path.");
      if (!existsSync(file) || !statSync(file).isFile())
        fail(
          404,
          path.startsWith("/app")
            ? "Build the Flutter app first. See the README."
            : "Page not found.",
        );
      const types = {
        ".html": "text/html; charset=utf-8",
        ".css": "text/css",
        ".js": "text/javascript",
        ".mjs": "text/javascript",
        ".json": "application/json",
        ".png": "image/png",
        ".ttf": "font/ttf",
        ".woff2": "font/woff2",
        ".wasm": "application/wasm",
        ".ico": "image/x-icon",
      };
      res.setHeader(
        "Content-Type",
        types[extname(file)] || "application/octet-stream",
      );
      res.setHeader("Cache-Control", "no-cache");
      if (!path.startsWith("/app"))
        res.setHeader(
          "Content-Security-Policy",
          "default-src 'self'; img-src 'self' data:; style-src 'self'; script-src 'self'; font-src 'self'; connect-src 'self'; base-uri 'self'; form-action 'self'",
        );
      res.writeHead(200);
      res.end(req.method === "HEAD" ? undefined : readFileSync(file));
    } catch (e) {
      const status = e.status || 500;
      if (status === 500) console.error(e);
      res.writeHead(status, { "Content-Type": "application/json" });
      res.end(
        JSON.stringify({
          error:
            status === 500 ? "Something went wrong. Please retry." : e.message,
        }),
      );
    }
  });
  server.on("close", () => db.close());
  return { server, db, finishAcademyDocuments: academyOperations.finishDocuments };
}
if (
  process.argv[1] &&
  resolve(process.argv[1]) === fileURLToPath(import.meta.url)
) {
  const { server, finishAcademyDocuments } = createPlatform();
  await finishAcademyDocuments();
  const port = Number(process.env.PORT || 8095);
  server.listen(port, "127.0.0.1", () =>
    console.log(
      `Net Z: http://localhost:${port}\nAdmin: http://localhost:${port}/admin\nFlutter: http://localhost:${port}/app/\nLocal account credentials: platform/data/LOCAL_ACCOUNTS.txt\nDevelopment only. Payments are disabled.`,
    ),
  );
}
