-- Purpose: Check capture-zero and one-bit serial delay in the bypass data register.
-- Timing: capture/shift occurs on falling TCK; outputs are sampled 20 ns after that edge.
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_Bypass_Register is
end tb_Bypass_Register;

architecture Test of tb_Bypass_Register is
    signal TCK        : std_logic := '0';
    signal ShiftDR    : std_logic := '0';
    signal CaptureDR  : std_logic := '0';
    signal TDI        : std_logic := '0';
    signal TDO_Bypass : std_logic;
begin
    TCK <= not TCK after 50 ns;

    dut: entity work.Bypass_Register
        port map (TCK, ShiftDR, CaptureDR, TDI, TDO_Bypass);

    stimulus: process
    begin
        wait for 1 ns;
        assert TDO_Bypass = '0' report "initial bypass value must be zero" severity error;

        wait until falling_edge(TCK);
        wait for 1 ns;
        CaptureDR <= '1';
        wait until falling_edge(TCK);
        wait for 20 ns;
        assert TDO_Bypass = '0' report "CaptureDR must load zero into bypass register" severity error;

        CaptureDR <= '0';
        ShiftDR <= '1';
        TDI <= '1';
        wait until falling_edge(TCK);
        wait for 20 ns;
        assert TDO_Bypass = '1' report "TDI=1 must appear after one falling-edge shift" severity error;

        TDI <= '0';
        wait until falling_edge(TCK);
        wait for 20 ns;
        assert TDO_Bypass = '0' report "TDI=0 must appear after one falling-edge shift" severity error;

        TDI <= '1';
        wait until falling_edge(TCK);
        wait for 20 ns;
        assert TDO_Bypass = '1' report "bypass register must continue shifting serial TDI" severity error;

        report "Bypass_Register DONE" severity note;
        wait;
    end process;
end Test;
