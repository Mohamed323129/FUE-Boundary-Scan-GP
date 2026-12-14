# GP Environment Setup Progress

Mode: MAINTENANCE MODE
Last verified step: Owner reports multiple fresh ISE projects work; independent checks confirm `ise_gui_probe` and `isim_global_test` generated runtime DLLs with hotfix hash F31D61..., and `isim_global_test` logged `GLOBAL_ISIM_PASS` at 40 ns. Added a qualified, host-specific verification note to `.opencode/skills/ise-win11-fixes/SKILL.md`. Fuse's exact copy source remains untraced; do not generalize to all machines. ProcMon troubleshooting was stopped per owner request.

## Guide sections
- [x] 0. Decisions made, and why â€” done (Windows ISE, WSL agents/GHDL, E: installation policy and WebPACK selected)
- [x] 1. Preparing Windows â€” done (restore point and utilities verified; owner selected E: for installations)
- [x] 2. Enabling WSL2 and installing Ubuntu â€” done (Ubuntu WSL2 on E:, account verified, 4 GB RAM and 4 processors verified)
- [x] 3. Tools inside Ubuntu â€” done (APT tools, native Node.js and Git configuration verified)
- [x] 4. The E:\GP project folder â€” done (folders, shared files, attributes, home symlink and local Git main repository verified)
- [x] 5. Installing OpenCode and connecting a model â€” done (native WSL v2.4.2 verified; owner connected provider, selected model and received a response)
- [x] 6. Installing ISE 14.7 natively on Windows 11 â€” done (E: installation, DLL hotfix, WebTalk, first launch and owner-confirmed license loading; synthesis/ISim tests in section 12)
- [x] 7. Context files â€” done (shared rules, technical context and initial shared files verified)
- [x] 8. The agents â€” done (all seven custom agents discovered with V2 permissions; enforcement tests remain in section 12)
- [x] 9. Skills: ready-made or custom? â€” done (five custom skills plus reviewed find-skills and fpga-development installed and verified)
- [x] 10. The learnharness decision â€” done (not installed; guide's teaching method is already in tutor-coder/vhdl-teaching)
- [x] 11. How the agents work together â€” done (shared files, permissions and WSL project workflow configured)
- [x] 12. End-to-end environment tests â€” done (12.1â€“12.4 passed, smoke cleanup completed, initial commit created)
- [x] 13. Common problems â€” done (actual setup issues diagnosed and documented in the relevant skills/progress)
- [x] 14. What comes after the environment â€” done (future options reviewed; no project work started)

## Owner decisions
- Permanent OpenCode location: WSL Ubuntu (owner delegated final choice; native installation selected for guide/Linux workflow compatibility; Windows OpenCode remains installed).
- All project agents respond in English (owner decision; env-keeper file and AGENTS.md updated).
- env-keeper permissions: routine read-only diagnostics and workflow-file edits allowed; explicit approval still required for sensitive actions.
- Installation location: install everything possible on E:. C: is allowed only when technically unavoidable, after explanation and explicit owner approval.
- Owner approved unavoidable WSL core components on C: and downloading Ubuntu with its virtual disk on E:.
- ISE approach: use the Windows version with documented compatibility fixes; do not pursue Linux ISE inside WSL.
- 2026-12-14 | Owner approved mouse/keyboard control of ISE for requested workflows without per-action permission prompts. `ise-compat` shell is set to allow; this also allows arbitrary shell commands as the logged-in user. See `shared/DECISIONS.md`.
- Node.js installation method: nvm with current LTS inside Ubuntu on E:.
- Session pause plan: after ISE reaches 100% and installation is verified, stop any remaining monitor, save progress, pause setup until tomorrow, and shut down the PC.

## Notes
- Created at session start because no progress file existed.
- Read the complete setup guide (1050 lines).
- Windows 11 Pro 64-bit, build 26100; RAM 15.93 GB.
- C: fixed NTFS; initial free space 40.11 GB, refreshed reading 39.83 GB (below the guide's 40 GB minimum). E: fixed NTFS with 174.25 GB free.
- Virtualization confirmed working: systeminfo reports Virtualization-based security Running and a hypervisor detected; no BIOS change needed now.
- Windows OpenCode v2.4.2 at C:\Users\m7mdo\AppData\Roaming\npm\opencode.ps1.
- Windows Node v24.21.0, npx 11.19.0, Git 2.56.0.windows.2.
- Initially WSL/Ubuntu were absent and GHDL was not found on Windows PATH.
- Elevated wsl --install --no-distribution returned exit code 0. wsl --status then reported Default Version: 2; wsl -l -v reported no installed distributions.
- After restart WSL 3.0.5.0 reported default version 2 with no WSL2 virtualization error; kernel 6.18.58.1-1.
- Ubuntu installed successfully with wsl --install Ubuntu --location E:\WSL\Ubuntu --version 2 --no-launch.
- Verified Ubuntu registration: BasePath E:\WSL\Ubuntu, Version 2; ext4.vhdx exists at E:\WSL\Ubuntu\ext4.vhdx (1420 MB at initial check).
- Owner completed Ubuntu account creation. Verified default user m7md, Ubuntu 26.04.1 LTS, kernel 6.18.58.1-microsoft-standard-WSL2, and /mnt/e/GP accessible.
- Created C:\Users\m7mdo\.wslconfig with memory=4GB and processors=4. After WSL restart, Ubuntu reported 3.8 Gi RAM and nproc=4.
- Ubuntu inventory: native /usr/bin/git 2.53.0, curl 8.18.0 and Python 3.14.4; missing unzip, gcc/make, pip, GHDL, GTKWave and native Linux Node.
- npx and opencode found through Windows interop paths (/mnt/c/...), not native Linux installations.
- APT update/install completed with exit code 0. WSL service-bus trigger warnings appeared, but direct checks verified GHDL 5.0.1, GCC 15.2.0, Make 4.4.1, UnZip 6.00, pip 25.1.1, python3-venv and GTKWave 3.3.126.
- apt-cache policy showed native Node.js candidate 22.22.1 and npm 9.2.0; the owner chose nvm instead.
- Inspected the pinned nvm v0.40.1 installer before execution. It cloned nvm-sh/nvm into /home/m7md/.nvm and appended loading lines to /home/m7md/.bashrc.
- Installed Node.js v26.15.0 LTS with nvm; checksum matched. Verified nvm 0.40.1, npx 11.21.3, and native paths under /home/m7md/.nvm/versions/node/v26.15.0/bin.
- Git identity was initially unset. Ubuntu Git now uses local-only author m7md <m7md@localhost>, core.autocrlf=input and core.filemode=false; no GitHub account or remote is connected.
- C:\Xilinx does not exist; standard ISE executables are absent.
- Windows Terminal, Git and VS Code found; 7z runs NanaZip 7.0 version 2610.2 (x64).
- Restore point verified from owner-provided Administrator PowerShell output: Before GP WSL and ISE setup, CreationTime 20261212001853.009262-000.
- Existing agent file: .opencode/agents/env-keeper.md.
- G: is fixed NTFS with 297.47 GB free.
- Extracted ISE installer folder: G:\Xilinx_ISE_Design_Suite_v14.7\Xilinx_ISE_Design_Suite_v14.7\Xilinx_ISE_DS_Win_14.7_1015_1.
- Verified xsetup.exe in bin\nt (1.31 MB) and bin\nt64 (1.92 MB); installer integrity and execution not tested.
- An initial filename search found no license; the owner then added G:\Xilinx.lic and supporting files, which were found on a fresh scan.
- G:\Xilinx.lic contains feature ISE_WebPACK, version 2026.10, permanent. License Manager acceptance has not been tested.
- G:\xilinx-ise-win10-hang-hotfix.zip contains nt and nt64 libPortability.dll files plus plan Ahead/rdiArgs.bat; inspected without extraction or execution.
- Both hotfix DLL SHA-256 hashes differ from the corresponding installer originals.
- rdiArgs.bat forces PlanAhead to win32; G:\win8planaheadfix.zip contains the same-sized script.
- G:\xilinx 14.7 install win11.txt describes the DLL patch, XILINX_VC_CHECK_NOOP=1, PlanAhead fix, and an additional collect2.exe rename. No instructions have been applied.
- Created src, tb, build, docs, shared, handoff and .opencode subfolders; initialized empty shared PLAN/STATUS/FINDINGS/DECISIONS files.
- Created .gitattributes and .gitignore from the guide; created /home/m7md/GP -> /mnt/e/GP symlink.
- Initialized local Git repository on branch main. Status shows expected untracked setup files; no commit or remote exists.
- The generic opencode.ai/install script is OpenCode 1-only; inspected it and did not run it. Inspected and used opencode.ai/v2/install instead.
- Installed native OpenCode v2.4.2 in /home/m7md/.opencode/bin; installer added its PATH entry to /home/m7md/.bashrc. Direct and interactive-shell checks both report opencode v2.4.2.
- Owner completed WSL OpenCode provider connection, selected a default model and confirmed a test prompt received a response. No credentials were shared in chat.
- XILINX_VC_CHECK_NOOP was initially unset; elevated setx /M exited 0 and Machine value 1 was verified. E: has 171.4 GB free before ISE installation.
- ISE install log reached post-install shortcuts and scripts but had no clear final success line. The 64-bit installer exited; ISE/xwebtalk/License Manager executables exist on E:.
- Replaced six installed libPortability.dll files (common/EDK/ISE, nt/nt64) with the supplied hotfix. Every target has a libPortability.dll.original.bak backup and every new hash matches the inspected hotfix.
- xwebtalk -install on exited 0. ISE Project Navigator opened with a responding _pn window titled ISE Project Navigator (P.20131013).
- Owner confirmed G:\Xilinx.lic was loaded in ISE License Manager. No synthesis or ISim test has run yet.
- Official V2 docs confirmed permissions lists, shell actions and last-match-wins ordering. Converted env-keeper and created six other agents in V2 format.
- opencode debug agents from /mnt/e/GP discovered doctor-reviewer, env-keeper, ise-compat, orchestrator, skill-scout, tutor-coder and verifier with the configured rules.
- Installed find-skills and fpga-development under .agents/skills after reading their SKILL.md files and Python scripts; npx skills list verifies both.
- Installer risk output: fpga-development Gen Safe/Socket 0 alerts/Snyk Low Risk; find-skills Gen Safe/Socket 0 alerts but Snyk Medium warning (details not independently reviewed).
- learnharness not installed; optional skill-creator skipped.
- Section 12.1 PASS: Ubuntu WSL2 running; GHDL 5.0.1, Node v26.15.0, npx 11.21.3, native OpenCode v2.4.2 and Git 2.53.0 verified.
- Section 12.2 PASS: smoke test printed SMOKE PASS/GHDL_RESULT and exited 0; intentional assertion failure returned exit code 1. Smoke testbench restored to passing form.
- Section 12.3 PASS: all seven agents discovered; orchestrator edit denied with identical before/after hash; doctor-reviewer edit/write tools unavailable with unchanged hash; tutor explained smoke register and logged STATUS; manager read the log; all agents listed the project skills.
- ise-compat returned XILINX_VC_CHECK_NOOP=1 and hotfix hash F31D61BAE911A382DF552EE477B07F52729FC65B414F85617188591147BFA1E6 using read-only PowerShell. shell:ask was auto-approved for this non-interactive test.
- skill-scout compared multiple PowerPoint candidates, wrote shared/SKILLS.md and installed nothing. It found a separate CRITICAL Snyk warning for anthropics pptx scripts/office/soffice.py; no PPTX skill installed.
- Initial local Git commit: 5f37efa Build GP development environment. The separate Test/ project was intentionally not included.
- Section 12.4 PASS: project created, synthesis/implementation completed, fuse elaboration completed, and ISim displayed the waveform with SMOKE PASS at 120 ns.
- ISim initially failed with a child-process communication error and Application Error 0x40000015 in libSimBridgeData.dll. Replacing the project-local libPortability.dll with the verified hotfix (backup preserved) resolved it. Finding closed.

- 2026-12-14 | presentation-maker agent created in `.opencode/agents/presentation-maker.md` and discovered by `opencode debug agents` with model nvidia/nvidia/nemotron-3-ultra-550b-a55b (variant high). Edits limited to `output files/**` and `shared/STATUS.md`; shell asks.
- 2026-12-14 | editorial-deck-style installed from the owner's ZIP after reading SKILL.md, references and all three scripts; pptx-generator (MiniMax, MIT) installed from GitHub. pptxgenjs in `.opencode/node_modules`, LibreOffice 26.2.7.3, Pillow and markitdown[pptx] in the gp venv.
- 2026-12-14 | Demo deck built by `example_deck.js`, converted to PDF by LibreOffice and rendered with pdftoppm; six slides matched the navy/paper/teal-orange reference style.
- 2026-12-14 | swarm skill installed from backnotprop/pstack (SHA-256 matched upstream, instructions only) and integrated into AGENTS.md plus shared/reports/README.md. Micro-test: 2 read-only workers raced on docs/WORKFLOW_GUIDE.md and returned identical PASS lines.
- 2026-12-14 | Overload listener `scripts/opencode-retry.ps1` tested twice: a real NVIDIA overload stopped OpenCode after 11 internal retries (script exit 1, as designed), and a simulated HTTP 429 proved the resume branch (attempt 2 ran with `--continue "continue"` and exit 0).


- 2026-12-14 | Created an ISE 14.7 on Windows 11 celebration invite; no environment changes.

- 2026-12-14 | Prepared manager briefing prompt explaining WSL2 and Windows ISE/ISim responsibilities; no environment changes.
