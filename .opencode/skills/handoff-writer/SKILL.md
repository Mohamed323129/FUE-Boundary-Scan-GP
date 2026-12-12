---
name: handoff-writer
description: Builds the handoff package for a finished block (VHDL, port table, testbench, verification log, note for the next team member). Use only when PLAN.md shows the block verified.
compatibility: opencode
---
## Preconditions
shared/PLAN.md marks the block verified, shared/FINDINGS.md has no open finding for it, and a real GHDL log exists.
If any is missing, stop and say which.

## Package layout (create handoff/<block>/)
1. `<block>.vhd` copy of the verified file from src/ (do not modify).
2. `port_table.md`: signal, direction, type/width, description, active edge. Take names from the VHDL, not from memory.
3. `<block>_tb.vhd` copy of the testbench from tb/.
4. `verification_log.md`: the exact commands, the final lines of output, the date, and the list of checks that passed.
5. `NOTE.md` for the next team member: what the block does in one paragraph, the timing convention it assumes
   (falling edge capture/shift, rising edge update), how it connects to its neighbours, and what was NOT verified (ISim, board).
6. Append one line to shared/STATUS.md and tick the Handed over column in shared/PLAN.md.

## Style
Plain English, short sentences, no claims without evidence.
