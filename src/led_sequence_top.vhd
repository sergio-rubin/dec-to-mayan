library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.dec_to_mayan_pkg.all;

entity led_sequence_top is
  generic (
    G_CLK_HZ       : positive := 27_000_000;
    G_LED_SECONDS  : positive := 3
  );
  port (
    clk_27m       : in  std_logic;
    keypad_rows_n : out std_logic_vector(3 downto 0);
    keypad_cols_n : in  std_logic_vector(3 downto 0);
    lower_bars    : out std_logic_vector(2 downto 0);
    lower_dots    : out std_logic_vector(3 downto 0);
    lower_zero    : out std_logic;
    upper_bars    : out std_logic_vector(2 downto 0);
    upper_dots    : out std_logic_vector(3 downto 0);
    upper_zero    : out std_logic;
    top_400       : out std_logic
  );
end entity;

architecture rtl of led_sequence_top is
  constant C_TICKS : positive := G_CLK_HZ * G_LED_SECONDS;
  constant C_COUNT_BITS : positive := clog2(C_TICKS);
  signal tick_count : unsigned(C_COUNT_BITS - 1 downto 0) := (others => '0');
  signal step_index : integer range 0 to 16 := 0;
  signal channels : std_logic_vector(16 downto 0);
begin
  keypad_rows_n <= (others => '1');

  process (clk_27m)
  begin
    if rising_edge(clk_27m) then
      if tick_count = to_unsigned(C_TICKS - 1, tick_count'length) then
        tick_count <= (others => '0');
        if step_index = 16 then
          step_index <= 0;
        else
          step_index <= step_index + 1;
        end if;
      else
        tick_count <= tick_count + 1;
      end if;
    end if;
  end process;

  process (step_index)
    variable next_channels : std_logic_vector(16 downto 0);
  begin
    next_channels := (others => '0');
    next_channels(step_index) := '1';
    channels <= next_channels;
  end process;

  lower_zero <= channels(0);
  lower_bars <= channels(3 downto 1);
  lower_dots <= channels(7 downto 4);
  upper_zero <= channels(8);
  upper_bars <= channels(11 downto 9);
  upper_dots <= channels(15 downto 12);
  top_400 <= channels(16);
end architecture;
