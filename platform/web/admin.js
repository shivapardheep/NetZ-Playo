import { icon } from "./desk-icons.js";
import { operationsPanel, installOperations } from "./academy-operations-ui.js";
import { competitionPanel, installCompetition } from "./competition-admin.js";
const $ = (s) => document.querySelector(s),
  esc = (s) =>
    String(s ?? "").replace(
      /[&<>"']/g,
      (c) =>
        ({
          "&": "&amp;",
          "<": "&lt;",
          ">": "&gt;",
          '"': "&quot;",
          "'": "&#39;",
        })[c],
    );
const money = (n) =>
  new Intl.NumberFormat("en-IN", {
    style: "currency",
    currency: "INR",
    maximumFractionDigits: 0,
  }).format(n / 100);
const day = () => new Date(Date.now() + 86400000).toISOString().slice(0, 10);
const moduleArt = {
  overview: "home-planner-3d",
  bookings: "home-court-3d",
  "academy-team": "academy-coach-3d",
  branches: "home-planner-3d",
  academy: "academy-batches-3d",
  competition: "match-trophy-3d",
  people: "games-community-3d",
};
let menuItems = [];
let data = null,
  tab = "overview",
  busy = false;
const role = (r) => data?.user.grants.some((g) => g.role === r);
async function api(path, body, method = body ? "POST" : "GET") {
  const r = await fetch(`/api${path}`, {
    method,
    headers:
      body || method === "DELETE" ? { "Content-Type": "application/json" } : {},
    body: body ? JSON.stringify(body) : method === "DELETE" ? "{}" : undefined,
  });
  const d = await r.json();
  if (!r.ok) {
    const error = Error(d.error);
    error.status = r.status;
    throw error;
  }
  return d;
}
let toastTimer;
function toast(text) {
  $("#toast").textContent = text;
  $("#toast").classList.add("visible");
  clearTimeout(toastTimer);
  toastTimer = setTimeout(() => $("#toast").classList.remove("visible"), 5000);
}
const brand =
  '<a class="brand" href="/" aria-label="Net Z home"><span>Net</span><img src="/assets/logo.png" alt="Z"></a>';
const empty = (text) => `<p class="empty">${esc(text)}</p>`;
const status = (s) =>
  `<span class="status ${s === "requested" || s === "open" ? "pending" : s === "cancelled" ? "cancelled" : ""}">${esc(s.replaceAll("_", " "))}</span>`;
const table = (headers, rows) =>
  rows.length
    ? `<div class="table-wrap"><table><thead><tr>${headers.map((h) => `<th>${h}</th>`).join("")}</tr></thead><tbody>${rows.map((r) => `<tr>${r.map((c) => `<td>${c}</td>`).join("")}</tr>`).join("")}</tbody></table></div>`
    : empty("No records yet.");
const button = (label, action, key = "") =>
  `<button class="button" data-action="${action}" data-id="${key}">${icon({ refresh: "refresh", grant: "admin_panel_settings", "tier-account": "person_add", "branch-create": "add_business", "branch-handoff": "handshake", block: "calendar_month", "academy-class": "calendar_today", "open-academy-desk": "school", product: "edit", resolve: "check_circle", "academy-approve": "check_circle", "academy-decline": "cancel", "academy-cancel": "cancel", approve: "how_to_reg", attendance: "fact_check", fulfil: "inventory_2" }[action] || "add")}${label.replace(/ [↻+]$/, "")}</button>`;
function login() {
  data = null;
  $("#admin-root").innerHTML =
    `<div class="admin-login"><section class="admin-login-art">${brand}<img class="login-art" src="/assets/home-planner-3d.png" alt=""></section><section class="admin-login-form"><form id="admin-login"><h2>Staff sign in</h2><p>Sign in with your assigned administration account.</p><label>Email<input type="email" name="email" required autocomplete="username"></label><label>Password<input type="password" name="password" minlength="10" required autocomplete="current-password"></label><p class="form-error" role="alert"></p><button class="button">Open workspace</button><a class="text-link" href="/">Back to the website</a></form></section></div>`;
}
function shell() {
  const menus = [
    ["overview", "dashboard", "Overview", true],
    [
      "academy-team",
      "school",
      "Academy desk",
      data.academy_operations?.length > 0,
    ],
    [
      "branches",
      "domain",
      "Branches & handoff",
      role("super_admin") || role("academy_admin") || role("venue_admin"),
    ],
    [
      "bookings",
      "calendar_month",
      "Court operations",
      role("venue") || role("venue_admin") || role("super_admin"),
    ],
    [
      "academy",
      "library_books",
      "Academy",
      role("academy") || role("academy_admin") || role("super_admin"),
    ],
    [
      "competition",
      "emoji_events",
      "Tournaments & matches",
      role("academy") ||
        role("academy_admin") ||
        role("venue") ||
        role("venue_admin") ||
        role("super_admin"),
    ],
    [
      "store",
      "storefront",
      "Commerce",
      role("commerce") || role("super_admin"),
    ],
    ["people", "manage_accounts", "People & access", role("super_admin")],
    ["support", "support_agent", "Support", role("super_admin")],
    ["audit", "history", "Activity log", role("super_admin")],
  ].filter((m) => m[3]);
  const active = menus.find((m) => m[0] === tab) || menus[0];
  tab = active[0];
  const navItem = ([key, glyph, label]) =>
    `<button class="nav-item ${key === tab ? "active" : ""}" data-tab="${key}" aria-current="${key === tab ? "page" : "false"}">${icon(glyph)}<span>${label}</span></button>`;
  menuItems = menus;
  const nav = menus.map(navItem).join("");
  const roleLabel = [
    ...new Set(
      data.user.grants
        .map((g) => g.role)
        .filter(
          (r) =>
            (!r.startsWith("staff_") && !r.startsWith("head_")) ||
            r === "head_coach",
        ),
    ),
  ]
    .map((r) => r.replaceAll("_", " "))
    .join(" · ");
  $("#admin-root").innerHTML = `<div class="admin-shell">
    <aside class="sidebar">${brand}<nav aria-label="Admin navigation">${nav}</nav>
      <div class="sidebar-bottom"><a href="/">${icon("language")}Customer website</a><a href="/app/">${icon("smartphone")}Player app</a><button data-action="logout">${icon("logout")}Sign out</button></div></aside>
    <main class="admin-main"><header class="admin-topbar"><div class="page-title"><span class="page-symbol">${moduleArt[tab] ? `<img src="/assets/${moduleArt[tab]}.png" alt="">` : icon(active[1])}</span><h1>${active[2]}</h1></div>
      <div class="operator"><div class="operator-badge">${esc(data.user.name[0])}</div><span>${esc(data.user.name)}<br><small class="muted">${esc(roleLabel)}</small></span><button class="icon-control" data-action="logout" aria-label="Sign out" title="Sign out">${icon("logout")}</button></div></header>
      <div id="admin-content"></div></main>
    <nav class="mobile-dock" aria-label="Mobile navigation">${menus.slice(0, 3).map(navItem).join("")}${menus.length > 3 ? `<button class="nav-item ${menus.indexOf(active) > 2 ? "active" : ""}" data-more>${icon("grid_view")}<span>More</span></button>` : ""}</nav>
    <dialog id="all-modules" aria-labelledby="modules-title"><button class="dialog-close" data-close aria-label="Close">${icon("close")}</button><h2 id="modules-title">Workspaces</h2><div class="module-grid">${nav}</div></dialog></div>`;
  render();
}
function bookingTable(rows) {
  return table(
    ["Player", "Court / branch", "Date / time", "Demo value", "Status"],
    rows.map((b) => [
      esc(b.name),
      `${esc(b.venue)}<br><small>Court ${b.court}</small>`,
      `${esc(b.date)}<br>${b.hour}:00 – ${b.hour + 1}:00`,
      money(b.amount),
      status(b.status),
    ]),
  );
}
function render() {
  let html = "";
  if (tab === "academy-team") {
    $("#admin-content").innerHTML = operationsPanel(data.academy_operations);
    return;
  }
  if (tab === "competition") {
    $("#admin-content").innerHTML = competitionPanel(data);
    return;
  }
  if (tab === "overview") {
    const active = data.bookings.filter((b) => b.status !== "cancelled").length,
      pending = data.admissions.filter((a) => a.status === "requested").length;
    const shortcuts = menuItems
      .filter(([key]) => key !== "overview")
      .map(
        ([key, glyph, label]) =>
          `<button class="launch-tile" data-tab="${key}"><span>${moduleArt[key] ? `<img src="/assets/${moduleArt[key]}.png" alt="">` : icon(glyph)}</span><b>${label}</b>${icon("chevron_right")}</button>`,
      )
      .join("");
    html = `<section class="launcher" aria-label="Open a workspace">${shortcuts}</section><div class="admin-greeting"><div><h2>Operations summary</h2></div>${button("Refresh ↻", "refresh")}</div><div class="metric-grid">${[
      [
        active,
        "Active reservations",
        "calendar_month",
        "bookings",
        role("venue") || role("venue_admin") || role("super_admin"),
      ],
      [
        pending,
        "Academy requests",
        "person_add",
        "academy",
        role("academy") || role("academy_admin") || role("super_admin"),
      ],
      [
        data.orders.length,
        "Store orders",
        "storefront",
        "store",
        role("commerce") || role("super_admin"),
      ],
      [
        data.venues.length,
        "Visible branches",
        "location_on",
        role("super_admin") || role("academy_admin") || role("venue_admin") ? "branches" : "",
        data.venues.length > 0,
      ],
      [
        data.academy_operations?.length,
        "Academy branches",
        "school",
        "academy-team",
        data.academy_operations?.length > 0,
      ],
    ]
      .filter((x) => x[4])
      .map(([n, t, glyph, key]) =>
        key
          ? `<button class="metric" data-tab="${key}"><span class="metric-icon">${icon(glyph)}</span><span>${t}</span><b>${n}</b>${icon("chevron_right")}</button>`
          : `<article class="metric"><span class="metric-icon">${icon(glyph)}</span><span>${t}</span><b>${n}</b></article>`,
      )
      .join(
        "",
      )}</div><div class="admin-grid"><section class="admin-panel"><div class="panel-head"><h3>Alerts & notifications (${(data.notifications || []).length})</h3></div>${
        (data.notifications || []).length
          ? data.notifications
              .slice(0, 8)
              .map(
                (n) =>
                  `<div class="branch-row"><span><b>${esc(n.title)}</b><small>${esc(n.body)} · ${esc(n.created.slice(0, 10))}</small></span></div>`,
              )
              .join("")
          : empty("No alerts yet.")
      }</section><section class="admin-panel"><h3>Your branch network</h3>${data.venues.map((v) => `<div class="branch-row"><span><b>${esc(v.name)}</b><small>${esc(v.area)} · ${v.courts} courts</small></span></div>`).join("") || empty("No branch operations assigned.")}</section></div>`;
  } else if (tab === "branches") {
    const canBranchEdit = role("super_admin") || role("academy_admin") || role("venue_admin");
    html = `<div class="admin-greeting"><div><h2>Branches & owner handoff</h2><p>Create new branches and assign isolated Branch Owners, Chief Coaches, or Venue Owners.</p></div>${
      canBranchEdit ? `${button("Create branch", "branch-create")} ${button("Hand over branch", "branch-handoff")}` : ""
    }</div><section class="admin-panel">${table(
      ["Branch", "Area & courts", "Enrolled", "Fee exceptions", "Assigned owners & chief"],
      (data.branches_admin || []).map((v) => [
        `<b>${esc(v.name)}</b><br><small>${esc(v.id)}</small>`,
        `${esc(v.area)} · ${v.courts} courts`,
        String(v.enrolled),
        String(v.open_fee_requests),
        v.owners.length
          ? v.owners
              .map(
                (o) =>
                  `<span class="grant-chip">${esc(o.name)} (${esc(o.role.replaceAll("_", " "))})<button data-action="revoke" data-id="${o.grant_id}" aria-label="Revoke ${esc(o.role)}">×</button></span>`,
              )
              .join("")
          : "Unassigned",
      ]),
    )}</section>`;
  } else if (tab === "bookings") {
    html = `<div class="admin-greeting"><div><h2>Court inventory</h2><p>Shared inventory for public bookings, academy allocations and maintenance.</p></div>${role("venue") ? button("Block a court +", "block") : ""}</div><section class="admin-panel">${bookingTable(data.bookings)}</section><p class="caption">Demo reservations only. Maintenance cannot overwrite an existing allocation. Cancellation is available to the booking owner; financial and override workflows remain disabled.</p>`;
    html += `<section class="admin-panel"><h3>Checkouts in progress</h3><p class="caption">Temporary court holds. These are not confirmed reservations; refresh to see expiry or confirmation.</p>${table(
      ["Customer", "Venue / court", "Date / time", "Expires (IST)"],
      (data.holds || []).map((h) => [
        esc(h.name),
        `${esc(h.venue)} · Court ${h.court}`,
        `${esc(h.date)} · ${h.hour}:00`,
        esc(
          new Date(h.expires).toLocaleTimeString("en-IN", {
            timeZone: "Asia/Kolkata",
          }),
        ),
      ]),
    )}</section>`;
  } else if (tab === "academy") {
    const ac = data.academy;
    html = `<div class="admin-greeting academy-greeting"><div><h2>Training operations</h2></div></div>
      <div class="academy-admin-actions">${role("chief_coach") ? button("Publish a batch", "open-academy-desk") : ""}${button("Schedule a class +", "academy-class")}</div>
      <section class="admin-panel"><h3>Training batches</h3>${table(
        ["Batch", "Branch / coach", "Level / plan", "Seats"],
        ac.batches.map((b) => [
          esc(b.name),
          `${esc(b.venue)}<br>${esc(b.coach)}`,
          `${esc(b.level)}<br>${esc(b.plan)}`,
          `${b.enrolled} / ${b.capacity}`,
        ]),
      )}</section>
      <section class="admin-panel"><h3>Batch requests & learners</h3>${table(
        ["Learner", "Batch", "Status", "Decision"],
        ac.members.map((m) => [
          esc(m.name),
          esc(m.batch),
          status(m.status),
          m.status === "requested" && role("staff_admit")
            ? `${button("Approve demo seat", "academy-approve", m.id)} ${button("Decline", "academy-decline", m.id)}`
            : "—",
        ]),
      )}</section>
      <section class="admin-panel"><h3>Class timetable · IST</h3>${table(
        ["Class", "When / where", "Roster", "Status", "Action"],
        ac.classes.map((c) => [
          `${esc(c.topic)}<br>${esc(c.batch)}`,
          `${esc(c.date)} · ${c.hour}:00<br>${esc(c.venue)} · Court ${c.court}`,
          c.roster
            .map((r) => `${esc(r.name)} · ${esc(r.status)}`)
            .join("<br>") || "No approved learners",
          status(c.status),
          c.status === "scheduled"
            ? button("Cancel class", "academy-cancel", c.id)
            : "—",
        ]),
      )}</section>
      <section class="admin-panel"><h3>Academy enquiries</h3>${table(
        ["Learner", "Academy", "Programme", "Status", "Action"],
        data.admissions.map((a) => [
          esc(a.name),
          esc(a.venue),
          esc(a.plan),
          status(a.status),
          role("academy") && a.status === "requested"
            ? button("Acknowledge enquiry", "approve", a.id)
            : "—",
        ]),
      )}</section>
      <div class="admin-banner"><b>Local demo academy</b><p>Batch approval assigns a demo seat. Classes reserve shared court inventory and check coach and learner clashes. Assigned coaches finalise attendance after class and review leave in the app. Paid plans, invoices, package entitlements, guardian onboarding, financial breaks, transfers and certificates are not enabled.</p></div>`;
  } else if (tab === "store") {
    html = `<div class="admin-greeting"><div><h2>Products and orders</h2><p>Catalogue, inventory and orders share the same source as the app.</p></div></div>${!role("commerce") ? '<div class="admin-banner"><b>Retail editing requires an explicit commerce assignment.</b><p>Platform owner access provides oversight. Grant the commerce role in People & access to perform retail operations.</p></div>' : ""}<section class="admin-panel"><h3>Product catalogue</h3>${table(
      ["Product", "Price", "Stock", "Version", "Action"],
      data.products.map((p) => [
        esc(p.name),
        money(p.price),
        String(p.stock),
        String(p.version),
        role("commerce")
          ? button("Edit product", "product", p.id)
          : "Read only",
      ]),
    )}</section><section class="admin-panel"><h3>Orders & fulfilment</h3>${table(
      ["Customer / order", "Items", "Fulfilment", "Value", "Status", "Action"],
      data.orders.map((o) => [
        `${esc(o.name)}<br><small>${esc(o.id.slice(0, 8))}</small>`,
        o.lines.map((l) => `${esc(l.name)} × ${l.quantity}`).join("<br>"),
        `${esc(o.fulfilment)}<br><small>${esc(o.address || o.venue_id)}</small>`,
        money(o.amount),
        status(o.status),
        role("commerce") && o.status === "demo_placed"
          ? button(
              o.fulfilment === "collection"
                ? "Mark ready"
                : "Simulate dispatch",
              "fulfil",
              o.id,
            )
          : "—",
      ]),
    )}</section>`;
  } else if (tab === "people") {
    html = `<div class="admin-greeting"><div><h2>Account permissions</h2><p>Create Tier 2 domain admins or assign branch roles to existing accounts.</p></div><div>${button("Create admin login", "tier-account")} ${button("Assign access +", "grant")}</div></div><section class="admin-panel">${table(
      ["Person", "Account", "Assigned roles"],
      data.users.map((u) => [
        esc(u.name),
        esc(u.email),
        u.grants.length
          ? u.grants
              .map(
                (g) =>
                  `<span class="grant-chip">${esc(g.role)} · ${esc(g.scope)}${g.role !== "super_admin" ? `<button data-action="revoke" data-id="${g.id}" aria-label="Revoke ${esc(g.role)}">×</button>` : ""}</span>`,
              )
              .join("")
          : "Personal account",
      ]),
    )}</section><p class="caption">Revocation takes effect on the next protected request. No admin screens are included in the native app.</p>`;
  } else if (tab === "support") {
    html = `<section class="admin-panel"><h3>Support requests</h3>${table(
      ["Person", "Request", "Status", "Action"],
      data.support.map((t) => [
        esc(t.name),
        esc(t.text),
        status(t.status),
        t.status === "open" ? button("Mark resolved", "resolve", t.id) : "—",
      ]),
    )}</section>`;
  } else if (tab === "audit") {
    html = `<section class="admin-panel"><h3>Recorded operations</h3>${table(
      ["Time", "Actor", "Action", "Resource", "Detail"],
      data.audit.map((a) => [
        esc(a.created),
        esc(a.actor_name || a.actor_id),
        esc(a.action),
        esc(a.resource.slice(0, 12)),
        esc(a.detail),
      ]),
    )}</section>`;
  }
  $("#admin-content").innerHTML = html;
}
async function refresh() {
  const first = !data;
  data = await api("/admin/overview");
  if (first && data.academy_operations?.length) tab = "academy-team";
  shell();
}
function editor(title, fields, operation) {
  $("#editor-content").innerHTML =
    `<h2>${title}</h2><form id="editor-form" data-operation="${operation}">${fields}<p class="form-error" role="alert"></p><button class="button">Save changes</button></form>`;
  $("#editor").showModal();
}
const input = (name, label, value = "", type = "text", extra = "") =>
  `<label>${label}<input name="${name}" type="${type}" value="${esc(value)}" required ${extra}></label>`;
const select = (name, label, options) =>
  `<label>${label}<select name="${name}">${options.map(([value, text]) => `<option value="${esc(value)}">${esc(text)}</option>`).join("")}</select></label>`;
document.addEventListener("click", async (e) => {
  if (e.target.closest("[data-more]")) {
    document.querySelector("#all-modules").showModal();
    return;
  }
  const close = e.target.closest("[data-close]");
  if (close) close.closest("dialog").close();
  const target = e.target.closest("[data-tab]");
  if (target) {
    tab = target.dataset.tab;
    shell();
    return;
  }
  const action = e.target.closest("[data-action]");
  if (!action || busy) return;
  const key = action.dataset.id;
  const name = action.dataset.action;
  try {
    if (name === "open-academy-desk") {
      tab = "academy-team";
      shell();
      return;
    }
    if (name === "logout") {
      await api("/auth/logout", {});
      login();
      return;
    }
    if (name === "refresh") {
      await refresh();
      toast("Workspace updated.");
      return;
    }
    if (name === "academy-batch") {
      const venues = data.venues.filter(
        (v) =>
          role("super_admin") ||
          data.user.grants.some(
            (g) =>
              g.role === "academy" && (g.scope === "*" || g.scope === v.id),
          ),
      );
      editor(
        "Create a demo training batch",
        input("name", "Batch name") +
          select(
            "venue_id",
            "Academy branch",
            venues.map((v) => [v.id, v.name]),
          ) +
          select(
            "coach_id",
            "Assigned coach",
            data.academy.coaches.map((c) => [
              c.id,
              `${c.name} · ${c.venue_id}`,
            ]),
          ) +
          select(
            "level",
            "Playing level",
            ["Beginner", "Intermediate", "Advanced"].map((v) => [v, v]),
          ) +
          select(
            "plan",
            "Programme type",
            ["Monthly programme", "Session package"].map((v) => [v, v]),
          ) +
          input("capacity", "Seat capacity", 8, "number", 'min="1" max="30"') +
          input("focus", "Training focus"),
        "academy-batch",
      );
      return;
    }
    if (name === "academy-class") {
      editor(
        "Schedule a one-hour class",
        select(
          "batch_id",
          "Batch",
          data.academy.batches.map((b) => [b.id, `${b.name} · ${b.venue}`]),
        ) +
          input("date", "Date", day(), "date") +
          input("hour", "Start hour · IST", 18, "number", 'min="6" max="21"') +
          input("court", "Court number", 1, "number", 'min="1"') +
          input("topic", "Session focus") +
          '<p class="caption">A real dated class in this local demo. Court, coach and learner overlaps are checked before saving.</p>',
        "academy-class",
      );
      return;
    }
    if (name === "product") {
      const p = data.products.find((p) => p.id === key);
      editor(
        "Edit retail product",
        input("name", "Product name", p.name) +
          input(
            "price",
            "Price in rupees",
            p.price / 100,
            "number",
            'min="1" step="0.01"',
          ) +
          input("stock", "Available stock", p.stock, "number", 'min="0"') +
          `<input type="hidden" name="version" value="${p.version}">`,
        `product:${key}`,
      );
      return;
    }
    if (name === "block") {
      const v = data.venues.filter((v) =>
        data.user.grants.some(
          (g) => g.role === "venue" && (g.scope === "*" || g.scope === v.id),
        ),
      );
      editor(
        "Block a court",
        select(
          "venue_id",
          "Branch",
          v.map((v) => [v.id, v.name]),
        ) +
          input("court", "Court number", 1, "number", 'min="1"') +
          input("date", "Date", day(), "date") +
          input(
            "hour",
            "Starting hour (24-hour)",
            18,
            "number",
            'min="6" max="21"',
          ) +
          '<p class="caption">One-hour maintenance block. Existing reservations are protected.</p>',
        "block",
      );
      return;
    }
    if (name === "attendance") {
      editor(
        "Record daily demo attendance",
        input("date", "Date", new Date().toISOString().slice(0, 10), "date") +
          select("status", "Attendance", [
            ["present", "Present"],
            ["absent", "Absent"],
            ["approved_leave", "Approved leave"],
          ]),
        `attendance:${key}`,
      );
      return;
    }
    if (name === "tier-account") {
      editor(
        "Create Tier 2 admin account",
        input("name", "Full name") +
          input("email", "Admin login email", "", "email") +
          input("password", "Initial password", "", "password", 'minlength="10" autocomplete="new-password"') +
          select("role", "Domain admin role", [
            ["academy_admin", "Academy admin (creates academy branches)"],
            ["venue_admin", "Venue / court admin (creates court venues)"],
            ["commerce", "Commerce admin (store & orders)"],
          ]),
        "tier-account",
      );
      return;
    }
    if (name === "branch-create") {
      editor(
        "Create branch and optional owner",
        input("name", "Branch name (e.g. Net Z Rajajinagar West)") +
          input("area", "Area / locality", "Bengaluru") +
          input("courts", "Courts", 4, "number", 'min="1" max="24"') +
          input("price_rupees", "Default court price (INR/hr)", 500, "number", 'min="100" max="10000"') +
          input("owner_name", "Branch owner name", "", "text", 'minlength="2" maxlength="60"') +
          input("owner_email", "Branch owner email", "", "email") +
          input("owner_password", "Branch owner password", "", "password", 'minlength="10" autocomplete="new-password"'),
        "branch-create",
      );
      return;
    }
    if (name === "branch-handoff") {
      const roles = role("super_admin")
        ? [
            ["branch_manager", "Branch owner (academy branch)"],
            ["chief_coach", "Chief coach (1 per branch)"],
            ["academy", "Academy overview admin"],
            ["venue", "Venue / court owner"],
          ]
        : role("academy_admin")
          ? [
              ["branch_manager", "Branch owner (academy branch)"],
              ["chief_coach", "Chief coach (1 per branch)"],
              ["academy", "Academy overview admin"],
            ]
          : [["venue", "Venue / court owner"]];
      editor(
        "Hand over branch to owner",
        select(
          "venue_id",
          "Branch",
          (data.branches_admin || data.venues).map((v) => [v.id, v.name]),
        ) +
          select("role", "Assigned role", roles) +
          input("name", "Owner full name") +
          input("email", "Owner login email", "", "email") +
          input("password", "Initial password (ignored if existing email)", "", "password", 'minlength="10" autocomplete="new-password"'),
        "branch-handoff",
      );
      return;
    }
    if (name === "grant") {
      editor(
        "Assign a scoped role",
        select(
          "user_id",
          "Account",
          data.users.map((u) => [u.id, `${u.name} · ${u.email}`]),
        ) +
          select("role", "Role", [
            ["academy_admin", "Academy admin (global branches)"],
            ["venue_admin", "Venue / court admin (global venues)"],
            ["commerce", "E-commerce admin"],
            ["venue", "Venue admin"],
            ["academy", "Academy admin"],
            ["branch_manager", "Branch manager / owner"],
            ["chief_coach", "Chief coach"],
            ["head_coach", "Head coach"],
            ["senior_coach", "Senior coach"],
            ["assistant_coach", "Assistant coach"],
            ["coach", "Coach"],
            ["admission_staff", "Admissions staff"],
            ["umpire", "Umpire"],
          ]) +
          select("scope", "Branch / match (ignored for commerce)", [
            ...data.venues.map((v) => [v.id, v.name]),
            ["m1", "Demo match m1"],
          ]),
        "grant",
      );
      return;
    }
    busy = true;
    action.disabled = true;
    if (name === "academy-approve" || name === "academy-decline")
      await api(`/admin/academy/members/${key}/decision`, {
        status: name === "academy-approve" ? "active" : "declined",
      });
    if (name === "academy-cancel")
      await api(`/admin/academy/classes/${key}/cancel`, {});
    if (name === "approve") await api(`/admin/admissions/${key}/approve`, {});
    if (name === "fulfil") await api(`/admin/orders/${key}/fulfil`, {});
    if (name === "revoke") await api(`/admin/grants/${key}`, null, "DELETE");
    if (name === "resolve") await api(`/admin/support/${key}/resolve`, {});
    await refresh();
    toast("Saved. The connected account can now see this update.");
  } catch (error) {
    toast(error.message);
    if (error.status === 401) login();
  } finally {
    busy = false;
    action.disabled = false;
  }
});
document.addEventListener("submit", async (e) => {
  if (e.target.matches("[data-desk-form]")) return;
  e.preventDefault();
  const form = e.target;
  const button = form.querySelector("button.button");
  if (!button) return;
  button.disabled = true;
  const fields = Object.fromEntries(new FormData(form));
  try {
    if (form.id === "admin-login") {
      await api("/admin/login", fields);
      await refresh();
      return;
    }
    const [op, key] = form.dataset.operation.split(":");
    if (op === "academy-batch")
      await api("/admin/academy/batches", {
        ...fields,
        capacity: Number(fields.capacity),
      });
    if (op === "academy-class")
      await api("/admin/academy/classes", {
        ...fields,
        court: Number(fields.court),
        hour: Number(fields.hour),
      });
    if (op === "product")
      await api(
        `/admin/products/${key}`,
        {
          ...fields,
          price: Math.round(Number(fields.price) * 100),
          stock: Number(fields.stock),
          version: Number(fields.version),
        },
        "PATCH",
      );
    if (op === "block")
      await api("/admin/blocks", {
        ...fields,
        court: Number(fields.court),
        hour: Number(fields.hour),
      });
    if (op === "attendance")
      await api("/admin/attendance", { ...fields, admission_id: key });
    if (op === "grant") await api("/admin/grants", fields);
    if (op === "tier-account") await api("/admin/accounts", fields);
    if (op === "branch-create")
      await api("/admin/branches", {
        ...fields,
        courts: Number(fields.courts),
        price_rupees: Number(fields.price_rupees),
      });
    if (op === "branch-handoff") await api("/admin/branch-handoff", fields);
    $("#editor").close();
    await refresh();
    toast("Saved successfully.");
  } catch (error) {
    form.querySelector(".form-error").textContent = error.message;
  } finally {
    button.disabled = false;
  }
});
installOperations({
  api,
  refresh,
  toast,
  getBranches: () => data?.academy_operations || [],
  render,
});
installCompetition({
  api,
  refresh,
  editor,
  input,
  select,
  toast,
  getData: () => data,
});
refresh().catch(() => login());
// No background replacement of forms or focus. Operators can explicitly refresh.
