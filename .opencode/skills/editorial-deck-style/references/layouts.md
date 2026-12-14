# Layout recipes (inches, slide 13.333 x 7.5)

Grid: left 0.89, width 11.9, gap 0.2, top 1.58, bottom 6.83.
`kit.col(n,i)` returns {x,w}. 2 cols: w 5.85. 3 cols: w 3.833. 4 cols: w 2.825.

## A. Agenda (4 x 2 cards)
Row 1 y 1.58 h 1.7; row 2 y 3.5 h 1.7. Card: label `01`, heading section name (caps), body one line, last line mono "7 slides".

## B. Three claims + proof row
Row 1: 3 cards, y 1.58 h 1.7 (label, bold claim, 2-line body).
Row 2: statCard x 0.89 w 4.3, y 3.5 h 3.33; teal card x 5.39 w 7.4 same y/h, heading 26 pt (the "gap" statement), body 14 pt.

## C. Figure + table
imageFrame x 0.89 y 1.58 w 4.9 h 3.6; table x 5.99 y 1.58 w 6.8 (colW 1.9/2.45/2.45, rowH 0.6); two cards below at y 5.4 h 1.43 (orange tint "shared limit" + default).
A full-width figure: imageFrame w 7.3 h 5.25 on the left, two stacked cards x 8.39 w 4.4 (h 1.75 default; h 3.3 teal "question").

## D. Flow with arrows
Three cards x 0.89 / 5.29 / 9.69, w 3.1, y 1.58 h 1.7 (middle one `dark`). Arrows centred in the 1.3 in gaps at y 2.28 with caption at y 2.72. Then two definition cards y 3.55 h 1.95, then band y 5.7 h 1.13.

## E. Before / after
Two cards of equal width, left default (orange label "BEFORE"), right teal tint (teal label "AFTER"), arrow between; band underneath with what changed.

## F. Timeline / history
timeline pills y 1.68; under it 3-4 cards (label = year, heading = event, body = one line); band at bottom for "two names / what stuck".

## G. Title + closing
Title: see SKILL.md section 3. Closing slide: two cards x 0.89 / 6.94, w 5.85, y 1.58 h 3.95 ("WE INHERIT" default, "WE COULD ADD · TO BE DECIDED" orange tint), band y 5.73 h 1.1 tagged `STATUS`.

## Sizing tips
- A card with a label + heading + 3 lines of 12 pt body needs h about 1.6.
- 12 pt Arial fits about 11 words per 3.4 in line width; keep body to 3 lines per card.
- Leave 0.2 in between rows; the last row ends at 6.83.
