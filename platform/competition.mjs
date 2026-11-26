import { randomBytes, createHash } from "node:crypto";
import { id } from "./db.mjs";

// Demo rules are explicitly versioned; these are not federation rankings.
export const COMPETITION_RULES = {
  version: "demo-v1",
  target: 21,
  cap: 30,
  best_of: 3,
  points: { winner: 100, finalist: 60, semifinalist: 30, participant: 10 },
};
const digest = (s) => createHash("sha256").update(s).digest("hex");
const now = () => new Date().toISOString();
export function createCompetitionService({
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
}) {
  const all = (s, ...p) => db.prepare(s).all(...p),
    get = (s, ...p) => db.prepare(s).get(...p),
    run = (s, ...p) => db.prepare(s).run(...p);
  db.exec(`
    CREATE TABLE IF NOT EXISTS competition_events(id TEXT PRIMARY KEY,venue_id TEXT NOT NULL REFERENCES venues(id),creator_id TEXT NOT NULL REFERENCES users(id),name TEXT NOT NULL,date TEXT NOT NULL,kind TEXT NOT NULL,discipline TEXT NOT NULL,status TEXT NOT NULL DEFAULT 'draft',ranked INTEGER NOT NULL DEFAULT 0,rules TEXT NOT NULL,created TEXT NOT NULL);
    CREATE TABLE IF NOT EXISTS competition_entries(id TEXT PRIMARY KEY,event_id TEXT NOT NULL REFERENCES competition_events(id),seed INTEGER NOT NULL,players TEXT NOT NULL,UNIQUE(event_id,seed));
    CREATE TABLE IF NOT EXISTS competition_matches(id TEXT PRIMARY KEY,event_id TEXT NOT NULL REFERENCES competition_events(id),round INTEGER NOT NULL,position INTEGER NOT NULL,a TEXT REFERENCES competition_entries(id),b TEXT REFERENCES competition_entries(id),next_id TEXT,next_side TEXT,state TEXT NOT NULL DEFAULT 'waiting',score TEXT NOT NULL DEFAULT '{"games":[[0,0]],"winner":null}',undo TEXT NOT NULL DEFAULT '[]',winner TEXT,version INTEGER NOT NULL DEFAULT 1,updated TEXT NOT NULL,UNIQUE(event_id,round,position));
    CREATE TABLE IF NOT EXISTS competition_links(hash TEXT PRIMARY KEY,match_id TEXT NOT NULL REFERENCES competition_matches(id),issuer_id TEXT NOT NULL REFERENCES users(id),expires INTEGER NOT NULL,revoked INTEGER NOT NULL DEFAULT 0);
    CREATE TABLE IF NOT EXISTS competition_actions(id TEXT PRIMARY KEY,match_id TEXT NOT NULL REFERENCES competition_matches(id),authority TEXT NOT NULL,request_id TEXT NOT NULL,body TEXT NOT NULL,result TEXT NOT NULL,created TEXT NOT NULL,UNIQUE(authority,request_id));
  `);
  const event = (key) =>
    get(
      "SELECT e.*,v.name venue FROM competition_events e JOIN venues v ON v.id=e.venue_id WHERE e.id=?",
      key,
    ) || fail(404, "Event not found.");
  const match = (key) =>
    get("SELECT * FROM competition_matches WHERE id=?", key) ||
    fail(404, "Match not found.");
  const entries = (key) =>
    all(
      "SELECT * FROM competition_entries WHERE event_id=? ORDER BY seed",
      key,
    ).map((e) => ({ ...e, players: JSON.parse(e.players) }));
  const canAdmin = (u, v) =>
    has(u.id, "super_admin") ||
    has(u.id, "academy", v) ||
    has(u.id, "venue", v);
  const canTrain = (u, v) =>
    has(u.id, "coach", v) &&
    (has(u.id, "chief_coach", v) ||
      (has(u.id, "head_coach", v) && has(u.id, "head_matches", v)));
  const canCoach = (u, e) =>
    e.kind !== "tournament" &&
    e.creator_id === u.id &&
    canTrain(u, e.venue_id);
  function authorised(u, e, isAdmin) {
    if (!(isAdmin ? canAdmin(u, e.venue_id) : canCoach(u, e)))
      fail(403, "This event is outside your assignment.");
  }
  const candidates = (u, isAdmin) =>
    all(
      `SELECT DISTINCT u.id,u.name,b.venue_id,b.coach_id FROM users u JOIN academy_members m ON m.user_id=u.id JOIN academy_batches b ON b.id=m.batch_id WHERE m.status='active'`,
    ).filter((p) =>
      isAdmin
        ? canAdmin(u, p.venue_id)
        : p.coach_id === u.id && canTrain(u, p.venue_id),
    );
  function snapshot(m) {
    const e = event(m.event_id),
      people = entries(e.id),
      a = people.find((p) => p.id === m.a),
      b = people.find((p) => p.id === m.b);
    const slot = get(
      "SELECT date,hour,court FROM allocations WHERE kind='tournament' AND source_id=?",
      m.id,
    );
    return {
      id: m.id,
      event_id: e.id,
      event: e.name,
      venue: e.venue,
      date: e.date,
      kind: e.kind,
      discipline: e.discipline,
      round: m.round,
      position: m.position,
      state: m.state,
      version: m.version,
      updated: m.updated,
      team_a: a?.players.map((p) => p.name).join(" / ") || "Awaiting player",
      team_b: b?.players.map((p) => p.name).join(" / ") || "Awaiting player",
      score: JSON.parse(m.score),
      winner:
        m.winner === m.a && m.winner
          ? "a"
          : m.winner === m.b && m.winner
            ? "b"
            : null,
      rules: JSON.parse(e.rules),
      slot: slot || null,
    };
  }
  function detail(e) {
    return {
      ...e,
      rules: JSON.parse(e.rules),
      entries: entries(e.id),
      matches: all(
        "SELECT * FROM competition_matches WHERE event_id=? ORDER BY round,position",
        e.id,
      ).map(snapshot),
    };
  }
  function publicDetail(e) {
    const d = detail(e);
    delete d.creator_id;
    d.entries = d.entries.map((p) => ({
      ...p,
      players: p.players.map(({ name }) => ({ name })),
    }));
    return d;
  }
  function workspace(u, isAdmin) {
    return {
      events: all("SELECT id FROM competition_events ORDER BY created DESC")
        .map((x) => event(x.id))
        .filter((e) => (isAdmin ? canAdmin(u, e.venue_id) : canCoach(u, e)))
        .map(detail),
      players: candidates(u, isAdmin),
      venues: all("SELECT id,name FROM venues").filter((v) =>
        isAdmin ? canAdmin(u, v.id) : canTrain(u, v.id),
      ),
      rules: COMPETITION_RULES,
    };
  }
  function advance(m) {
    if (m.next_id) {
      run(
        `UPDATE competition_matches SET ${m.next_side}=?,version=version+1,updated=? WHERE id=?`,
        m.winner,
        now(),
        m.next_id,
      );
      const next = match(m.next_id);
      if (next.a && next.b)
        run("UPDATE competition_matches SET state='ready' WHERE id=?", next.id);
    } else
      run(
        "UPDATE competition_events SET status='completed' WHERE id=?",
        m.event_id,
      );
  }
  function standings() {
    const year = new Date(Date.now() + 19800000).getUTCFullYear().toString(),
      totals = new Map();
    for (const e of all(
      "SELECT * FROM competition_events WHERE status='completed' AND kind='tournament' AND ranked=1 AND substr(date,1,4)=?",
      year,
    )) {
      const ms = all(
          "SELECT * FROM competition_matches WHERE event_id=? ORDER BY round DESC",
          e.id,
        ),
        final = ms[0];
      if (!final || final.state !== "final") continue;
      for (const entry of entries(e.id)) {
        const loss = ms.find(
          (m) =>
            m.state === "final" &&
            [m.a, m.b].includes(entry.id) &&
            m.winner !== entry.id,
        );
        const finish =
          final.winner === entry.id
            ? "winner"
            : loss?.id === final.id
              ? "finalist"
              : loss?.round === final.round - 1
                ? "semifinalist"
                : "participant";
        for (const p of entry.players) {
          if (p.id.startsWith("guest-")) continue;
          const key = `${e.discipline}:${p.id}`;
          const row = totals.get(key) || {
            player_id: p.id,
            name: p.name,
            discipline: e.discipline,
            points: 0,
            events: 0,
          };
          row.points += COMPETITION_RULES.points[finish];
          row.events++;
          totals.set(key, row);
        }
      }
    }
    const rows = [...totals.values()].sort(
      (a, b) =>
        a.discipline.localeCompare(b.discipline) ||
        b.points - a.points ||
        a.name.localeCompare(b.name),
    );
    for (const row of rows)
      row.rank =
        1 +
        rows.filter(
          (r) => r.discipline === row.discipline && r.points > row.points,
        ).length;
    return {
      year,
      scheme:
        "Local demo · finishing-position points · not an official ranking",
      rules: COMPETITION_RULES,
      rows,
    };
  }
  function own(u) {
    const mine = all("SELECT * FROM competition_entries").filter((e) =>
      JSON.parse(e.players).some((p) => p.id === u.id),
    );
    const ids = new Set(mine.map((e) => e.id));
    const records = all(
      "SELECT * FROM competition_matches ORDER BY updated DESC",
    )
      .filter((m) => ids.has(m.a) || ids.has(m.b))
      .map((m) => ({
        ...snapshot(m),
        result:
          m.state === "final"
            ? ids.has(m.winner)
              ? "Won"
              : "Lost"
            : m.state === "bye"
              ? "Bye"
              : "Pending",
      }));
    return {
      matches: records,
      rankings: standings().rows.filter((r) => r.player_id === u.id),
      year: standings().year,
    };
  }
  function capability(token) {
    string(token, 40, 100);
    const link = get(
      "SELECT * FROM competition_links WHERE hash=?",
      digest(token),
    );
    if (!link || link.revoked || link.expires <= Date.now())
      fail(
        403,
        "This scoring link expired or was replaced. Ask the organiser for a new link.",
      );
    const m = match(link.match_id),
      e = event(m.event_id),
      u = { id: link.issuer_id };
    if (!(canAdmin(u, e.venue_id) || canCoach(u, e)))
      fail(403, "The link issuer no longer has access.");
    return { link, m, e };
  }
  function score(body) {
    const { link, m, e } = capability(body.token),
      requestId = string(body.request_id, 8, 100);
    return transaction(() => {
      const fingerprint = JSON.stringify({
        version: body.version,
        action: body.action,
      });
      const prior = get(
        "SELECT * FROM competition_actions WHERE authority=? AND request_id=?",
        link.hash,
        requestId,
      );
      if (prior) {
        if (prior.body !== fingerprint)
          fail(409, "This request ID already has different scoring details.");
        return JSON.parse(prior.result);
      }
      if (m.version !== body.version)
        fail(
          409,
          "Another device changed the score. Refresh before continuing.",
        );
      if (!["ready", "live", "submitted"].includes(m.state))
        fail(409, "This match is not open for scoring.");
      let value = JSON.parse(m.score),
        history = JSON.parse(m.undo);
      if (body.action === "undo") {
        if (!history.length) fail(409, "There is no point to undo.");
        value = history.pop();
      } else {
        if (!["a", "b"].includes(body.action))
          fail(400, "Choose a scoring side or undo.");
        if (value.winner !== null)
          fail(409, "The match is complete and awaits organiser approval.");
        history.push(structuredClone(value));
        const game = value.games.at(-1),
          side = body.action === "a" ? 0 : 1,
          rules = JSON.parse(e.rules);
        game[side]++;
        if (
          game[side] >= rules.target &&
          (game[side] - game[1 - side] >= 2 || game[side] === rules.cap)
        ) {
          const wins = value.games.filter((g) => g[side] > g[1 - side]).length;
          if (wins > rules.best_of / 2) value.winner = body.action;
          else value.games.push([0, 0]);
        }
      }
      run(
        "UPDATE competition_matches SET score=?,undo=?,state=?,version=version+1,updated=? WHERE id=?",
        JSON.stringify(value),
        JSON.stringify(history),
        value.winner ? "submitted" : "live",
        now(),
        m.id,
      );
      const result = snapshot(match(m.id));
      run(
        "INSERT INTO competition_actions VALUES(?,?,?,?,?,?,?)",
        id(),
        m.id,
        link.hash,
        requestId,
        fingerprint,
        JSON.stringify(result),
        now(),
      );
      audit(link.issuer_id, "competition.point", m.id, {
        action: body.action,
        version: result.version,
      });
      return result;
    });
  }
  async function handle(req, path, body) {
    const method = req.method;
    if (path === "/api/competition/public" && method === "GET")
      return {
        events: all(
          "SELECT id FROM competition_events WHERE kind='tournament' AND status!='draft' ORDER BY date DESC",
        ).map((x) => publicDetail(event(x.id))),
        standings: standings(),
      };
    if (path === "/api/competition/umpire/view" && method === "POST") {
      const { m, link } = capability(body.token);
      return { ...snapshot(m), link_expires: link.expires };
    }
    if (path === "/api/competition/umpire/score" && method === "POST")
      return score(body);
    const isAdmin = path.startsWith("/api/admin/competition"),
      u = isAdmin ? admin(req) : session(req);
    const prefix = isAdmin
      ? "/api/admin/competition"
      : "/api/competition/teaching";
    if (path === prefix && method === "GET") return workspace(u, isAdmin);
    if (path === prefix + "/events" && method === "POST")
      return transaction(() => {
        const venue = string(body.venue_id),
          kind = body.kind,
          discipline = body.discipline;
        if (!get("SELECT id FROM venues WHERE id=?", venue))
          fail(404, "Branch not found.");
        if (
          !["tournament", "test", "trial"].includes(kind) ||
          !["singles", "doubles"].includes(discipline)
        )
          fail(400, "Choose a supported match type.");
        if (
          isAdmin
            ? !canAdmin(u, venue)
            : kind === "tournament" || !canTrain(u, venue)
        )
          fail(403, "This event needs the assigned organiser or coach.");
        const ranked = kind === "tournament" && body.ranked === true;
        if (![1, 3].includes(body.best_of))
          fail(400, "Choose one game or best of three.");
        const rules = { ...COMPETITION_RULES, best_of: body.best_of };
        const key = id();
        run(
          "INSERT INTO competition_events(id,venue_id,creator_id,name,date,kind,discipline,ranked,rules,created) VALUES(?,?,?,?,?,?,?,?,?,?)",
          key,
          venue,
          u.id,
          string(body.name, 3, 100),
          date(body.date),
          kind,
          discipline,
          ranked ? 1 : 0,
          JSON.stringify(rules),
          now(),
        );
        audit(u.id, "competition.created", key, { kind, discipline });
        return detail(event(key));
      });
    const route = path
      .slice(prefix.length)
      .match(
        /^\/events\/([^/]+)\/(entries|remove-entry|draw|link|revoke|approve|schedule)$/,
      );
    if (!path.startsWith(prefix) || !route || method !== "POST")
      fail(404, "Competition action not found.");
    const e = event(route[1]);
    authorised(u, e, isAdmin);
    return transaction(() => {
      const action = route[2];
      if (action === "entries") {
        if (e.status !== "draft")
          fail(409, "Players are locked after publishing the draw.");
        const existing = entries(e.id),
          size = e.discipline === "singles" ? 1 : 2;
        if (e.kind !== "tournament" && existing.length >= 2)
          fail(
            409,
            "A training match has two sides. Remove an entry before replacing it.",
          );
        if (existing.length >= 32)
          fail(409, "This demo supports at most 32 entries.");
        if (!Array.isArray(body.players) || body.players.length !== size)
          fail(400, `Choose ${size} player(s) for this entry.`);
        const allowed = candidates(u, isAdmin).filter(
          (p) => p.venue_id === e.venue_id,
        );
        const players = body.players.map((p) => {
          if (!p || typeof p !== "object")
            fail(400, "Choose a player or enter a guest name.");
          if (p.user_id) {
            const found = allowed.find((x) => x.id === p.user_id);
            if (!found) fail(403, "Select an assigned branch learner.");
            return { id: found.id, name: found.name };
          }
          return { id: `guest-${id()}`, name: string(p.name, 2, 60) };
        });
        if (
          new Set(players.map((p) => p.id)).size !== size ||
          players.some((p) =>
            existing.some((x) => x.players.some((y) => y.id === p.id)),
          )
        )
          fail(409, "A player can only enter once in this draw.");
        run(
          "INSERT INTO competition_entries VALUES(?,?,?,?)",
          id(),
          e.id,
          existing.length + 1,
          JSON.stringify(players),
        );
        audit(u.id, "competition.entry", e.id);
        return detail(event(e.id));
      }
      if (action === "remove-entry") {
        if (e.status !== "draft")
          fail(409, "Entries are locked after publishing the draw.");
        const entry = entries(e.id).find((x) => x.id === body.entry_id);
        if (!entry) fail(404, "Entry not found.");
        run("DELETE FROM competition_entries WHERE id=?", entry.id);
        const remaining = entries(e.id);
        run("UPDATE competition_entries SET seed=-seed WHERE event_id=?", e.id);
        remaining.forEach((x, i) =>
          run("UPDATE competition_entries SET seed=? WHERE id=?", i + 1, x.id),
        );
        audit(u.id, "competition.entry.removed", e.id);
        return detail(event(e.id));
      }
      if (action === "draw") {
        if (e.status !== "draft") return detail(e);
        const list = entries(e.id);
        if (list.length < 2 || (e.ranked && list.length < 4))
          fail(
            400,
            e.ranked
              ? "A ranked demo needs at least four entries."
              : "Add at least two entries.",
          );
        if (e.kind !== "tournament" && list.length !== 2)
          fail(400, "A test/trial match has exactly two sides.");
        const size = 2 ** Math.ceil(Math.log2(list.length)),
          rounds = Math.log2(size),
          ids = [];
        for (let r = 0; r < rounds; r++)
          ids.push(Array.from({ length: size / 2 ** (r + 1) }, () => id()));
        let seeds = [1, 2];
        while (seeds.length < size)
          seeds = seeds.flatMap((s) => [s, seeds.length * 2 + 1 - s]);
        for (let r = rounds - 1; r >= 0; r--)
          for (let p = 0; p < ids[r].length; p++) {
            const a = r === 0 ? list[seeds[p * 2] - 1]?.id : null,
              b = r === 0 ? list[seeds[p * 2 + 1] - 1]?.id : null;
            run(
              "INSERT INTO competition_matches(id,event_id,round,position,a,b,next_id,next_side,state,updated) VALUES(?,?,?,?,?,?,?,?,?,?)",
              ids[r][p],
              e.id,
              r + 1,
              p + 1,
              a || null,
              b || null,
              ids[r + 1]?.[Math.floor(p / 2)] || null,
              p % 2 ? "b" : "a",
              a && b ? "ready" : "waiting",
              now(),
            );
          }
        run("UPDATE competition_events SET status='active' WHERE id=?", e.id);
        for (const m of all(
          "SELECT * FROM competition_matches WHERE event_id=? AND round=1",
          e.id,
        ))
          if (!m.a || !m.b) {
            run(
              "UPDATE competition_matches SET state='bye',winner=? WHERE id=?",
              m.a || m.b,
              m.id,
            );
            advance(match(m.id));
          }
        audit(u.id, "competition.draw", e.id, { entries: list.length });
        return detail(event(e.id));
      }
      const m = match(string(body.match_id));
      if (m.event_id !== e.id)
        fail(403, "This match belongs to another event.");
      if (action === "link" || action === "revoke") {
        run("UPDATE competition_links SET revoked=1 WHERE match_id=?", m.id);
        audit(u.id, `competition.link.${action}`, m.id);
        if (action === "revoke") return { ok: true };
        if (["final", "bye"].includes(m.state))
          fail(409, "This match does not need an umpire link.");
        const token = randomBytes(32).toString("base64url"),
          expires = Date.now() + 7 * 86400000;
        run(
          "INSERT INTO competition_links VALUES(?,?,?,?,0)",
          digest(token),
          m.id,
          u.id,
          expires,
        );
        return {
          token,
          expires,
          web_path: `/umpire.html#${token}`,
          app_path: `/app/#umpire=${token}`,
        };
      }
      if (action === "approve") {
        if (m.state === "final") return snapshot(m);
        if (body.version !== m.version)
          fail(409, "The result changed. Refresh before approving.");
        const score = JSON.parse(m.score);
        if (m.state !== "submitted" || !score.winner)
          fail(409, "The umpire must complete the match first.");
        run(
          "UPDATE competition_matches SET state='final',winner=?,version=version+1,updated=? WHERE id=?",
          score.winner === "a" ? m.a : m.b,
          now(),
          m.id,
        );
        advance(match(m.id));
        run("UPDATE competition_links SET revoked=1 WHERE match_id=?", m.id);
        for (const en of entries(e.id).filter((x) => [m.a, m.b].includes(x.id)))
          for (const p of en.players)
            if (!p.id.startsWith("guest-"))
              notify(
                p.id,
                "Match result approved",
                `${e.name}: your ${e.kind} match result is in Matches & rankings.`,
              );
        audit(u.id, "competition.approved", m.id, { version: m.version });
        return snapshot(match(m.id));
      }
      if (action === "schedule") {
        if (m.state !== "ready")
          fail(409, "Schedule a ready match before scoring begins.");
        const day = date(body.date, true, body.hour),
          hour = integer(body.hour, 6, 21),
          court = integer(
            body.court,
            1,
            get("SELECT courts FROM venues WHERE id=?", e.venue_id).courts,
          );
        if (
          get(
            "SELECT id FROM allocations WHERE venue_id=? AND court=? AND date=? AND hour=? AND source_id!=?",
            e.venue_id,
            court,
            day,
            hour,
            m.id,
          )
        )
          fail(409, "This court is already reserved.");
        const players = entries(e.id)
          .filter((x) => [m.a, m.b].includes(x.id))
          .flatMap((x) => x.players.map((p) => p.id));
        for (const p of players) {
          if (
            get(
              "SELECT c.id FROM academy_classes c JOIN academy_roster r ON r.class_id=c.id JOIN academy_members a ON a.id=r.member_id WHERE a.user_id=? AND c.date=? AND c.hour=? AND c.status='scheduled'",
              p,
              day,
              hour,
            ) ||
            get(
              "SELECT id FROM bookings WHERE user_id=? AND date=? AND hour=? AND status!='cancelled'",
              p,
              day,
              hour,
            )
          )
            fail(409, "A player has another class or booking at this time.");
          for (const other of all(
            "SELECT m.* FROM competition_matches m JOIN allocations a ON a.source_id=m.id WHERE a.kind='tournament' AND a.date=? AND a.hour=? AND m.id!=?",
            day,
            hour,
            m.id,
          )) {
            if (
              entries(other.event_id)
                .filter((x) => [other.a, other.b].includes(x.id))
                .some((x) => x.players.some((y) => y.id === p))
            )
              fail(409, "A player has another match at this time.");
          }
        }
        run(
          "DELETE FROM allocations WHERE kind='tournament' AND source_id=?",
          m.id,
        );
        run(
          "INSERT INTO allocations VALUES(?,?,?,?,?,?,?)",
          id(),
          e.venue_id,
          court,
          day,
          hour,
          "tournament",
          m.id,
        );
        audit(u.id, "competition.scheduled", m.id, { day, hour, court });
        return snapshot(m);
      }
    });
  }
  return { handle, own, workspace, standings };
}
