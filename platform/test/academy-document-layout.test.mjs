import assert from "node:assert/strict";
import { test } from "node:test";
import {
  documentTitles,
  renderAcademyDocument,
} from "../academy-documents.mjs";

test("long student records fit the designated front and reverse print formats", async () => {
  const student = "W".repeat(60);
  for (const [kind, title] of Object.entries(documentTitles)) {
    const bytes = await renderAcademyDocument(
      {
        kind,
        title: kind === "certificate" ? "W".repeat(70) : title,
        student,
        id: "912d83ad-60f1-47df-afdc-370f51d2767d",
        member_id: "member-demo-learner-demo-batch-foundation-1",
        venue: "Net Z JP Nagar",
        batch: "B".repeat(80),
        level: "Intermediate",
        plan: "Monthly training programme",
        issuer: "Net Z Academy",
        day: "2026-11-14",
        message: "A".repeat(450),
        payment: {
          amount: 275000,
          method: "UPI",
          reference: "R".repeat(100),
          paid_on: "2026-11-13",
        },
      },
      {
        student_number: "NETZ5021",
        school_name: "W".repeat(100),
        emergency_name: "W".repeat(80),
        emergency_phone: "+91 90000 22222",
      },
    );
    const pdf = bytes.toString("latin1");
    assert.equal(
      [...pdf.matchAll(/\/Type \/Page\b/g)].length,
      ["admission", "identity"].includes(kind) ? 2 : 1,
      kind,
    );
    const [, width, height] = pdf.match(/\/MediaBox \[0 0 ([\d.]+) ([\d.]+)\]/);
    const sizes = { identity: [153.07, 242.65], certificate: [841.89, 595.28] };
    assert.deepEqual(
      [Number(width), Number(height)],
      sizes[kind] || [595.28, 841.89],
      kind,
    );
  }
});
