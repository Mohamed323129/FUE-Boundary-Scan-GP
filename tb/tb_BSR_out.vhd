-- Purpose: Check the fixed six-cell output BSR chain, capture order, shift length, and update modes.
-- Timing: inputs change after falling edges; capture/shift is sampled 20 ns after falling TCK.
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_BSR_out is
end tb_BSR_out;

architecture Test of tb_BSR_out is
    signal TCK       : std_logic := '0';
    signal ShiftDR   : std_logic := '0';
    signal CaptureDR : std_logic := '0';
    signal UpdateDR  : std_logic := '0';
    signal Mode      : std_logic := '0';
    signal SI        : std_logic := '0';
    signal CO        : std_logic_vector(5 downto 0) := "101011";
    signal SO        : std_logic;
    signal SO_bus    : std_logic_vector(5 downto 0);
    signal PO        : std_logic_vector(5 downto 0);
begin
    TCK <= not TCK after 50 ns;

    dut: entity work.BSR_out
        port map (TCK, ShiftDR, CaptureDR, UpdateDR, Mode, SI, CO, SO, SO_bus, PO);

    stimulus: process
        variable expected_bit: std_logic;
    begin
        wait for 1 ns;
        assert SO = '0' report "initial BSR_out SO must be zero" severity error;

        wait until falling_edge(TCK);
        wait for 1 ns;
        CaptureDR <= '1';
        wait until falling_edge(TCK);
        wait for 20 ns;
        assert SO_bus = CO report "BSR_out capture must map CO(i) to SO_bus(i)" severity error;
        assert SO = CO(5) report "BSR_out SO must be cell 5" severity error;

        CaptureDR <= '0';
        ShiftDR <= '1';
        SI <= '0';
        for i in 0 to 5 loop
            wait until falling_edge(TCK);
            wait for 20 ns;
            if i < 5 then
                expected_bit := CO(4 - i);
            else
                expected_bit := '0';
            end if;
            assert SO = expected_bit report "BSR_out captured bits must shift out cell 5 down to cell 0" severity error;
        end loop;

        SI <= '1';
        for i in 0 to 5 loop
            wait until falling_edge(TCK);
            wait for 20 ns;
            if i < 5 then
                assert SO = '0' report "BSR_out marker must not reach SO before six shifts" severity error;
            else
                assert SO = '1' report "BSR_out SI marker must reach SO after exactly six shifts" severity error;
            end if;
        end loop;

        ShiftDR <= '0';
        CaptureDR <= '1';
        CO <= "010110";
        wait until falling_edge(TCK);
        wait for 20 ns;
        assert SO_bus = CO report "BSR_out second capture must update SO_bus" severity error;
        Mode <= '1';
        UpdateDR <= '1';
        wait until rising_edge(TCK);
        wait for 20 ns;
        assert PO = CO report "BSR_out Mode=1 must output captured values after rising-edge update" severity error;

        UpdateDR <= '0';
        CO <= not CO;
        wait for 1 ns;
        assert PO = "010110" report "BSR_out Mode=1 must retain updated values when CO changes" severity error;
        Mode <= '0';
        wait for 1 ns;
        assert PO = CO report "BSR_out Mode=0 must pass CO to PO" severity error;

        report "BSR_out DONE" severity note;
        wait;
    end process;
end Test;
