library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_mayan_decoder is
end entity;

architecture test of tb_mayan_decoder is
  signal enable : std_logic := '0';
  signal value  : unsigned(4 downto 0) := (others => '0');
  signal bars   : std_logic_vector(2 downto 0);
  signal dots   : std_logic_vector(3 downto 0);
  signal zero   : std_logic;
begin
  dut : entity work.mayan_decoder
    port map (
      enable_i => enable,
      value_i => value,
      bars_o => bars,
      dots_o => dots,
      zero_o => zero
    );

  stimulus : process
    variable expected_bars : std_logic_vector(2 downto 0);
    variable expected_dots : std_logic_vector(3 downto 0);
    variable expected_zero : std_logic;
    variable bar_count     : natural;
    variable dot_count     : natural;
  begin
    enable <= '1';

    for number in 0 to 19 loop
      value <= to_unsigned(number, value'length);
      wait for 1 ns;

      bar_count := number / 5;
      dot_count := number mod 5;
      expected_bars := (others => '0');
      expected_dots := (others => '0');
      expected_zero := '0';

      for index in 0 to 2 loop
        if index < bar_count then
          expected_bars(index) := '1';
        end if;
      end loop;

      for index in 0 to 3 loop
        if index < dot_count then
          expected_dots(index) := '1';
        end if;
      end loop;

      if number = 0 then
        expected_zero := '1';
      end if;

      assert bars = expected_bars
        report "Barras incorrectas para " & integer'image(number)
        severity failure;
      assert dots = expected_dots
        report "Puntos incorrectos para " & integer'image(number)
        severity failure;
      assert zero = expected_zero
        report "Símbolo cero incorrecto para " & integer'image(number)
        severity failure;
    end loop;

    enable <= '0';
    value <= to_unsigned(19, value'length);
    wait for 1 ns;
    assert bars = "000" and dots = "0000" and zero = '0'
      report "enable_i no apagó todas las salidas"
      severity failure;

    report "tb_mayan_decoder: OK" severity note;
    wait;
  end process;
end architecture;
