-- Purpose: Select the serial data source for TDO from IR, BSR, or bypass paths.
-- Ports: Instruction_out(3:0), ShiftIR, TDO_IR, TDO_BSR, TDO_Bypass -> TDO.
-- Timing: combinational; the supervisor-required falling-edge TDO register is outside this block.
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity TDO_Mux is
    port (
        Instruction_out: in  std_logic_vector(3 downto 0);
        ShiftIR        : in  std_logic;
        TDO_IR         : in  std_logic;
        TDO_BSR        : in  std_logic;
        TDO_Bypass     : in  std_logic;
        TDO            : out std_logic
    );
end TDO_Mux;

architecture Combinational of TDO_Mux is
begin
    process (Instruction_out, ShiftIR, TDO_IR, TDO_BSR, TDO_Bypass)
    begin
        if ShiftIR = '1' then
            TDO <= TDO_IR;
        elsif (Instruction_out = "0000") or
              (Instruction_out = "0100") or
              (Instruction_out = "0010") then
            TDO <= TDO_BSR;
        elsif Instruction_out = "1111" then
            TDO <= TDO_Bypass;
        else
            TDO <= TDO_IR;
        end if;
    end process;
end Combinational;
