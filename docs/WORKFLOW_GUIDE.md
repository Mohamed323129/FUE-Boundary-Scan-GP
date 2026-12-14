# GP workflow guide and next-session handoff

Last updated: 2026-12-12

## 1. Where we stopped

Both main goals are complete:

1. Xilinx ISE 14.7 WebPACK works on Windows 11 from `E:\Xilinx`.
2. The development workflow for the owner's graduation-project blocks is ready.

The final environment test passed in ISim with a visible waveform and `SMOKE PASS` at 120 ns.
Smoke-test artifacts were removed, and the environment was committed locally:

```text
5f37efa Build GP development environment
ae03f7d Record environment setup completion
```

**We stopped immediately before starting the owner's actual VHDL work.** No owner block has been written or verified yet.
The separate `Test/` project remains untracked and was not included in the environment commits.

## 2. Environment facts to remember

- Project: `E:\GP` on Windows = `/mnt/e/GP` in Ubuntu.
- Agents: native OpenCode v2.4.2 inside WSL Ubuntu.
- OpenCode executable: `/home/m7md/.opencode/bin/opencode`.
- GHDL 5.0.1 runs in Ubuntu. ISE and ISim run on Windows from `E:\Xilinx`.
- ISE WebPACK license was loaded by the owner.
- ISE opens successfully; synthesis/implementation and the ISim smoke test passed.
- The required `libPortability.dll` hotfix was applied with original backups.
- Install everything possible on `E:`. Use `C:` only when unavoidable and explicitly approved.
- Git is local only; no GitHub remote is connected.
- No physical FPGA board has been tested.
- `find-skills` has an installer-reported Snyk Medium warning.
- No PowerPoint skill is installed. The reviewed Anthropic PPTX helper has a separate CRITICAL warning that must be resolved before installation/use.

## 3. How to resume next time

Start here:

```powershell
wsl -d Ubuntu --cd /mnt/e/GP -- /home/m7md/.opencode/bin/opencode
```

Press **Tab** to choose an agent.

Useful files:

- `SETUP_PROGRESS.md`: completed environment steps and final mode.
- `docs/WORKFLOW_GUIDE.md`: this guide.
- `shared/PLAN.md`: block-level project checklist.
- `shared/STATUS.md`: what each agent actually did.
- `shared/FINDINGS.md`: open/closed technical findings.
- `shared/DECISIONS.md`: owner and workflow decisions.
- `docs/PROJECT_CONTEXT.md`: thesis-derived technical context; verify against real VHDL before relying on it.

If this chat is unavailable but the workflow needs repair, give `SETUP_PROGRESS.md` and the setup guide to an outside assistant.

## 4. Agent responsibilities

| Agent | Use it for | Do not use it for |
|---|---|---|
| `orchestrator` | Current state, next step, evidence checklist, coordination | Writing VHDL |
| `tutor-coder` | Learning VHDL and writing owner's blocks with explanations | Independent verification claims |
| `verifier` | Testbenches, GHDL PASS/FAIL evidence, findings and verification reports | Fixing `src/` |
| `doctor-reviewer` | Strict read-only review and examiner questions | Editing files or running commands |
| `ise-compat` | Real ISE/ISim/Windows/WSL errors and logs | General VHDL teaching |
| `skill-scout` | Finding and comparing skills without installing without approval | Installing whatever it finds |
| `env-keeper` | OpenCode, agents, skills, permissions, shared workflow and Git | VHDL or ISE internals |

## 5. Recommended learning and implementation order

Follow this order:

1. `Boundary_Scan_Cell`
2. `BSR_in`
3. `BSR_out`
4. `Bypass_Register` (actual filename may be `Bypas_Register.vhd`; verify it)
5. `TDO_Mux`

Do not start with the TAP controller, Instruction Register, or top level; they are outside the owner's assigned scope.

## 6. VHDL or schematics?

### Recommended method for the owner's blocks: VHDL-93

Use VHDL for the cell, BSR chains, Bypass Register, and TDO mux because:

- The block specifications and timing behavior are explicit in `PROJECT_CONTEXT.md`.
- GHDL can compile and test VHDL directly.
- Self-checking testbenches provide repeatable evidence.
- The verifier can independently prove behavior and bit order.

### Schematic method

Schematics can help visualize structural connections, especially at the existing top level, but:

- GHDL cannot simulate an ISE `.sch` schematic.
- Schematic testing depends on ISim.
- A schematic does not replace block-level VHDL tests.
- `Main_Proj.sch` and the top level are outside the owner's assigned scope.

### Best fit: mixed workflow

Write and verify the owner's blocks in VHDL. Keep the existing top-level schematic/integration method for the responsible team member.
Do not convert the owner's blocks into schematic-only implementations.

## 7. Exact prompts for the project workflow

### Step A — First session: current state

Choose **orchestrator** and send:

