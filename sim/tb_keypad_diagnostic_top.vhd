library ieee;
use ieee.std_logic_1164.all;
use std.env.all;

entity tb_keypad_diagnostic_top is
end entity;

architecture test of tb_keypad_diagnostic_top is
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

  dut : entity work.keypad_diagnostic_top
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
    procedure press_key(constant matrix_index : in integer) is
    begin
      pressed_key <= matrix_index;
      wait for 120 * C_CLK_PERIOD;
      pressed_key <= -1;
      wait for 80 * C_CLK_PERIOD;
    end procedure;
  begin
    wait for 20 * C_CLK_PERIOD;
    assert upper_dots(3) = '0' and upper_zero = '0' and top_400 = '0' and
           upper_dots(2 downto 0) = "000" and upper_bars = "000" and
           lower_bars = "000" and lower_dots = "0000" and lower_zero = '0'
      report "Los drivers externos no iniciaron apagados" severity failure;

    press_key(10); -- 9: tecla detectada, centena rechazada
    assert upper_dots(3) = '1' and upper_zero = '0' and top_400 = '0'
      report "9 inicial no debe avanzar la captura" severity failure;

    press_key(12); -- *: reinicia y cambia rojo
    assert upper_dots(3) = '0' and upper_zero = '0' and top_400 = '0'
      report "* no reinició la captura" severity failure;

    press_key(13); -- 0: primera cifra
    assert upper_dots(3) = '1' and upper_zero = '1' and top_400 = '0'
      report "La primera cifra no encendió azul" severity failure;

    press_key(13); -- 0: segunda cifra
    assert upper_dots(3) = '0' and upper_zero = '0' and top_400 = '1'
      report "La segunda cifra no encendió verde" severity failure;

    press_key(10); -- 9: tercera cifra
    assert upper_dots(3) = '1' and upper_zero = '1' and top_400 = '1'
      report "La tercera cifra no encendió azul y verde" severity failure;

    report "tb_keypad_diagnostic_top: OK" severity note;
    finish;
  end process;
end architecture;
