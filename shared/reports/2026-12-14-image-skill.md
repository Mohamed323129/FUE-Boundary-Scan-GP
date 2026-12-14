# Image sourcing for decks — 2026-12-14

Researched by skill-scout (model github-copilot/auto). Nothing installed.

## Verdict

There is no published skill that scrapes images, downloads them and inserts them into PowerPoint.
What exists in this workspace already covers download + insert with attribution; only broad
discovery across open sources is missing, and the candidates for that are search-only and need
API credentials.

## Existing capability

`.opencode/skills/editorial-deck-style/scripts/fetch_images.py`

- Downloads from a direct image URL or searches Wikimedia Commons; writes `images.json` with
  `source`, `url`, `license`; the style kit then places the image with a credit caption.
- Limits: no general page scraping, no arbitrary-site search, no license validation, no domain
  allowlist, no robots.txt check, weak fallback license label ("check source page"), uses
  `tempfile.mktemp()`, no download size cap.
- No dedicated image skill exists in `.opencode/skills/` or `.agents/skills/`.
- A user-level `presentation-images` skill exists at `C:\Users\m7mdo\.claude\skills\presentation-images`;
  it searches/downloads Wikimedia but does not record creator/license or insert images.

## Candidates (checked 2026-12-14)

| Rank | Skill / repo | Stars / installs | Last commit | License | Real limits |
|---|---|---:|---|---|---|
| 1 | Openverse — github.com/toosean/skills (openverse) | 0 / 149 | 2026-05-08 | none listed | Best attribution metadata (creator, license, license URL); license filters. Search only, no download/insert. Requires OPENVERSE_CLIENT_ID and OPENVERSE_CLIENT_SECRET. |
| 2 | Open Images for Free Use — peter-duffy95/open-images-for-free-use-skill | 0 / 1.4K | 2026-06-05 | none listed | Bundled license texts; returns a URL; small catalog; no full credit line; no PPTX integration. |
| 3 | Brave Images Search — brave/brave-search-skills | 200 / 1.8K | 2026-12-07 | MIT | Broad search with metadata; no download/insert; no rights check; needs a paid Brave Search API key. |

Script review: Openverse ships `scripts/openverse_search.py` (OAuth to `api.openverse.org`, prints
JSON/Markdown, fetches no image bytes, runs no remote code). Open Images ships `SKILL.md`,
`index.json` and eight license text files, no scripts; its instructions use curl/strings/grep.
Brave ships only `SKILL.md`.

## Recommendation

Keep `fetch_images.py` as the download/insert/credit path. Add Openverse only if broader openly
licensed discovery is really needed, installed project-local and used only by presentation-maker.
Even then, a human or agent must verify each landing page and carry the attribution into
`images.json`.

Install command (NOT run): `npx skills add toosean/skills@openverse` from `/mnt/e/GP`.

## Risks

- Search results and license metadata do not grant reuse rights; verify each source page.
- Openverse needs credentials; the repo has no license and low usage.
- No candidate was tested against a real image or deck.
