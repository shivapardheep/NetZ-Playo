import PDFDocument from "pdfkit";
import { fileURLToPath } from "node:url";

export const documentTitles = {
  admission: "Admission receipt",
  payment: "Payment receipt",
  identity: "Student ID card",
  certificate: "Certificate",
};

export const documentLayoutVersion = 8;
const asset = (name) =>
  fileURLToPath(new URL("./document-assets/" + name, import.meta.url));
const ink = "#112044";
const muted = "#52627B";
const paper = "#FFFFFF";
const blue = "#244FCD";
const violet = "#6141B4";
const navy = "#14245C";
const haze = "#F0EEFC";
const divider = "#D6DCEF";
const money = new Intl.NumberFormat("en-IN", {
  minimumFractionDigits: 2,
  maximumFractionDigits: 2,
});
const date = new Intl.DateTimeFormat("en-GB", {
  day: "2-digit",
  month: "short",
  year: "numeric",
  timeZone: "UTC",
});
const dateText = (value) =>
  date.format(new Date(value.slice(0, 10) + "T00:00:00Z"));

// Fit against the actual font metrics so long names and coach-authored awards stay in their boxes.
function type(doc, value, x, y, width, height, size, options = {}) {
  const {
    font = "Regular",
    color = ink,
    align = "left",
    middle = false,
    tracking = 0,
  } = options;
  const text = String(value ?? "");
  const wrap = { width, align, characterSpacing: tracking, paragraphGap: 0 };
  doc.font(font).fillColor(color).fontSize(size);
  let measured = doc.heightOfString(text, wrap);
  while (measured > height && size > 3) {
    size -= 0.25;
    doc.fontSize(size);
    measured = doc.heightOfString(text, wrap);
  }
  doc.text(
    text,
    x,
    y + (middle ? Math.max(0, (height - measured) / 2) : 0),
    wrap,
  );
}
function label(doc, value, x, y, width, color = muted, size = 8) {
  type(doc, value.toUpperCase(), x, y, width, size * 1.6, size, {
    font: "Heavy",
    color,
    tracking: size * 0.12,
  });
}
function line(doc, x1, y1, x2, y2, color, weight = 0.7) {
  doc
    .moveTo(x1, y1)
    .lineTo(x2, y2)
    .lineWidth(weight)
    .strokeColor(color)
    .stroke();
}
function logo(doc, x, y, width, onDark = false) {
  doc.image(
    asset(onDark ? "academy-white.png" : "academy-original.png"),
    x,
    y,
    { width },
  );
}

function portrait(doc, record, profile, x, y, width, height = width) {
  const avatar =
    Number.isInteger(profile.avatar) &&
    profile.avatar >= 0 &&
    profile.avatar < 6;
  const source =
    profile.photo || (avatar && asset("avatar-" + profile.avatar + ".png"));
  doc.save();
  if (width === height) doc.circle(x + width / 2, y + height / 2, width / 2);
  else doc.rect(x, y, width, height);
  doc.clip();
  doc.rect(x, y, width, height).fill("#E9EEFF");
  if (source) {
    doc.image(source, x, y, {
      cover: [width, height],
      align: "center",
      valign: "center",
    });
  } else {
    const initials = record.student
      .trim()
      .split(/\s+/)
      .slice(0, 2)
      .map((word) => Array.from(word)[0])
      .join("")
      .toUpperCase();
    type(doc, initials, x, y, width, height, width * 0.34, {
      align: "center",
      middle: true,
      font: "Heavy",
      color: blue,
    });
  }
  doc.restore();
}

