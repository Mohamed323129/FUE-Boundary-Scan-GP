library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity BS_Datapath_Wrapper is
    Generic (
        IN_WIDTH  : integer := 9;
        OUT_WIDTH : integer := 6
    );
    Port (
        TCK             : in  STD_LOGIC;
        TDI             : in  STD_LOGIC;
        ShiftDR         : in  STD_LOGIC;
        CaptureDR       : in  STD_LOGIC;
        UpdateDR        : in  STD_LOGIC;
        ShiftIR         : in  STD_LOGIC;
        Instruction_out : in  STD_LOGIC_VECTOR(3 downto 0);
        mode_test_i     : in  STD_LOGIC;
        mode_test_o     : in  STD_LOGIC;
        TDO_IR          : in  STD_LOGIC;
        Chip_Inputs     : in  STD_LOGIC_VECTOR(IN_WIDTH - 1 downto 0);
        Core_Inputs     : out STD_LOGIC_VECTOR(IN_WIDTH - 1 downto 0);
        Core_Outputs    : in  STD_LOGIC_VECTOR(OUT_WIDTH - 1 downto 0);
        Chip_Outputs    : out STD_LOGIC_VECTOR(OUT_WIDTH - 1 downto 0);
        TDO_mux_out     : out STD_LOGIC
    );
end BS_Datapath_Wrapper;

architecture Structural of BS_Datapath_Wrapper is

    component BSR_in
        Generic ( WIDTH : integer := 9 );
        Port (
            TCK, ShiftDR, CaptureDR, UpdateDR, Mode, SI : in  STD_LOGIC;
            SO                                          : out STD_LOGIC;
            PI                                          : in  STD_LOGIC_VECTOR(WIDTH - 1 downto 0);
            CI                                          : out STD_LOGIC_VECTOR(WIDTH - 1 downto 0)
        );
    end component;

    component BSR_out
        Generic ( WIDTH : integer := 6 );
        Port (
            TCK, ShiftDR, CaptureDR, UpdateDR, Mode, SI : in  STD_LOGIC;
            SO                                          : out STD_LOGIC;
            CO                                          : in  STD_LOGIC_VECTOR(WIDTH - 1 downto 0);
            PO                                          : out STD_LOGIC_VECTOR(WIDTH - 1 downto 0)
        );
    end component;

    component Bypass_Register
        Port (
            TCK, ShiftDR, CaptureDR, TDI : in  STD_LOGIC;
            TDO_Bypass                   : out STD_LOGIC
        );
    end component;

    component TDO_Mux
        Port (
            Instruction_out                      : in  STD_LOGIC_VECTOR(3 downto 0);
            ShiftIR, TDO_IR, TDO_BSR, TDO_Bypass : in  STD_LOGIC;
            TDO_mux_out                          : out STD_LOGIC
        );
    end component;

    signal bsr_chain_mid : STD_LOGIC;
    signal tdo_bsr_wire  : STD_LOGIC;
    signal tdo_byr_wire  : STD_LOGIC;

begin

    U_BSR_IN : BSR_in
        generic map ( WIDTH => IN_WIDTH )
        port map (
            TCK       => TCK,
            ShiftDR   => ShiftDR,
            CaptureDR => CaptureDR,
            UpdateDR  => UpdateDR,
            Mode      => mode_test_i,
            SI        => TDI,
            SO        => bsr_chain_mid,
            PI        => Chip_Inputs,
            CI        => Core_Inputs
        );

    U_BSR_OUT : BSR_out
        generic map ( WIDTH => OUT_WIDTH )
        port map (
            TCK       => TCK,
            ShiftDR   => ShiftDR,
            CaptureDR => CaptureDR,
            UpdateDR  => UpdateDR,
            Mode      => mode_test_o,
            SI        => bsr_chain_mid,
            SO        => tdo_bsr_wire,
            CO        => Core_Outputs,
            PO        => Chip_Outputs
        );

    U_BYPASS : Bypass_Register
        port map (
            TCK        => TCK,
            ShiftDR    => ShiftDR,
            CaptureDR  => CaptureDR,
            TDI        => TDI,
            TDO_Bypass => tdo_byr_wire
        );

    U_TDO_MUX : TDO_Mux
        port map (
            Instruction_out => Instruction_out,
            ShiftIR         => ShiftIR,
            TDO_IR          => TDO_IR,
            TDO_BSR         => tdo_bsr_wire,
            TDO_Bypass      => tdo_byr_wire,
            TDO_mux_out     => TDO_mux_out
        );

end Structural;