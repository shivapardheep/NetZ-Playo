import { test } from "node:test";
import assert from "node:assert/strict";
import { createPlatform } from "../server.mjs";
import { seedAcademyDemo } from "../seed-academy-demo.mjs";

test("explicit demo import populates training, preserves records on rerun and skips court conflicts", () => {
  const p = createPlatform({ database: ":memory:", credentials: null });
  const clock = () => Date.parse("2026-11-11T12:00:00Z");
  try {
    p.db
      .prepare("INSERT INTO allocations VALUES(?,?,?,?,?,?,?)")
      .run("occupied", "b1", 2, "2026-11-12", 7, "maintenance", "existing");
    const first = seedAcademyDemo(p.db, { clock });
    assert.equal(first.accounts, 14);
    assert.equal(first.classes, 29);
    assert.equal(first.skippedConflicts, 1);
    assert.equal(
      p.db
        .prepare("SELECT source_id FROM allocations WHERE id=?")
        .get("occupied").source_id,
      "existing",
    );
    const learner = p.db
      .prepare("SELECT * FROM users WHERE id='demo-learner-demo-batch-foundation-1'")
      .get();
    assert.equal(learner.name, "Demo Player");
    p.db
      .prepare(
        "UPDATE academy_roster SET status='late' WHERE class_id='demo-class-demo-batch-foundation--7'",
      )
      .run();
    const second = seedAcademyDemo(p.db, { clock });
    assert.equal(second.accounts, 0);
    assert.equal(second.classes, 0);
    assert.equal(
      p.db.prepare("SELECT password FROM users WHERE id=?").get(learner.id)
        .password,
      learner.password,
    );
    assert.equal(
      p.db
        .prepare(
          "SELECT status FROM academy_roster WHERE class_id='demo-class-demo-batch-foundation--7' LIMIT 1",
        )
        .get().status,
      "late",
    );
    assert.equal(
      p.db.prepare("SELECT count(*) n FROM academy_assessments").get().n,
      12,
    );
  } finally {
    p.db.close();
  }
});
