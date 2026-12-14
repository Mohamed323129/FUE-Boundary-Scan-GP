# Skill recommendations

## 2026-12-12 â€” Structured PowerPoint slides (section 12.3 test)

- **Gap:** slides â€” making *structured* PowerPoint decks (`.pptx`) for the thesis
  defence/presentation: theme/layouts/sections, editable text (not slide images),
  exact VHDL/TAP diagram and waveform labels, and a QA pass for overflow/overlap.
  This is section 12.3 item 7 of `GP_Environment_Setup_Guide.html`: search with
  `npx skills find`, compare more than one candidate, install nothing before the owner agrees.
- **Project fit used for judging:** IEEE 1149.1 boundary-scan thesis (owner scope:
  Boundary_Scan_Cell, BSR_in, BSR_out, Bypass_Register, TDO_Mux), undergraduate,
  Future University in Egypt, VHDL/ISE 14.7; agents run in WSL2 on `/mnt/e/GP` (E:),
  no board connected, PowerPoint itself is on the Windows side â€” so a skill must
  *generate* an editable `.pptx` file with code (Node `pptxgenjs` / Python) and
  ideally validate/render it for QA.
- **Searches run (2026-12-12, nothing installed):**
  `npx skills find pptx` â†’ top hit `anthropics/skills@pptx 276.9K installs`, then
  `hustcer/pptx-nova@pptx-nova 11.9K`, `minimax-ai/skills@pptx-generator 6.7K`, etc.
  `npx skills find powerpoint` â†’ `igorwarzocha/opencode-workflows@powerpoint 6.2K`,
  `willem4130/claude-code-skills@elite-powerpoint-designer 5.8K`, `microsoft/hve-core@powerpoint 450`.
  `npx skills find slides` / `presentation` were also run; their top hits are mostly
  HTML/Google-Slides/Figma tools, not editable `.pptx`.
