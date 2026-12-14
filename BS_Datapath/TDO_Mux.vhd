library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity TDO_Mux is
    Port (
        Instruction_out : in  STD_LOGIC_VECTOR(3 downto 0);
        ShiftIR         : in  STD_LOGIC;
        TDO_IR          : in  STD_LOGIC;
        TDO_BSR         : in  STD_LOGIC;
        TDO_Bypass      : in  STD_LOGIC;
        TDO_mux_out     : out STD_LOGIC
    );
end TDO_Mux;

architecture Behavioral of TDO_Mux is
begin

    process(Instruction_out, ShiftIR, TDO_IR, TDO_BSR, TDO_Bypass)
    begin
        if ShiftIR = '1' then
            TDO_mux_out <= TDO_IR;
        else
            case Instruction_out is
                when "0000" | "0010" | "0100" =>
                    TDO_mux_out <= TDO_BSR;
                when "1111" =>
                    TDO_mux_out <= TDO_Bypass;
                when others =>
                    TDO_mux_out <= TDO_IR;
            end case;
        end if;
    end process;

end Behavioral;