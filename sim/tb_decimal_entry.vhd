library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use std.env.all;

use work.dec_to_mayan_pkg.all;

entity tb_decimal_entry is
end entity;

architecture test of tb_decimal_entry is
  constant C_CLK_PERIOD : time := 10 ns;

  signal clk       : std_logic := '0';
  signal rst       : std_logic := '1';
  signal key_valid : std_logic := '0';
  signal key_code  : key_code_t := KEY_0;
  signal hundreds  : std_logic_vector(3 downto 0);
  signal tens      : std_logic_vector(3 downto 0);
  signal units_bcd : std_logic_vector(3 downto 0);
  signal position  : std_logic_vector(1 downto 0);
  signal complete  : std_logic;
  signal error_pulse : std_logic;
begin
  clk <= not clk after C_CLK_PERIOD / 2;

  dut : entity work.decimal_entry
    port map (
      clk_i => clk,
      rst_i => rst,
      key_valid_i => key_valid,
      key_code_i => key_code,
      hundreds_o => hundreds,
      tens_o => tens,
      units_o => units_bcd,
      position_o => position,
      complete_o => complete,
      error_pulse_o => error_pulse
    );

  stimulus : process
    procedure press_key(constant code : in key_code_t) is
    begin
      key_code <= code;
      key_valid <= '1';
      wait until rising_edge(clk);
      wait for 1 ns;
      key_valid <= '0';
      wait until rising_edge(clk);
      wait for 1 ns;
    end procedure;
  begin
    wait until rising_edge(clk);
    rst <= '0';
    wait until rising_edge(clk);

    press_key(KEY_3);
    press_key(KEY_6);
    press_key(KEY_5);
    assert hundreds = x"3" and tens = x"6" and units_bcd = x"5"
      report "La captura de 365 falló"
      severity failure;
    assert complete = '1' and position = "11"
      report "365 no quedó marcado como completo"
      severity failure;

    key_code <= KEY_7;
    key_valid <= '1';
    wait until rising_edge(clk);
    wait for 1 ns;
    assert error_pulse = '1'
      report "Se aceptó un cuarto dígito"
      severity failure;
    key_valid <= '0';

    press_key(KEY_STAR);
    assert hundreds = x"0" and tens = x"0" and units_bcd = x"0"
      report "La tecla * no reinició los dígitos"
      severity failure;
    assert complete = '0' and position = "00"
      report "La tecla * no reinició la posición"
      severity failure;

    press_key(KEY_4);

    key_code <= KEY_1;
    key_valid <= '1';
    wait until rising_edge(clk);
    wait for 1 ns;
    assert error_pulse = '1' and position = "01"
      report "Se aceptó una decena distinta de cero después de 4"
      severity failure;
    key_valid <= '0';
    wait until rising_edge(clk);

    press_key(KEY_0);

    key_code <= KEY_1;
    key_valid <= '1';
    wait until rising_edge(clk);
    wait for 1 ns;
    assert error_pulse = '1' and position = "10"
      report "Se aceptó una unidad distinta de cero después de 40"
      severity failure;
    key_valid <= '0';
    wait until rising_edge(clk);

    press_key(KEY_0);
    assert hundreds = x"4" and tens = x"0" and units_bcd = x"0"
      report "La captura de 400 falló"
      severity failure;
    assert complete = '1'
      report "400 no quedó marcado como completo"
      severity failure;

    press_key(KEY_STAR);
    key_code <= x"5";
    key_valid <= '1';
    wait until rising_edge(clk);
    wait for 1 ns;
    assert error_pulse = '1' and position = "00"
      report "Se aceptó una centena mayor que 4"
      severity failure;

    report "tb_decimal_entry: OK" severity note;
    finish;
  end process;
end architecture;