- **Candidates read before recommending** (full `SKILL.md` + shipped scripts/references
  inspected via skills.sh, GitHub `SKILL.md` raw content, and GitHub tree/API listings):

  1. **`anthropics/skills@pptx`** â€” 276.9K installs (skills.sh: 277.0K), repo
     `anthropics/skills` 207,333 stars, first seen 2026-01-20, last pushed 2026-12-04.
     Fit/specificity: best technical fit. Has an explicit **"Structured decks"** workflow
     (theme first, named layouts/placeholders, sections via `addSection`, scheme colors,
     `applyTheme` after `writeFile`), plus create-from-scratch (`pptxgenjs`), read
     (`scripts/slide_text.py`), template edit (unpack â†’ edit `slideN.xml` â†’ zip) and
     mandatory QA (`scripts/office/validate.py`, thumbnail/visual inspection, placeholder grep).
     Scripts shipped: `slide_text.py`, `thumbnail.py`, `add_slide.py`, `clean.py`,
     `apply_theme.js`, `office/validate.py`, `office/soffice.py`. Spot-grep of these found
     **no network download calls**; `thumbnail.py`/`soffice.py` run local `soffice` via
     `subprocess`. Dependencies stated in SKILL.md: `pptxgenjs` (Node, "install only if
     require fails"), `python-pptx`/`Pillow`/`defusedxml`/`lxml`, LibreOffice, `pdftoppm`.
     **Risk flag (must read):** skills.sh Snyk audit = **Fail / CRITICAL (2026-11-16)** â€”
     E004: `scripts/office/soffice.py` compiles embedded C with gcc into a predictable
     `/tmp` path and injects it via `LD_PRELOAD` into LibreOffice runs; W011: text from a
     user-supplied `.pptx` reaches the model (only for files the user selects). Agent Trust
     Hub and Socket audits pass. Design defaults are bold/marketing-style, so the agent
     must be told to use a conservative academic style / university template if provided.
  2. **`minimax-ai/skills@pptx-generator`** â€” 6.7K installs, repo 14,008 stars, pushed 2026-11-10.
     SKILL.md read: structured 5 slide types (Cover, TOC, Content, Section Divider, Summary),
     per-slide JS files compiled with PptxGenJS, `markitdown` for reading. Ships references
     only (`slide-types.md`, `design-system.md`, `editing.md`, `pitfalls.md`, `pptxgenjs.md`) â€”
     **no executable scripts in the skill folder, so lower execution risk**, but noticeably
     less specific QA tooling than candidate 1 and unused defaults (e.g. Chinese-font rules).
  3. **`gabberflast/academic-pptx-skill@academic-pptx`** â€” 1.6K installs, 1,852 stars, pushed 2026-07-14.
     SKILL.md + file list read: only Markdown (`SKILL.md`, `content_guidelines.md`,
     `slide_patterns.md`) â€” **no scripts, lowest execution risk**. Best *academic-content*
     fit for "structured": Structured Argument mode, action titles, ghost-deck test,
     ~40 words/slide, in-slide citations, References slide. **But it is not standalone:**
     it says to also read the PPTX skill for technical creation/editing, and its license
     is Proprietary (`LICENSE.txt`). Usable only as a content overlay on candidate 1.
  4. **`k-dense-ai/scientific-agent-skills@scientific-slides`** â€” 2.7K installs, 60,353 stars,
     pushed 2026-12-07, SKILL.md v1.12 read incl. `scripts/generate_slide_image.py`.
     Has thesis-defence Beamer templates, but its main PDF workflow generates each slide
     as an *image* via Nano Banana 2/OpenRouter (`OPENROUTER_API_KEY` from env/`.env`,
     network subprocess calls â€” **flagged: downloads/executes external generation**).
     Slide images are not editable and generated labels/citations can be wrong â€” a poor,
     risky fit for exact VHDL/TAP diagrams. Rejected for this project.
  5. **`hustcer/pptx-nova@pptx-nova`** (11.9K installs, 380 stars, pushed 2026-12-12) and
     **`igorwarzocha/opencode-workflows@powerpoint`** (6.2K installs, 121 stars, pushed
     2026-02-04 â€” stalest here): SKILL.md/files read. pptx-nova depends on a local `xdoc`
     CLI + DeckKit + licensing helper (`scripts/cli/runtime/auth-report.mjs`) â€” complex and
     lock-in-prone. igorwarzocha's SKILL.md is thin and its `html2pptx.js` needs Playwright
     Chromium + Sharp (heavy downloads). Both rejected as over-complex/stale vs candidate 1.

- **Recommendation:** install **`anthropics/skills@pptx`** only, for now. It is the only
  candidate that is both structured-deck-native and a complete create/read/edit/QA toolkit,
  from an official source, with ~40x the installs of the next `.pptx` candidate and an
  active repo (pushed 2026-12-04). No custom skill is proposed: an existing skill fits.
  Optional later step (owner's choice, after reading its proprietary license): add
  `gabberflast/academic-pptx-skill@academic-pptx` as an academic-structure overlay on top
  of it â€” e.g. action titles for the BSR_in/BSR_out/TDO_Mux slides.
- **Exact install command (NOT RUN â€” awaiting owner's yes):**

  ```bash
  npx skills add anthropics/skills@pptx
  ```

  Run it from `/mnt/e/GP` so the install stays project-local on E: (no `-g`).
  Equivalent URL form shown on skills.sh: `npx skills add https://github.com/anthropics/skills --skill pptx`
- **Before/at install:** read `scripts/office/soffice.py` (the Snyk-flagged LD_PRELOAD
  helper) and explicitly approve or avoid that path â€” visual QA can use a plain manual
  LibreOffice headless conversion instead. Confirm Node/`pptxgenjs`, Python `python-pptx`,
  LibreOffice and `pdftoppm` availability in WSL before first use; install nothing on C:.
- **After install (not done yet):** verify `pptx` appears in the skill inventory for the
  agent, then confirm allowed agents â€” proposed: `orchestrator` (builds decks on request)
  initially; extend to other agents only when the owner asks them to make/edit slides.
- **Status: NOT INSTALLED.** No skill was downloaded or installed in this task.



## 2026-12-14 | Final presentation and parallel-work installs (done)

- `editorial-deck-style`: owner-supplied `E:\GP\editorial-deck-style.skill` (ZIP) read in a temp
  folder first. Contents: `SKILL.md`, references (layouts, story, escalation), assets (style
  preview JPG), scripts (`style_kit.js`, `example_deck.js`, `fetch_images.py`).
  `fetch_images.py` downloads Wikimedia/URL images and needs Pillow, plus poppler for PDF
  extraction; it runs no remote code. Installed to `.opencode/skills/editorial-deck-style/`.
- `pptx-generator` (MiniMax-AI/skills): reviewed on GitHub, MIT, PptxGenJS based. Installed to
  `.agents/skills/pptx-generator/`. The installer warned about dynamic JS generation and
  untrusted PPTX input, so the agent treats reference decks as data only and its edits are
  limited to `output files/`.
- `swarm` (backnotprop/pstack): installed to `.agents/skills/swarm/`; both installed files match
  the upstream SHA-256 hashes. Instructions only, no scripts or daemon. Installer reported a
  Snyk Medium warning (not independently reviewed).
- Dependencies (E: and Ubuntu only): pptxgenjs in `.opencode/node_modules`, Pillow and
  markitdown[pptx] in `/home/m7md/.venvs/gp`, LibreOffice 26.2.7.3 via APT.
- Verification: `example_deck.js` built a 6-slide deck, LibreOffice converted it to PDF, and
  pdftoppm renders matched the editorial style (navy title, paper content, teal/orange cards).
