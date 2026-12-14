library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity Boundary_Scan_Cell is
    Port (
        TCK       : in  STD_LOGIC;
        ShiftDR   : in  STD_LOGIC;
        CaptureDR : in  STD_LOGIC;
        UpdateDR  : in  STD_LOGIC;
        Mode      : in  STD_LOGIC; -- '0': Normal/SAMPLE, '1': Test (EXTEST/INTEST)
        SI        : in  STD_LOGIC; -- Serial In (from TDI or previous cell)
        PI        : in  STD_LOGIC; -- Parallel In (from Pin or Core output)
        SO        : out STD_LOGIC; -- Serial Out (to next cell or Data Mux)
        PO        : out STD_LOGIC  -- Parallel Out (to Core input or Chip pin)
    );
end Boundary_Scan_Cell;

architecture Behavioral of Boundary_Scan_Cell is
    signal capture_ff   : STD_LOGIC := '0';
    signal update_latch : STD_LOGIC := '0';
begin

    -- 1. Capture & Shift Stage (Falling Edge of TCK)
    process(TCK)
    begin
        if falling_edge(TCK) then
            if ShiftDR = '1' then
                capture_ff <= SI;
            elsif CaptureDR = '1' then
                capture_ff <= PI;
            end if;
        end if;
    end process;

    SO <= capture_ff;

    -- 2. Update Stage (Rising Edge of TCK - prevents glitches during shifting)
    process(TCK)
    begin
        if rising_edge(TCK) then
            if UpdateDR = '1' then
                update_latch <= capture_ff;
            end if;
        end if;
    end process;

    -- 3. Output Isolation Mux
    PO <= update_latch when Mode = '1' else PI;

end Behavioral;