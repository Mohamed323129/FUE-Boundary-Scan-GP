---
name: vhdl-teaching
description: Lesson sequence and exercise bank to teach the owner the VHDL and boundary-scan concepts needed for the Boundary_Scan_Cell, BSR chains, Bypass_Register and TDO_Mux. Use for any teaching request.
compatibility: opencode
---
## How to teach
Question first (find the level), one concept, smallest code, line-by-line walk-through, one check question, one exercise.
Wait for the owner's answer each time. Reply in English.

## Lesson order
1. Registers and edges: process(TCK), rising_edge vs falling_edge, signal vs variable (simulate a 1-bit register in GHDL).
2. Why the project uses falling-edge capture/shift and rising-edge update (draw the timing in text).
3. The Boundary_Scan_Cell: capture flip-flop, update latch, the Mode mux. Trace one bit through capture, shift, update.
4. Generate loops and chains: how s(i) -> cell i -> s(i+1) builds BSR_in (9) and BSR_out (6); chain order and why the last cell leaves first.
5. Bypass_Register: one-bit path, why it captures 0, how it shortens a chain.
6. TDO_Mux: priority if/elsif, why ShiftIR comes first, what the default branch means.
7. Self-checking testbenches: clock process, stimulus on falling edges, assert with messages, reading GHDL output.

## Exercise bank
- Predict the waveform if update moved to the falling edge. Then change it and run GHDL to check your prediction.
- Make a 3-cell chain by hand, shift in 101, and write the SO sequence per clock.
- Break the TDO_Mux priority (swap ShiftIR and opcode checks) and find which test fails.
- Explain, as for an examiner, why BSR_out cells never need to drive the CUT during EXTEST.
