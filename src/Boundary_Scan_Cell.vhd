-- Purpose: One boundary-scan cell with separate capture/shift and update storage.
-- Ports: TCK, ShiftDR, CaptureDR, UpdateDR, Mode, SI, PI -> SO, PO.
-- Timing: capture/shift on falling TCK (shift has priority); update on rising TCK.
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity Boundary_Scan_Cell is
    port (
        TCK      : in  std_logic;
        ShiftDR  : in  std_logic;
        CaptureDR: in  std_logic;
        UpdateDR : in  std_logic;
        Mode     : in  std_logic;
        SI       : in  std_logic;
        PI       : in  std_logic;
        SO       : out std_logic;
        PO       : out std_logic
    );
end Boundary_Scan_Cell;

architecture RTL of Boundary_Scan_Cell is
    signal capture_ff  : std_logic := '0';
    signal update_latch: std_logic := '0';
begin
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

    SO <= capture_ff;
    PO <= PI when Mode = '0' else update_latch;
end RTL;
