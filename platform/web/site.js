const $ = (s) => document.querySelector(s);
const escape = (s) =>
  String(s ?? "").replace(
    /[&<>"']/g,
    (c) =>
      ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" })[
        c
      ],
  );
const money = (n) =>
  new Intl.NumberFormat("en-IN", {
    style: "currency",
    currency: "INR",
    maximumFractionDigits: 0,
  }).format(n / 100);
let catalog = { venues: [], products: [], games: [], matches: [] },
  user = null,
  bag = new Map(),
  orderKey = crypto.randomUUID();
async function api(path, body) {
  const r = await fetch(`/api${path}`, {
    method: body ? "POST" : "GET",
    headers: body
      ? { "Content-Type": "application/json", "Idempotency-Key": orderKey }
      : {},
    body: body ? JSON.stringify(body) : undefined,
  });
  const data = await r.json();
  if (!r.ok) throw Error(data.error);
  return data;
}
let toastTimer;
function toast(text) {
  $("#toast").textContent = text;
  $("#toast").classList.add("visible");
  clearTimeout(toastTimer);
  toastTimer = setTimeout(() => $("#toast").classList.remove("visible"), 4500);
}
function venues() {
  const q = $("#venue-search").value.toLowerCase();
  const items = catalog.venues.filter((v) =>
    `${v.name} ${v.area}`.toLowerCase().includes(q),
  );
  $("#venue-list").innerHTML =
    items
      .map(
        (v) =>
          `<article class="venue-card"><a href="/app/#venues"><div class="venue-photo"><img src="/assets/court.png" alt="Illustrative indoor badminton court"><span class="chip">Indoor · ${v.courts} courts</span></div><div class="venue-content"><h3>${escape(v.name)}</h3><p>${escape(v.area)} · Bengaluru</p><div class="venue-bottom"><b class="tabular">${money(v.price)} <small>/ hour · demo</small></b><span class="round-link" aria-hidden="true">→</span></div></div></a></article>`,
      )
      .join("") ||
    '<p class="empty">No courts match that area. Try another search.</p>';
}
function games() {
  const items = catalog.games.slice(0, 2);
  $("#game-list").innerHTML = items.length
    ? items
        .map(
          (g) =>
            `<article class="game-card"><span class="chip">${escape(g.skill)} · ${g.closed ? "Closed" : `${g.capacity - g.players} places left`}</span><h3>${escape(g.title)}</h3><p>${escape(g.venue)} · ${escape(g.date)} · ${g.hour}:00</p><a class="text-link" href="/app/#games">Meet ${escape(g.host)} and join</a></article>`,
        )
        .join("")
    : '<article class="game-card"><span class="chip">Open play</span><h3>Be the first to host a game</h3><p>Pick a time, invite interest and let a new playing circle begin.</p><a class="text-link" href="/app/#games">Host a game</a></article><article class="game-card"><span class="chip">All levels</span><h3>From first serves to friendly doubles</h3><p>Join requests stay pending until the host accepts. Conversation opens when you’re in.</p></article>';
}
function live() {
  $("#live-list").innerHTML = catalog.matches
    .map(
      (m) =>
        `<article class="live-card"><h3>Net Z Weekend Open · ${escape(m.status)} · demo</h3><div class="score-row"><span>${escape(m.team_a)}</span><b class="tabular">${m.score_a}</b></div><div class="score-row"><span>${escape(m.team_b)}</span><b class="tabular">${m.score_b}</b></div></article>`,
    )
    .join("");
}
function products() {
  $("#product-list").innerHTML = catalog.products
    .map(
      (p) =>
        `<article class="product-card"><img src="/assets/${escape(p.asset)}" alt="Illustrative ${escape(p.name)}"><div class="product-info"><div class="section-tag">${escape(p.category)}</div><h3>${escape(p.name)}</h3><p>${escape(p.description)}</p><div class="product-footer"><b class="tabular">${money(p.price)}</b><button class="button small" data-add="${p.id}" ${p.stock === 0 ? "disabled" : ""}>${p.stock ? "Add to bag" : "Out of stock"}</button></div></div></article>`,
    )
    .join("");
}
async function refresh() {
  catalog = await api("/catalog");
  venues();
  games();
  live();
  products();
  $("#order-venue").innerHTML = catalog.venues
    .map((v) => `<option value="${v.id}">${escape(v.name)}</option>`)
    .join("");
}
function bagView() {
  const items = [...bag.entries()].map(([key, quantity]) => ({
    ...catalog.products.find((p) => p.id === key),
    quantity,
  }));
  $("#bag-lines").innerHTML =
    items
      .map(
        (p) =>
          `<div class="bag-line"><img src="/assets/${escape(p.asset)}" alt=""><span><b>${escape(p.name)}</b><br><span class="tabular">${p.quantity} × ${money(p.price)}</span></span><button data-remove="${p.id}" aria-label="Remove ${escape(p.name)}">×</button></div>`,
      )
      .join("") ||
    '<p class="empty">Your bag is ready for your next-game essentials.</p>';
  $("#order-form button").disabled = !items.length;
  $("#bag-count").textContent = items.reduce((s, p) => s + p.quantity, 0);
}
document.addEventListener("click", (e) => {
  const close = e.target.closest("[data-close]");
  if (close) close.closest("dialog").close();
  const add = e.target.closest("[data-add]");
  if (add) {
    const p = catalog.products.find((p) => p.id === add.dataset.add);
    if ((bag.get(p.id) || 0) >= Math.min(10, p.stock)) {
      toast("You’ve reached the available quantity.");
      return;
    }
    bag.set(p.id, (bag.get(p.id) || 0) + 1);
    orderKey = crypto.randomUUID();
    bagView();
    toast(`${p.name} added to your bag.`);
  }
  const remove = e.target.closest("[data-remove]");
  if (remove) {
    bag.delete(remove.dataset.remove);
    orderKey = crypto.randomUUID();
    bagView();
  }
});
$("#venue-search").addEventListener("input", venues);
$("#account-button").addEventListener("click", () =>
  user ? location.assign("/app/#profile") : $("#account-dialog").showModal(),
);
$("#bag-button").addEventListener("click", () => {
  bagView();
  $("#bag-dialog").showModal();
});
$("#terms-button").addEventListener("click", () =>
  $("#terms-dialog").showModal(),
);
$("#login-form").addEventListener("submit", async (e) => {
  e.preventDefault();
  const form = e.target;
  const button = form.querySelector("button.button");
  button.disabled = true;
  try {
    const result = await api(
      "/auth/login",
      Object.fromEntries(new FormData(form)),
    );
    user = result.user;
    $("#account-button").textContent = user.name;
    $("#account-dialog").close();
    form.reset();
    toast("Your account is connected.");
  } catch (err) {
    form.querySelector(".form-error").textContent = err.message;
  } finally {
    button.disabled = false;
  }
});
$("#order-form").addEventListener(
  "input",
  () => (orderKey = crypto.randomUUID()),
);
$("#order-form").addEventListener("submit", async (e) => {
  e.preventDefault();
  const form = e.target;
  const button = form.querySelector("button");
  button.disabled = true;
  try {
    if (!user)
      throw Error(
        "Sign in before placing an order. Close your bag and choose Sign in.",
      );
    const fields = Object.fromEntries(new FormData(form));
    await api("/orders", {
      ...fields,
      items: [...bag.entries()].map(([product_id, quantity]) => ({
        product_id,
        quantity,
      })),
    });
    bag.clear();
    orderKey = crypto.randomUUID();
    bagView();
    $("#bag-dialog").close();
    toast(
      "Demo order placed. View it in your app account. No money collected.",
    );
    await refresh();
  } catch (err) {
    form.querySelector(".form-error").textContent = err.message;
  } finally {
    button.disabled = !bag.size;
  }
});
refresh().catch((e) => toast(e.message));
api("/me")
  .then((u) => {
    user = u;
    $("#account-button").textContent = u.name;
  })
  .catch(() => {});
setInterval(async () => {
  if (document.hidden) return;
  try {
    catalog = await api("/catalog");
    live();
    games();
  } catch {
    /* Keep last successful scores; show update failure. */ $(
      "#live .caption",
    ).textContent =
      "Connection interrupted. Scores may be out of date; retrying automatically.";
  }
}, 5000);
