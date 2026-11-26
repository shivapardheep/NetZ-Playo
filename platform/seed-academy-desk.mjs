// Explicit local demo setup. Existing accounts and edited privileges are preserved on rerun.
import { randomBytes } from "node:crypto";
import { appendFileSync } from "node:fs";
import { fileURLToPath } from "node:url";
import { createPlatform } from "./server.mjs";
import { hash, id } from "./db.mjs";

const { db } = createPlatform();
const credentials = fileURLToPath(
  new URL("./data/ACADEMY_DESK_ACCOUNTS.txt", import.meta.url),
);
const accounts = [
  ["branch-manager", "Demo Branch Manager", ["branch_manager"], ["b1"]],
  [
    "chief-coach",
    "Demo Chief Coach",
    ["chief_coach"],
    ["b1", "b2", "b3", "b4"],
  ],
  [
    "admissions",
    "Demo Admissions Staff",
    ["admission_staff", "staff_admit", "staff_time_request"],
    ["b1"],
  ],
  [
    "head-coach",
    "Demo Head Coach",
    [
      "coach",
      "head_coach",
      "head_students",
      "head_schedule",
      "head_matches",
      "head_leave",
    ],
    ["b1"],
  ],
  [
    "assistant-coach",
    "Demo Assistant Coach",
    ["coach", "assistant_coach"],
    ["b1"],
  ],
  ["senior-coach", "Demo Senior Coach", ["coach", "senior_coach"], ["b1"]],
];
const lines = [];
db.exec("BEGIN IMMEDIATE");
try {
  for (const [slug, name, roles, branches] of accounts) {
    const uid = "desk-demo-" + slug,
      email = uid + "@netz.local";
    if (db.prepare("SELECT id FROM users WHERE id=?").get(uid)) continue;
    const password = randomBytes(18).toString("base64url");
    db.prepare(
      "INSERT INTO users(id,name,email,password,created) VALUES(?,?,?,?,?)",
    ).run(uid, name, email, hash(password), new Date().toISOString());
    for (const branch of branches)
      for (const role of roles)
        db.prepare("INSERT INTO grants VALUES(?,?,?,?)").run(
          id(),
          uid,
          role,
          branch,
        );
    lines.push(name + "\nEmail: " + email + "\nPassword: " + password + "\n");
  }
  if (lines.length)
    appendFileSync(
      credentials,
      "\nNet Z academy desk · local demonstration accounts\n\n" +
        lines.join("\n") +
        "\n",
      { mode: 0o600 },
    );
  db.exec("COMMIT");
  console.log("Demo accounts created:", lines.length);
} catch (e) {
  db.exec("ROLLBACK");
  throw e;
} finally {
  db.close();
}
