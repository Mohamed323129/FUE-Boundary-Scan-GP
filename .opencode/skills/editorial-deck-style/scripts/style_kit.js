/**
 * style_kit.js — helpers for the "Editorial Teal/Orange" slide style.
 * Requires: npm i pptxgenjs   (node >= 16)
 * Usage:    const kit = require("./style_kit");
 *           const pres = kit.createDeck("My title");
 *           const s = kit.contentSlide(pres, { section: "01 · THE PROBLEM", title: "...", notes: "..." });
 *           kit.card(s, { ...kit.col(3, 0), y: kit.TOP, h: 1.7, label: "...", heading: "...", body: "..." });
 *           await pres.writeFile({ fileName: "out.pptx" });
 */
const pptxgen = require("pptxgenjs");

// ---------- design tokens ----------
const COLOR = {
  bg: "F5F2EB",        // slide background (warm paper)
  ink: "101B2D",       // titles, dark cards, table header
  body: "46505F",      // body text on light cards
  card: "FBFAF6",      // card fill
  cardLine: "E0D9CC",  // card outline
  altRow: "EFEBE2",    // table zebra row
  orange: "A84D0E",    // eyebrow + default labels + "observe/risk" accents
  orangeTint: "F8E5D3",
  teal: "0F6E6E",      // "control/solution" accents
  tealTint: "DDEDEB",
  amber: "F2A541",     // accent ON dark backgrounds only
  onDark: "F5F2EB",
  onDarkBody: "C9D3DF",
  panelDark: "1A2A42", // panel on the dark title slide
  panelLine: "2A3D57",
  slot: "C6B7A9",      // dashed image-slot outline
  muted: "8A8F98",     // sources / captions
  white: "FFFFFF",
};
const FONT = { head: "Arial", mono: "Courier New" };
const L = 0.89, W = 11.9, TOP = 1.58, BOTTOM = 6.83, GAP = 0.2; // inches, 13.33 x 7.5 slide
const R = L + W; // right edge 12.79

// ---------- deck ----------
function createDeck(title) {
  const pres = new pptxgen();
  pres.layout = "LAYOUT_WIDE";
  pres.title = title || "Presentation";
  pres.theme = { headFontFace: FONT.head, bodyFontFace: FONT.head };
  pres.defineSlideMaster({
    title: "CONTENT",
    background: { color: COLOR.bg },
    objects: [{ placeholder: { options: { name: "title", type: "title", x: L, y: 0.92, w: W, h: 0.49, fontFace: FONT.head, fontSize: 30, bold: true, color: COLOR.ink, margin: 0, valign: "top", align: "left" }, text: "" } }],
  });
  pres.defineSlideMaster({ title: "DARK", background: { color: COLOR.ink } });
  return pres;
}

/** n equal columns inside the content width. Returns {x,w} for column i. */
function col(n, i, gap = GAP, x0 = L, width = W) {
  const w = (width - gap * (n - 1)) / n;
  return { x: x0 + i * (w + gap), w };
}

// ---------- slides ----------
/** Dark opening slide. panel = { label, rows: [[mono, text], ...] } optional right panel. meta = [[label, value], ...] */
function titleSlide(pres, o) {
  const s = pres.addSlide({ masterName: "DARK" });
  s.addText(o.eyebrow || "", { x: L, y: 1.23, w: 6.4, h: 0.23, fontFace: FONT.mono, fontSize: 12, bold: true, color: COLOR.amber, charSpacing: 2, margin: 0 });
  s.addText((o.title || []).join("\n"), { x: L, y: 1.69, w: 6.4, h: 1.69, fontFace: FONT.head, fontSize: 60, bold: true, color: COLOR.onDark, margin: 0, valign: "top", lineSpacingMultiple: 0.9 });
  s.addShape("rect", { x: L, y: 3.49, w: 0.67, h: 0.06, fill: { color: COLOR.amber }, line: { color: COLOR.amber, width: 0 } });
  if (o.lede) s.addText(o.lede, { x: L, y: 3.74, w: 6.4, h: 0.95, fontFace: FONT.head, fontSize: 16, color: COLOR.onDarkBody, margin: 0, valign: "top" });
  (o.meta || []).forEach(([label, value], i) => {
    const x = L + i * 2.85;
    s.addText(label, { x, y: 4.92, w: 2.7, h: 0.23, fontFace: FONT.mono, fontSize: 12, bold: true, color: COLOR.amber, margin: 0 });
    s.addText(value, { x, y: 5.16, w: 2.7, h: 0.5, fontFace: FONT.head, fontSize: 12, color: COLOR.onDark, margin: 0, valign: "top" });
  });
  if (o.panel) {
    s.addShape("roundRect", { x: 7.59, y: 0.78, w: 4.85, h: 5.93, rectRadius: 0.1, fill: { color: COLOR.panelDark }, line: { color: COLOR.panelLine, width: 1 } });
    s.addText(o.panel.label, { x: 7.87, y: 1.1, w: 4.3, h: 0.23, fontFace: FONT.mono, fontSize: 12, bold: true, color: COLOR.amber, margin: 0 });
    o.panel.rows.forEach(([a, b], i) => {
      const y = 1.6 + i * 0.52;
      s.addText(a, { x: 7.87, y, w: 1.1, h: 0.4, fontFace: FONT.mono, fontSize: 12, bold: true, color: COLOR.amber, margin: 0, valign: "middle" });
      s.addText(b, { x: 9.05, y, w: 3.2, h: 0.4, fontFace: FONT.head, fontSize: 12, color: COLOR.onDark, margin: 0, valign: "middle" });
    });
  }
  if (o.notes) s.addNotes(o.notes);
  return s;
}

