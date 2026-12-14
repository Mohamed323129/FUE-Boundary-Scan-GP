library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity Bypass_Register is
    Port (
        TCK        : in  STD_LOGIC;
        ShiftDR    : in  STD_LOGIC;
        CaptureDR  : in  STD_LOGIC;
        TDI        : in  STD_LOGIC;
        TDO_Bypass : out STD_LOGIC
    );
end Bypass_Register;

architecture Behavioral of Bypass_Register is
    signal byr_ff : STD_LOGIC := '0';
begin

    process(TCK)
    begin
        if falling_edge(TCK) then
            if CaptureDR = '1' then
                byr_ff <= '0';
            elsif ShiftDR = '1' then
                byr_ff <= TDI;
            end if;
        end if;
    end process;

    TDO_Bypass <= byr_ff;

end Behavioral;