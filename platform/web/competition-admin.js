import { icon } from "./desk-icons.js";
const esc = (s) =>
  String(s ?? "").replace(
    /[&<>"']/g,
    (c) =>
      ({ "&": "&amp;", "<": "&lt;", ">": "&gt;", '"': "&quot;", "'": "&#39;" })[
        c
      ],
  );
const btn = (label, action, event = "", match = "") =>
  `<button type="button" class="button" data-comp="${action}" data-event="${event}" data-match="${match}">${icon({ create: "add_circle", entry: "person_add", draw: "emoji_events", link: "link", revoke: "lock", schedule: "calendar_month", approve: "check_circle", "remove-entry": "cancel" }[action])}${label.replace(/ [＋+]$/, "")}</button>`;
export function competitionPanel(data) {
  const c = data.competition;
  return `<div class="competition-hero"><div><h2>Event management</h2><p>Player entries, singles & doubles, match-specific umpire links.</p></div></div><div class="competition-actions">${btn("Create event +", "create")}</div><p class="competition-note">Demo ranking: winner 100 · finalist 60 · semifinalist 30 · other entrants 10. Singles and doubles are separate. Both registered doubles partners receive the full award. Training/test/trial matches never award tournament points. Guest entries have event records only.</p>${
    c.events
      .map(
        (e) =>
          `<details class="competition-card" open><summary>${esc(e.name)} · ${esc(e.status)}</summary><p>${esc(e.venue)} · ${esc(e.date)} · ${esc(e.kind)} · ${esc(e.discipline)} · Best of ${e.rules.best_of}</p><p class="caption">${e.ranked ? "Demo ranked tournament · minimum four entries" : "Unranked"} · Event date is informational; reserve each ready match’s court separately.</p><div class="entry-preview">${e.entries.map((en) => `<span class="chip">Seed ${en.seed}: ${en.players.map((p) => esc(p.name)).join(" / ")} ${e.status === "draft" ? btn("Remove", "remove-entry", e.id, en.id) : ""}</span>`).join("")}</div>${e.status === "draft" ? `<div class="competition-actions">${btn("Add player / pair", "entry", e.id)}${btn("Preview & publish draw", "draw", e.id)}</div>` : ""}${[
            ...new Set(e.matches.map((m) => m.round)),
          ]
            .map(
              (r) =>
                `<h3>${r === Math.max(...e.matches.map((m) => m.round)) ? "Final" : `Round ${r}`}</h3><div class="bracket-round">${e.matches
                  .filter((m) => m.round === r)
                  .map(
                    (m) =>
                      `<section class="fixture-card"><span class="status">${esc(m.state)}</span><h4>${esc(m.team_a)}<br>vs ${esc(m.team_b)}</h4><div class="game-strip">${m.score.games.map((g, i) => `<span class="chip">G${i + 1} ${g[0]}–${g[1]}</span>`).join("")}</div><p class="caption">${m.slot ? `${esc(m.slot.date)} · ${m.slot.hour}:00 IST · Court ${m.slot.court}` : "No court reserved"}</p><div class="competition-actions">${!["final", "bye"].includes(m.state) ? btn("Create / replace umpire link", "link", e.id, m.id) + btn("Revoke link", "revoke", e.id, m.id) : ""}${m.state === "ready" ? btn("Reserve court", "schedule", e.id, m.id) : ""}${m.state === "submitted" ? btn("Review result", "approve", e.id, m.id) : ""}</div></section>`,
                  )
                  .join("")}</div>`,
            )
            .join("")}</details>`,
      )
      .join("") ||
    '<p class="empty">Create your first competition or training match.</p>'
  }`;
}
export function installCompetition({
  api,
  refresh,
  editor,
  input,
  select,
  toast,
  getData,
}) {
  let working = false;
  document.addEventListener("click", async (ev) => {
    const b = ev.target.closest("[data-comp]");
    if (!b || working) return;
    const c = getData().competition,
      e = c.events.find((e) => e.id === b.dataset.event),
      m = e?.matches.find((m) => m.id === b.dataset.match),
      action = b.dataset.comp;
    try {
      if (action === "create") {
        editor(
          "Create an event",
          input("name", "Event name") +
            select(
              "venue_id",
              "Your branch",
              c.venues.map((v) => [v.id, v.name]),
            ) +
            input(
              "date",
              "Event date",
              new Date().toISOString().slice(0, 10),
              "date",
            ) +
            select("kind", "Event type", [
              ["tournament", "Tournament"],
              ["test", "Academy test match"],
              ["trial", "Academy trial match"],
            ]) +
            select("discipline", "Discipline", [
              ["singles", "Singles"],
              ["doubles", "Doubles"],
            ]) +
            select("best_of", "Match length", [
              [3, "Best of three games"],
              [1, "One game"],
            ]) +
            select("ranked", "Ranking", [
              [false, "Unranked"],
              [true, "Demo tournament ranking"],
            ]) +
            '<p class="caption">21 points, win by two, cap 30. Published local demo rules. No entry fee collected.</p>',
          "competition-create",
        );
        return;
      }
      if (action === "entry") {
        const players = c.players.filter((p) => p.venue_id === e.venue_id);
        editor(
          "Add " + (e.discipline === "singles" ? "a player" : "a doubles pair"),
          Array.from(
            { length: e.discipline === "singles" ? 1 : 2 },
            (_, i) =>
              select("player" + i, "Player " + (i + 1), [
                ["guest", "Add guest by display name"],
                ...players.map((p) => [p.id, p.name]),
              ]) +
              `<label>Guest display name (only for guest)<input name="guest${i}" maxlength="60"></label>`,
          ).join("") +
            '<p class="caption">Registered learners link to their student records. Guest names stay separate; do not enter private contact details. Entry order defines seeds.</p>',
          `competition-entry:${e.id}`,
        );
        return;
      }
      if (action === "schedule") {
        editor(
          "Reserve one court hour",
          input("date", "Date", e.date, "date") +
            input(
              "hour",
              "Start hour · IST",
              10,
              "number",
              'min="6" max="21"',
            ) +
            input("court", "Court number", 1, "number", 'min="1"') +
            `<input type="hidden" name="match_id" value="${m.id}">`,
          "competition-schedule:" + e.id,
        );
        return;
      }
      if (
        action === "remove-entry" &&
        !confirm("Remove this entry before publishing the draw?")
      )
        return;
      if (action === "draw") {
        if (e.entries.length < 2)
          throw Error("Add at least two entries first.");
        let seeds = [1, 2],
          size = 2 ** Math.ceil(Math.log2(e.entries.length));
        while (seeds.length < size)
          seeds = seeds.flatMap((s) => [s, seeds.length * 2 + 1 - s]);
        const label = (n) =>
          e.entries[n - 1]?.players.map((p) => p.name).join(" / ") || "BYE";
        const preview = Array.from(
          { length: size / 2 },
          (_, i) => `${label(seeds[i * 2])} vs ${label(seeds[i * 2 + 1])}`,
        ).join("\n");
        if (
          !confirm(
            "Publish this seeded knockout draw? Entries will lock.\n\n" +
              preview,
          )
        )
          return;
      }
      if (
        action === "approve" &&
        !confirm(
          `Approve ${m.team_a} vs ${m.team_b}?\n${m.score.games.map((g) => g.join("–")).join(", ")}\nWinner: ${m["team_" + m.score.winner]}\nThis advances the bracket and locks scoring.`,
        )
      )
        return;
      if (
        action === "link" &&
        !confirm(
          "Create a new link for this match? Any previous link will stop working. Anyone holding the new link can score this match.",
        )
      )
        return;
      working = true;
      b.disabled = true;
      const result = await api(`/admin/competition/events/${e.id}/${action}`, {
        match_id: m?.id,
        version: m?.version,
        entry_id: action === "remove-entry" ? b.dataset.match : undefined,
      });
      if (action === "link") {
        const web = location.origin + result.web_path,
          app = location.origin + result.app_path;
        editor(
          "Share this match’s umpire link",
          `<p>Anyone holding this link can score <b>${esc(m.team_a)} vs ${esc(m.team_b)}</b>. Expires ${esc(new Date(result.expires).toLocaleString())}.</p><label>Browser link · no app needed<textarea class="share-link" readonly>${esc(web)}</textarea></label><label>Flutter app link<textarea class="share-link" readonly>${esc(app)}</textarea></label><a class="button" href="${esc(web)}" target="_blank" rel="noreferrer">Open umpire scoreboard</a><p class="caption">Localhost links work on this computer. Use a reachable HTTPS deployment for other devices. Copy and share the link only with your umpire.</p>`,
          "competition-link",
        );
        document
          .querySelector(
            '#editor-form button[type="submit"], #editor-form > button:last-child',
          )
          ?.remove();
      } else {
        await refresh();
        toast("Competition updated.");
      }
    } catch (err) {
      toast(err.message);
    } finally {
      working = false;
      b.disabled = false;
    }
  });
  document.addEventListener(
    "submit",
    async (ev) => {
      const form = ev.target;
      if (!form.dataset.operation?.startsWith("competition-")) return;
      ev.preventDefault();
      ev.stopImmediatePropagation();
      const [op, key] = form.dataset.operation.split(":"),
        fields = Object.fromEntries(new FormData(form));
      const button = form.querySelector("button");
      if (button) button.disabled = true;
      try {
        if (op === "competition-create")
          await api("/admin/competition/events", {
            ...fields,
            best_of: Number(fields.best_of),
            ranked: fields.ranked === "true",
          });
        if (op === "competition-entry") {
          const e = getData().competition.events.find((e) => e.id === key);
          const players = Array.from(
            { length: e.discipline === "singles" ? 1 : 2 },
            (_, i) =>
              fields["player" + i] === "guest"
                ? { name: fields["guest" + i] }
                : { user_id: fields["player" + i] },
          );
          await api(`/admin/competition/events/${key}/entries`, { players });
        }
        if (op === "competition-schedule")
          await api(`/admin/competition/events/${key}/schedule`, {
            ...fields,
            hour: Number(fields.hour),
            court: Number(fields.court),
          });
        document.querySelector("#editor").close();
        await refresh();
        toast("Saved.");
      } catch (err) {
        form.querySelector(".form-error").textContent = err.message;
      } finally {
        if (button) button.disabled = false;
      }
    },
    true,
  );
}
