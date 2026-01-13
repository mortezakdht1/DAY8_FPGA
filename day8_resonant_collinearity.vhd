library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity day8_resonant_collinearity is
    generic (
        ROWS : integer := 12;
        COLS : integer := 12;
        MAX_ANTS : integer := 64
    );
    port (
        clk        : in  std_logic;
        reset_n    : in  std_logic;
        start      : in  std_logic;
        done       : out std_logic;
        antinode_count : out unsigned(15 downto 0)
    );
end entity;

architecture rtl of day8_resonant_collinearity is

    type grid_t is array (0 to ROWS-1, 0 to COLS-1) of character;

   constant GRID : grid_t := (
        0  => ('.','.','.','.','.','.','.','.','.','.','.','.'),
        1  => ('.','.','.','.','.','.','.','.','.','.','.','.'),
        2  => ('.','.','.','.','.','.','0','.','.','.','.','.'),
        3  => ('.','.','.','.','.','.','.','.','.','0','.','.'),
        4  => ('.','.','.','.','.','0','.','.','.','.','.','.'),
        5  => ('.','.','.','.','.','.','.','.','0','.','.','.'),
        6  => ('.','.','.','.','0','.','.','.','.','.','.','.'),
        7  => ('.','.','.','.','.','.','A','.','.','.','.','.'),
        8  => ('.','.','.','.','.','.','.','.','.','.','.','.'),
        9  => ('.','.','.','.','.','.','.','.','.','.','.','.'),
        10 => ('.','.','.','.','.','.','.','.','A','.','.','.'),
       11 => ('.','.','.','.','.','.','.','.','.','A','.','.')
    );

    constant N : integer := ROWS*COLS;

    type int_arr is array (0 to MAX_ANTS-1) of integer;
    type chr_arr is array (0 to MAX_ANTS-1) of character;

    signal ants_r : int_arr := (others => 0);
    signal ants_c : int_arr := (others => 0);
    signal ants_f : chr_arr := (others => '.');
    signal ants_n : integer range 0 to MAX_ANTS := 0;

    signal marked : std_logic_vector(N-1 downto 0) := (others => '0');
    signal cnt    : unsigned(15 downto 0) := (others => '0');

    function idx(r, c : integer) return integer is
    begin
        return r*COLS + c;
    end function;

    type state_t is (IDLE, SCAN, PAIRS, FINISH);
    signal state : state_t := IDLE;

    signal sr : integer range 0 to ROWS := 0;
    signal sc : integer range 0 to COLS := 0;

    signal i_idx : integer range 0 to MAX_ANTS := 0;
    signal j_idx : integer range 0 to MAX_ANTS := 0;

begin

    process(clk, reset_n)
        variable ch  : character;
        variable dr, dc : integer;
        variable r1, c1, r2, c2 : integer;
        variable p1, p2 : integer;
    begin
        if reset_n = '0' then
            state   <= IDLE;
            done    <= '0';
            sr      <= 0;
            sc      <= 0;
            ants_n  <= 0;
            marked  <= (others => '0');
            cnt     <= (others => '0');
            i_idx   <= 0;
            j_idx   <= 0;

        elsif rising_edge(clk) then
            case state is

                when IDLE =>
                    done <= '0';
                    if start = '1' then
                        sr     <= 0;
                        sc     <= 0;
                        ants_n <= 0;
                        marked <= (others => '0');
                        cnt    <= (others => '0');
                        i_idx  <= 0;
                        j_idx  <= 0;
                        state  <= SCAN;
                    end if;

                when SCAN =>
                    ch := GRID(sr, sc);
                    if ch /= '.' then
                        if ants_n < MAX_ANTS then
                            ants_r(ants_n) <= sr;
                            ants_c(ants_n) <= sc;
                            ants_f(ants_n) <= ch;
                            ants_n <= ants_n + 1;
                        end if;
                    end if;

                    if sc = COLS-1 then
                        sc <= 0;
                        if sr = ROWS-1 then
                            i_idx <= 0;
                           j_idx <= 1;
                            state <= PAIRS;
                        else
                            sr <= sr + 1;
                        end if;
                    else
                        sc <= sc + 1;
                    end if;

                when PAIRS =>
                    if ants_n < 2 then
                        state <= FINISH;
                    else
                        if i_idx < ants_n-1 then
                           if j_idx < ants_n then
                                if ants_f(i_idx) = ants_f(j_idx) then
                                    dr := ants_r(j_idx) - ants_r(i_idx);
                                    dc := ants_c(j_idx) - ants_c(i_idx);


                                    r1 := ants_r(i_idx) - dr;
                                    c1 := ants_c(i_idx) - dc;
                                    r2 := ants_r(j_idx) + dr;
                                    c2 := ants_c(j_idx) + dc;

                                    if (r1 >= 0) and (r1 < ROWS) and (c1 >= 0) and (c1 < COLS) then
                                        p1 := idx(r1, c1);
                                        if marked(p1) = '0' then
                                            marked(p1) <= '1';
                                            cnt <= cnt + 1;
                                        end if;
                                    end if;

                                    if (r2 >= 0) and (r2 < ROWS) and (c2 >= 0) and (c2 < COLS) then
                                        p2 := idx(r2, c2);
                                        if marked(p2) = '0' then
                                           marked(p2) <= '1';
                                            cnt <= cnt + 1;
                                        end if;
                                    end if;
                                end if;

                                j_idx <= j_idx + 1;
                        else
                               i_idx <= i_idx + 1;
                                j_idx <= i_idx + 2;
                         end if;
                        else
                            state <= FINISH;
                        end if;
                  end if;

                when FINISH =>
                    done  <= '1';
                    state <= FINISH;

            end case;
        end if;
    end process;

    antinode_count <= cnt;

end architecture;
