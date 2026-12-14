// Example: builds a 6-slide demo using every component. Run: node example_deck.js out.pptx
const kit = require("./style_kit");
const { COLOR, L, W, TOP } = kit;

(async () => {
  const pres = kit.createDeck("Style demo");

  kit.titleSlide(pres, {
    eyebrow: "TOPIC AREA · SUBJECT",
    title: ["Deck", "Title"],
    lede: "One or two sentences that say what the audience will understand by the end.",
    meta: [["SUPERVISOR", "Prof. Dr. Name"], ["DEPARTMENT", "Department name"]],
    panel: { label: "PRESENTED BY", rows: [["20220001", "First Student"], ["20220002", "Second Student"], ["20220003", "Third Student"]] },
    notes: "Welcome. Say what the talk covers and in what order.",
  });

  // agenda: numbered cards in a 4-column grid
  let s = kit.contentSlide(pres, { section: "AGENDA", title: "Four parts", notes: "Each part answers a question the part before it raised." });
  ["THE PROBLEM", "THE IDEA", "THE DESIGN", "THE RESULT"].forEach((t, i) => {
    const c = kit.col(4, i);
    kit.card(s, { ...c, y: TOP, h: 1.7, label: "0" + (i + 1), heading: t, body: "One line saying what this part answers." });
  });

  // three cards + dark stat + teal gap card
  s = kit.contentSlide(pres, { section: "01 · THE PROBLEM", title: "Cost climbs, and nothing localizes the fault", notes: "Walk the three cards left to right, then land on the gap." });
  ["THE PACKAGES", "THE FIXTURE", "THE ALTERNATIVES"].forEach((t, i) => kit.card(s, { ...kit.col(3, i), y: TOP, h: 1.7, label: t, heading: "Short bold claim", body: "Two lines of plain explanation in grey." }));
  kit.statCard(s, { x: L, y: 3.5, w: 4.3, h: 3.33, label: "FIXTURE BUILD COST · 2000 FIGURES", rows: [["1,024 nails", "$5k"], ["5,120 nails", "$50k"]], takeaway: "5× the nails, 10× the cost", source: "Source: name the publication and year." });
  kit.card(s, { x: L + 4.5, y: 3.5, w: W - 4.5, h: 3.33, variant: "teal", label: "THE GAP", heading: "A big statement in one line", headingSize: 26, body: "One supporting sentence." });

  // image frame + table + two cards
  s = kit.contentSlide(pres, { section: "01 · THE PROBLEM", title: "A figure on the left, a comparison on the right", notes: "Point at the figure first, then read the table by row." });
  kit.imageFrame(s, { x: L, y: TOP, w: 4.9, h: 3.6, fig: "FIG 1.1", source: "Source: Wikimedia Commons" });
  kit.table(s, { x: L + 5.1, y: TOP, w: W - 5.1, colW: [1.9, 2.45, 2.45], header: ["", "Option A", "Option B"], rows: [["Fixture", "Custom", "None"], ["Contact", "All at once", "One by one"], ["New layout", "New fixture", "New program"]], rowH: 0.6 });
  kit.card(s, { x: L, y: 5.4, w: 5.8, h: 1.43, variant: "orange", label: "THE SHARED LIMIT", body: "A single sentence stating what both options cannot do." });
  kit.card(s, { x: L + 6.0, y: 5.4, w: 5.9, h: 1.43, label: "ANOTHER LIMIT", body: "A supporting card with grey body text." });

  // flow: card -> arrow -> dark card -> arrow -> card, then two cards, then band
  s = kit.contentSlide(pres, { section: "02 · THE IDEA", title: "Control the input, observe the output", notes: "Left to right: control, the hidden node, observe." });
  kit.card(s, { x: L, y: TOP, w: 3.1, h: 1.7, label: "PRIMARY INPUTS", heading: "Where we can drive", body: "The pins we can set from outside." });
  kit.arrow(s, { x: L + 3.1, y: 2.28, w: 1.3, text: "CONTROL", tone: "teal" });
  kit.card(s, { x: L + 4.4, y: TOP, w: 3.1, h: 1.7, variant: "dark", label: "INTERNAL NODE", heading: "The fault site", body: "Deep inside the logic." });
  kit.arrow(s, { x: L + 7.5, y: 2.28, w: 1.3, text: "OBSERVE", tone: "orange" });
  kit.card(s, { x: L + 8.8, y: TOP, w: 3.1, h: 1.7, label: "PRIMARY OUTPUT", heading: "Where we can read", body: "The pins we can measure." });
  kit.card(s, { ...kit.col(2, 0), y: 3.55, h: 1.95, label: "CONTROLLABILITY", labelColor: COLOR.teal, heading: "Set the node to 0 or 1", body: "Definition in one or two sentences." });
  kit.card(s, { ...kit.col(2, 1), y: 3.55, h: 1.95, label: "OBSERVABILITY", heading: "See the node at an output", body: "Definition in one or two sentences." });
  kit.band(s, { y: 5.7, h: 1.13, tag: "THE LINK", bold: "The takeaway in one bold sentence.", text: "One regular sentence that leads to the next slide." });

  // timeline + chips + closing
  s = kit.contentSlide(pres, { section: "03 · HISTORY", title: "From a proposal to a standard", notes: "Dates left to right." });
  kit.timeline(s, { y: TOP + 0.1, items: [{ label: "1985" }, { label: "1990" }, { label: "1994" }, { label: "NOW", active: true }] });
  ["TCK", "TMS", "TDI", "TDO"].forEach((t, i) => kit.chip(s, { x: L + i * 1.3, y: 2.6, w: 1.15, text: t, tone: i === 3 ? "orange" : "teal" }));
  kit.card(s, { ...kit.col(2, 0), y: 3.4, h: 2.0, label: "WE INHERIT", heading: "A verified base", body: ["First point", "Second point", "Third point"] });
  kit.card(s, { ...kit.col(2, 1), y: 3.4, h: 2.0, variant: "orange", label: "WE COULD ADD · TO BE DECIDED", heading: "Candidates", body: ["First candidate", "Second candidate"] });
  kit.band(s, { y: 5.7, h: 1.13, tag: "STATUS", bold: "Not decided yet.", text: "Say plainly what is open." });

  await pres.writeFile({ fileName: process.argv[2] || "style_demo.pptx" });
  console.log("wrote", process.argv[2] || "style_demo.pptx");
})();
