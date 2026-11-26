import { icon } from "./desk-icons.js";
const esc = (value) =>
  String(value ?? "").replace(
    /[&<>"']/g,
    (c) =>
      ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" })[
        c
      ],
  );
const labels = {
  staff_admit: "Admit students",
  staff_time_request: "Request batch times",
  head_students: "View branch students",
  head_student_edit: "Edit student name & contacts",
  head_batches: "Create & update batches",
  head_schedule: "Schedule classes",
  head_leave: "Review branch leave",
  head_matches: "Record match scores & rankings",
  head_documents: "View branch documents",
  head_fees: "Manage fee structures",
  head_coach_attendance: "Mark coach attendance",
  admission_staff: "Admissions staff",
  chief_coach: "Chief coach",
  head_coach: "Head coach",
  senior_coach: "Senior coach",
  assistant_coach: "Assistant coach",
  coach: "Coach",
};
const option = (id, label) =>
  `<option value="${esc(id)}">${esc(label)}</option>`;
const select = (name, label, opts, required = true) =>
  `<label>${label}<select name="${name}" ${required ? "required" : ""}>${opts.join("")}</select></label>`;
const input = (name, label, type = "text", extra = "") =>
  `<label>${label}<input required name="${name}" type="${type}" ${extra}></label>`;
const taskIcons = {
  Batches: "calendar_month",
  Admissions: "person_add",
  Students: "groups",
  Team: "manage_accounts",
  "Documents & payments": "folder_open",
  Documents: "folder_open",
  "Calendar & attendance": "fact_check",
  "Matches & rankings": "emoji_events",
  "Publish a batch": "calendar_month",
  "Update a batch": "edit_calendar",
  "Schedule a class": "schedule",
  "Admit a student": "how_to_reg",
  "Request another time": "pending_actions",
  "Staff accounts, chief coach & privileges": "admin_panel_settings",
  "Coaches & privileges": "manage_accounts",
  "Branch coach telephone": "call",
  "Fixed branch fee schedule": "payments",
  "Custom fee exception requests": "request_quote",
  "Record an academy payment": "payments",
  "Award a certificate": "workspace_premium",
  "Student documents": "folder_open",
  "Leave requests": "calendar_today",
  "Academic calendar": "calendar_month",
  "Coach / teacher attendance": "fact_check",
  "Student rankings": "emoji_events",
  "Record post-match score": "scoreboard",
  "Academy reminders & announcements": "campaign",
};
const kindIcon = {
  identity: "badge",
  payment: "receipt_long",
  certificate: "workspace_premium",
  admission: "description",
};
const form = (op, fields, button) =>
  `<form data-desk-form="${op}">${fields}<p class="form-error" role="alert"></p><button class="button">${icon({ team: "manage_accounts", admit: "how_to_reg", issue: "workspace_premium", payment: "receipt_long", publish: "calendar_month", "batch-update": "edit_calendar", schedule: "schedule", time: "pending_actions", contact: "call", leave: "check_circle", "student-contact": "save", "student-fee": "payments", "branch-fee": "payments", "fee-request": "request_quote", "fee-reminder": "notifications_active", "coach-attendance": "fact_check", "match-result": "scoreboard", announcement: "campaign" }[op] || "save")}${button}</button></form>`;
const section = (title, body, open = false) =>
  `<details class="admin-panel" ${open ? "open" : ""}><summary><strong>${icon(taskIcons[title])}${esc(title)}</strong></summary><div class="desk-body">${body}</div></details>`;
const hours = Array.from({ length: 16 }, (_, i) =>
  option(i + 6, String(i + 6).padStart(2, "0") + ":00 IST"),
);
const checks = (keys, selected = []) =>
  keys
    .map(
      (k) =>
        `<label class="desk-check"><input type="checkbox" name="privileges" value="${k}" ${selected.includes(k) ? "checked" : ""}>${labels[k]}</label>`,
    )
    .join("");
const accountFields = () =>
  input("name", "Full name", "text", 'maxlength="60"') +
  input("email", "Login email", "email") +
  input(
    "password",
    "Initial password",
    "password",
    'minlength="10" maxlength="128" autocomplete="new-password"',
  );
const headKeys = [
  "head_students",
  "head_student_edit",
  "head_batches",
  "head_schedule",
  "head_leave",
  "head_matches",
  "head_documents",
  "head_fees",
  "head_coach_attendance",
];
const staffKeys = ["staff_admit", "staff_time_request"];
let deskTab;
let selectedBranch = "";
const roster = (v) =>
  v.students.map((s) => option(s.member_id, s.student + " · " + s.batch));
const batchOptions = (rows) =>
  rows
    .filter((b) => b.seats > 0)
    .map((b) =>
      option(
        b.id,
        b.name +
          " · " +
          b.hour +
          ":00 IST · " +
          b.next_date +
          " · " +
          b.seats +
          " available",
      ),
    );
