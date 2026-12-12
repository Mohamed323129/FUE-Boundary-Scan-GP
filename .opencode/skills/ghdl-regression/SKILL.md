---
name: ghdl-regression
description: Compile, elaborate and run a VHDL block testbench with GHDL for this project and report PASS/FAIL with real output. Use whenever a block must be verified in simulation.
compatibility: opencode
---
## What I do
Run a self-checking testbench with GHDL in WSL and give an honest PASS/FAIL based on the real exit code and output.

## Rules
- Use `--std=93c`. Add `--ieee=synopsys` only for files that use STD_LOGIC_UNSIGNED (Adder4, not in the owner's scope).
- Compile in dependency order: Boundary_Scan_Cell, BSR_in, BSR_out, Bypass_Register (src/Bypas_Register.vhd), TDO_Mux, then the testbench.
- Use the helper: `.opencode/skills/ghdl-regression/scripts/run_ghdl.sh <tb_entity> <stop_time> <files...>`.
  It writes to build/ and returns a non-zero exit code on any assertion of severity error or worse.
- Testbenches must use `assert <condition> report "<what failed>" severity error;` and end with `report "<TB> DONE"`.
- Clock: 100 ns period, first rising edge at 50 ns, first falling edge at 100 ns.
  Drive inputs on FALLING edges; sample outputs just before the next edge.
- Never write PASS without quoting the command and its final lines of output. A compile error is a FAIL, not a warning.
- Waveforms: build/<tb>.vcd can be opened with gtkwave; say so, do not describe waveforms you did not inspect.

## Common errors
- `unit "work.xxx" not found`: wrong compile order or missing file in the command.
- `no declaration for "unsigned"/"+"`: needs --ieee=synopsys for STD_LOGIC_UNSIGNED code.
- Line-ending problems: run `dos2unix` on the file (install with `sudo apt install dos2unix`).
