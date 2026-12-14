library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity BS_Datapath_tb is
end BS_Datapath_tb;

architecture Behavioral of BS_Datapath_tb is

    component BS_Datapath_Wrapper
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
            Chip_Inputs     : in  STD_LOGIC_VECTOR(8 downto 0);
            Core_Inputs     : out STD_LOGIC_VECTOR(8 downto 0);
            Core_Outputs    : in  STD_LOGIC_VECTOR(5 downto 0);
            Chip_Outputs    : out STD_LOGIC_VECTOR(5 downto 0);
            TDO_mux_out     : out STD_LOGIC
        );
    end component;

    signal TCK             : STD_LOGIC := '0';
    signal TDI             : STD_LOGIC := '0';
    signal ShiftDR         : STD_LOGIC := '0';
    signal CaptureDR       : STD_LOGIC := '0';
    signal UpdateDR        : STD_LOGIC := '0';
    signal ShiftIR         : STD_LOGIC := '0';
    signal Instruction_out : STD_LOGIC_VECTOR(3 downto 0) := "1111";
    signal mode_test_i     : STD_LOGIC := '0';
    signal mode_test_o     : STD_LOGIC := '0';
    signal TDO_IR          : STD_LOGIC := '0';
    signal Chip_Inputs     : STD_LOGIC_VECTOR(8 downto 0) := "010101010";
    signal Core_Inputs     : STD_LOGIC_VECTOR(8 downto 0);
    signal Core_Outputs    : STD_LOGIC_VECTOR(5 downto 0) := "110011";
    signal Chip_Outputs    : STD_LOGIC_VECTOR(5 downto 0);
    signal TDO_mux_out     : STD_LOGIC;

    constant TCK_PERIOD : time := 100 ns;

begin

    UUT : BS_Datapath_Wrapper
        port map (
            TCK             => TCK,
            TDI             => TDI,
            ShiftDR         => ShiftDR,
            CaptureDR       => CaptureDR,
            UpdateDR        => UpdateDR,
            ShiftIR         => ShiftIR,
            Instruction_out => Instruction_out,
            mode_test_i     => mode_test_i,
            mode_test_o     => mode_test_o,
            TDO_IR          => TDO_IR,
            Chip_Inputs     => Chip_Inputs,
            Core_Inputs     => Core_Inputs,
            Core_Outputs    => Core_Outputs,
            Chip_Outputs    => Chip_Outputs,
            TDO_mux_out     => TDO_mux_out
        );

    -- TCK Clock Generator (10 MHz / 100 ns period)
    TCK_GEN : process
    begin
        TCK <= '0';
        wait for TCK_PERIOD / 2;
        TCK <= '1';
        wait for TCK_PERIOD / 2;
    end process;

    -- Stimulus Process (TDI changes on Rising Edge per Anti-Race Rule)
    STIM : process
    begin
        wait for 100 ns;

        -- 1. Test BYPASS Instruction ("1111")
        Instruction_out <= "1111";
        mode_test_i <= '0';
        mode_test_o <= '0';
        -- Capture-DR (must load '0' into BYR on falling edge)
        CaptureDR <= '1';
        wait for TCK_PERIOD;
        CaptureDR <= '0';
        -- Shift-DR (pass TDI='1' through BYR in 1 clock cycle)
        TDI <= '1';
        ShiftDR <= '1';
        wait for TCK_PERIOD;
        ShiftDR <= '0';

        wait for 100 ns;

        -- 2. Test INTEST Instruction ("0100") -> Capture, Shift 15 bits, Update
        Instruction_out <= "0100";
        mode_test_i <= '1';
        mode_test_o <= '1';
        -- Capture-DR: loads Chip_Inputs ("010101010") and Core_Outputs ("110011")
        CaptureDR <= '1';
        wait for TCK_PERIOD;
        CaptureDR <= '0';

        -- Shift-DR: shift out 15 captured bits while shifting in all '1's
        TDI <= '1';
        ShiftDR <= '1';
        wait for 15 * TCK_PERIOD;
        ShiftDR <= '0';

        -- Update-DR: latch all '1's to Core_Inputs & Chip_Outputs on rising edge
        UpdateDR <= '1';
        wait for TCK_PERIOD;
        UpdateDR <= '0';

        wait;
    end process;

end Behavioral;