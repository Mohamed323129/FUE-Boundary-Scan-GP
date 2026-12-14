-- Purpose: Check TDO mux opcode selection, default selection, and ShiftIR priority.
-- Timing: combinational outputs are sampled after input changes; the top-level TDO register is not tested here.
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_TDO_Mux is
end tb_TDO_Mux;

architecture Test of tb_TDO_Mux is
    signal Instruction_out: std_logic_vector(3 downto 0) := "0000";
    signal ShiftIR        : std_logic := '0';
    signal TDO_IR         : std_logic := '0';
    signal TDO_BSR        : std_logic := '0';
    signal TDO_Bypass     : std_logic := '0';
    signal TDO            : std_logic;
begin
    dut: entity work.TDO_Mux
        port map (Instruction_out, ShiftIR, TDO_IR, TDO_BSR, TDO_Bypass, TDO);

    stimulus: process
    begin
        TDO_IR <= '0';
        TDO_BSR <= '1';
        TDO_Bypass <= '0';
        Instruction_out <= "0000";
        wait for 1 ns;
        assert TDO = '1' report "opcode 0000 must select TDO_BSR" severity error;
        Instruction_out <= "0100";
        wait for 1 ns;
        assert TDO = '1' report "opcode 0100 must select TDO_BSR" severity error;
        Instruction_out <= "0010";
        wait for 1 ns;
        assert TDO = '1' report "opcode 0010 must select TDO_BSR" severity error;

        TDO_IR <= '0';
        TDO_BSR <= '0';
        TDO_Bypass <= '1';
        Instruction_out <= "1111";
        wait for 1 ns;
        assert TDO = '1' report "opcode 1111 must select TDO_Bypass" severity error;

        TDO_IR <= '1';
        TDO_BSR <= '0';
        TDO_Bypass <= '0';
        Instruction_out <= "0001";
        wait for 1 ns;
        assert TDO = '1' report "opcode 0001 must default to TDO_IR" severity error;
        Instruction_out <= "1000";
        wait for 1 ns;
        assert TDO = '1' report "opcode 1000 must default to TDO_IR" severity error;
        Instruction_out <= "0011";
        wait for 1 ns;
        assert TDO = '1' report "opcode 0011 must default to TDO_IR" severity error;

        ShiftIR <= '1';
        Instruction_out <= "0000";
        wait for 1 ns;
        assert TDO = '1' report "ShiftIR must override BSR opcode and select TDO_IR" severity error;
        Instruction_out <= "0100";
        wait for 1 ns;
        assert TDO = '1' report "ShiftIR must override INTEST opcode and select TDO_IR" severity error;
        Instruction_out <= "0010";
        wait for 1 ns;
        assert TDO = '1' report "ShiftIR must override SAMPLE/PRELOAD opcode and select TDO_IR" severity error;
        Instruction_out <= "0001";
        wait for 1 ns;
        assert TDO = '1' report "ShiftIR must retain priority for default opcode" severity error;

        TDO_IR <= '0';
        TDO_Bypass <= '1';
        Instruction_out <= "1111";
        wait for 1 ns;
        assert TDO = '0' report "ShiftIR must override BYPASS and select TDO_IR" severity error;

        report "TDO_Mux DONE" severity note;
        wait;
    end process;
end Test;
