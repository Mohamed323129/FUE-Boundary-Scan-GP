-- Purpose: Fixed six-cell output boundary-scan register.
-- Ports: TCK, ShiftDR, CaptureDR, UpdateDR, Mode, SI, CO(5:0) -> SO, SO_bus(5:0), PO(5:0).
-- Timing: cells capture/shift on falling TCK; their update latches load on rising TCK.
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity BSR_out is
    port (
        TCK      : in  std_logic;
        ShiftDR  : in  std_logic;
        CaptureDR: in  std_logic;
        UpdateDR : in  std_logic;
        Mode     : in  std_logic;
        SI       : in  std_logic;
        CO       : in  std_logic_vector(5 downto 0);
        SO       : out std_logic;
        SO_bus   : out std_logic_vector(5 downto 0);
        PO       : out std_logic_vector(5 downto 0)
    );
end BSR_out;

architecture Structural of BSR_out is
    signal chain : std_logic_vector(6 downto 0);
begin
    chain(0) <= SI;
    SO <= chain(6);
    SO_bus <= chain(6 downto 1);

    cells: for i in 0 to 5 generate
        cell_i: entity work.Boundary_Scan_Cell
            port map (
                TCK       => TCK,
                ShiftDR   => ShiftDR,
                CaptureDR => CaptureDR,
                UpdateDR  => UpdateDR,
                Mode      => Mode,
                SI        => chain(i),
                PI        => CO(i),
                SO        => chain(i + 1),
                PO        => PO(i)
            );
    end generate cells;
end Structural;
