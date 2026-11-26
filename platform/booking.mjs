import { id } from "./db.mjs";

// Development fixture terms only; these are not published commercial policies.
export const demoBookingPolicy = Object.freeze({
  version: "local-court-demo-v1",
  title: "Local demonstration reservation",
  text: "One hour of synthetic court inventory. No money is collected, no real admission is granted, and cancellation releases only this local reservation. No refund is involved.",
  quote_seconds: 180,
  hold_seconds: 300,
});

export function createBookingService({
  db,
  once,
  transaction,
  exists,
  fail,
  string,
  integer,
  date,
  audit,
  notify,
  clock = Date.now,
}) {
  const get = (sql, ...args) => db.prepare(sql).get(...args);
  const all = (sql, ...args) => db.prepare(sql).all(...args);
  const run = (sql, ...args) => db.prepare(sql).run(...args);
  const timestamp = () => new Date(clock()).toISOString();
  function owned(table, key, user) {
    const record = exists(table, string(key));
    if (record.user_id !== user.id)
      fail(403, "This checkout belongs to another account.");
    return record;
  }
  function quoteView(q) {
    return {
      ...q,
      venue: exists("venues", q.venue_id).name,
      policy: JSON.parse(q.policy),
      server_time: clock(),
      duration_minutes: 60,
    };
  }
  function holdView(h) {
    return {
      ...h,
      quote: quoteView(exists("booking_quotes", h.quote_id)),
      server_time: clock(),
    };
  }
  function expire() {
    const expired = all(
      "SELECT id FROM booking_holds WHERE status='active' AND expires<=?",
      clock(),
    );
    if (!expired.length) return;
    transaction(() => {
      for (const h of expired) {
        // Delete only the allocation still owned by this exact hold.
        run("DELETE FROM allocations WHERE kind='hold' AND source_id=?", h.id);
        run(
          "UPDATE booking_holds SET status='expired' WHERE id=? AND status='active'",
          h.id,
        );
      }
    });
  }
  function quote(req, user, body) {
    const result = once(req, user, "booking.quote", body, () => {
      const venue = exists("venues", string(body.venue_id));
      const court = integer(body.court, 1, venue.courts);
      const hour = integer(body.hour, 6, 21);
      const day = date(body.date, true, hour);
      const start = Date.parse(
        `${day}T${String(hour).padStart(2, "0")}:00:00+05:30`,
      );
      if (start <= clock()) fail(409, "This court time has already started.");
      const quoteId = id();
      run(
        "INSERT INTO booking_quotes VALUES(?,?,?,?,?,?,?,?,?,?,?)",
        quoteId,
        user.id,
        venue.id,
        court,
        day,
        hour,
        venue.price,
        "INR",
        JSON.stringify(demoBookingPolicy),
        Math.min(start, clock() + demoBookingPolicy.quote_seconds * 1000),
        timestamp(),
      );
      return { id: quoteId };
    });
    return quoteView(owned("booking_quotes", result.id, user));
  }
  function hold(req, user, body) {
    const result = once(req, user, "booking.hold", body, () => {
      const q = owned("booking_quotes", body.quote_id, user);
      const previous = get(
        "SELECT * FROM booking_holds WHERE quote_id=?",
        q.id,
      );
      if (previous) return { id: previous.id };
      if (q.expires <= clock())
        fail(409, "This quote has expired. Review a new quote.");
      if (
        get(
          "SELECT count(*) n FROM booking_holds WHERE user_id=? AND status='active'",
          user.id,
        ).n >= 3
      )
        fail(409, "Finish or release an existing checkout first.");
      if (
        get(
          "SELECT id FROM allocations WHERE venue_id=? AND court=? AND date=? AND hour=?",
          q.venue_id,
          q.court,
          q.date,
          q.hour,
        )
      )
        fail(409, "This court is no longer available. Choose another time.");
      const holdId = id();
      const start = Date.parse(
        `${q.date}T${String(q.hour).padStart(2, "0")}:00:00+05:30`,
      );
      run(
        "INSERT INTO booking_holds VALUES(?,?,?,?,?,?,?)",
        holdId,
        q.id,
        user.id,
        "active",
        Math.min(start, clock() + JSON.parse(q.policy).hold_seconds * 1000),
        null,
        timestamp(),
      );
      run(
        "INSERT INTO allocations VALUES(?,?,?,?,?,?,?)",
        id(),
        q.venue_id,
        q.court,
        q.date,
        q.hour,
        "hold",
        holdId,
      );
      audit(user.id, "booking.hold_created", holdId, { quote_id: q.id });
      return { id: holdId };
    });
    return holdView(owned("booking_holds", result.id, user));
  }
  function read(user, holdId) {
    return holdView(owned("booking_holds", holdId, user));
  }
  function release(user, holdId) {
    transaction(() => {
      const h = owned("booking_holds", holdId, user);
      if (h.status === "confirmed")
        fail(
          409,
          "This checkout is already confirmed. Open your booking to cancel it.",
        );
      if (h.status !== "active") return;
      run("DELETE FROM allocations WHERE kind='hold' AND source_id=?", h.id);
      run("UPDATE booking_holds SET status='released' WHERE id=?", h.id);
      audit(user.id, "booking.hold_released", h.id);
    });
    return read(user, holdId);
  }
  function confirm(req, user, body) {
    const result = once(req, user, "booking", body, () => {
      const h = owned("booking_holds", body.hold_id, user);
      const q = owned("booking_quotes", h.quote_id, user);
      const policy = JSON.parse(q.policy);
      if (body.accepted !== true || body.policy_version !== policy.version)
        fail(400, "Review and accept these exact reservation terms.");
      if (h.status === "confirmed") return { id: h.booking_id };
      if (h.status !== "active" || h.expires <= clock())
        fail(409, "This hold is no longer active. Choose a time again.");
      const allocation = get(
        "SELECT * FROM allocations WHERE kind='hold' AND source_id=?",
        h.id,
      );
      if (
        !allocation ||
        allocation.venue_id !== q.venue_id ||
        allocation.court !== q.court ||
        allocation.date !== q.date ||
        allocation.hour !== q.hour
      )
        fail(409, "This hold no longer owns the court. Choose a time again.");
      const bookingId = id();
      run(
        "INSERT INTO bookings VALUES(?,?,?,?,?,?,?,?,?)",
        bookingId,
        user.id,
        q.venue_id,
        q.court,
        q.date,
        q.hour,
        q.amount,
        "demo_reserved",
        timestamp(),
      );
      run(
        "UPDATE allocations SET kind='booking',source_id=? WHERE id=?",
        bookingId,
        allocation.id,
      );
      run(
        "UPDATE booking_holds SET status='confirmed',booking_id=? WHERE id=?",
        bookingId,
        h.id,
      );
      run(
        "INSERT INTO booking_acceptances VALUES(?,?,?,?,?)",
        bookingId,
        q.id,
        user.id,
        policy.version,
        timestamp(),
      );
      audit(user.id, "booking.created", bookingId, {
        hold_id: h.id,
        quote_id: q.id,
        policy_version: policy.version,
      });
      notify(
        user.id,
        "Demo court reserved",
        `${exists("venues", q.venue_id).name} · ${q.date} · ${q.hour}:00. No payment was collected.`,
      );
      return { id: bookingId };
    });
    return exists("bookings", result.id);
  }
  const active = (user) =>
    all(
      "SELECT * FROM booking_holds WHERE user_id=? AND status='active' ORDER BY created DESC",
      user,
    ).map(holdView);
  return { expire, quote, hold, read, release, confirm, active };
}