// The folded bands follow the direction and colours of the three strokes in the Z.
function ribbonPanel(doc, x, y, w, h) {
  doc.save().rect(x, y, w, h).clip().translate(x, y);
  const gradient = doc
    .linearGradient(0, 0, w, h)
    .stop(0, "#133D99")
    .stop(0.46, "#3739A3")
    .stop(1, "#6530A4");
  doc.rect(0, 0, w, h).fill(gradient);
  doc.scale(w, h);
  doc
    .moveTo(0.39, 1.12)
    .bezierCurveTo(0.76, 0.84, 0.47, 0.17, 0.88, -0.12)
    .lineTo(1.18, -0.12)
    .bezierCurveTo(0.66, 0.35, 0.97, 0.81, 0.62, 1.12)
    .closePath()
    .fill(
      doc
        .linearGradient(0.48, 1, 0.95, 0)
        .stop(0, "#236ABF")
        .stop(0.54, "#564FD2")
        .stop(1, "#9E6BE0"),
    );
  doc
    .moveTo(0.69, 1.1)
    .bezierCurveTo(0.96, 0.81, 0.93, 0.3, 1.16, 0.2)
    .lineTo(1.18, 1.1)
    .closePath()
    .fill("#6347BB");
  doc.restore();
}
function field(doc, key, value, x, y, width, height, size = 12, color = ink) {
  label(doc, key, x, y, width, muted, size < 9 ? 5.8 : 8);
  const top = size < 9 ? 10 : 16;
  type(doc, value || "Not recorded", x, y + top, width, height - top, size, {
    font: "Heavy",
    color,
  });
}

function identity(doc, r, p) {
  const w = doc.page.width,
    h = doc.page.height,
    x = 12,
    body = w - x * 2;
  const center = (value, y, height, size, options = {}) =>
    type(doc, value, x, y, body, height, size, {
      align: "center",
      middle: true,
      ...options,
    });
  const caption = (value, y, color = muted) =>
    center(value.toUpperCase(), y, 9, 5.7, {
      font: "Heavy",
      color,
      tracking: 0.65,
    });
  // Keep the 7:9 passport crop at a smaller scale on the wallet card.
  const mm = 72 / 25.4;
  const photoWidth = 15.4 * mm,
    photoHeight = 19.8 * mm;
  const photoX = (w - photoWidth) / 2,
    photoY = 32;
  doc.rect(0, 0, w, h).fill(paper);
  ribbonPanel(doc, 0, 0, w, 63);
  logo(doc, (w - 45) / 2, 9, 45, true);
  doc
    .lineWidth(0.5)
    .rect(photoX - 1.7, photoY - 1.7, photoWidth + 3.4, photoHeight + 3.4)
    .fillAndStroke(paper, divider);
  portrait(doc, r, p, photoX, photoY, photoWidth, photoHeight);
  center(r.student, 93, 29, 14.3, { font: "Heavy", color: navy });
  center("Student ID  ·  " + p.student_number, 123, 14, 8.5, {
    font: "Heavy",
    color: violet,
  });
  line(doc, 23, 144, w - 23, 144, divider);
  caption("School", 151);
  center(p.school_name || "Not recorded", 161, 23, 9.2, { font: "Heavy" });
  caption("Academy branch", 189);
  center(r.venue, 199, 22, 9.2, { font: "Heavy" });
  doc.rect(0, 227, w, h - 227).fill(haze);
  center("Issued " + dateText(r.day), 227, h - 227, 6.4, { color: navy });

  doc.addPage();
  doc.rect(0, 0, w, h).fill(paper);
  ribbonPanel(doc, 0, 0, w, 83);
  caption("Emergency phone", 14, paper);
  center(p.emergency_phone || "Not recorded", 26, 29, 14.5, {
    font: "Heavy",
    color: paper,
  });
  center(p.emergency_name || "Contact name not recorded", 57, 20, 8.2, {
    color: paper,
  });
  caption("Student ID", 91, violet);
  center(p.student_number, 102, 16, 11.5, { font: "Heavy", color: navy });
  center(r.student, 121, 24, 11.5, { font: "Heavy" });
  line(doc, 23, 152, w - 23, 152, divider);
  caption("Training batch", 162);
  center(r.batch, 173, 25, 9.5, { font: "Heavy" });
  caption("Card reference", 202);
  center(r.id, 211, 11, 5.8, { color: muted });
  doc.rect(0, 227, w, h - 227).fill(haze);
  center("Net Z local academy demo", 227, h - 227, 6.2, { color: navy });
}

