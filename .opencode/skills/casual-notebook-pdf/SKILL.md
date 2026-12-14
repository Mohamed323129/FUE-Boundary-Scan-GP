---
name: casual-notebook-pdf
description: Turn lesson notes, code explanations or verification summaries into a casual handwritten-style notebook PDF (cream pages, red headings, blue equations, English). Use when the owner asks for a notebook or PDF explanation.
---

# Casual notebook PDF

The owner's preferred study-notes look: a handwritten-style font, not formal, on cream pages with dark red headings and blue equations.
Adapted from a shared skill. Output goes to `output files/` in the project.

## When to use
- The owner asks for a notebook or asks the tutor to put an explanation in a PDF.
- Not for the thesis or official deliverables (those stay plain documents).

## Content rules
- Use what is already in the lesson or the chat. Keep the owner's wording. Do not shorten or drop explanations.
- For a code explanation: show the VHDL snippet in English, then a short explanation in simple English under each step, starting with "Explanation:".
- Include every step, table and timing sketch (use a pipe table for edge/timing tables, a ```latex block for formulas).
- Section titles (`##`, `###`) in English so they get the handwritten heading font.
- No em dashes. Keep code, signal names and technical identifiers in English.
- Facts about the project (ports, timing, opcodes) come from docs/PROJECT_CONTEXT.md and the real VHDL files, never from memory.

## Build
1. Write the content to `output files/<name>.md`.
2. Run, from the project root:
   `.opencode/skills/casual-notebook-pdf/scripts/build.sh "output files/<name>.md" "output files/<name>.pdf" "<Title>" "<Subtitle>"`
3. First run downloads fonts and KaTeX with npm into `~/.cache/casual-notebook`. It needs internet and the venv from the environment guide (markdown, beautifulsoup4, playwright, and the Playwright chromium).
4. If KaTeX reports a failing formula, fix that ```latex block and rebuild.

## Markdown the script understands
Headings, paragraphs, lists, pipe tables, `~~0~~` for a crossed-out value, ```latex blocks (several on one line separated by `, \quad` stack), and ```fig blocks (a JSON membership/aggregated-output sketch).
Leave a blank line before every list, table and block. Fenced code blocks have no special styling: prefer short snippets, or describe the code in a list.

## Check before reporting done
- Render pages with `pdftoppm -r 60 -png <pdf> /tmp/pg` and look at them if you can see images: text direction is correct, tables fit, and no label is stranded at a page bottom. If you cannot view images, say so and ask the owner to open the PDF.
- Tell the owner the PDF path (output files/...) and log one line in shared/STATUS.md.
- Chat reply: short, in English.