```text
I am returning after the environment setup. Read AGENTS.md, docs/PROJECT_CONTEXT.md, docs/WORKFLOW_GUIDE.md, shared/PLAN.md, shared/STATUS.md, shared/FINDINGS.md and SETUP_PROGRESS.md. Tell me exactly where we stopped and give me ONE next step for my assigned blocks. Do not write VHDL.
```

### Step B — Learn the first concepts and begin the cell

Choose **tutor-coder** and send:

```text
Start my learning path with Boundary_Scan_Cell. First ask me 2-3 short questions to assess my level. Explain registers, falling-edge capture/shift and rising-edge update in simple English, then explain the cell's ports and behavior before showing code. Use VHDL-93 and the existing PROJECT_CONTEXT names. Do not write any other block yet. Ask me one comprehension question and wait for my answer.
```

### Step C — Write and explain the cell

After answering the tutor's questions, send:

```text
Now create only the Boundary_Scan_Cell VHDL in src/ using the agreed port names and timing convention. Explain it line by line and compile it with GHDL. Do not call it independently verified; that belongs to verifier. Log your work in shared/STATUS.md.
```

### Step D — Independent verification

Choose **verifier** and send:

```text
Verify only Boundary_Scan_Cell. Read its actual VHDL and PROJECT_CONTEXT sections 3, 4 and 7. Create a self-checking block-level testbench in tb/, covering initialization, capture, shift priority, no-strobe behavior, rising-edge update and both Mode values. Run GHDL with real commands and report PASS/FAIL per check. Log findings and verification evidence. Do not edit src/.
```

### Step E — ISim confirmation

If GHDL passes, use Project Navigator on Windows. Ask **orchestrator**:

```text
Give me the exact ISim checklist for Boundary_Scan_Cell, based on the verifier's real GHDL results. Do not mark ISim verified until I report a real result.
```

If an ISE/ISim error occurs, give **ise-compat** the exact error and log:

```text
Diagnose this real ISE/ISim symptom: <PASTE EXACT ERROR>. Read the relevant logs and ise-win11-fixes skill. Suggest ONE diagnostic step at a time. Do not modify Windows or E:\Xilinx yourself.
```

### Step F — Review and handoff

Choose **doctor-reviewer** and send:

```text
Review Boundary_Scan_Cell and its evidence like a strict examiner. Check VHDL, port table, testbench, timing convention, GHDL/ISim logs and open findings. Report must-fix/should-fix/nice-to-have items with file and line, then give me 5 likely examiner questions with short model answers. Do not edit anything.
```

Then ask **verifier** to prepare the handoff only when all evidence exists:

```text
Check whether Boundary_Scan_Cell meets every handoff precondition. If anything is missing, stop and list it. If everything exists, use handoff-writer to prepare the block handoff package and log it.
```

### Step G — Remaining blocks

Repeat the same sequence for `BSR_in`, `BSR_out`, `Bypass_Register`, and `TDO_Mux`.
Change the verification prompt to require the exact chain length and bit order for BSR blocks, capture-zero/one-bit-delay for Bypass, and every opcode/priority/default path for TDO_Mux.

## 8. Preparing a quick presentation for the doctor

Do this **after** the blocks have real verification evidence. Do not present unverified claims.

### 1. Evidence inventory

Ask **orchestrator**:

```text
Summarize only my verified work for a short doctor presentation. For each completed block, list its purpose, my exact contribution, timing convention, GHDL evidence, ISim evidence, and remaining limitations. Do not claim anything that lacks a real log.
```

### 2. Strict pre-presentation review

Ask **doctor-reviewer**:

```text
Review this presentation evidence as a strict examiner. Identify unsupported claims and the 5 hardest questions the doctor may ask about these blocks. Suggest short evidence-based answers. Do not edit files.
```

### 3. Select a slide skill safely

Ask **skill-scout**:

```text
Find and compare at least two skills for creating a short structured academic PowerPoint presentation from verified VHDL evidence. Read SKILL.md and every shipped script before recommending. Do not install anything. Include security risks, especially native code, LD_PRELOAD, downloads and credential access.
```

No PPTX skill is currently installed. The earlier Anthropic PPTX candidate had a CRITICAL `soffice.py` warning, so do not install it casually.

### 4. Configure presentation output permissions when ready

Current agents do not have permission to create presentation files. Ask **env-keeper**:

```text
Prepare a presentation/ output folder and propose the minimal V2 permission change needed for one suitable agent to create presentation files there. Do not change src/, tb/, handoff/ or any unrelated permission. Show me the exact diff and wait for approval.
```

### 5. Suggested short presentation structure

1. Project purpose and your assigned scope.
2. Boundary-scan timing convention in one diagram.
3. Each completed block: role, interface and one key design decision.
4. Verification evidence: GHDL and ISim results, not just code screenshots.
5. Problems fixed and limitations remaining.
6. Handoff artifacts and next steps.

Keep it evidence-based and short enough to explain confidently without reading every slide.

## 9. The immediate next action

Open WSL OpenCode, select **orchestrator**, and send the **Step A** prompt above. That is the exact point where project work resumes.