function receiptFooter(doc, r, side) {
  const x = 42,
    y = doc.page.height - 53,
    body = doc.page.width - 2 * x;
  line(doc, x, y, x + body, y, divider);
  type(doc, "Receipt ID   " + r.id, x, y + 11, body - 146, 22, 8, {
    color: muted,
  });
  type(
    doc,
    "Local academy demo   /   " + side,
    x + body - 145,
    y + 11,
    145,
    22,
    8,
    { color: muted, align: "right" },
  );
}
function receipt(doc, r, p) {
  const paid = r.kind === "payment";
  const w = doc.page.width,
    x = 42,
    body = w - 2 * x;
  const accent = paid ? violet : blue;
  doc.rect(0, 0, w, doc.page.height).fill(paper);
  ribbonPanel(doc, 0, 0, w, 160);
  logo(doc, x, 26, 83, true);
  type(doc, r.title, x - 1, 78, body, 62, 34, { font: "Heavy", color: paper });
  portrait(doc, r, p, x, 193, 56);
  type(doc, r.student, x + 71, 187, body - 199, 48, 21, {
    font: "Heavy",
    middle: true,
  });
  type(doc, p.student_number, x + 71, 237, body - 199, 19, 10.5, {
    font: "Heavy",
    color: accent,
  });
  field(
    doc,
    "Date issued",
    r.day && dateText(r.day),
    w - x - 112,
    201,
    112,
    47,
    12,
  );
  doc.roundedRect(x, 276, body, 103, 8).fill(paid ? haze : "#EAF1FF");
  doc.roundedRect(x + 13, 293, 3, 68, 1.5).fill(accent);
  label(
    doc,
    paid ? "Amount received" : "Admitted programme",
    x + 28,
    291,
    body - 54,
    accent,
  );
  type(
    doc,
    paid ? "INR " + money.format(r.payment.amount / 100) : r.plan,
    x + 28,
    312,
    body - 54,
    54,
    paid ? 34 : 26,
    { font: "Heavy", color: navy, middle: true },
  );
  type(
    doc,
    paid ? "Payment details" : "Enrolment details",
    x,
    412,
    body,
    31,
    18,
    { font: "Heavy", color: navy },
  );
  const rows = paid
    ? [
        ["Payment date", dateText(r.payment.paid_on)],
        ["Payment method", r.payment.method],
        ["Payment reference", r.payment.reference || "Not supplied"],
        ["Academy branch", r.venue],
        ["Training batch", r.batch],
      ]
    : [
        ["School", p.school_name || "Not recorded"],
        ["Academy branch", r.venue],
        ["Training batch", r.batch],
        ["Training level", r.level],
      ];
  let y = 453;
  for (const [key, value] of rows) {
    line(doc, x, y, w - x, y, divider);
    type(doc, key, x, y + 2, 125, 40, 11, { middle: true, color: muted });
    type(doc, value, x + 138, y + 2, body - 138, 40, 13, {
      middle: true,
      font: "Heavy",
    });
    y += 44;
  }
  line(doc, x, y, w - x, y, divider);
  field(doc, "Issued by", r.issuer, x, y + 22, body, 55, 13);
  receiptFooter(doc, r, paid ? "1 of 1" : "1 of 2");
  if (paid) return;

  doc.addPage();
  doc.rect(0, 0, w, doc.page.height).fill(paper);
  ribbonPanel(doc, 0, 0, w, 160);
  logo(doc, x, 26, 83, true);
  type(doc, "Emergency contact", x, 78, body, 62, 33, {
    font: "Heavy",
    color: paper,
  });
  field(doc, "Contact name", p.emergency_name, x, 201, body, 63, 17);
  doc.roundedRect(x, 276, body, 103, 8).fill(haze);
  label(doc, "Emergency phone", x + 23, 292, body - 46, violet);
  type(
    doc,
    p.emergency_phone || "Not recorded",
    x + 23,
    316,
    body - 46,
    51,
    32,
    { font: "Heavy", color: navy },
  );
  type(doc, "Student details", x, 413, body, 32, 18, {
    font: "Heavy",
    color: navy,
  });
  line(doc, x, 453, w - x, 453, divider);
  field(doc, "Student", r.student, x, 473, body - 151, 80, 18);
  field(doc, "Student ID", p.student_number, w - x - 125, 473, 125, 80, 15);
  line(doc, x, 565, w - x, 565, divider);
  field(doc, "School", p.school_name, x, 588, body, 73, 15);
  field(doc, "Academy branch", r.venue, x, 675, body, 69, 15);
  receiptFooter(doc, r, "2 of 2");
}