/** Standard content slide: orange mono eyebrow (section) + one-line sentence title. */
function contentSlide(pres, o) {
  const s = pres.addSlide({ masterName: "CONTENT" });
  s.addText(o.section || "", { x: L, y: 0.67, w: W, h: 0.23, fontFace: FONT.mono, fontSize: 12, bold: true, color: COLOR.orange, charSpacing: 1, margin: 0 });
  s.addText(o.title, { placeholder: "title", align: "left", valign: "top" });
  if (o.notes) s.addNotes(o.notes);
  return s;
}

/** Dark closing slide with the same title treatment as content slides (use contentSlide on a DARK master if needed). */

// ---------- components ----------
const VARIANT = {
  default: { fill: COLOR.card, line: COLOR.cardLine, label: COLOR.orange, head: COLOR.ink, body: COLOR.body },
  teal:    { fill: COLOR.tealTint, line: null, label: COLOR.teal, head: COLOR.ink, body: COLOR.ink },
  orange:  { fill: COLOR.orangeTint, line: null, label: COLOR.orange, head: COLOR.ink, body: COLOR.ink },
  dark:    { fill: COLOR.ink, line: null, label: COLOR.amber, head: COLOR.onDark, body: COLOR.onDarkBody },
};

/**
 * Card = rounded rect + ONE text box: mono LABEL, bold heading, grey body.
 * o: {x,y,w,h,variant,label,labelColor,heading,headingSize,body (string | string[] -> bullets),bodySize}
 */
function card(s, o) {
  const v = VARIANT[o.variant || "default"];
  s.addShape("roundRect", { x: o.x, y: o.y, w: o.w, h: o.h, rectRadius: 0.08, fill: { color: v.fill }, line: v.line ? { color: v.line, width: 1 } : { color: v.fill, width: 0 } });
  const runs = [];
  if (o.label) runs.push({ text: o.label, options: { fontFace: FONT.mono, fontSize: 12, bold: true, color: o.labelColor || v.label, breakLine: true, paraSpaceAfter: 4 } });
  if (o.heading) runs.push({ text: o.heading, options: { fontFace: FONT.head, fontSize: o.headingSize || 16, bold: true, color: v.head, breakLine: true, paraSpaceAfter: 4 } });
  const bs = o.bodySize || 12;
  if (Array.isArray(o.body)) o.body.forEach((t, i) => runs.push({ text: t, options: { fontFace: FONT.head, fontSize: bs, color: v.body, bullet: { indent: 12 }, breakLine: i < o.body.length - 1, paraSpaceAfter: 3 } }));
  else if (o.body) runs.push({ text: o.body, options: { fontFace: FONT.head, fontSize: bs, color: v.body } });
  s.addText(runs, { x: o.x + 0.18, y: o.y + 0.16, w: o.w - 0.36, h: o.h - 0.28, margin: 0, valign: "top", lineSpacingMultiple: 1.05 });
}

