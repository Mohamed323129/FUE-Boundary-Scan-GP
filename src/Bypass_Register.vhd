-- Purpose: One-bit IEEE 1149.1 bypass data register.
-- Ports: TCK, ShiftDR, CaptureDR, TDI -> TDO_Bypass.
-- Timing: capture-zero and shift-register update occur on falling TCK; shift has priority.
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity Bypass_Register is
    port (
        TCK       : in  std_logic;
        ShiftDR   : in  std_logic;
        CaptureDR : in  std_logic;
        TDI       : in  std_logic;
        TDO_Bypass: out std_logic
    );
end Bypass_Register;

architecture RTL of Bypass_Register is
    signal bypass_ff : std_logic := '0';
begin
    process (TCK)
    begin
        if falling_edge(TCK) then
            if ShiftDR = '1' then
                bypass_ff <= TDI;
            elsif CaptureDR = '1' then
                bypass_ff <= '0';
            end if;
        end if;
    end process;

    TDO_Bypass <= bypass_ff;
end RTL;
