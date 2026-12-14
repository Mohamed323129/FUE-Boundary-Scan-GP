-- Purpose: Check the fixed nine-cell input BSR chain, capture order, shift length, and update modes.
-- Timing: inputs change after falling edges; capture/shift is sampled 20 ns after falling TCK.
library IEEE;
use IEEE.STD_LOGIC_1164.ALL;

entity tb_BSR_in is
end tb_BSR_in;

architecture Test of tb_BSR_in is
    signal TCK       : std_logic := '0';
    signal ShiftDR   : std_logic := '0';
    signal CaptureDR : std_logic := '0';
    signal UpdateDR  : std_logic := '0';
    signal Mode      : std_logic := '0';
    signal SI        : std_logic := '0';
    signal PI        : std_logic_vector(8 downto 0) := "101001011";
    signal SO        : std_logic;
    signal SO_bus    : std_logic_vector(8 downto 0);
    signal CI        : std_logic_vector(8 downto 0);
begin
    TCK <= not TCK after 50 ns;

    dut: entity work.BSR_in
        port map (TCK, ShiftDR, CaptureDR, UpdateDR, Mode, SI, PI, SO, SO_bus, CI);

    stimulus: process
        variable expected_bit: std_logic;
    begin
        wait for 1 ns;
        assert SO = '0' report "initial BSR_in SO must be zero" severity error;

        wait until falling_edge(TCK);
        wait for 1 ns;
        CaptureDR <= '1';
        wait until falling_edge(TCK);
        wait for 20 ns;
        assert SO_bus = PI report "BSR_in capture must map PI(i) to SO_bus(i)" severity error;
        assert SO = PI(8) report "BSR_in SO must be cell 8" severity error;

        CaptureDR <= '0';
        ShiftDR <= '1';
        SI <= '0';
        for i in 0 to 8 loop
            wait until falling_edge(TCK);
            wait for 20 ns;
            if i < 8 then
                expected_bit := PI(7 - i);
            else
                expected_bit := '0';
            end if;
            assert SO = expected_bit report "BSR_in captured bits must shift out cell 8 down to cell 0" severity error;
        end loop;

        SI <= '1';
        for i in 0 to 8 loop
            wait until falling_edge(TCK);
            wait for 20 ns;
            if i < 8 then
                assert SO = '0' report "BSR_in marker must not reach SO before nine shifts" severity error;
            else
                assert SO = '1' report "BSR_in SI marker must reach SO after exactly nine shifts" severity error;
            end if;
        end loop;

        ShiftDR <= '0';
        CaptureDR <= '1';
        PI <= "110010101";
        wait until falling_edge(TCK);
        wait for 20 ns;
        assert SO_bus = PI report "BSR_in second capture must update SO_bus" severity error;
        Mode <= '1';
        UpdateDR <= '1';
        wait until rising_edge(TCK);
        wait for 20 ns;
        assert CI = PI report "BSR_in Mode=1 must output captured values after rising-edge update" severity error;

        UpdateDR <= '0';
        PI <= not PI;
        wait for 1 ns;
        assert CI = "110010101" report "BSR_in Mode=1 must retain updated values when PI changes" severity error;
        Mode <= '0';
        wait for 1 ns;
        assert CI = PI report "BSR_in Mode=0 must pass PI to CI" severity error;

        report "BSR_in DONE" severity note;
        wait;
    end process;
end Test;
