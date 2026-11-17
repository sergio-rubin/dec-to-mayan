library ieee;
use ieee.std_logic_1164.all;
use std.env.all;

entity tb_dec_to_mayan_top is
end entity;

architecture test of tb_dec_to_mayan_top is
  constant C_CLK_PERIOD : time := 10 ns;

  signal clk : std_logic := '0';
  signal rows_n : std_logic_vector(3 downto 0);
  signal cols_n : std_logic_vector(3 downto 0) := (others => '1');
  signal pressed_key : integer range -1 to 15 := -1;

  signal lower_bars : std_logic_vector(2 downto 0);
  signal lower_dots : std_logic_vector(3 downto 0);
  signal lower_zero : std_logic;
  signal upper_bars : std_logic_vector(2 downto 0);
  signal upper_dots : std_logic_vector(3 downto 0);
  signal upper_zero : std_logic;
  signal top_400 : std_logic;
begin
  clk <= not clk after C_CLK_PERIOD / 2;

  dut : entity work.dec_to_mayan_top
    generic map (
      G_CLK_HZ => 4_000,
      G_KEYPAD_FRAME_HZ => 100,
      G_DEBOUNCE_FRAMES => 2,
      G_POR_CYCLES => 4
    )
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

  keypad_model : process (pressed_key, rows_n)
    variable columns : std_logic_vector(3 downto 0);
    variable row_number : integer;
    variable column_number : integer;
  begin
    columns := (others => '1');
    if pressed_key >= 0 then
      row_number := pressed_key / 4;
      column_number := pressed_key mod 4;
      if rows_n(row_number) = '0' then
        columns(column_number) := '0';
      end if;
    end if;
    cols_n <= columns;
  end process;

  stimulus : process
    procedure press_matrix_key(constant matrix_index : in integer) is
    begin
      pressed_key <= matrix_index;
      wait for 120 * C_CLK_PERIOD;
      pressed_key <= -1;
      wait for 80 * C_CLK_PERIOD;
    end procedure;
  begin
    wait for 20 * C_CLK_PERIOD;

    -- 365: índices de matriz 2='3', 6='6', 5='5'.
    press_matrix_key(2);
    press_matrix_key(6);
    press_matrix_key(5);
    assert upper_bars = "111" and upper_dots = "0111" and upper_zero = '0'
      report "El dígito superior de 365 no representa 18"
      severity failure;
    assert lower_bars = "001" and lower_dots = "0000" and lower_zero = '0'
      report "El dígito inferior de 365 no representa 5"
      severity failure;
    assert top_400 = '0'
      report "365 activó el indicador 400"
      severity failure;

    press_matrix_key(12); -- '*'
    press_matrix_key(4);  -- '4'
    press_matrix_key(13); -- '0'
    press_matrix_key(13); -- '0'
    assert top_400 = '1'
      report "400 no activó el LED superior"
      severity failure;
    assert upper_bars = "000" and upper_dots = "0000" and upper_zero = '0'
      report "400 no apagó el disco superior"
      severity failure;
    assert lower_bars = "000" and lower_dots = "0000" and lower_zero = '0'
      report "400 no apagó el disco inferior"
      severity failure;

    report "tb_dec_to_mayan_top: integración OK" severity note;
    finish;
  end process;
end architecture;
