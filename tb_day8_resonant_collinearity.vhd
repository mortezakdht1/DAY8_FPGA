library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_day8_resonant_collinearity is
end entity;

architecture sim of tb_day8_resonant_collinearity is
    signal clk   : std_logic := '0';
    signal reset_n : std_logic := '0';
    signal start : std_logic := '0';
    signal done  : std_logic;
   signal antinode_count : unsigned(15 downto 0);
begin

    clk <= not clk after 5 ns;

    dut: entity work.day8_resonant_collinearity
        generic map (
            ROWS => 12,
            COLS => 12,
            MAX_ANTS => 64
            
        )
        port map (
            clk => clk,
            reset_n => reset_n,
            start => start,
           done => done,
            antinode_count => antinode_count
        );

    process
    begin
        reset_n <= '0';
       wait for 30 ns;
        reset_n <= '1';
        wait for 30 ns;


        start <= '1';
        wait for 10 ns;
       start <= '0';

        wait until done = '1';
        wait for 20 ns;

        report "ANTINODES = " & integer'image(to_integer(antinode_count));

        assert to_integer(antinode_count) = 14
            report "Wrong antinode count"
            severity failure;

        wait;
    end process;

end architecture;