/** Bottom takeaway band. variant: teal (default) | orange | dark. bold = lead sentence, text = rest. */
function band(s, o) {
  const v = VARIANT[o.variant || "teal"];
  const y = o.y, h = o.h || 0.9;
  s.addShape("roundRect", { x: L, y, w: W, h, rectRadius: 0.08, fill: { color: v.fill }, line: { color: v.fill, width: 0 } });
  s.addText(o.tag, { x: L + 0.18, y, w: 2.4, h, fontFace: FONT.mono, fontSize: 12, bold: true, color: v.label, margin: 0, valign: "middle" });
  const runs = [];
  if (o.bold) runs.push({ text: o.bold + (o.text ? " " : ""), options: { bold: true } });
  if (o.text) runs.push({ text: o.text });
  s.addText(runs, { x: L + 2.81, y, w: W - 3.0, h, fontFace: FONT.head, fontSize: 14, color: v.body === COLOR.onDarkBody ? COLOR.onDark : COLOR.ink, margin: 0, valign: "middle" });
}

/** Big-number card on a dark background: label, rows [[small, BIG]], takeaway, source. */
function statCard(s, o) {
  s.addShape("roundRect", { x: o.x, y: o.y, w: o.w, h: o.h, rectRadius: 0.08, fill: { color: COLOR.ink }, line: { color: COLOR.ink, width: 0 } });
  s.addText(o.label, { x: o.x + 0.2, y: o.y + 0.16, w: o.w - 0.4, h: 0.25, fontFace: FONT.mono, fontSize: 12, bold: true, color: COLOR.amber, margin: 0 });
  (o.rows || []).forEach(([small, big], i) => {
    const y = o.y + 0.55 + i * 0.55;
    s.addText(small, { x: o.x + 0.2, y, w: 1.7, h: 0.5, fontFace: FONT.mono, fontSize: 14, color: COLOR.onDark, margin: 0, valign: "middle" });
    s.addText(big, { x: o.x + 1.95, y, w: o.w - 2.1, h: 0.5, fontFace: FONT.mono, fontSize: 30, bold: true, color: COLOR.amber, margin: 0, valign: "middle" });
  });
  if (o.takeaway) s.addText(o.takeaway, { x: o.x + 0.2, y: o.y + o.h - 1.05, w: o.w - 0.4, h: 0.4, fontFace: FONT.head, fontSize: 16, bold: true, color: COLOR.onDark, margin: 0, valign: "middle" });
  if (o.source) s.addText(o.source, { x: o.x + 0.2, y: o.y + o.h - 0.62, w: o.w - 0.4, h: 0.5, fontFace: FONT.head, fontSize: 10, color: COLOR.onDarkBody, margin: 0, valign: "top" });
}

/**
 * Picture in a cream frame with a dashed slot, then caption "FIG x.y  description  Source: ...".
 * o: {x,y,w,h, entry | path, fig:"FIG 1.1", desc, source, alt, cover}
 *   entry = one record from loadManifest(...) (file, desc, source) - preferred, keeps credits honest.
 * The image is fitted INSIDE the slot (never stretched). Without a file, a dashed [ INSERT IMAGE ] slot is drawn.
 * Alt text = desc (describe what the picture shows, for accessibility).
 */
function imageFrame(s, o) {
  const e = o.entry || {};
  const path = o.path || e.file, desc = o.desc || e.desc || "", src = o.source || e.source || "";
  s.addShape("roundRect", { x: o.x, y: o.y, w: o.w, h: o.h, rectRadius: 0.08, fill: { color: COLOR.card }, line: { color: COLOR.cardLine, width: 1 } });
  const sx = o.x + 0.15, sy = o.y + 0.15, sw = o.w - 0.3, sh = o.h - 0.75;
  s.addShape("rect", { x: sx, y: sy, w: sw, h: sh, fill: { color: COLOR.white }, line: { color: COLOR.slot, width: 1.25, dashType: "dash" } });
  if (path) s.addImage({ path, x: sx + 0.12, y: sy + 0.12, w: sw - 0.24, h: sh - 0.24, sizing: { type: o.cover ? "cover" : "contain", w: sw - 0.24, h: sh - 0.24 }, altText: o.alt || desc || src || "figure" });
  else s.addText("[ INSERT IMAGE ]" + (desc ? "\n" + desc : ""), { x: sx, y: sy, w: sw, h: sh, align: "center", valign: "middle", fontFace: FONT.mono, fontSize: 12, color: COLOR.slot });
  const runs = [{ text: (o.fig || "FIG") + "  ", options: { fontFace: FONT.mono, bold: true, color: COLOR.orange, fontSize: 11 } }];
  if (desc) runs.push({ text: desc + (src ? "  " : ""), options: { fontFace: FONT.head, color: COLOR.ink, fontSize: 10 } });
  if (src) runs.push({ text: /^source/i.test(src) ? src : "Source: " + src, options: { fontFace: FONT.head, color: COLOR.body, fontSize: 10 } });
  s.addText(runs, { x: o.x + 0.18, y: o.y + o.h - 0.5, w: o.w - 0.36, h: 0.35, margin: 0, valign: "middle" });
}