function contactFields(data = {}) {
  return [
    ["school_name", "School name", "text"],
    ["phone", "Student phone", "tel"],
    ["emergency_name", "Emergency contact name", "text"],
    ["emergency_phone", "Emergency contact phone", "tel"],
  ]
    .map(
      ([name, label, type]) =>
        `<label>${label}<input name="${name}" type="${type}" maxlength="${type === "tel" ? 25 : name === "school_name" ? 100 : 80}" value="${esc(data[name] || "")}"></label>`,
    )
    .join("");
}
function docLink(doc) {
  return `<a class="doc-link" href="/api/admin/academy-operations/documents/${encodeURIComponent(doc.id)}" target="_blank" rel="noopener" aria-label="Open ${esc(doc.title)} PDF for ${esc(doc.student)} in a new tab">${icon("open_in_new")}<span>View PDF</span></a>`;
}
function documentLibrary(v, rows = v.issued) {
  return rows.length
    ? `<ul class="record-files">${rows.map((d) => `<li data-filter-row="${esc([d.title,d.student,d.batch].join(" ").toLowerCase())}"><span class="file-type file-${esc(d.kind)}">${icon(kindIcon[d.kind])}</span><div><b>${esc(d.title)}</b><small>${esc(d.student)} · ${esc(d.batch)} · ${esc(d.created.slice(0, 10))}</small></div>${docLink(d)}</li>`).join("")}</ul>`
    : "<p>No documents recorded.</p>";
}
const portrait = (s) =>
  s.has_portrait
    ? `<img class="student-avatar" loading="lazy" alt="" src="/api/admin/academy-operations/portraits/${encodeURIComponent(s.member_id)}">`
    : `<span class="student-avatar">${esc(
        s.student
          .split(/\s+/)
          .slice(0, 2)
          .map((n) => n[0])
          .join(""),
      )}</span>`;
