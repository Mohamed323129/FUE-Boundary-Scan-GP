-- Purpose: Connect the fixed BSR input/output chains, bypass register, and TDO data mux.
-- Ports: TAP/IR controls and serial data; PI(8:0)/CO(5:0) parallel inputs -> CI(8:0)/PO(5:0), TDO_mux_out.
-- Timing: inherits falling-edge capture/shift/TDO data and rising-edge cell update; no TAP, IR, or TDO output register.
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity BS_Datapath_Wrapper is
    port (
        TCK            : in  std_logic;
        ShiftDR        : in  std_logic;
        CaptureDR      : in  std_logic;
        UpdateDR       : in  std_logic;
        ShiftIR        : in  std_logic;
        mode_test_i    : in  std_logic;
        mode_test_o    : in  std_logic;
        Instruction_out: in  std_logic_vector(3 downto 0);
        TDI            : in  std_logic;
        TDO_IR         : in  std_logic;
        PI             : in  std_logic_vector(8 downto 0);
        CI             : out std_logic_vector(8 downto 0);
        CO             : in  std_logic_vector(5 downto 0);
        PO             : out std_logic_vector(5 downto 0);
        TDO_mux_out    : out std_logic
    );
end BS_Datapath_Wrapper;

architecture Structural of BS_Datapath_Wrapper is
    signal bsr_in_so    : std_logic;
    signal bsr_out_so   : std_logic;
    signal bypass_tdo   : std_logic;
begin
    input_register: entity work.BSR_in
        port map (
            TCK       => TCK,
            ShiftDR   => ShiftDR,
            CaptureDR => CaptureDR,
            UpdateDR  => UpdateDR,
            Mode      => mode_test_i,
            SI        => TDI,
            PI        => PI,
            SO        => bsr_in_so,
            SO_bus    => open,
            CI        => CI
        );

    output_register: entity work.BSR_out
        port map (
            TCK       => TCK,
            ShiftDR   => ShiftDR,
            CaptureDR => CaptureDR,
            UpdateDR  => UpdateDR,
            Mode      => mode_test_o,
            SI        => bsr_in_so,
            CO        => CO,
            SO        => bsr_out_so,
            SO_bus    => open,
            PO        => PO
        );

    bypass_register: entity work.Bypass_Register
        port map (
            TCK        => TCK,
            ShiftDR    => ShiftDR,
            CaptureDR  => CaptureDR,
            TDI        => TDI,
            TDO_Bypass => bypass_tdo
        );

    data_mux: entity work.TDO_Mux
        port map (
            Instruction_out => Instruction_out,
            ShiftIR         => ShiftIR,
            TDO_IR          => TDO_IR,
            TDO_BSR         => bsr_out_so,
            TDO_Bypass      => bypass_tdo,
            TDO             => TDO_mux_out
        );
end Structural;
