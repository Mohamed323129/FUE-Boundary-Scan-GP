library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity BSR_in is
    Generic (
        WIDTH : integer := 9
    );
    Port (
        TCK       : in  STD_LOGIC;
        ShiftDR   : in  STD_LOGIC;
        CaptureDR : in  STD_LOGIC;
        UpdateDR  : in  STD_LOGIC;
        Mode      : in  STD_LOGIC; -- Driven by mode_test_i from IR Decoder
        SI        : in  STD_LOGIC; -- Connected directly to TDI
        SO        : out STD_LOGIC; -- Connected to SI of BSR_out
        PI        : in  STD_LOGIC_VECTOR(WIDTH - 1 downto 0); -- From Chip Pins
        CI        : out STD_LOGIC_VECTOR(WIDTH - 1 downto 0)  -- To CUT Core Inputs
    );
end BSR_in;

architecture Structural of BSR_in is
    component Boundary_Scan_Cell
        Port (
            TCK, ShiftDR, CaptureDR, UpdateDR, Mode, SI, PI : in  STD_LOGIC;
            SO, PO                                          : out STD_LOGIC
        );
    end component;

    signal chain : STD_LOGIC_VECTOR(WIDTH downto 0);
begin

    chain(0) <= SI;

    GEN_BSR_IN : for i in 0 to WIDTH - 1 generate
        U_CELL : Boundary_Scan_Cell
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
    end generate;

    SO <= chain(WIDTH);

end Structural;