# Agent configuration audit — 2026-12-14

- **Orchestrator:** orchestrator (project manager)
- **Method:** swarm skill, partition shape — 2 independent read-only workers in parallel, orchestrator aggregates. Worker model inherited from parent (no explicit model requested). Neither worker edited files or appended to `shared/STATUS.md`; this report and the single STATUS line are the orchestrator's writes.
- **Done predicate:** both worker returns consolidated here with file:line evidence. No project/VHDL work was started.
- **Overall verdict: ISSUES** — proven stale model references remain (Worker 1); skills side is clean (Worker 2 PASS).

## Project state at audit start (context only)

- `shared/PLAN.md`: all 5 owner blocks unchecked (VHDL / testbench / verified / handed over).
- `src/` and `tb/`: empty (listed, 0 entries each).
- `shared/FINDINGS.md`: 1 closed finding, no open findings.

## Worker 1 — verifier: agent frontmatter (`.opencode/agents/`)

**Verdict: ISSUES** (5 stale `nvidia` model references proven; frontmatter structurally valid; no mode blocks its role).

Exactly 8 files enumerated: `verifier.md`, `tutor-coder.md`, `skill-scout.md`, `presentation-maker.md`, `orchestrator.md`, `ise-compat.md`, `env-keeper.md`, `doctor-reviewer.md`.

| File | Frontmatter | `mode:` | `model:` |
|---|---|---|---|
| `verifier.md` | valid (`:1`–`:12`), `description:` at `:2` | `all` (`:3`) | `nvidia/moonshotai/kimi-k3.1-pro#high` (`:4`) — **stale** |
| `tutor-coder.md` | valid (`:1`–`:12`), `description:` at `:2` | `all` (`:3`) | `github-copilot/auto` (`:4`) |
| `skill-scout.md` | valid (`:1`–`:9`), `description:` at `:2` | `all` (`:3`) | `nvidia/z-ai/glm-5.3-flash#none` (`:4`) — **stale** |
| `presentation-maker.md` | valid (`:1`–`:10`), `description:` at `:2` | `all` (`:3`) | `github-copilot/auto` (`:4`) |
| `orchestrator.md` | valid (`:1`–`:9`), `description:` at `:2` | `primary` (`:3`) | `github-copilot/auto` (`:4`) |
| `ise-compat.md` | valid (`:1`–`:11`), `description:` at `:2` | `all` (`:3`) | `nvidia/minimaxai/minimax-m3.1-flash` (`:4`) — **stale** |
| `env-keeper.md` | valid (`:1`–`:9`), `description:` at `:2` | `primary` (`:3`) | `nvidia/moonshotai/kimi-k3.1-pro#low` (`:4`) — **stale** |
| `doctor-reviewer.md` | valid (`:1`–`:8`), `description:` at `:2` | `all` (`:3`) | `nvidia/nvidia/nemotron-3-ultra-550b-a55b#high` (`:4`) — **stale** |

Findings:

1. **Stale `nvidia` references: 5 hits, all in `model:` fields, 0 in body text** — `verifier.md:4`, `skill-scout.md:4`, `ise-compat.md:4`, `env-keeper.md:4`, `doctor-reviewer.md:4` (exact lines in table above). No `nvidia` hits in `tutor-coder.md`, `presentation-maker.md`, or `orchestrator.md`.
2. **Modes: no blockers.** `mode: all` on the six worker agents permits subagent use; `mode: primary` on `orchestrator.md:3` and `env-keeper.md:3` matches their owner-facing roles. `doctor-reviewer.md` read-only behaviour is enforced by its permission lines (`:6-7`), not by `mode`.
3. **Observation (not proven invalid):** no file declares `name:` inside frontmatter, so name-vs-filename comparison is impossible. Absence alone was not counted as invalid YAML/frontmatter.
4. **Gaps:** no OpenCode runtime/schema validation was run; model IDs were not checked against a provider catalog — "stale" is per audit brief (post model-switch) against exact file contents.

## Worker 2 — doctor-reviewer: skills inventory

**Verdict: PASS** (no issues proven, no gaps).

- `.opencode/skills/` — **8**: `bsr-block-checks`, `casual-notebook-pdf`, `editorial-deck-style`, `ghdl-regression`, `graphify`, `handoff-writer`, `ise-win11-fixes`, `vhdl-teaching`.
- `.agents/skills/` — **4**: `find-skills`, `fpga-development`, `pptx-generator`, `swarm`.
- **Total distinct: 12.** No folder name duplicated across both roots.
- **`SKILL.md` name vs folder: 0 mismatches.** All 12 declare `name:` at line 2 exactly matching the folder name.
- **Agent-named skills: 7 distinct references, all FOUND, 0 missing** — `ise-win11-fixes` (`env-keeper.md:14`, `ise-compat.md:14`), `editorial-deck-style` + `pptx-generator` (`presentation-maker.md:15`), `find-skills` (`skill-scout.md:15`), `casual-notebook-pdf` (`tutor-coder.md:23`), `ghdl-regression` + `bsr-block-checks` (`verifier.md:15`). `doctor-reviewer.md` and `orchestrator.md` name no skills.
- **`shared/SKILLS.md` cross-check:** the three skills it records as installed (`editorial-deck-style`, `pptx-generator`, `swarm`) are all present; skills it records as not installed are correctly absent. No inventoried skill is wrongly listed there.

## Consolidated issue list

1. `.opencode/agents/verifier.md:4` — stale model `nvidia/moonshotai/kimi-k3.1-pro#high`.
2. `.opencode/agents/skill-scout.md:4` — stale model `nvidia/z-ai/glm-5.3-flash#none`.
3. `.opencode/agents/ise-compat.md:4` — stale model `nvidia/minimaxai/minimax-m3.1-flash`.
4. `.opencode/agents/env-keeper.md:4` — stale model `nvidia/moonshotai/kimi-k3.1-pro#low`.
5. `.opencode/agents/doctor-reviewer.md:4` — stale model `nvidia/nvidia/nemotron-3-ultra-550b-a55b#high`.

Everything else audited passed: frontmatter structure (8/8), modes (8/8 no role block), skill folders vs `SKILL.md` names (12/12), agent-named skills (7/7 found).

## Next step (single)

**env-keeper** — replace the 5 stale `nvidia` `model:` references listed above with the intended post-switch models (confirm any `name:`-field requirement against the installed OpenCode version while there), then re-run this audit or a runtime check to confirm acceptance. Do not start block/VHDL work until the owner says so.

## Resolution (env-keeper, 2026-12-14 15:59)
All five stale nvidia model references were replaced with github-copilot/auto. Re-check: `opencode debug agents` reports providerID github-copilot, id auto for all 8 agents, and no `nvidia/` string remains in .opencode/agents.
