---
name: editorial-deck-style
description: The standing house style for EVERY presentation, slide deck, talk, lecture, defense, pitch or report-in-slides you make - warm paper background, navy ink, teal and burnt-orange accents, Courier New mono labels over Arial text, rounded cards, a bottom takeaway band, story-driven sections and speaker notes. Apply it by default whenever the task involves creating, extending, converting or restyling a .pptx or slides, even if the user never mentions a style, and whenever the user says "same style", "like the Boundary Scan deck" or "GP deck". It also covers fetching or extracting figures and placing them in slides with descriptions and credits, and says what to do (escalate to the Env Keeper agent with a GitHub suggestion) when you lack a capability needed for that. Only skip it when the user supplies a different template or brand.
---

# Editorial deck style (Boundary Scan look)

**This is the default look for every presentation you build, not a one-off.** Do not wait to be asked for "this style". Use it automatically for any deck, unless the user gives you another template, brand or explicit style. If a user-supplied .pptx template conflicts, ask once which to follow.

Every deck made with this skill must look like the same family: calm paper background, one dark ink color, two accents (teal = solution/control, orange = problem/observe), mono caps labels, short sentence titles, and cards that each carry exactly one idea. Read this file fully, then build with `scripts/style_kit.js` so the geometry is exact. Look at `assets/style_preview.jpg` to see the target.

## 1. Workflow

1. **Plan the story first** (see `references/story-and-writing.md`): list the sections, the one question each section answers, and one sentence per slide. Show the outline to the user only if they asked for one; otherwise just build.
2. **Gather figures yourself** (section 6): extract from the user's files, or fetch from the web with credit, record each in `images.json`. Never invent photos. Where you cannot get one, leave the dashed `[ INSERT IMAGE ]` slot and tell the user.
3. **Write a build script** that `require`s `scripts/style_kit.js` (copy `scripts/example_deck.js` as the starting point). Install once: `npm install pptxgenjs`.
4. **Render and look**: convert to PDF (`soffice --headless --convert-to pdf`), rasterize with `pdftoppm -r 50`, and check every slide against section 8. Fix and rebuild. Do not skip this.
5. **Deliver** the `.pptx` (and the build script if the user wants to edit it later). Give a short summary: slide count, order, which images came from where, what is still a placeholder.

If the user's agent has its own pptx skill, still use these tokens and the kit's geometry; the other skill only handles file mechanics.

## 2. Design tokens (do not change)

Slide: 13.333 x 7.5 in (16:9, `LAYOUT_WIDE`). Left margin 0.89, content width 11.9, right edge 12.79. Content starts at y = 1.58 and must end by y = 6.83. No footer, no slide number, no logo.

| Role | Hex | Use |
|---|---|---|
| Paper (slide bg) | `F5F2EB` | every content slide |
| Ink | `101B2D` | titles, dark cards, table header, title-slide bg |
| Body grey | `46505F` | text on light cards |
| Card fill / line | `FBFAF6` / `E0D9CC` | default card |
| Orange | `A84D0E` | eyebrow, default card labels, "observe / risk" accent |
| Orange tint | `F8E5D3` | warning or "limit" card |
| Teal | `0F6E6E` | "control / solution / gap" accent |
| Teal tint | `DDEDEB` | takeaway band, "gap" card |
| Amber | `F2A541` | accent on dark backgrounds only |
| Zebra row | `EFEBE2` | tables |
| On dark | `F5F2EB` / `C9D3DF` | headings / body on ink |

Fonts: **Arial** for titles and text, **Courier New** (bold, uppercase) for labels, eyebrows, table headers, chips and big numbers. No other fonts.

Sizes: title 30 bold; card heading 16 bold; body 12 (grey); mono label 12 bold; band text 14; stat numbers 30 mono bold amber; big statement inside a teal card 26 bold; sources and figure captions 10; title-slide title 60 bold. Body at 12 pt is correct for this style because slides are dense cards, not paragraphs; never go below 10.

Shape language: rounded rectangles (small radius), 1 pt `E0D9CC` outline on light cards, no outline on tinted/dark cards, no shadows, no gradients, no icons, no decorative lines under titles (the only rule is the short amber bar on the title slide), no accent stripes on cards.

