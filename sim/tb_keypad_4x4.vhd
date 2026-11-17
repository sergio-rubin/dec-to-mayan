library ieee;
use ieee.std_logic_1164.all;
use std.env.all;

use work.dec_to_mayan_pkg.all;

entity tb_keypad_4x4 is
end entity;

architecture test of tb_keypad_4x4 is
  constant C_CLK_PERIOD : time := 10 ns;

  signal clk : std_logic := '0';
  signal rst : std_logic := '1';
  signal rows_n : std_logic_vector(3 downto 0);
  signal cols_n : std_logic_vector(3 downto 0) := (others => '1');
  signal key_valid : std_logic;
  signal key_code : key_code_t;
  signal pressed_key : integer range -1 to 15 := -1;
  signal event_count : natural := 0;
  signal last_code : key_code_t := KEY_0;
begin
  clk <= not clk after C_CLK_PERIOD / 2;

  dut : entity work.keypad_4x4
    generic map (
      G_CLK_HZ => 4_000,
      G_FRAME_HZ => 100,
      G_DEBOUNCE_FRAMES => 2
    )
    port map (
      clk_i => clk,
      rst_i => rst,
      row_drive_n_o => rows_n,
      col_sense_n_i => cols_n,
      key_valid_o => key_valid,
      key_code_o => key_code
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

  monitor : process (clk)
  begin
    if rising_edge(clk) then
      if key_valid = '1' then
        event_count <= event_count + 1;
        last_code <= key_code;
      end if;
    end if;
  end process;

  stimulus : process
  begin
    wait for 4 * C_CLK_PERIOD;
    rst <= '0';
    wait for 8 * C_CLK_PERIOD;

    pressed_key <= 0; -- '1': fila 0, columna 0
    wait for 120 * C_CLK_PERIOD;
    assert event_count = 1 and last_code = KEY_1
      report "El escáner no produjo exactamente un evento para la tecla 1"
      severity failure;

    wait for 120 * C_CLK_PERIOD;
    assert event_count = 1
      report "Se repitió una tecla que seguía presionada"
      severity failure;

    pressed_key <= -1;
    wait for 80 * C_CLK_PERIOD;
    pressed_key <= 12; -- '*': fila 3, columna 0
    wait for 120 * C_CLK_PERIOD;
    assert event_count = 2 and last_code = KEY_STAR
      report "El escáner no decodificó la tecla *"
      severity failure;

    pressed_key <= -1;
    wait for 80 * C_CLK_PERIOD;
    report "tb_keypad_4x4: OK" severity note;
    finish;
  end process;
end architecture;
