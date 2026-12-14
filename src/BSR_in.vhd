-- Purpose: Fixed nine-cell input boundary-scan register.
-- Ports: TCK, ShiftDR, CaptureDR, UpdateDR, Mode, SI, PI(8:0) -> SO, SO_bus(8:0), CI(8:0).
-- Timing: cells capture/shift on falling TCK; their update latches load on rising TCK.
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity BSR_in is
    port (
        TCK      : in  std_logic;
        ShiftDR  : in  std_logic;
        CaptureDR: in  std_logic;
        UpdateDR : in  std_logic;
        Mode     : in  std_logic;
        SI       : in  std_logic;
        PI       : in  std_logic_vector(8 downto 0);
        SO       : out std_logic;
        SO_bus   : out std_logic_vector(8 downto 0);
        CI       : out std_logic_vector(8 downto 0)
    );
end BSR_in;

architecture Structural of BSR_in is
    signal chain : std_logic_vector(9 downto 0);
begin
    chain(0) <= SI;
    SO <= chain(9);
    SO_bus <= chain(9 downto 1);

    cells: for i in 0 to 8 generate
        cell_i: entity work.Boundary_Scan_Cell
            port map (
                TCK       => TCK,
                ShiftDR   => ShiftDR,
                CaptureDR => CaptureDR,
                UpdateDR  => UpdateDR,
                Mode      => Mode,
                SI        => chain(i),
                PI        => PI(i),
                SO        => chain(i + 1),
                PO        => CI(i)
            );
    end generate cells;
end Structural;
