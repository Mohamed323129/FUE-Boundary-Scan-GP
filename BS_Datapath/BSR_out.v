library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity BSR_out is
    Generic (
        WIDTH : integer := 6
    );
    Port (
        TCK       : in  STD_LOGIC;
        ShiftDR   : in  STD_LOGIC;
        CaptureDR : in  STD_LOGIC;
        UpdateDR  : in  STD_LOGIC;
        Mode      : in  STD_LOGIC;
        SI        : in  STD_LOGIC;
        SO        : out STD_LOGIC;
        CO        : in  STD_LOGIC_VECTOR(WIDTH - 1 downto 0);
        PO        : out STD_LOGIC_VECTOR(WIDTH - 1 downto 0)
    );
end BSR_out;

architecture Structural of BSR_out is
    component Boundary_Scan_Cell
        Port (
            TCK, ShiftDR, CaptureDR, UpdateDR, Mode, SI, PI : in  STD_LOGIC;
            SO, PO                                          : out STD_LOGIC
        );
    end component;

    signal chain : STD_LOGIC_VECTOR(WIDTH downto 0);
begin

    chain(0) <= SI;

    GEN_BSR_OUT : for i in 0 to WIDTH - 1 generate
        U_CELL : Boundary_Scan_Cell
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
    end generate;

    SO <= chain(WIDTH);

end Structural;
