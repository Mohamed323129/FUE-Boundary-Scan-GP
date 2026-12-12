---
name: bsr-block-checks
description: Project-specific check lists and testbench patterns for Boundary_Scan_Cell, BSR_in, BSR_out, Bypass_Register and TDO_Mux of the boundary-scan thesis. Use when writing or reviewing block-level tests.
compatibility: opencode
---
## Source of truth
Read docs/PROJECT_CONTEXT.md sections 3, 4, 5 and 7, and the real VHDL in src/. Never assume a port name.

## Testbench pattern (all blocks)
1. TCK: `TCK <= not TCK after 50 ns;` starting at '0' (rising 50 ns, falling 100 ns).
2. Stimulus changes happen right after a FALLING edge; wait `for 20 ns` after the edge before sampling outputs.
3. A constant-time table of (stimulus, expected) pairs; one `assert` per row with a message that names the row.

## Boundary_Scan_Cell checks
- Initial: SO='0'. CaptureDR=1, ShiftDR=0 at a falling edge: SO=PI.
- ShiftDR=1, CaptureDR=1 together: SO=SI (shift wins).
- No strobe: SO unchanged. UpdateDR=1 at a RISING edge: update latch takes SO; PO with Mode=1 equals it; with Mode=0 equals PI.
- UpdateDR=1 with a falling edge only: PO must not change (update is rising-edge).

## BSR_in (9) / BSR_out (6) checks
- Chain length: shift a single '1' from SI with ShiftDR=1; it must appear on SO after exactly 9 (BSR_in) or 6 (BSR_out) falling edges, not 8/10 or 5/7.
- Capture a known pattern, shift it out, and compare bit order with PROJECT_CONTEXT section 4 (last cell leaves first).
- SO_bus(i) equals cell i's captured value. Check an update with Mode=1 and Mode=0.

## Bypass_Register checks
- After CaptureDR the output is 0. During ShiftDR, TDI appears at TDO_Bypass one falling edge later.

## TDO_Mux checks
- Truth table: Instruction_out 0000, 0100, 0010 -> TDO_BSR; 1111 -> TDO_Bypass; 0001, 1000, 0011 -> TDO_IR.
- ShiftIR=1 overrides every opcode and selects TDO_IR. Drive the three data inputs to different constants so a wrong selection is visible.

## Reporting
A finding must contain: file, line, signal, time, expected value, actual value, and the command used.