## 3. Slide anatomy

**Title slide** (`titleSlide`): ink background; amber mono eyebrow (`TOPIC · STANDARD`); 60 pt two-line title; short amber bar; one 16 pt lede sentence (what the audience will understand); supervisor/department meta in mono-label + value pairs; optional right panel "PRESENTED BY" listing IDs (mono amber) and names.

**Content slide** (`contentSlide`): mono orange eyebrow `NN · SECTION NAME` at y 0.67, then a one-line sentence title at y 0.92 (max about 55 characters so it fits one line at 30 pt). Under it, a grid of components (section 4). Always set `notes`.

**Section rhythm**: eyebrow text is identical on all slides of a section. Open each section with the question it answers; close it with a `band` that hands over to the next section.

## 4. Components (all in `style_kit.js`)

Use `kit.col(n, i)` for equal columns (gap 0.2). Typical heights: single row of cards 1.7; two-up cards 1.95; band 0.9-1.13; a band sits at the bottom (y about 5.7-5.95, ending at 6.83).

- `card({x,y,w,h,variant,label,heading,body})` - mono LABEL, bold heading, grey body (string, or array for bullets). Variants: `default` (cream, outlined), `teal`, `orange`, `dark`. One idea per card; body is 1-3 short lines.
- `band({y,h,tag,bold,text,variant})` - full-width takeaway: mono tag left (`THE LINK`, `THE CATCH`, `THE GAP`, `THE RULE`, `STATUS`, `WHY IT MATTERS`), bold lead sentence + regular follow-up. Default teal; use `orange` for caveats, `dark` for the strongest point.
- `statCard` - dark card with mono label, rows of (small text, BIG amber number), a bold takeaway and a source line. Use for one striking quantitative fact, always with a source.
- `imageFrame({x,y,w,h,path,fig,source})` - cream frame, white dashed slot, picture fitted inside (never stretched), caption `FIG 1.1  Source: ...`. Number figures `FIG <section>.<n>`. Always credit the source.
- `table({x,y,w,colW,header,rows,rowH})` - ink header in mono caps, bold first column, zebra rows, row height 0.6. Max about 7 rows and 4 columns.
- `chip` (mono pill for names/signals), `arrow` (teal = control/forward, orange = observe/result, with mono caption), `timeline` (ink pills on a line, current one orange), `source` (small grey line).

Layout recipes that recur: image-left + table/cards-right; three claim cards + (stat card + teal gap card); input -> arrow -> dark core card -> arrow -> output with two definition cards and a band; before/after pair of cards with an arrow; agenda of numbered cards with "N slides" counts; closing slide "what we inherit / what we could add" plus a `STATUS` band. See `references/layouts.md` for coordinates.

## 5. Writing rules (short version)

- Titles are claims, not topics: "Each package put the pins further out of reach", not "Packages".
- Plain words, short sentences, present tense, no jargon without a one-line explanation in the same card. Spell out an acronym at first use.
- Labels are 1-3 uppercase words (`THE CATCH`, `WHY A MODEL`). Headings are 2-6 words.
- Be honest: mark undecided items "TO BE DECIDED", cite sources for numbers and photos, never invent data, quotes or fault codes.
- Speaker notes: 3-6 spoken sentences per slide in plain English, telling the presenter what to say and how to move to the next slide.

Full guidance and examples: `references/story-and-writing.md`.

## 6. Images: fetch, place, describe, credit

You are expected to get the pictures into the slides yourself. Use `scripts/fetch_images.py` (python3 + Pillow; `pdf` mode needs poppler):

```
python scripts/fetch_images.py pptx  old_deck.pptx  work/img          # pull pictures out of a deck
python scripts/fetch_images.py pdf   thesis.pdf     work/img --pages 33-36
python scripts/fetch_images.py commons "ball grid array" work/img --key bga --desc "BGA package, underside"
python scripts/fetch_images.py url https://... work/img --key board --desc "..." --source "Name, site" --license "CC BY-SA 4.0"
python scripts/fetch_images.py show  work/img
```