function certificate(doc, r, p) {
  const w = doc.page.width,
    h = doc.page.height,
    x = 70,
    right = w - 67,
    body = right - x;
  doc.rect(0, 0, w, h).fill("#FCFBFF");
  ribbonPanel(doc, 0, 0, 22, h);
  doc.rect(22, 0, 3, h).fill("#B6ADFF");
  doc
    .save()
    .opacity(0.075)
    .image(asset("academy-original.png"), w * 0.24, 0, {
      fit: [w * 0.52, h],
      align: "center",
      valign: "center",
    })
    .restore();
  logo(doc, x, 42, 108);
  doc
    .circle(right - 39, 79, 40)
    .lineWidth(2)
    .strokeColor("#7763C9")
    .stroke();
  doc
    .circle(right - 39, 79, 36.5)
    .lineWidth(0.6)
    .strokeColor("#B3A6EC")
    .stroke();
  portrait(doc, r, p, right - 73, 45, 68);
  // Keep the header ornament clear of both the title and the photograph.
  line(doc, x, 116, right - 104, 116, divider);
  const serif = /^[ -~ -ÿ–-”]+$/.test(r.title) ? "Times-Bold" : "Heavy";
  type(doc, r.title, x - 2, 134, body, 85, 45, {
    font: serif,
    middle: true,
    color: navy,
  });
  label(doc, "Presented to", x, 239, body, violet, 9);
  type(doc, r.student, x, 257, body, 63, 34, {
    font: "Heavy",
    middle: true,
    color: navy,
  });
  doc.rect(x, 332, 49, 3).fill(
    doc
      .linearGradient(x, 332, x + 49, 332)
      .stop(0, blue)
      .stop(1, violet),
  );
  type(doc, r.message, x, 352, body - 27, 81, 14, { color: "#374260" });
  line(doc, x, 449, right, 449, divider);
  const half = (body - 35) / 2;
  field(doc, "Issued by", r.issuer, x, 464, half, 44, 12);
  field(doc, "Branch and batch", r.venue, x + half + 35, 464, half, 44, 12);
  type(doc, dateText(r.day), x, 510, half, 23, 10, { color: muted });
  type(doc, r.batch, x + half + 35, 510, half, 28, 10, { color: muted });
  line(doc, x, 545, right, 545, divider);
  type(doc, "Certificate ID   " + r.id, x, 556, body - 161, 21, 8, {
    color: muted,
  });
  type(doc, "Net Z local academy demo", right - 156, 556, 156, 21, 8, {
    color: muted,
    align: "right",
  });
}
export function renderAcademyDocument(record, profile = {}) {
  return new Promise((resolve, reject) => {
    const card = record.kind === "identity";
    const doc = new PDFDocument({
      size: card ? [153.07, 242.65] : "A4",
      layout: record.kind === "certificate" ? "landscape" : "portrait",
      margin: 0,
      info: { Title: record.title, Author: "Net Z Academy" },
    });
    const chunks = [];
    doc.on("data", (chunk) => chunks.push(chunk));
    doc.on("end", () => resolve(Buffer.concat(chunks)));
    doc.on("error", reject);
    doc.registerFont("Regular", asset("manrope-500.ttf"));
    doc.registerFont("Heavy", asset("manrope-750.ttf"));
    if (card) identity(doc, record, profile);
    else if (record.kind === "certificate") certificate(doc, record, profile);
    else receipt(doc, record, profile);
    doc.end();
  });
}
