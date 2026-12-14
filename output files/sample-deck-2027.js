// Four-slide 2027 style sample. Uses the Boundary Scan editorial style kit.
const kit = require("../.opencode/skills/editorial-deck-style/scripts/style_kit.js");
const { COLOR, FONT, L, W, TOP } = kit;

const pres = kit.createDeck("IEEE 1149.1 Boundary Scan Wrapper for a 4-bit Adder");

// Title slide follows the kit's title-slide tokens, using the full width for the long title.
{
  const s = pres.addSlide({ masterName: "DARK" });
  s.addText("2027 PROJECT · STYLE SAMPLE", {
    x: L, y: 1.08, w: W, h: 0.28, fontFace: FONT.mono, fontSize: 12,
    bold: true, color: COLOR.amber, charSpacing: 2, margin: 0,
  });
  s.addText("IEEE 1149.1 Boundary Scan\nWrapper for a 4-bit Adder", {
    x: L, y: 1.75, w: W, h: 2.05, fontFace: FONT.head, fontSize: 60,
    bold: true, color: COLOR.onDark, margin: 0, valign: "top",
    lineSpacingMultiple: 0.9,
  });
  s.addShape("rect", {
    x: L, y: 4.13, w: 0.67, h: 0.06,
    fill: { color: COLOR.amber }, line: { color: COLOR.amber, width: 0 },
  });
  s.addText("STYLE SAMPLE - no project results yet", {
    x: L, y: 4.48, w: W, h: 0.48, fontFace: FONT.head, fontSize: 18,
    color: COLOR.onDarkBody, margin: 0, valign: "top",
  });
  s.addNotes("Introduce this as a visual sample for the 2027 project. The title identifies the design focus: an IEEE 1149.1 boundary-scan wrapper around a 4-bit adder. No project results are presented; next, establish the project scope and target.");
}

// Project overview.
{
  const s = kit.contentSlide(pres, {
    section: "PROJECT SNAPSHOT",
    title: "A JTAG wrapper built around a four-bit adder",
    notes: "This project studies a single-chip JTAG boundary-scan wrapper around a 4-bit full-adder. The design is written in VHDL-93. The stated toolchain and board are Xilinx ISE 14.7 with ISim and a Nexys 3 Spartan-6; next, we will identify the five blocks in the owner's scope.",
  });
  const cards = [
    { label: "PURPOSE", heading: "Boundary scan", body: "A JTAG wrapper around a 4-bit full-adder circuit under test." },
    { label: "DESCRIPTION", heading: "VHDL-93", body: "The design language specified for the project blocks." },
    { label: "TARGET", heading: "ISE 14.7 · Nexys 3", body: "Xilinx ISE 14.7 with ISim; Nexys 3 using a Spartan-6 FPGA." },
  ];
  cards.forEach((c, i) => kit.card(s, { ...kit.col(3, i), y: TOP, h: 3.0, ...c }));
  kit.band(s, {
    y: 4.95, h: 0.95, tag: "SCOPE",
    bold: "Planned work: build and check each block separately.",
    text: "This sample describes the plan, not completed work.",
  });
  kit.source(s, "Source: docs/PROJECT_CONTEXT.md", L, 6.52, W);
}

// All five blocks, current state explicit.
{
  const s = kit.contentSlide(pres, {
    section: "OWNER'S FIVE BLOCKS",
    title: "Five blocks are queued for implementation",
    notes: "These are the five blocks assigned to the owner: Boundary_Scan_Cell, BSR_in, BSR_out, Bypass_Register, and TDO_Mux. The current plan marks each as not started. The brief also states that src/ and tb/ are empty, so this slide makes no claim of implementation or verification; next, show the intended sequence of work.",
  });
  const blocks = ["Boundary_Scan_Cell", "BSR_in", "BSR_out", "Bypass_Register", "TDO_Mux"];
  blocks.slice(0, 3).forEach((name, i) => kit.card(s, {
    ...kit.col(3, i), y: TOP, h: 1.72,
    label: "NOT STARTED", heading: name, body: "No implementation or block testbench yet.",
  }));
  blocks.slice(3).forEach((name, i) => kit.card(s, {
    ...kit.col(2, i), y: 3.55, h: 1.72,
    label: "NOT STARTED", heading: name, body: "No implementation or block testbench yet.",
  }));
  kit.band(s, {
    y: 5.62, h: 0.78, tag: "STATUS",
    bold: "All five blocks remain not started.",
    text: "The provided brief says src/ and tb/ are empty.",
  });
  kit.source(s, "Source: shared/PLAN.md; empty-directory status from the provided brief", L, 6.55, W);
}

// Roadmap only; no stages represented as complete.
{
  const s = kit.contentSlide(pres, {
    section: "ROADMAP · 2027",
    title: "The next work runs from RTL to handoff",
    notes: "This is the planned sequence, not a completion report. First, write the VHDL blocks and create standalone testbenches. Then compile and simulate with GHDL, followed by a separate ISim check in the ISE toolchain. The handoff should include source, port information, testbenches, real run logs, and a note for the next team member.",
  });
  const steps = [
    ["01", "Write VHDL", "Implement the five owner blocks in VHDL-93."],
    ["02", "Build testbenches", "Create a standalone testbench for each block."],
    ["03", "Run GHDL", "Compile and simulate with --std=93c."],
    ["04", "Check ISim", "Run the ISE 14.7 simulator as a separate check."],
    ["05", "Handoff", "Package source, port tables, tests, run logs, and a next-step note."],
  ];
  steps.forEach(([label, heading, body], i) => kit.card(s, {
    ...kit.col(5, i), y: TOP + 0.15, h: 2.9,
    label, heading, body,
  }));
  kit.band(s, {
    y: 5.0, h: 0.9, tag: "PLAN",
    bold: "Verification evidence comes before handoff.",
    text: "No simulation result or completed milestone is claimed here.",
  });
  kit.source(s, "Sources: docs/PROJECT_CONTEXT.md; handoff requirements from project instructions", L, 6.52, W);
}

(async () => {
  const output = "output files/sample-deck-2027.pptx";
  await pres.writeFile({ fileName: output });
  console.log("wrote", output);
})();
