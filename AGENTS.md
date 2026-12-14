# GP project rules (apply to every agent)

## Who and what
- Owner: an undergraduate (Egyptian, Future University in Egypt) working on one part of a team graduation thesis:
  an IEEE 1149.1 boundary-scan wrapper around a 4-bit adder, written in VHDL for Xilinx ISE 14.7 (ISim) and a Nexys 3 Spartan-6 board.
- This machine is primarily for SIMULATION. Real FPGA work may be considered later, but no board is currently connected.
- Full technical context lives in docs/PROJECT_CONTEXT.md. Read it completely before any task.

## Owner's scope (do not work outside it unless asked)
- IN: Boundary_Scan_Cell, BSR_in, BSR_out, Bypass_Register, TDO_Mux (the data mux).
- OUT: TAP controller, Instruction Register, top level, seven-segment display, Arduino firmware, Python GUI.
  You may READ them to understand interfaces, but do not edit them or review them unless asked.

## Start-of-task routine
1. Read AGENTS.md, docs/PROJECT_CONTEXT.md, input/README.md, shared/PLAN.md, shared/STATUS.md, shared/FINDINGS.md. Use input/README.md to select relevant original reference materials when needed.
2. State in one or two lines what you understood the current state to be.
3. Do the task inside your permissions.

## End-of-task routine
- Append ONE line to shared/STATUS.md: `YYYY-MM-DD HH:MM | agent-name | what was done | files touched`.
- If you found a problem, write it in shared/FINDINGS.md: file, line, symptom, likely cause, status (open/closed).

## Honesty and evidence
- Never invent results. A block is "verified" only if you ran a command and can quote its output.
- If a tool, file or simulation output is missing, say so plainly. Do not guess port names: read the source file.
- Where the thesis text and the VHDL code disagree, the CODE and the testbench win, but you must flag the disagreement in FINDINGS.md.
- Do not edit a file another agent is working on. Check STATUS.md for the latest entries first.

## Language and teaching
- Reply in English. Keep code, identifiers, signal names and technical terms in English.
- The owner is learning. Explain the idea before the code, and keep explanations concrete.

## Environment facts
- Agents run in WSL2 Ubuntu. Project folder: /mnt/e/GP (same folder is E:\GP on Windows).
- ISE 14.7 is installed at E:\Xilinx and runs on Windows only. Agents do not run ISE GUI. GHDL is the command-line simulator in WSL.
- Install everything possible on E:. Use C: only when technically unavoidable, after explanation and explicit owner approval.
- Windows commands can be run from WSL with cmd.exe or powershell.exe, only with the owner's approval.

## Definition of "handed over"
A block is ready to hand over only when ALL exist: the VHDL file in src/, a port table, a block-level testbench in tb/,
a pass/fail log from a real run, and no open finding on it. See the handoff-writer skill.

## graphify

This project has a knowledge graph at graphify-out/ with god nodes, community structure, and cross-file relationships.

When the user types `/graphify`, use the installed graphify skill or instructions before doing anything else.

Rules:
- When graphify-out/graph.json exists, run `/home/m7md/.local/bin/graphify query "<question>"` before your first grep, search or source-file read for a codebase question, and put this rule in every subagent prompt that explores code. Read raw files only for lines the graph or an earlier read already located. Use `/home/m7md/.local/bin/graphify path "<A>" "<B>"` for relationships and `/home/m7md/.local/bin/graphify explain "<concept>"` for focused concepts. When the answer is under a Markdown heading, `/home/m7md/.local/bin/graphify section "<heading>"` prints that section's text, so the .md need not be opened. These return a scoped subgraph, usually much smaller than GRAPH_REPORT.md or raw grep output.
- Dirty graphify-out/ files are expected after hooks or incremental updates; dirty graph files are not a reason to skip graphify. Only skip graphify if the task is about stale or incorrect graph output, or the user explicitly says not to use it.
- If graphify-out/wiki/index.md exists, use it for broad navigation instead of raw source browsing.
- Read graphify-out/GRAPH_REPORT.md only for broad architecture review or when query/path/explain do not surface enough context.
- After modifying code, run `/home/m7md/.local/bin/graphify update .` to keep the graph current (AST-only, no API cost).
- A committed graphify-out/graph.json is rewritten whole on every build, so a large diff to it in a pull request is expected. Do not flag it as churn or suggest skipping the graph rebuild or its hooks.

## Parallel swarm work
- Use the swarm skill only for independent slices that can run safely in parallel.
- orchestrator frames the work, chooses the workers and consolidates the results.
- Every worker brief must state its exact scope, allowed files, verification method and required evidence.
- Workers return PASS, ISSUES or BLOCKED. They must not edit the same files or append to shared/STATUS.md simultaneously.
- Workers report back to orchestrator; orchestrator writes one consolidated result and one STATUS.md line.
- Use only agents whose mode allows the required role. Read-only workers stay read-only.
