import { DatabaseSync } from "node:sqlite";
import { randomBytes, scryptSync, randomUUID } from "node:crypto";
import { mkdirSync, existsSync, writeFileSync } from "node:fs";
import { dirname } from "node:path";

export const id = () => randomUUID();
export const hash = (password, salt = randomBytes(16).toString("hex")) =>
  `${salt}:${scryptSync(password, salt, 64).toString("hex")}`;
export const tomorrow = (offset = 1) =>
  new Date(Date.now() + offset * 86400000).toISOString().slice(0, 10);
export function openDatabase(path, credentialPath) {
  if (path !== ":memory:") mkdirSync(dirname(path), { recursive: true });
  const db = new DatabaseSync(path);
  db.exec(`PRAGMA foreign_keys=ON; PRAGMA journal_mode=WAL; PRAGMA busy_timeout=5000;
    CREATE TABLE IF NOT EXISTS users(id TEXT PRIMARY KEY,name TEXT NOT NULL,email TEXT UNIQUE NOT NULL,password TEXT NOT NULL,avatar INTEGER,photo TEXT,created TEXT NOT NULL);
    CREATE TABLE IF NOT EXISTS sessions(token TEXT PRIMARY KEY,user_id TEXT NOT NULL REFERENCES users(id),kind TEXT NOT NULL,expires INTEGER NOT NULL);
    CREATE TABLE IF NOT EXISTS grants(id TEXT PRIMARY KEY,user_id TEXT NOT NULL REFERENCES users(id),role TEXT NOT NULL,scope TEXT NOT NULL,UNIQUE(user_id,role,scope));
    CREATE TABLE IF NOT EXISTS venues(id TEXT PRIMARY KEY,name TEXT NOT NULL,area TEXT NOT NULL,courts INTEGER NOT NULL,price INTEGER NOT NULL,description TEXT NOT NULL);
    CREATE TABLE IF NOT EXISTS allocations(id TEXT PRIMARY KEY,venue_id TEXT NOT NULL REFERENCES venues(id),court INTEGER NOT NULL,date TEXT NOT NULL,hour INTEGER NOT NULL,kind TEXT NOT NULL,source_id TEXT NOT NULL,UNIQUE(venue_id,court,date,hour));
    CREATE TABLE IF NOT EXISTS bookings(id TEXT PRIMARY KEY,user_id TEXT NOT NULL REFERENCES users(id),venue_id TEXT NOT NULL REFERENCES venues(id),court INTEGER NOT NULL,date TEXT NOT NULL,hour INTEGER NOT NULL,amount INTEGER NOT NULL,status TEXT NOT NULL,created TEXT NOT NULL);
    CREATE TABLE IF NOT EXISTS games(id TEXT PRIMARY KEY,host_id TEXT NOT NULL REFERENCES users(id),title TEXT NOT NULL,venue_id TEXT NOT NULL REFERENCES venues(id),date TEXT NOT NULL,hour INTEGER NOT NULL,capacity INTEGER NOT NULL,skill TEXT NOT NULL,closed INTEGER NOT NULL DEFAULT 0,created TEXT NOT NULL);
    CREATE TABLE IF NOT EXISTS members(game_id TEXT NOT NULL REFERENCES games(id),user_id TEXT NOT NULL REFERENCES users(id),status TEXT NOT NULL,PRIMARY KEY(game_id,user_id));
    CREATE TABLE IF NOT EXISTS messages(id TEXT PRIMARY KEY,game_id TEXT NOT NULL REFERENCES games(id),user_id TEXT NOT NULL REFERENCES users(id),text TEXT NOT NULL,created TEXT NOT NULL);
    CREATE TABLE IF NOT EXISTS products(id TEXT PRIMARY KEY,name TEXT NOT NULL,category TEXT NOT NULL,price INTEGER NOT NULL,stock INTEGER NOT NULL,asset TEXT NOT NULL,description TEXT NOT NULL,version INTEGER NOT NULL DEFAULT 1);
    CREATE TABLE IF NOT EXISTS orders(id TEXT PRIMARY KEY,user_id TEXT NOT NULL REFERENCES users(id),amount INTEGER NOT NULL,fulfilment TEXT NOT NULL,address TEXT NOT NULL,venue_id TEXT NOT NULL REFERENCES venues(id),status TEXT NOT NULL,created TEXT NOT NULL);
    CREATE TABLE IF NOT EXISTS order_lines(order_id TEXT NOT NULL REFERENCES orders(id),product_id TEXT NOT NULL REFERENCES products(id),name TEXT NOT NULL,quantity INTEGER NOT NULL,price INTEGER NOT NULL,PRIMARY KEY(order_id,product_id));
    CREATE TABLE IF NOT EXISTS admissions(id TEXT PRIMARY KEY,user_id TEXT NOT NULL REFERENCES users(id),venue_id TEXT NOT NULL REFERENCES venues(id),plan TEXT NOT NULL,status TEXT NOT NULL,created TEXT NOT NULL,UNIQUE(user_id,venue_id));
    CREATE TABLE IF NOT EXISTS attendance(admission_id TEXT NOT NULL REFERENCES admissions(id),date TEXT NOT NULL,status TEXT NOT NULL,actor_id TEXT NOT NULL REFERENCES users(id),PRIMARY KEY(admission_id,date));
    CREATE TABLE IF NOT EXISTS feedback(id TEXT PRIMARY KEY,admission_id TEXT NOT NULL REFERENCES admissions(id),actor_id TEXT NOT NULL REFERENCES users(id),text TEXT NOT NULL,created TEXT NOT NULL);
    CREATE TABLE IF NOT EXISTS tournaments(id TEXT PRIMARY KEY,name TEXT NOT NULL,venue_id TEXT NOT NULL REFERENCES venues(id),date TEXT NOT NULL,description TEXT NOT NULL);
    CREATE TABLE IF NOT EXISTS entries(tournament_id TEXT NOT NULL REFERENCES tournaments(id),user_id TEXT NOT NULL REFERENCES users(id),created TEXT NOT NULL,PRIMARY KEY(tournament_id,user_id));
    CREATE TABLE IF NOT EXISTS matches(id TEXT PRIMARY KEY,tournament_id TEXT NOT NULL REFERENCES tournaments(id),team_a TEXT NOT NULL,team_b TEXT NOT NULL,score_a INTEGER NOT NULL,score_b INTEGER NOT NULL,version INTEGER NOT NULL DEFAULT 1,status TEXT NOT NULL,history TEXT NOT NULL DEFAULT '[]');
    CREATE TABLE IF NOT EXISTS notifications(id TEXT PRIMARY KEY,user_id TEXT NOT NULL REFERENCES users(id),title TEXT NOT NULL,body TEXT NOT NULL,created TEXT NOT NULL);
    CREATE TABLE IF NOT EXISTS support(id TEXT PRIMARY KEY,user_id TEXT NOT NULL REFERENCES users(id),text TEXT NOT NULL,status TEXT NOT NULL,created TEXT NOT NULL);
    CREATE TABLE IF NOT EXISTS audit(id TEXT PRIMARY KEY,actor_id TEXT NOT NULL,action TEXT NOT NULL,resource TEXT NOT NULL,detail TEXT NOT NULL,created TEXT NOT NULL);
    CREATE TABLE IF NOT EXISTS idempotency(user_id TEXT NOT NULL,operation TEXT NOT NULL,key TEXT NOT NULL,body TEXT NOT NULL,result TEXT NOT NULL,PRIMARY KEY(user_id,operation,key));
    CREATE TABLE IF NOT EXISTS acceptance(user_id TEXT NOT NULL REFERENCES users(id),version TEXT NOT NULL,created TEXT NOT NULL,PRIMARY KEY(user_id,version));
    CREATE TABLE IF NOT EXISTS booking_quotes(id TEXT PRIMARY KEY,user_id TEXT NOT NULL REFERENCES users(id),venue_id TEXT NOT NULL REFERENCES venues(id),court INTEGER NOT NULL,date TEXT NOT NULL,hour INTEGER NOT NULL,amount INTEGER NOT NULL,currency TEXT NOT NULL,policy TEXT NOT NULL,expires INTEGER NOT NULL,created TEXT NOT NULL);
    CREATE TABLE IF NOT EXISTS booking_holds(id TEXT PRIMARY KEY,quote_id TEXT UNIQUE NOT NULL REFERENCES booking_quotes(id),user_id TEXT NOT NULL REFERENCES users(id),status TEXT NOT NULL CHECK(status IN ('active','expired','released','confirmed')),expires INTEGER NOT NULL,booking_id TEXT REFERENCES bookings(id),created TEXT NOT NULL);
    CREATE TABLE IF NOT EXISTS booking_acceptances(booking_id TEXT PRIMARY KEY REFERENCES bookings(id),quote_id TEXT NOT NULL REFERENCES booking_quotes(id),user_id TEXT NOT NULL REFERENCES users(id),policy_version TEXT NOT NULL,created TEXT NOT NULL);
    CREATE INDEX IF NOT EXISTS active_hold_expiry ON booking_holds(status,expires);
  `);
  if (!db.prepare("SELECT id FROM venues LIMIT 1").get()) {
    const branches = [
      ["b1", "Net Z Rajajinagar", "Rajajinagar", 3, 450],
      ["b2", "Net Z Malleshwaram", "Malleshwaram", 4, 500],
      ["b3", "Net Z Whitefield", "Whitefield", 2, 400],
      ["b4", "Net Z JP Nagar", "JP Nagar", 3, 450],
    ];
    for (const [i, name, area, courts, price] of branches) {
      db.prepare("INSERT INTO venues VALUES(?,?,?,?,?,?)").run(
        i,
        name,
        area,
        courts,
        price * 100,
        "Indoor badminton · synthetic courts · Bengaluru",
      );
      db.prepare("INSERT INTO allocations VALUES(?,?,?,?,?,?,?)").run(
        id(),
        i,
        1,
        tomorrow(),
        18,
        "academy",
        `class-${i}`,
      );
    }
    const products = [
      [
        "p1",
        "Aero Control racket",
        "Rackets",
        2499,
        12,
        "product-racket.png",
        "Lightweight control. Made for your next rally.",
      ],
      [
        "p2",
        "Feather Flight · 12 pack",
        "Shuttles",
        899,
        20,
        "product-shuttles.png",
        "A consistent flight for everyday practice.",
      ],
      [
        "p3",
        "Court Flow shoes",
        "Shoes",
        3299,
        8,
        "product-shoes.png",
        "Grip, support and room to move.",
      ],
    ];
    for (const [i, n, c, p, s, a, d] of products)
      db.prepare(
        "INSERT INTO products(id,name,category,price,stock,asset,description) VALUES(?,?,?,?,?,?,?)",
      ).run(i, n, c, p * 100, s, a, d);
    db.prepare("INSERT INTO tournaments VALUES(?,?,?,?,?)").run(
      "t1",
      "Net Z Weekend Open",
      "b1",
      tomorrow(7),
      "Local demonstration event · interest registration only · no fees or official rankings",
    );
    db.prepare(
      "INSERT INTO matches(id,tournament_id,team_a,team_b,score_a,score_b,status) VALUES(?,?,?,?,?,?,?)",
    ).run("m1", "t1", "Arjun / Dev", "Kabir / Rohan", 18, 16, "live");
  }
  const accounts = [
    ["owner", "Platform owner", "super_admin", "*"],
    ["commerce", "Store manager", "commerce", "*"],
    ["venue", "Venue manager", "venue", "b1"],
    ["academy", "Academy manager", "academy", "b1"],
    ["coach", "Coach Maya", "coach", "b1"],
    ["umpire", "Match official", "umpire", "m1"],
  ];
  const credentials = [];
  for (const [slug, name, role, scope] of accounts) {
    const email = `${slug}@netz.local`;
    if (!db.prepare("SELECT id FROM users WHERE email=?").get(email)) {
      const password = randomBytes(15).toString("base64url");
      db.prepare(
        "INSERT INTO users(id,name,email,password,avatar,created) VALUES(?,?,?,?,?,?)",
      ).run(slug, name, email, hash(password), 0, new Date().toISOString());
      db.prepare("INSERT INTO grants VALUES(?,?,?,?)").run(
        id(),
        slug,
        role,
        scope,
      );
      credentials.push(
        `${name}\nEmail: ${email}\nPassword: ${password}\nRole: ${role} · ${scope}\n`,
      );
    }
  }
  if (credentialPath && credentials.length && !existsSync(credentialPath))
    writeFileSync(
      credentialPath,
      `LOCAL DEVELOPMENT ACCOUNTS — SYNTHETIC DATA ONLY\nDo not publish or commit this file.\n\n${credentials.join("\n")}`,
      { mode: 0o600 },
    );
  return db;
}
