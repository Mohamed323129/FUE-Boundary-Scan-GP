# The Boundary Scan Timing Convention

## Big idea

Think of TCK as a two-sided work schedule. The falling edge is the scan side: a cell captures parallel data or shifts one bit. The rising edge is the update side: a cell copies its prepared scan value to the update latch. Keeping those jobs on opposite edges gives the scan data time to settle before it is applied to the wrapped circuit.

This project uses a supervisor-required convention. It differs from generic descriptions that may put boundary-scan actions on rising edges, so follow this project's timing notes and testbench convention.

## The two edges

| TCK event | Project action | What changes |
|---|---|---|
| Falling edge | TAP state register advances; a cell may capture or shift | Capture/shift data is prepared in the scan path |
| After the falling edge | State-decode logic makes capture/shift strobes assert | The selected operation is indicated during the following half-cycle |
| Rising edge | UpdateDR is retimed inside the TAP; an enabled cell copies its scan value into its update latch | The prepared value can control the wrapped circuit |

The state register changes on the falling edge. Its state-decode outputs respond after that edge. Cells perform capture or shift on falling edges, while the update latch changes only on a rising edge when UpdateDR is asserted.

## A timing picture

One clock period is 100 ns. In the project's testbench, the first rising edge is at 50 ns and the first falling edge is at 100 ns.

| Time | 50 ns | 100 ns | 150 ns | 200 ns | 250 ns |
|---|---|---|---|---|---|
| TCK event | Rising | Falling | Rising | Falling | Rising |
| Main role | Update-side edge | State/capture/shift-side edge | Update-side edge | State/capture/shift-side edge | Update-side edge |
| Testbench input drive | Hold inputs stable | Drive TMS, TDI, TRST_n | Keep driven values stable | Drive next values | Keep driven values stable |

The testbench drives TMS, TDI, and TRST_n on falling edges. That is the project convention even though the thesis text says TDI is driven on the rising edge. The testbench and code comments agree with the falling-edge convention, so flag the written mismatch rather than silently mixing the two schedules.

## What the cell does

The scan value is the value being captured or shifted. The update latch is a separate stored value. For a boundary-scan cell in test mode, the parallel output uses the update latch, not the live parallel input.

```vhdl
process (TCK)
begin
    if falling_edge(TCK) then
        if ShiftDR = '1' then
            capture_ff <= SI;
        elsif CaptureDR = '1' then
            capture_ff <= PI;
        end if;
    end if;
end process;

process (TCK)
begin
    if rising_edge(TCK) then
        if UpdateDR = '1' then
            update_latch <= capture_ff;
        end if;
    end if;
end process;
```

Explanation: The first process runs only on falling edges. ShiftDR has priority, so if ShiftDR and CaptureDR are both high, SI is shifted into the scan value. Otherwise CaptureDR loads PI. If neither control is high, the scan value holds its old value.

Explanation: The second process runs only on rising edges. It copies the prepared scan value into the update latch only when UpdateDR is high. Otherwise the latch holds its old value. This separation is the key timing rule: falling edge prepares; rising edge updates.

## The sequence in plain English

1. On a falling edge, the TAP state register advances.
2. After that edge, the decoded capture/shift strobes reflect the new state.
3. On a falling edge selected for cell work, the cell shifts SI or captures PI into its scan value. Shift wins if both controls are high.
4. On a rising edge with UpdateDR high, the update latch receives the scan value.
5. In test mode, the cell's parallel output is driven from that update latch. Outside test mode, it follows the parallel input.

## Timing equations

```latex
\text{falling edge: } \text{capture or shift} \qquad \text{rising edge: } \text{update latch}
```

```latex
\text{ShiftDR} = 1 \Rightarrow \text{capture\_ff}_{next} = \text{SI}
```

```latex
\text{ShiftDR} = 0,\; \text{CaptureDR} = 1 \Rightarrow \text{capture\_ff}_{next} = \text{PI}
```

```latex
\text{rising edge and UpdateDR} = 1 \Rightarrow \text{update\_latch}_{next} = \text{capture\_ff}
```

The word “next” means the value after the relevant clock edge. A clocked VHDL signal assignment does not change the stored value in the middle of the process; it takes effect after the process suspends.

## Remember it

| If you are asking... | Look at... |
|---|---|
| When does a scan bit enter or move through a cell? | A falling edge of TCK |
| When does captured or shifted data reach the update latch? | A rising edge with UpdateDR high |
| When does the TAP state register advance? | A falling edge of TCK |
| When does the testbench drive TMS, TDI, and TRST_n? | Falling edges of TCK |
| Which TDI edge should this project use? | Falling edge, while noting that the thesis text disagrees |

A short memory aid: **fall to prepare, rise to update**.
