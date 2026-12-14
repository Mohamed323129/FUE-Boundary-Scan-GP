# Story structure and writing guide

## The deck is told as a story, not a list
Pattern used in the reference deck (66 slides, 8 parts): THE PROBLEM -> THE FAULTS (what we look for) -> THE IDEA -> THE CHIP -> THE CONTROLLER -> INSTRUCTIONS -> THE BOARD -> THE PROJECTS. Each part answers a question the previous one raised, and the last slide of a part says what the next part will answer.

Planning steps:
1. Write the audience's starting question in one sentence (e.g. "How do you test a connection you cannot touch?").
2. Split the answer into 4-8 parts. Each part gets an uppercase name (`01 · THE PROBLEM`).
3. For each part list 3-10 slides, one idea each, ordered: object -> difficulty -> existing approach -> its limit -> new idea -> how it works -> example/result.
4. Insert an agenda slide after the title with slide counts per part (only for decks over about 12 slides).
5. Finish with "what we inherit / what we could add" or a summary band, never a bare "Thank you".

Short decks (9-12 slides, e.g. a contribution or progress talk): title -> one-slide lineage/overview -> 2-3 slides per project -> comparison table ("Same blocks, different choices") -> verification/results -> pitfalls -> inherit/add. Cut by merging slides, not by shrinking text.

## Slide title patterns
- Claim: "Each package put the pins further out of reach"
- Question: "How do you test a connection you cannot touch?" (use for the first slide of a part)
- Contrast: "Flying probes drop the fixture, not the pads"
- Rule: "Same blocks, different choices"
Keep to one line (about 55 characters).

## Card copy
- LABEL (mono caps): the role of the card: `THE CATCH`, `WHY A MODEL`, `WHAT IT BUYS`, `THE LIMIT`.
- Heading: the claim in 2-6 words ("Pins you can't touch").
- Body: 1-3 short sentences, concrete numbers where they exist ("0.4-1.0 mm pitch").
- Band: the so-what, bold first sentence, then one plain sentence.

## Tone
Plain English for mixed-level students; define a term the first time (BGA, TAP, BSR). No hype words. Say "we" for the team. State limits openly (`NOT DECIDED YET`).

## Evidence and credit
Photos and diagrams: `FIG n.m  Source: ...`. Numbers from outside sources: a source line. Results that came from the team's own work: say which project and thesis figure. Do not use AI-generated or invented images as evidence; use the dashed placeholder.

## Speaker notes
3-6 sentences, spoken style, first sentence says what the slide shows, last sentence leads to the next slide. Example: "Packages evolved to carry more pins in less space. ... The trend is clear: physical access to every pin shrinks with each generation."

## Common mistakes to avoid
Topic-only titles; paragraphs of text; three different label styles; mixing teal and orange meaning (teal = solution/control, orange = problem/observe); tables over 7 rows; stretched images; cards touching the footer edge; undefined acronyms; slides without notes.
