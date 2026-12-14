-- Purpose: Check boundary-cell reset values, falling-edge capture/shift, and rising-edge update.
-- Timing: inputs change after falling edges; active-edge results are sampled 20 ns later.
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_Boundary_Scan_Cell is
end tb_Boundary_Scan_Cell;

architecture Test of tb_Boundary_Scan_Cell is
    signal TCK       : std_logic := '0';
    signal ShiftDR   : std_logic := '0';
    signal CaptureDR : std_logic := '0';
    signal UpdateDR  : std_logic := '0';
    signal Mode      : std_logic := '0';
    signal SI        : std_logic := '0';
    signal PI        : std_logic := '0';
    signal SO        : std_logic;
    signal PO        : std_logic;
begin
    TCK <= not TCK after 50 ns;

    dut: entity work.Boundary_Scan_Cell
        port map (TCK, ShiftDR, CaptureDR, UpdateDR, Mode, SI, PI, SO, PO);

    stimulus: process
    begin
        wait for 1 ns;
        assert SO = '0' report "initial SO must be zero" severity error;
        assert PO = '0' report "Mode=0 PO must follow PI initially" severity error;

        wait until falling_edge(TCK);
        wait for 1 ns;
        PI <= '1';
        CaptureDR <= '1';
        wait until falling_edge(TCK);
        wait for 20 ns;
        assert SO = '1' report "capture on falling edge must load PI" severity error;

        CaptureDR <= '0';
        PI <= '0';
        wait until falling_edge(TCK);
        wait for 20 ns;
        assert SO = '1' report "no strobe must hold the captured value" severity error;

        wait until falling_edge(TCK);
        wait for 1 ns;
        SI <= '0';
        ShiftDR <= '1';
        CaptureDR <= '1';
        wait until falling_edge(TCK);
        wait for 20 ns;
        assert SO = '0' report "shift must win when ShiftDR and CaptureDR are both high" severity error;

        wait until falling_edge(TCK);
        wait for 1 ns;
        ShiftDR <= '0';
        CaptureDR <= '1';
        PI <= '1';
        Mode <= '1';
        wait until falling_edge(TCK);
        wait for 20 ns;
        assert SO = '1' report "capture preparation for update must load PI" severity error;

        wait until rising_edge(TCK);
        wait for 1 ns;
        UpdateDR <= '1';
        wait until falling_edge(TCK);
        wait for 1 ns;
        UpdateDR <= '0';
        wait for 19 ns;
        assert PO = '0' report "falling edge must not update PO" severity error;

        UpdateDR <= '1';
        wait until rising_edge(TCK);
        wait for 20 ns;
        assert PO = '1' report "rising edge with UpdateDR must latch SO to PO" severity error;

        UpdateDR <= '0';
        Mode <= '0';
        PI <= '0';
        wait for 1 ns;
        assert PO = '0' report "Mode=0 must bypass the update latch and follow PI" severity error;

        report "Boundary_Scan_Cell DONE" severity note;
        wait;
    end process;
end Test;