function feeFields(fee = {}) {
  const rupees = fee && Number.isFinite(fee.amount) ? (fee.amount / 100).toFixed(2) : "";
  return (
    select(
      "mode",
      "Fee rule",
      [
        `<option value="custom" ${fee?.is_custom ? "selected" : ""}>Custom fee override (exception)</option>`,
        `<option value="fixed" ${!fee?.is_custom ? "selected" : ""}>Use fixed branch fee</option>`,
      ],
    ) +
    input("plan_name", "Fee plan name", "text", `maxlength="80" value="${esc(fee?.plan_name || "Monthly custom fee")}"`) +
    input("rupees", "Monthly fee amount (INR)", "number", `step=".01" min="0" max="1000000" value="${esc(rupees)}"`) +
    '<input type="hidden" name="frequency" value="Monthly">' +
    `<label>Due date<input name="due_on" type="date" value="${esc(fee?.due_on || "")}"></label>` +
    select(
      "status",
      "Fee status",
      ["pending", "partial", "paid", "waived"].map(
        (x) => `<option value="${esc(x)}" ${fee?.status === x ? "selected" : ""}>${esc(x)}</option>`,
      ),
    ) +
    `<label class="full-field">Override reason / notes<input name="notes" type="text" maxlength="240" value="${esc(fee?.notes || "")}"></label>`
  );
}
const moneyInr = (paise) => "₹" + ((paise || 0) / 100).toFixed(2);
function branchFeeSection(v) {
  const current = (v.branch_fees || [])
    .map(
      (f) =>
        `<div class="branch-row"><span><b>${esc(f.plan)}</b><small>${esc(f.frequency)}${f.notes ? " · " + esc(f.notes) : ""}</small></span><span class="fee-tag">Fixed · <span class="num">${moneyInr(f.amount)}</span></span></div>`,
    )
    .join("");
  return section(
    "Fixed branch fee schedule",
    (current || "<p>Set the fixed branch fees so all students follow standard pricing unless an exception is approved.</p>") +
      form(
        "branch-fee",
        select("plan", "Programme type", [
          option("Monthly programme", "Monthly programme"),
          option("Session package", "Session package"),
        ]) +
          input("rupees", "Fixed monthly fee (INR)", "number", 'step=".01" min="0" max="1000000"') +
          '<input type="hidden" name="frequency" value="Monthly">' +
          `<label class="full-field">Fee schedule note<input name="notes" type="text" maxlength="240" placeholder="Fixed monthly branch tuition"></label>`,
        "Save fixed branch fee",
      ) +
      form("fee-reminder", "", "Notify students with unpaid fees"),
    true,
  );
}
function feeRequestsSection(v) {
  const rosterOpts = v.students.length
    ? roster(v)
    : (v.fee_roster || []).map((s) => option(s.member_id, `${s.student} · ${s.batch}`));
  const pendingRows = (v.fee_requests || [])
    .map(
      (fr) =>
        `<div class="branch-row"><span><b>${esc(fr.student)} · <span class="num">${moneyInr(fr.requested_amount)}</span></b><small>${esc(fr.batch)} · ${esc(fr.reason)} · Requested by ${esc(fr.requested_by)} (${esc(fr.status)})</small></span>${
          v.access.fees && fr.status === "requested"
            ? form(
                "student-fee",
                `<input type="hidden" name="request_id" value="${esc(fr.id)}"><input type="hidden" name="member_id" value="${esc(fr.member_id)}"><input type="hidden" name="plan_name" value="Approved custom exception"><input type="hidden" name="amount" value="${fr.requested_amount}"><input type="hidden" name="rupees" value="${(fr.requested_amount / 100).toFixed(2)}"><input type="hidden" name="frequency" value="Monthly"><input type="hidden" name="status" value="pending"><input type="hidden" name="notes" value="${esc(fr.reason)}">`,
                "Approve custom fee",
              )
            : ""
        }</div>`,
    )
    .join("");
  const askForm =
    v.access.fee_request && rosterOpts.length
      ? form(
          "fee-request",
          select("member_id", "Student", rosterOpts) +
            input("rupees", "Requested custom fee (INR)", "number", 'step=".01" min="0" max="1000000"') +
            input("reason", "Reason for exception", "text", 'minlength="4" maxlength="240"'),
          "Ask branch admin",
        )
      : "";
  return pendingRows || askForm
    ? section(
        "Custom fee exception requests",
        (pendingRows || "<p>No custom fee requests recorded.</p>") + askForm,
      )
    : "";
}
function studentDirectory(v) {
  const rows = v.students
    .map((s) => {
      const files = v.issued.filter((d) => d.member_id === s.member_id);
      const feeText = s.fee_structure
        ? `${s.fee_structure.is_custom ? "Custom override" : "Fixed"} · ${s.fee_structure.plan_name} · ${moneyInr(s.fee_structure.amount)} · ${s.fee_structure.frequency} (${s.fee_structure.status})`
        : "Fixed branch fee not configured";
      const rankText = s.ranking && s.ranking.played > 0
        ? `#${s.ranking.rank} · ${s.ranking.wins}W-${s.ranking.losses}L (${s.ranking.point_diff >= 0 ? "+" : ""}${s.ranking.point_diff})`
        : "No matches recorded";
      const info = [
        ["Student ID", s.student_number],
        ["School", s.contact.school_name],
        ["Email", s.email],
        ["Branch", s.venue],
        ["Batch", s.batch],
        ["Coach", s.coach],
        ["Level", s.level],
        ["Programme", s.plan],
        ["Fee structure", feeText],
        ["Total paid", moneyInr(s.paid_total)],
        ["Branch rank", rankText],
        ["Enrolled", s.enrolled_on?.slice(0, 10)],
        ["Phone", s.contact.phone],
        ["Emergency contact", s.contact.emergency_name],
        ["Emergency phone", s.contact.emergency_phone],
      ];
      const next = s.next_class;
      return `<details class="student-record" data-filter-row="${esc([s.student, s.email, s.batch, s.student_number, s.contact.school_name, s.coach].join(" ").toLowerCase())}"><summary>${portrait(s)}<div><b>${esc(s.student)}</b><small>${esc(s.batch)} · ${esc(s.level)}</small></div><span class="enrolled">Enrolled</span>${icon("chevron_right")}</summary>
      <div class="record-body"><dl class="student-info">${info.map(([k, val]) => `<div><dt>${k}</dt><dd>${esc(val || "Not recorded")}</dd></div>`).join("")}</dl>
      <h4>${icon("calendar_today")}Next class</h4><p>${next ? esc(next.date) + " · " + next.hour + ":00 IST · Court " + next.court : "No upcoming class scheduled."}</p>
      <h4>${icon("fact_check")}Attendance</h4><p>${s.attendance.map((a) => esc(a.status.replaceAll("_", " ")) + " · " + a.total).join(" / ") || "No attendance recorded."}</p>
      <h4>${icon("sticky_note_2")}Latest coach remarks</h4>${s.remarks.map((r) => `<p><b>${esc(r.skill)} · ${esc(r.coach)}</b><br>${esc(r.note)}</p>`).join("") || "<p>No remarks recorded.</p>"}
      <h4>${icon("folder_open")}Student documents</h4>${documentLibrary(v, files)}
      ${v.access.student_edit ? `<details class="contact-edit"><summary>${icon("edit")}Edit student name & contact details</summary>${form("student-contact", `<input type="hidden" name="member_id" value="${esc(s.member_id)}"><label>Student name<input name="name" type="text" minlength="2" maxlength="60" value="${esc(s.student)}"></label>` + contactFields(s.contact), "Save student details")}</details>` : ""}
      ${v.access.fees ? `<details class="contact-edit"><summary>${icon("payments")}Manage fee structure</summary>${form("student-fee", `<input type="hidden" name="member_id" value="${esc(s.member_id)}">` + feeFields(s.fee_structure), "Save fee structure")}</details>` : ""}</div></details>`;
    })
    .join("");
  return `<section class="admin-panel directory"><div class="directory-head"><h3>${icon("groups")}Student directory</h3><label class="search-field">${icon("search")}<input type="search" data-student-search placeholder="Find by name, student ID or batch" aria-label="Find by name, student ID or batch"></label></div>${rows || "<p>No enrolled students in this branch.</p>"}<p data-no-matches hidden>No matching students.</p></section>`;
}
function admission(v) {
  const options = batchOptions(v.batches);
  return section(
    "Admit a student",
    form(
      "admit",
      "<div data-seat-options>" +
        select(
          "batch_id",
          "Available batch",
          options.length ? options : [option("", "No available batch")],
        ) +
        "</div>" +
        select("account_mode", "Student account", [
          option("existing", "Existing student"),
          option("new", "Create student login"),
        ]) +
        input("email", "Student login email", "email") +
        "<fieldset data-new-student hidden disabled>" +
        input("name", "Student name") +
        input(
          "password",
          "Initial student password",
          "password",
          'minlength="10" autocomplete="new-password"',
        ) +
        '<label class="desk-check"><input name="adult" type="checkbox" required>Student is an adult demo learner</label></fieldset>' +
        '<details class="contact-edit full-field"><summary>School and contact details</summary><fieldset>' +
        contactFields() +
        "</fieldset></details>",
      "Confirm admission",
    ) +
      v.applications
        .map(
          (a) =>
            `<div class="branch-row"><span><b>${esc(a.name)}</b><small>${esc(a.email)} · ${esc(a.batch)}</small></span><button type="button" class="text-button" data-applicant="${esc(a.email)}" data-batch="${esc(a.batch_id)}">Use application</button></div>`,
        )
        .join(""),
    true,
  );
}
function contacts(v) {
  const cards = v.contacts
    .map(
      (c) =>
        `<div class="branch-row"><span><b>${esc(c.name)}</b><small>${esc(c.email)}</small></span>${c.phone ? `<a class="text-link" href="tel:${esc(c.phone.replace(/[^+\d]/g, ""))}">Call ${esc(c.phone)}</a>` : "<small>Telephone pending</small>"}</div>`,
    )
    .join("");
  return section(
    "Request another time",
    (cards || "<p>No chief coach assigned to this branch yet.</p>") +
      (v.access.request
        ? form(
            "time",
            select("hour", "Requested start time", hours) +
              input(
                "note",
                "Student or enquiry reference",
                "text",
                'maxlength="180"',
              ),
            "Send time request",
          )
        : "") +
      (v.requests || [])
        .map(
          (r) =>
            `<p>${esc(r.note)} · ${r.hour}:00 IST · ${r.batch_id ? "Batch published" : "Waiting for chief coach"}</p>`,
        )
        .join(""),
  );
}
function team(v, isStaff) {
  const roles = isStaff
    ? ["admission_staff", "chief_coach"]
    : ["coach", "assistant_coach", "senior_coach", "head_coach"];
  const accounts = v.team.filter((g) => roles.includes(g.role));
  return section(
    isStaff ? "Staff accounts, chief coach & privileges" : "Coaches & privileges",
    form(
      "team",
      select(
        "role",
        "Role",
        roles.map((r) => option(r, labels[r])),
      ) +
        accountFields() +
        (isStaff
          ? "<fieldset data-staff-checks>" + checks(staffKeys) + "</fieldset>"
          : "<fieldset data-head-checks hidden disabled>" +
            checks(headKeys) +
            "</fieldset>"),
      "Create account",
    ) +
      accounts
        .map(
          (g) =>
            `<details class="desk-member"><summary>${esc(g.name)} · ${labels[g.role]}</summary><p>${esc(g.email)}</p>${
              g.role === "head_coach" || g.role === "admission_staff"
                ? form(
                    "team",
                    `<input type="hidden" name="user_id" value="${esc(g.id)}"><input type="hidden" name="role" value="${esc(g.role)}">` +
                      checks(g.role === "admission_staff" ? staffKeys : headKeys, g.privileges),
                    "Update privileges",
                  )
                : g.role === "chief_coach"
                  ? "<p class=\"muted\">1 chief coach per branch · full coaching operations.</p>"
                  : "<p class=\"muted\">Class attendance access only (during active batch window).</p>"
            }</details>`,
        )
        .join(""),
    true,
  );
}
function publish(v) {
  const requests = [
    option("", "New batch time"),
    ...v.requests
      .filter((r) => !r.batch_id)
      .map((r) => option(r.id, r.note + " · " + r.hour + ":00 IST")),
  ];
  const coachList = v.coaches?.length
    ? v.coaches
    : v.team.filter((g) => g.role !== "admission_staff");
  const coachOpts = coachList.map((g) =>
    option(g.id, g.name + (g.role ? " · " + labels[g.role] : "")),
  );
  return section(
    "Publish a batch",
    form(
      "publish",
      select("request_id", "Time request", requests, false) +
        select(
          "batch_id",
          "Programme",
          [
            option("", "Create a new batch"),
            ...v.drafts.map((d) => option(d.id, d.name + " · existing batch")),
          ],
          false,
        ) +
        "<fieldset data-new-batch>" +
        input("name", "Batch name", "text", 'minlength="3" maxlength="80"') +
        select("coach_id", "Assigned coach", coachOpts) +
        select(
          "level",
          "Level",
          ["Beginner", "Intermediate", "Advanced"].map((x) => option(x, x)),
        ) +
        input("capacity", "Seats", "number", 'min="1" max="30" value="8"') +
        input(
          "focus",
          "Training focus",
          "text",
          'minlength="5" maxlength="500"',
        ) +
        select(
          "plan",
          "Programme type",
          ["Monthly programme", "Session package"].map((x) => option(x, x)),
        ) +
        "</fieldset>" +
        input("date", "First class date", "date") +
        select("hour", "Start time", hours) +
        input(
          "court",
          "Court",
          "number",
          'min="1" max="' + v.courts + '" value="1"',
        ),
      "Publish and reserve first class",
    ),
    true,
  );
}
function batchUpdateSection(v) {
  const batches = v.all_batches || [];
  if (!batches.length) return "";
  const first = batches[0];
  const coachOpts = (v.coaches || []).map(
    (c) => `<option value="${esc(c.id)}" ${c.id === first.coach_id ? "selected" : ""}>${esc(c.name)}</option>`,
  );
  return section(
    "Update a batch",
    form(
      "batch-update",
      select(
        "batch_id",
        "Existing batch",
        batches.map((b) => option(b.id, `${b.name} (${b.enrolled}/${b.capacity} enrolled)`)),
      ) +
        input("name", "Batch name", "text", `minlength="3" maxlength="80" value="${esc(first.name)}"`) +
        select("coach_id", "Assigned coach", coachOpts) +
        select(
          "level",
          "Level",
          ["Beginner", "Intermediate", "Advanced"].map(
            (x) => `<option value="${esc(x)}" ${first.level === x ? "selected" : ""}>${esc(x)}</option>`,
          ),
        ) +
        input("capacity", "Seats", "number", `min="1" max="30" value="${esc(first.capacity)}"`) +
        input("focus", "Training focus", "text", `minlength="5" maxlength="500" value="${esc(first.focus)}"`) +
        select(
          "plan",
          "Programme type",
          ["Monthly programme", "Session package"].map(
            (x) => `<option value="${esc(x)}" ${first.plan === x ? "selected" : ""}>${esc(x)}</option>`,
          ),
        ),
      "Save batch updates",
    ),
  );
}
function calendarSection(v) {
  const items = v.calendar || [];
  const rows = items.length
    ? `<div class="table-wrap"><table><thead><tr><th>Date & time</th><th>Batch</th><th>Coach</th><th>Court</th><th>Class</th><th>Coach attendance</th></tr></thead><tbody>${items
        .map(
          (c) =>
            `<tr><td>${esc(c.date)}<br><small>${String(c.hour).padStart(2, "0")}:00 IST</small></td><td>${esc(c.batch)}<br><small>${c.roster_count} on roster</small></td><td>${esc(c.coach)}${c.substitute_coach ? `<br><small>Sub: ${esc(c.substitute_coach)}</small>` : ""}</td><td>Court ${c.court}</td><td>${esc(c.topic)}<br><small>${esc(c.status)}</small></td><td>${esc(c.coach_status.replaceAll("_", " "))}${c.attendance_note ? `<br><small>${esc(c.attendance_note)}</small>` : ""}</td></tr>`,
        )
        .join("")}</tbody></table></div>`
    : "<p>No classes on this branch academic calendar yet.</p>";
  const coachOpts = [
    option("", "None (regular coach)"),
    ...(v.coaches || []).map((c) => option(c.id, c.name)),
  ];
  const attendanceForm =
    v.access.coach_attendance && items.length
      ? section(
          "Coach / teacher attendance",
          form(
            "coach-attendance",
            select(
              "class_id",
              "Class session",
              items.map((c) =>
                option(
                  c.id,
                  `${c.date} · ${String(c.hour).padStart(2, "0")}:00 · ${c.batch} (${c.coach})`,
                ),
              ),
            ) +
              select("status", "Attendance status", [
                option("present", "Present"),
                option("late", "Late"),
                option("absent", "Absent"),
                option("substituted", "Substituted"),
                option("unmarked", "Unmarked"),
              ]) +
              select("substitute_coach_id", "Substitute coach (if substituted)", coachOpts, false) +
              `<label class="full-field">Note<input name="note" type="text" maxlength="200" placeholder="Optional arrival or handover note"></label>`,
            "Save coach attendance",
          ),
          true,
        )
      : "";
  return section("Academic calendar", rows, true) + attendanceForm + announcementSection(v);
}
function announcementSection(v) {
  const a = v.access || {};
  if (!(a.chief || a.manager || a.schedule || a.batches_edit)) return "";
  const list = (v.announcements || [])
    .map(
      (n) =>
        `<li><strong>${esc(n.kind)} · ${esc(n.title)}</strong><span>${esc(n.batch)} · ${esc(n.sender)} · ${esc(n.created.slice(0, 10))}</span><small>${esc(n.message)}</small></li>`,
    )
    .join("");
  return section(
    "Academy reminders & announcements",
    form(
      "announcement",
      select(
        "batch_id",
        "Target audience",
        [
          option("", "All active branch batches"),
          ...v.batches.map((b) => option(b.id, b.name)),
        ],
        false,
      ) +
        select("kind", "Alert category", [
          option("Academy reminder", "Academy reminder"),
          option("Match & tournament alert", "Match & tournament alert"),
          option("Schedule notice", "Schedule notice"),
        ]) +
        input("title", "Headline", "text", 'minlength="3" maxlength="90"') +
        `<label class="full-field">Message<textarea required name="message" rows="3" minlength="5" maxlength="500" placeholder="Notify branch or batch players about timings, kits, or test matches."></textarea></label>`,
      "Send reminder to students",
    ) +
      (list
        ? `<ul class="admin-list" style="margin-top:14px">${list}</ul>`
        : "<p>No branch announcements sent yet.</p>"),
  );
}
function matchesSection(v) {
  const ranks = v.rankings || [];
  const rankTable = ranks.length
    ? `<div class="table-wrap"><table class="ranking-table"><thead><tr><th>Rank</th><th>Student</th><th>Batch</th><th class="num">Played</th><th class="num">W</th><th class="num">L</th><th class="num">PF</th><th class="num">PA</th><th class="num">+/-</th></tr></thead><tbody>${ranks
        .map(
          (r) =>
            `<tr><td><span class="rank-pill ${r.rank <= 3 ? "top" : ""}">#${r.rank}</span></td><td><strong>${esc(r.student)}</strong></td><td>${esc(r.batch)}</td><td class="num">${r.played}</td><td class="num">${r.wins}</td><td class="num">${r.losses}</td><td class="num">${r.points_for}</td><td class="num">${r.points_against}</td><td class="num">${r.point_diff >= 0 ? "+" + r.point_diff : r.point_diff}</td></tr>`,
        )
        .join("")}</tbody></table></div>`
    : "<p>No enrolled students ranked in this branch yet.</p>";
  const history = (v.matches || [])
    .map(
      (m) =>
        `<div class="branch-row"><span><b>${esc(m.player_a)} (${m.score_a}) vs ${esc(m.player_b)} (${m.score_b})</b><small>${esc(m.match_date)} · ${esc(m.kind)} · ${esc(m.batch_a || "")} vs ${esc(m.batch_b || "")} · Winner: ${esc(m.winner)}${m.notes ? " · " + esc(m.notes) : ""}</small></span></div>`,
    )
    .join("");
  const recordForm =
    v.access.matches && v.students.length >= 2
      ? section(
          "Record post-match score",
          form(
            "match-result",
            select("player_a_member_id", "Student A", roster(v)) +
              input("score_a", "Student A score", "number", 'min="0" max="100" value="21"') +
              select("player_b_member_id", "Student B", roster(v)) +
              input("score_b", "Student B score", "number", 'min="0" max="100" value="15"') +
              input("match_date", "Match date", "date") +
              select("kind", "Match type", [
                option("Batch match", "Batch vs batch match"),
                option("Weekly test match", "Weekly test match"),
                option("Assessment match", "Assessment match"),
              ]) +
              `<label class="full-field">Match notes<input name="notes" type="text" maxlength="240" placeholder="Friday test match observations"></label>`,
            "Save match score",
          ),
          true,
        )
      : "";
  return recordForm + section("Student rankings", rankTable + (history ? `<h4>Recent batch matches</h4>${history}` : ""), true);
}
function documents(v) {
  const fileSearch = v.issued.length ? `<label class="search-field">${icon("search")}<input type="search" data-document-search aria-label="Find a document or student" placeholder="Find a document or student"></label>` : "";
  const library = section("Student documents",`<div class="document-search">${fileSearch}${documentLibrary(v)}<p data-no-matches hidden>No matching documents.</p></div>`,true);
  if (!v.access.chief || !v.students.length) return library;
  return (
    section(
      "Award a certificate",
      form(
        "issue",
        select("member_id", "Student", roster(v)) +
          '<input type="hidden" name="kind" value="certificate">' +
          input("title", "Award title", "text", 'maxlength="70"') +
          '<label class="full-field">Certificate wording<textarea name="message" required minlength="3" maxlength="450"></textarea></label>',
        "Save award",
      ),
    ) +
    library +
    section(
      "Record an academy payment",
      form(
        "payment",
        select("member_id", "Student", roster(v)) +
          input(
            "rupees",
            "Amount received (INR)",
            "number",
            'step=".01" min=".01" max="1000000"',
          ) +
          select(
            "method",
            "Method",
            ["Cash", "UPI", "Bank transfer", "Card"].map((t) => option(t, t)),
          ) +
          input("paid_on", "Payment date", "date") +
          input(
            "reference",
            "Payment reference",
            "text",
            'minlength="2" maxlength="80"',
          ),
        "Record payment & receipt",
      ),
    )
  );
}
export function operationsPanel(branches) {
  const v = branches.find((v) => v.id === selectedBranch) || branches[0];
  if (!v) return "";
  selectedBranch = v.id;
  const a = v.access;
  const sections = [
    ["Batches", a.batches_edit || a.schedule],
    ["Admissions", a.admit || a.request],
    ["Students", a.students || a.fees || a.leave],
    ["Calendar & attendance", a.chief || a.schedule || a.coach_attendance],
    ["Matches & rankings", a.matches || a.students],
    ["Team", a.manager || a.chief],
    [a.chief || a.fees ? "Documents & payments" : "Documents", a.documents],
  ].filter(([, allowed]) => allowed);
  if (!sections.some(([key]) => key === deskTab)) deskTab = sections[0]?.[0];
  const branchSelect =
    "<label>Branch<select data-desk-branch>" +
    branches
      .map(
        (b) =>
          `<option value="${esc(b.id)}" ${b.id === v.id ? "selected" : ""}>${esc(b.name)}</option>`,
      )
      .join("") +
    "</select></label>";
  const toolbar = `<div class="desk-toolbar"><div class="branch-heading"><span class="branch-symbol">${icon("location_on")}</span>${branchSelect}</div><button class="text-link" data-action="refresh">${icon("refresh")}Refresh</button></div>`;
  const stats = [
    [
      a.students || a.fees,
      "Enrolled students",
      new Set(v.students.map((s) => s.user_id)).size,
    ],
    [a.schedule || a.admit || a.batches_edit, "Published batches", v.batches.length],
    [
      a.schedule || a.admit || a.batches_edit,
      "Available seats",
      v.batches.reduce((n, b) => n + Math.max(0, b.seats), 0),
    ],
    [
      a.batches_edit || a.request,
      "Open time requests",
      v.requests.filter((r) => !r.batch_id).length,
    ],
    [
      a.manager,
      "Staff accounts",
      v.team.filter((g) => g.role === "admission_staff").length,
    ],
  ].filter(([show]) => show);
  const summary = stats.length
    ? `<div class="desk-stats">${stats.map(([, label, value]) => `<div><i>${icon({ "Enrolled students": "groups", "Published batches": "calendar_month", "Available seats": "event_seat", "Open time requests": "pending_actions", "Staff accounts": "manage_accounts" }[label])}</i><span>${label}</span><strong>${value}</strong></div>`).join("")}</div>`
    : "";
  const tabs = `<nav class="desk-tabs" aria-label="Branch tasks">${sections.map(([key]) => `<button type="button" data-desk-tab="${key}" aria-current="${deskTab === key ? "page" : "false"}">${icon(taskIcons[key])}${key}</button>`).join("")}</nav>`;
  return (
    toolbar +
    summary +
    tabs +
    '<div class="desk-work">' +
    (deskTab === "Team" && a.manager ? team(v, true) : "") +
    (deskTab === "Team" && a.chief ? team(v, false) : "") +
    (deskTab === "Batches" && a.batches_edit ? publish(v) + batchUpdateSection(v) : "") +
    (deskTab === "Batches" && a.batches_edit && !a.chief
      ? section(
          "Branch coach telephone",
          form(
            "contact",
            input("phone", "Telephone for admissions staff", "tel", 'maxlength="24"'),
            "Save telephone",
          ),
        )
      : "") +
    (deskTab === "Admissions" && a.admit ? admission(v) : "") +
    (deskTab === "Admissions" && (a.request || a.admit) ? contacts(v) : "") +
    (deskTab === "Team" && a.chief
      ? section(
          "Branch coach telephone",
          form(
            "contact",
            input(
              "phone",
              "Telephone for admissions staff",
              "tel",
              'maxlength="24"',
            ),
            "Save telephone",
          ),
        )
      : "") +
    (deskTab === "Batches" && a.schedule && v.batches.length
      ? section(
          "Schedule a class",
          form(
            "schedule",
            select(
              "batch_id",
              "Batch",
              v.batches.map((b) => option(b.id, b.name)),
            ) +
              input("date", "Class date", "date") +
              select("hour", "Start time", hours) +
              input(
                "court",
                "Court",
                "number",
                'min="1" max="' + v.courts + '"',
              ) +
              input("topic", "Class topic", "text", 'minlength="3"'),
            "Reserve class",
          ),
        )
      : "") +
    (deskTab === "Batches" ? announcementSection(v) : "") +
    (deskTab === "Students" && (a.students || a.fees) ? studentDirectory(v) : "") +
    (deskTab === "Students" && a.fees ? branchFeeSection(v) : "") +
    (deskTab === "Students" && a.fee_request ? feeRequestsSection(v) : "") +
    (deskTab === "Admissions" && a.fee_request && !a.students ? feeRequestsSection(v) : "") +
    (deskTab === "Calendar & attendance" && (a.chief || a.schedule || a.coach_attendance)
      ? calendarSection(v)
      : "") +
    (deskTab === "Matches & rankings" && (a.matches || a.students)
      ? matchesSection(v)
      : "") +
    (["Documents & payments", "Documents"].includes(deskTab) && a.documents
      ? documents(v)
      : "") +
    (deskTab === "Students" && a.leave
      ? section(
          "Leave requests",
          v.leaves
            .map((l) =>
              form(
                "leave",
                `<p>${esc(l.name)} · ${esc(l.batch)} · ${esc(l.date)}<br>${esc(l.reason)}</p><input type="hidden" name="leave_id" value="${esc(l.id)}">` +
                  select("status", "Decision", [
                    option("approved", "Approve"),
                    option("declined", "Decline"),
                  ]),
                "Save decision",
              ),
            )
            .join("") || "<p>No pending requests.</p>",
        )
      : "") +
    (sections.length
      ? "</div>"
      : "<p>Your branch tools will appear here once configured by your branch administrator.</p></div>")
  );
}
export function installOperations({
  api,
  refresh,
  toast,
  getBranches,
  render,
}) {
  document.addEventListener("input", (e) => {
    if (!e.target.matches("[data-student-search],[data-document-search]")) return;
    const list = e.target.closest(".directory,.document-search"),
      query = e.target.value.trim().toLowerCase();
    const rows = [...list.querySelectorAll(list.matches(".directory")?".student-record[data-filter-row]":".record-files li[data-filter-row]")];
    rows.forEach((r) => (r.hidden = !r.dataset.filterRow.includes(query)));
    list.querySelector("[data-no-matches]").hidden =
      !rows.length || rows.some((r) => !r.hidden);
  });
  const branch = () => getBranches().find((b) => b.id === selectedBranch);
  function toggle(form, selector, on) {
    const el = form.querySelector(selector);
    if (el) {
      el.hidden = !on;
      el.disabled = !on;
    }
  }
  document.addEventListener("click", (e) => {
    const tab = e.target.closest("[data-desk-tab]");
    if (tab) {
      deskTab = tab.dataset.deskTab;
      render();
      document.querySelector('[data-desk-tab][aria-current="page"]')?.focus();
      return;
    }
    const action = e.target.closest("[data-applicant]");
    if (!action) return;
    const form = document.querySelector('[data-desk-form="admit"]');
    if (!form) return;
    form.elements.account_mode.value = "existing";
    toggle(form, "[data-new-student]", false);
    form.elements.email.value = action.dataset.applicant;
    form.elements.batch_id.value = action.dataset.batch;
    form.elements.batch_id.focus();
  });
  document.addEventListener("change", (e) => {
    if (e.target.matches("[data-desk-branch]")) {
      selectedBranch = e.target.value;
      render();
      return;
    }
    const form = e.target.closest("[data-desk-form]");
    if (!form) return;
    const f = form.elements;
    toggle(form, "[data-new-student]", f.account_mode?.value === "new");
    toggle(form, "[data-new-batch]", !f.batch_id?.value);
    toggle(form, "[data-head-checks]", f.role?.value === "head_coach");
    toggle(form, "[data-staff-checks]", f.role?.value === "admission_staff");

    if (form.dataset.deskForm === "batch-update" && e.target.name === "batch_id") {
      const selected = branch()?.all_batches?.find((x) => x.id === e.target.value);
      if (selected) {
        f.name.value = selected.name;
        f.coach_id.value = selected.coach_id;
        f.level.value = selected.level;
        f.capacity.value = String(selected.capacity);
        f.focus.value = selected.focus;
        f.plan.value = selected.plan;
      }
    }
    if (e.target.name === "request_id" && e.target.value)
      f.hour.value = String(
        branch().requests.find((r) => r.id === e.target.value).hour,
      );
    delete form.dataset.requestKey;
  });
  document.addEventListener("submit", async (e) => {
    const form = e.target.closest("[data-desk-form]");
    if (!form) return;
    e.preventDefault();
    const data = new FormData(form),
      b = { ...Object.fromEntries(data), venue_id: selectedBranch },
      op = form.dataset.deskForm;
    if (op === "team") b.privileges = data.getAll("privileges");
    if (op === "issue")
      b.request_key = form.dataset.requestKey ||= crypto.randomUUID();
    if (op === "admit") {
      b.new_student = b.account_mode === "new";
      b.adult = data.has("adult");
    }
    for (const field of ["hour", "capacity", "court", "score_a", "score_b"])
      if (field in b) b[field] = Number(b[field]);
    if (op === "payment" || op === "student-fee" || op === "branch-fee")
      b.amount = Math.round(Number(b.rupees) * 100);
    if (op === "fee-request")
      b.requested_amount = Math.round(Number(b.rupees) * 100);
    const btn = form.querySelector("button");
    if (btn.disabled) return;
    btn.disabled = true;
    try {
      await api(
        op === "schedule"
          ? "/admin/academy/classes"
          : "/admin/academy-operations/" + op,
        b,
      );
      await refresh();
      toast(
        {
          issue: "Document issued to the student.",
          admit: "Student admitted.",
          publish: "Batch published for admissions.",
        }[op] || "Saved.",
      );
    } catch (err) {
      form.querySelector(".form-error").textContent = err.message;
    } finally {
      btn.disabled = false;
    }
  });
  // Refresh availability while staff fill in the admission. Preserve their other fields.
  let pending = false;
  setInterval(async () => {
    const picker = document.querySelector(
      '[data-desk-form="admit"] select[name="batch_id"]',
    );
    if (!picker || document.hidden || pending) return;
    const branchId = selectedBranch;
    pending = true;
    try {
      const data = await api("/admin/academy-operations");
      if (!picker.isConnected || branchId !== selectedBranch) return;
      const available = batchOptions(
        data.branches.find((v) => v.id === branchId && v.access.admit)
          ?.batches || [],
      );
      const old = picker.value,
        markup = (
          available.length ? available : [option("", "No available batch")]
        ).join("");
      if (picker.innerHTML !== markup) {
        picker.innerHTML = markup;
        if (old) picker.value = old;
      }
    } catch (err) {
      picker.innerHTML = option("", "Refresh to check access and availability");
    } finally {
      pending = false;
    }
  }, 5000);
}
