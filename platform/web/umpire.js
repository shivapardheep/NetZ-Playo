const token = location.hash.slice(1),
  $ = (s) => document.querySelector(s);
const esc = (s) =>
  String(s ?? "").replace(
    /[&<>"']/g,
    (c) =>
      ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" })[
        c
      ],
  );
let data = null,
  busy = false,
  pending = null;
async function api(path, body) {
  const r = await fetch("/api/competition/umpire/" + path, {
    method: "POST",
    headers: { "Content-Type": "application/json" },
    body: JSON.stringify({ ...body, token }),
    cache: "no-store",
  });
  const v = await r.json();
  if (!r.ok) {
    const e = Error(v.error);
    e.status = r.status;
    throw e;
  }
  return v;
}
function render() {
  $("#retry").hidden = !pending;
  $("#refresh").disabled = busy;
  if (!data) return;
  const game = data.score.games.at(-1),
    locked = busy || pending || !["ready", "live"].includes(data.state);
  $("#score").innerHTML =
    `<div class="panel-head"><div><span class="chip">${esc(data.kind)} · ${esc(data.discipline)}</span><h2>${esc(data.event)}</h2><p>${esc(data.venue)} · Round ${data.round}</p></div><span class="status">${esc(data.state)}</span></div><p class="caption">${data.slot ? `${esc(data.slot.date)} · ${data.slot.hour}:00 IST · Court ${data.slot.court}` : "Unscheduled · no court reserved"}<br>Best of ${data.rules.best_of} · ${data.rules.target} points · win by 2 · cap ${data.rules.cap}</p><div class="live-score">${["a", "b"].map((side, i) => `<section><h3>${esc(data["team_" + side])}</h3><b aria-label="${esc(data["team_" + side])} score">${game[i]}</b><button class="button point-button" data-point="${side}" ${locked ? "disabled" : ""}>+1 point</button></section>`).join("")}</div><div class="game-strip">${data.score.games.map((g, i) => `<span class="chip">Game ${i + 1}: ${g[0]} – ${g[1]}</span>`).join("")}</div><p>${data.state === "submitted" ? "Match complete. Awaiting organiser approval. You can undo a mistake before approval." : data.state === "final" ? "Result approved. Scoring is locked." : data.state === "waiting" ? "Waiting for previous-round winners." : ""}</p><button class="button secondary" data-point="undo" ${busy || pending || !["live", "submitted"].includes(data.state) ? "disabled" : ""}>Undo last point</button><p class="caption">Server version ${data.version} · Last update ${esc(new Date(data.updated).toLocaleString())}</p>`;
  $("#retry").hidden = !pending;
  $("#refresh").disabled = busy;
}
async function load() {
  if (busy || pending) return;
  busy = true;
  try {
    data = await api("view", {});
    $("#message").textContent = "Connected · scores saved on the server";
    $("#open-app").href = "/app/#umpire=" + encodeURIComponent(token);
    $("#open-app").hidden = false;
  } catch (e) {
    data = null;
    $("#score").innerHTML = "";
    $("#message").textContent = e.message;
  } finally {
    busy = false;
    render();
  }
}
async function send() {
  if (busy || !pending) return;
  busy = true;
  render();
  try {
    data = await api("score", pending);
    pending = null;
    $("#message").textContent = "Point saved";
  } catch (e) {
    $("#message").textContent = e.message;
    if (e.status) {
      pending = null;
      if (e.status === 403) {
        data = null;
        $("#score").innerHTML = "";
      }
    }
  } finally {
    busy = false;
    render();
  }
}
$("#score").addEventListener("click", (e) => {
  const b = e.target.closest("[data-point]");
  if (!b || busy || pending || !data) return;
  pending = {
    action: b.dataset.point,
    version: data.version,
    request_id: crypto.randomUUID(),
  };
  send();
});
$("#retry").onclick = send;
$("#refresh").onclick = () => {
  pending = null;
  load();
};
if (/^[A-Za-z0-9_-]{43}$/.test(token)) {
  load();
  setInterval(() => {
    if (!document.hidden) load();
  }, 5000);
} else
  $("#message").textContent =
    "Open the complete umpire link shared by your organiser.";
