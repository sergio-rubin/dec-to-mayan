library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.env.all;

entity tb_led_sequence_top is
end entity;

architecture test of tb_led_sequence_top is
  constant C_CLK_PERIOD : time := 10 ns;
  constant C_TICKS : natural := 30;
  signal clk : std_logic := '0';
  signal rows_n : std_logic_vector(3 downto 0);
  signal cols_n : std_logic_vector(3 downto 0) := (others => '1');
  signal lower_bars : std_logic_vector(2 downto 0);
  signal lower_dots : std_logic_vector(3 downto 0);
  signal lower_zero : std_logic;
  signal upper_bars : std_logic_vector(2 downto 0);
  signal upper_dots : std_logic_vector(3 downto 0);
  signal upper_zero : std_logic;
  signal top_400 : std_logic;
  signal channels : std_logic_vector(16 downto 0);
begin
  clk <= not clk after C_CLK_PERIOD / 2;
  channels <= top_400 & upper_dots & upper_bars & upper_zero &
              lower_dots & lower_bars & lower_zero;

  dut : entity work.led_sequence_top
    generic map (G_CLK_HZ => 10, G_LED_SECONDS => 3)
    port map (
      clk_27m => clk,
      keypad_rows_n => rows_n,
      keypad_cols_n => cols_n,
      lower_bars => lower_bars,
      lower_dots => lower_dots,
      lower_zero => lower_zero,
      upper_bars => upper_bars,
      upper_dots => upper_dots,
      upper_zero => upper_zero,
      top_400 => top_400
    );

  stimulus : process
  begin
    wait for 1 ns;
    assert rows_n = "1111" report "El barrido del teclado no quedó inactivo" severity failure;
    for step in 0 to 16 loop
      assert channels = std_logic_vector(shift_left(to_unsigned(1, 17), step))
        report "Canal incorrecto en el paso " & integer'image(step + 1)
        severity failure;
      wait for C_TICKS * C_CLK_PERIOD;
    end loop;
    assert channels = std_logic_vector(to_unsigned(1, 17))
      report "La secuencia no volvió al primer canal" severity failure;
    report "tb_led_sequence_top: 17 canales, 3 segundos cada uno y repetición OK" severity note;
    finish;
  end process;
end architecture;
