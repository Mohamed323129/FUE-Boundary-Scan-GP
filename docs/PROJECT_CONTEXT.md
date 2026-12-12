# Project context

> Derived from the thesis and its listings, not yet checked against the actual VHDL files. Review before relying on it.
> The Register_Bypass source is not printed in the thesis; read the real file when available.

## 1. The project
Graduation thesis, Future University in Egypt, Electrical Engineering (Communication and Computer),
supervisor Prof. Dr. Mohammed Mahallawy.
Title: Embedded Built-in Self-Test of Digital Integrated Circuits in Industrial Applications.
A single-chip IEEE 1149.1 boundary-scan wrapper around a 4-bit full-adder (the CUT):
- 16-state TAP controller, 4-bit Instruction Register, 1-bit Bypass Register,
- split boundary-scan register: BSR_in = 9 cells (A[3:0], B[3:0], Cin), BSR_out = 6 cells (Sum[3:0], Cout, Ofl).
Target board history: CoolRunner-II CPLD, then Nexys 3 (Spartan-6 XC6SLX16-CSG324). Toolchain: Xilinx ISE 14.7 + ISim.
The team has an external Arduino TAP driver and a Python GUI; they are not the owner's work.

## 2. Owner's scope
Boundary_Scan_Cell, BSR_in, BSR_out, Bypass_Register (file name in the project tree is Bypas_Register.vhd),
and TDO_Mux (the data multiplexer).
The owner builds them, verifies each as a standalone block, and hands them to the next team member.

## 3. Timing convention (supervisor-required, differs from generic IEEE rising-edge text)
- TAP state register: FALLING edge of TCK. Capture/shift strobes are decodes of the state, so they assert after the falling edge.
- Cell capture/shift: falling_edge(TCK). Cell update latch: rising_edge(TCK).
  UpdateDR/UpdateIR are retimed to the rising edge inside the TAP.
- TDO is registered on the falling edge in the top level (tdo_mux_wire -> TDO).
- The testbench drives TMS, TDI, TRST_n on falling edges. Clock: first rising edge at 50 ns, first falling edge at 100 ns, 100 ns period.
- The thesis text (section 3.2, Appendix H) says TDI is driven on the rising edge; the testbench and comments say falling.
  Treat code/testbench as truth and flag it.

## 4. Block specifications (derived from the thesis listings)

### Boundary_Scan_Cell
Ports: TCK, ShiftDR, CaptureDR, UpdateDR, Mode, SI, PI (in); SO, PO (out).
- capture_ff (init '0'): on falling_edge(TCK): if ShiftDR='1' then capture_ff <= SI elsif CaptureDR='1' then capture_ff <= PI.
  Shift has priority over capture.
- update_latch (init '0'): on rising_edge(TCK): if UpdateDR='1' then update_latch <= capture_ff.
- SO <= capture_ff. PO <= PI when Mode='0' else update_latch.

### BSR_in (9 cells)
Ports: TCK, ShiftDR, CaptureDR, UpdateDR, Mode, SI, PI(8 downto 0), SO, SO_bus(8 downto 0), CI(8 downto 0).
Generate loop i=0..8 chains s(i) -> cell i -> s(i+1); SI feeds s(0); SO = s(9); SO_bus = s(9 downto 1).
PI(i) -> cell i PI; CI(i) <- cell i PO.
At top level: PI = A_in & B_in & Cin_in, so PI(8:5)=A, PI(4:1)=B, PI(0)=Cin. Mode is driven by mode_test_i.

### BSR_out (6 cells)
Same structure with CO(5 downto 0) as parallel inputs and PO(5 downto 0) as parallel outputs,
SO = s(6), SO_bus = s(6 downto 1). Mode is driven by mode_test_o.
At top level: CO = Ofl & Cout & Sum, so CO(5)=Ofl, CO(4)=Cout, CO(3:0)=Sum.

### Chain order
TDI -> BSR_in cell0 ... cell8 -> BSR_out cell0 ... cell5 -> TDO_BSR.
The first bit that leaves on TDO after capture is BSR_out(5)=Ofl; the last is BSR_in(0)=Cin.
Captured stream order: Ofl, Cout, Sum3..Sum0, A3..A0, B3..B0, Cin (15 bits).

### Bypass_Register
Ports (from the top-level component): TCK, ShiftDR, CaptureDR, TDI (in); TDO_Bypass (out).
Expected behaviour: captures '0' at CaptureDR, then TDI passes with a one-bit delay while shifting.
Its source is not printed in the thesis: read src/Bypas_Register.vhd and do not assume details.

### TDO_Mux
Ports: Instruction_out(3 downto 0), ShiftIR, TDO_IR, TDO_BSR, TDO_Bypass (in); TDO (out). Combinational process.
Priority: ShiftIR='1' -> TDO_IR; Instruction_out in {0000, 0100, 0010} -> TDO_BSR; 1111 -> TDO_Bypass;
anything else -> TDO_IR.

## 5. Instructions
| Instruction | Opcode | mode_test_i | mode_test_o (per Table 3.1) |
|---|---|---|---|
| EXTEST | 0000 | 0 | 1 |
| SAMPLE/PRELOAD | 0010 | 0 | 0 |
| INTEST | 0100 | 1 | 1 |
| BYPASS | 1111 | 0 | 0 |
IR resets to 1111 (BYPASS). Capture-IR loads 0001. The IR code sets mode_test_i only for 0100 and mode_test_o only for 0000.
Table 3.1 says INTEST has mode_test_o=1, the code does not. Flag it; it matters to anyone testing BSR_out Mode.

## 6. Reference vector (top-level, for context only)
EXTEST with A=0001, B=0110, Cin=0 gives TDO = 000111000101100 (Ofl=0, Cout=0, Sum=0111, then A, B, Cin).

## 7. Verification checklist per block
- Cell: initial values '0'; capture on falling edge loads PI only when CaptureDR=1; shift loads SI;
  shift beats capture when both are 1; update latches only on rising edge with UpdateDR=1;
  PO follows PI when Mode=0 and the latch when Mode=1.
- BSR_in / BSR_out: length is exactly 9 / 6 (a marker bit appears at SO after 9 / 6 falling shift edges);
  bit order matches section 4; SO_bus equals each cell's capture_ff.
- Bypass_Register: reads 0 after capture; one-bit delay of TDI during shift.
- TDO_Mux: every opcode path, ShiftIR priority, default to TDO_IR for undefined opcodes (for example 0001, 1000, 0011).

## 8. Toolchain facts
- Code style is VHDL-93 with IEEE.STD_LOGIC_1164. GHDL: use --std=93c.
  Adder4 (not in scope) uses STD_LOGIC_UNSIGNED and needs --ieee=synopsys.
- ISE project file for the whole design: Main_Proj (schematic Main_Proj.sch).
  GHDL cannot simulate the schematic, only the VHDL files.

## 9. Known thesis issues (read-only information, flag if relevant)
- Table 3.1 vs code for INTEST mode_test_o (above). Section 3.2 TDI edge (above).
- Page 27 "Seven Segment" listing is a copy of TDO_Mux.
- Cross-references to section 3.5.3 / 3.5.4 are shifted; the TMS stuck-at-1 case appears in Table 3.2 but has no section.
