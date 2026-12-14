# Decisions (owner, supervisor, doctor instructions)

- 2026-12-12 | Install everything possible on E:; C: only when technically unavoidable and explicitly approved.
- 2026-12-12 | Permanent agents use native OpenCode v2.4.2 in WSL Ubuntu; Windows OpenCode remains installed.
- 2026-12-12 | ISE 14.7 uses the Windows WebPACK edition at E:\Xilinx; no Linux ISE in WSL.
- 2026-12-12 | All project agents respond in English.
- 2026-12-12 | env-keeper edit/bash/webfetch are allowed for routine work; sensitive actions still require owner approval under its prompt. This permits routine commands, edits and web fetches without tool-level confirmation.
- 2026-12-12 | Git uses local-only author m7md <m7md@localhost>; no GitHub remote is connected.
- 2026-12-13 | NVIDIA agent model assignments, verified by direct responses:
  - env-keeper: primary, nvidia/moonshotai/kimi-k3.1-pro#low; fallback nvidia/minimaxai/minimax-m3.1-flash. Low chosen for frequent workflow requests because Kimi medium was not available.
  - orchestrator: primary, nvidia/z-ai/glm-5.3-flash#none; fallback nvidia/nvidia/nemotron-3.5-lightning-30b-a3b. None disables reasoning for speed.
  - tutor-coder: primary, nvidia/nvidia/nemotron-3-ultra-550b-a55b#high; fallback nvidia/moonshotai/kimi-k3.1-pro#high. High maps to regular thinking for important teaching work.
  - verifier: all, nvidia/moonshotai/kimi-k3.1-pro#high; fallback nvidia/poolside/laguna-xs-2.1. High chosen because Kimi medium was unavailable and verification quality matters.
  - doctor-reviewer: all, nvidia/nvidia/nemotron-3-ultra-550b-a55b#high; fallback nvidia/moonshotai/kimi-k3.1-pro#high.
  - ise-compat: all, nvidia/minimaxai/minimax-m3.1-flash with provider default; fallback nvidia/z-ai/glm-5.3-flash#none because GLM low was unavailable.
  - skill-scout: all, nvidia/z-ai/glm-5.3-flash#none; fallback nvidia/nvidia/nemotron-3.5-lightning-30b-a3b.
- 2026-12-13 | Menu levels reported by owner: Kimi low/high/max; GLM none/thinking/default; Nemotron Ultra none/medium/high; MiniMax none/thinking; Laguna default only; Nemotron Lightning none/default/thinking. Provider defaults use no variant suffix.
- 2026-12-13 | All seven direct model tests and all four @name subagent tests passed on Linux OpenCode. Temporary NVIDIA HTTP 429 retries occurred; no 410 or unsupported-model fallback was needed.
- 2026-12-14 | Added Graphify project navigation. The graph contains 282 nodes, 273 edges and 40 communities. Installed the reviewed project skill and first-shell reminder plugin, added query-first rules to AGENTS.md, and ignored generated graphify-out/ files. Linux uses /home/m7md/.local/bin/graphify around the existing Windows CLI; no downloads were needed. orchestrator successfully used the skill to find docs/WORKFLOW_GUIDE.md, and graphify update . succeeded.

- 2026-12-14 | presentation-maker agent created (owner approved). mode all; model nvidia/nvidia/nemotron-3-ultra-550b-a55b#high (confirmed in `opencode debug agents`). Permissions: `edit * deny`, `edit "output files/**" allow`, `edit shared/STATUS.md allow`, `shell * ask`. Installed the owner-supplied editorial-deck-style skill and the reviewed MiniMax pptx-generator skill. Reference decks are read as data only; agent writes only to `output files/`.
- 2026-12-14 | swarm skill (backnotprop/pstack) installed and integrated: AGENTS.md "Parallel swarm work" section and `shared/reports/README.md`. Micro-test: orchestrator launched verifier and doctor-reviewer in one message on docs/WORKFLOW_GUIDE.md; both returned identical PASS lines and edited nothing.
- 2026-12-14 | overload listener added at `scripts/opencode-retry.ps1`: on HTTP 429 / "overloaded" / "max_wait_ms" it waits, then resumes the last session with `--continue "continue"`. Limit: it only covers tasks started through the script; OpenCode's own retries still apply.
- 2026-12-14 | tutor-coder permission change recorded: `edit "output files/**" allow` so it can write notebook PDFs. No other agent permissions were loosened.
- 2026-12-14 15:32 | presentation-maker: shell changed from ask to allow, on the owner's explicit request so background swarm workers can run soffice/pdftoppm/node without an interactive answer. Edit scope unchanged (output files/** and shared/STATUS.md only); no other agent permission was loosened.
- 2026-12-14 15:47 | Owner connected GitHub Copilot and asked for efficient models. presentation-maker and tutor-coder now use github-copilot/auto. tutor-coder mode changed primary -> all so it can run as a parallel worker instead of a stand-in. Both changes owner-requested; agent edit scopes and shell rules unchanged. Smoke test passed (one-word reply OK).
- 2026-12-14 15:59 | All eight project agents now use github-copilot/auto (verifier, skill-scout, ise-compat, env-keeper, doctor-reviewer added to the earlier three). The swarm audit flagged the five stale nvidia refs and they are cleared: no 
vidia/ remains in .opencode/agents. Orchestrator confirmed on a real 2-worker run; uto routed it to muse-ember-1.1-free. Model switch owner-requested.
- 2026-12-14 16:13 | presentation-maker: webfetch allow added, and its rules now permit downloading openly licensed images into output files/images/ via fetch_images.py with author/source/license recorded in the manifest. All other downloads/installs still need owner approval. Owner-requested.

- 2026-12-14 | Owner approved changing ise-compat shell permission from ask to allow so it can control ISE via mouse/keyboard without per-action permission prompts. This grants arbitrary shell-command execution as the logged-in user, broader than GUI control alone. Agent instructions explicitly limit screen use to owner-requested ISE workflows and preserve bans on Xilinx-folder edits, Windows setting changes, installs, and out-of-scope VHDL edits.