/** Read the images.json written by scripts/fetch_images.py -> { key: {file,w,h,desc,source,url,license} } */
function loadManifest(file) {
  return JSON.parse(require("fs").readFileSync(file, "utf8"));
}

/** Table: ink header with mono caps, bold first column, zebra rows. header[0] may be "" . */
function table(s, o) {
  const border = { type: "solid", color: COLOR.ink, pt: 0.75 };
  const rows = [o.header.map((t) => ({ text: String(t).toUpperCase(), options: { fontFace: FONT.mono, bold: true, fontSize: 12, color: COLOR.onDark, fill: { color: COLOR.ink }, border, valign: "middle", margin: [0, 0.12, 0, 0.12] } }))];
  o.rows.forEach((r, ri) => rows.push(r.map((t, ci) => ({ text: String(t), options: { fontFace: FONT.head, fontSize: 12, bold: ci === 0, color: ci === 0 ? COLOR.ink : COLOR.body, fill: { color: ri % 2 ? COLOR.altRow : COLOR.card }, border, valign: "middle", margin: [0, 0.12, 0, 0.12] } }))));
  s.addTable(rows, { x: o.x, y: o.y, w: o.w, colW: o.colW, rowH: o.rowH || 0.6 });
}

/** Mono pill, e.g. for protocol/part names. tone: teal | orange | dark */
function chip(s, o) {
  const t = { teal: [COLOR.tealTint, COLOR.teal], orange: [COLOR.orangeTint, COLOR.orange], dark: [COLOR.ink, COLOR.amber] }[o.tone || "teal"];
  s.addShape("roundRect", { x: o.x, y: o.y, w: o.w, h: 0.34, rectRadius: 0.17, fill: { color: t[0] }, line: { color: t[0], width: 0 } });
  s.addText(o.text, { x: o.x, y: o.y, w: o.w, h: 0.34, align: "center", valign: "middle", fontFace: FONT.mono, fontSize: 12, bold: true, color: t[1], margin: 0 });
}

/** Small arrow between cards with a mono caption under it. tone: teal (control) | orange (observe) */
function arrow(s, o) {
  const c = o.tone === "orange" ? COLOR.orange : COLOR.teal;
  s.addShape("rightArrow", { x: o.x + (o.w - 0.4) / 2, y: o.y, w: 0.4, h: 0.36, fill: { color: c }, line: { color: c, width: 0 } });
  if (o.text) s.addText(o.text, { x: o.x, y: o.y + 0.42, w: o.w, h: 0.3, align: "center", fontFace: FONT.mono, fontSize: 12, bold: true, color: c, margin: 0 });
}

/** Horizontal timeline: dark pills on a line. items = [{label, active}] */
function timeline(s, o) {
  s.addShape("line", { x: L, y: o.y + 0.17, w: W, h: 0, line: { color: COLOR.ink, width: 1.5 } });
  o.items.forEach((it, i) => {
    const n = o.items.length, w = 0.95, x = L + (n === 1 ? 0 : i * ((W - w) / (n - 1)));
    s.addShape("roundRect", { x, y: o.y, w, h: 0.34, rectRadius: 0.17, fill: { color: it.active ? COLOR.orange : COLOR.ink }, line: { color: COLOR.bg, width: 0 } });
    s.addText(it.label, { x, y: o.y, w, h: 0.34, align: "center", valign: "middle", fontFace: FONT.mono, fontSize: 12, bold: true, color: COLOR.onDark, margin: 0 });
  });
}

/** Small grey source line (use under figures / stats when the number is not yours). */
function source(s, text, x, y, w) {
  s.addText(text, { x, y, w, h: 0.25, fontFace: FONT.head, fontSize: 10, color: COLOR.muted, margin: 0 });
}

module.exports = { createDeck, titleSlide, contentSlide, card, band, statCard, imageFrame, table, chip, arrow, timeline, source, loadManifest, col, COLOR, FONT, L, W, R, TOP, BOTTOM, GAP };
