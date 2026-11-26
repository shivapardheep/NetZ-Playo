import { resolve, dirname } from "node:path";
import { fileURLToPath } from "node:url";
import { createPlatform } from "./server.mjs";
import { COMPETITION_RULES } from "./competition.mjs";
export function seedCompetitionDemo(db) {
  const get = (s, ...p) => db.prepare(s).get(...p),
    run = (s, ...p) => db.prepare(s).run(...p);
  if (get("SELECT id FROM competition_events WHERE id='demo-competition-cup'"))
    return { skipped: true };
  const people = [1, 2].map((n) =>
    get(
      "SELECT id,name FROM users WHERE id=?",
      `demo-learner-demo-batch-b4-${n}`,
    ),
  );
  if (people.some((p) => !p || !p.name.startsWith("Demo Arjun")))
    throw Error("Expected synthetic academy demo learners are missing.");
  const coach = get("SELECT id FROM users WHERE id='demo-coach-tara'");
  if (!coach) throw Error("Demo coach is missing.");
  const created = new Date().toISOString(),
    day = new Date(Date.now() + 19800000).toISOString().slice(0, 10),
    rules = JSON.stringify({ ...COMPETITION_RULES, best_of: 1 });
  db.exec("BEGIN IMMEDIATE");
  try {
    const event = (key, name, kind, status, ranked = 0) =>
      run(
        "INSERT INTO competition_events VALUES(?,?,?,?,?,?,?,?,?,?,?)",
        key,
        "b4",
        coach.id,
        name,
        day,
        kind,
        "singles",
        status,
        ranked,
        rules,
        created,
      );
    const entry = (key, event, seed, players) =>
      run(
        "INSERT INTO competition_entries VALUES(?,?,?,?)",
        key,
        event,
        seed,
        JSON.stringify(players),
      );
    const match = (
      key,
      event,
      round,
      pos,
      a,
      b,
      winner,
      points,
      next = null,
      side = null,
    ) =>
      run(
        "INSERT INTO competition_matches(id,event_id,round,position,a,b,next_id,next_side,state,score,winner,updated) VALUES(?,?,?,?,?,?,?,?,?,?,?,?)",
        key,
        event,
        round,
        pos,
        a,
        b,
        next,
        side,
        winner ? "final" : "ready",
        JSON.stringify({
          games: [points],
          winner: winner === a ? "a" : winner === b ? "b" : null,
        }),
        winner,
        created,
      );
    for (const kind of ["test", "trial", "practice"]) {
      const key = "demo-competition-" + kind;
      event(
        key,
        kind === "practice"
          ? "Demo training match · ready to umpire"
          : `Demo academy ${kind} · sample result`,
        kind === "practice" ? "test" : kind,
        kind === "practice" ? "active" : "completed",
      );
      entry(key + "-a", key, 1, [people[0]]);
      entry(key + "-b", key, 2, [people[1]]);
      match(
        key + "-match",
        key,
        1,
        1,
        key + "-a",
        key + "-b",
        kind === "practice" ? null : key + (kind === "trial" ? "-b" : "-a"),
        kind === "practice" ? [0, 0] : kind === "trial" ? [18, 21] : [21, 16],
      );
    }
    const cup = "demo-competition-cup";
    // This synthetic tournament belongs to the owner; a coach cannot create tournaments in the native app.
    event(
      cup,
      "Net Z Academy Demo Cup · sample results",
      "tournament",
      "completed",
      1,
    );
    run("UPDATE competition_events SET creator_id='owner' WHERE id=?", cup);
    for (let i = 0; i < 4; i++)
      entry(`${cup}-e${i + 1}`, cup, i + 1, [
        i < 2
          ? people[i]
          : { id: `guest-demo-cup-${i}`, name: `Demo guest ${i - 1}` },
      ]);
    match(
      cup + "-semi1",
      cup,
      1,
      1,
      cup + "-e1",
      cup + "-e4",
      cup + "-e1",
      [21, 13],
      cup + "-final",
      "a",
    );
    match(
      cup + "-semi2",
      cup,
      1,
      2,
      cup + "-e2",
      cup + "-e3",
      cup + "-e2",
      [21, 17],
      cup + "-final",
      "b",
    );
    match(
      cup + "-final",
      cup,
      2,
      1,
      cup + "-e1",
      cup + "-e2",
      cup + "-e1",
      [21, 19],
    );
    run(
      "INSERT INTO audit VALUES(?,?,?,?,?,?)",
      "demo-competition-import",
      "local-demo-import",
      "competition.demo.seeded",
      cup,
      JSON.stringify({
        events: 4,
        synthetic: true,
        source: "seed-competition-demo-v1",
      }),
      created,
    );
    db.exec("COMMIT");
    return { events: 4, matches: 6, synthetic: true };
  } catch (e) {
    db.exec("ROLLBACK");
    throw e;
  }
}
if (
  process.argv[1] &&
  resolve(process.argv[1]) === fileURLToPath(import.meta.url)
) {
  const p = createPlatform();
  try {
    console.log(JSON.stringify(seedCompetitionDemo(p.db)));
  } finally {
    p.db.close();
  }
}