Each command normalizes the file (max 1800 px wide, PNG for diagrams/transparency, JPEG for photos) and appends an entry to `work/img/images.json`: `{file, w, h, desc, source, url, license}`. Then in the build script:

```js
const m = kit.loadManifest("work/img/images.json");
kit.imageFrame(s, { x: kit.L, y: kit.TOP, w: 7.3, h: 5.25, entry: m.bga, fig: "FIG 1.1" });
```

Rules:
1. **Look at every image** before using it (open it with your image viewer) and write `--desc` to say what it actually shows. The description becomes the caption (`FIG 1.1  <desc>  Source: <credit>`) and the picture's alt text. Edit `images.json` if the auto text is wrong.
2. Prefer, in order: images the user gave you; the user's own thesis/report figures; Wikimedia Commons / openly licensed sources; the manufacturer's or standard's own diagrams with credit. Never use AI-generated pictures as evidence, never hot-link (always download and embed so the deck works offline), never strip the credit.
3. Fit, don't stretch: `imageFrame` letterboxes inside the dashed slot. Pick a frame close to the image's aspect ratio (wide diagrams: full width and low height; portrait photos: a narrow frame beside text). Use `cover: true` only for photos where cropping is harmless.
4. Pictures that already contain text/labels (schematics, GUI screenshots, waveforms) must stay large enough to read: at least 6 in wide on the slide.
5. If a download fails (offline, blocked domain, 403), do not retry endlessly: tell the user which domain was blocked (they can allow it in network settings), keep the dashed placeholder with its description so the slot is easy to fill, and continue.
6. Mention in your final summary which figures came from where and which are still placeholders.

## 7. When you lack a capability: escalate to the Env Keeper

If you cannot do part of this work with the tools you have (for example you cannot fetch or embed images, cannot run node/python, cannot render slides to check them, or this skill's scripts will not run in your environment), do not silently produce a worse deck and do not improvise an install. Instead:

1. **Do the part you can** (outline, copy, notes, placeholders) so the user is not blocked.
2. **Search GitHub for a repo** that provides the missing capability. Useful queries: `pptxgenjs image embed`, `python-pptx add picture alt text`, `pptx skill claude`, `agent skill pptx images`, `wikimedia commons downloader python`. Prefer repos that are maintained (recent commits), have a clear license (MIT/Apache/BSD), an install section, and no need for credentials. Read the README and skim the code for anything that executes downloaded content, exfiltrates data or asks for secrets; reject such repos.
3. **Send a proposal to the Env Keeper agent** (your manager agent that controls what is installed in your environment) through whatever agent-to-agent channel you have. Use the template in `references/escalation.md`: what you were asked, what is missing, the 1-3 best repos with URL / license / last update / why it fits / risks, and the exact install steps you would run.
4. **Do not download, install or run the repo yourself** unless the Env Keeper approves. Ask it to acquire the skill/tool for you, then continue when it confirms. If you have no way to reach the Env Keeper, put the same proposal in your reply to the user.

## 8. Pre-delivery checklist

Render and view every slide, then confirm:
- Eyebrow + one-line title on every content slide; title does not wrap or touch the cards.
- Nothing overlaps; nothing crosses y = 6.83 or the left/right margins; equal gaps (0.2) between cards.
- Every slide has a visual structure (cards, table, figure, stat), not a bare bullet list.
- Only the tokens in section 2 are used; labels are Courier New, text is Arial.
- Images are sharp, undistorted, described and credited (caption + alt text from `images.json`); no leftover placeholder unless told to the user.
- Numbers, names and IDs match the source material exactly.
- Notes exist on every slide; slide count matches what the user asked for.
- Section eyebrows are consistent and the order tells one continuous story.

## 9. Using python-pptx or another library instead

The kit is pptxgenjs. If you must use another library, copy the tokens and geometry from section 2 and `references/layouts.md` exactly: card corner radius is about 6% (`adj 6000`), card outline 1 pt, image slot outline 1.25 pt dashed `C6B7A9`, paragraph spacing 4 pt after label and heading, line spacing about 1.05-1.3, text boxes with zero margins placed 0.18 in inside the card.
