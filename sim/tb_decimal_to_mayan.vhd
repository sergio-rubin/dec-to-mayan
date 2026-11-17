library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity tb_decimal_to_mayan is
end entity;

architecture test of tb_decimal_to_mayan is
  signal hundreds : std_logic_vector(3 downto 0) := (others => '0');
  signal tens     : std_logic_vector(3 downto 0) := (others => '0');
  signal units_bcd : std_logic_vector(3 downto 0) := (others => '0');
  signal upper_value : unsigned(4 downto 0);
  signal lower_value : unsigned(4 downto 0);
  signal is_400      : std_logic;
begin
  dut : entity work.decimal_to_mayan
    port map (
      hundreds_i => hundreds,
      tens_i => tens,
      units_i => units_bcd,
      upper_value_o => upper_value,
      lower_value_o => lower_value,
      is_400_o => is_400
    );

  stimulus : process
    variable h : natural;
    variable t : natural;
    variable u : natural;
  begin
    for number in 0 to 400 loop
      h := number / 100;
      t := (number / 10) mod 10;
      u := number mod 10;
      hundreds <= std_logic_vector(to_unsigned(h, 4));
      tens <= std_logic_vector(to_unsigned(t, 4));
      units_bcd <= std_logic_vector(to_unsigned(u, 4));
      wait for 1 ns;

      if number = 400 then
        assert is_400 = '1'
          report "No se detectó 400"
          severity failure;
      else
        assert is_400 = '0'
          report "Falso 400 para " & integer'image(number)
          severity failure;
        assert to_integer(upper_value) = number / 20
          report "Dígito superior incorrecto para " & integer'image(number)
          severity failure;
        assert to_integer(lower_value) = number mod 20
          report "Dígito inferior incorrecto para " & integer'image(number)
          severity failure;
      end if;
    end loop;

    report "tb_decimal_to_mayan: 000..400 OK" severity note;
    wait;
  end process;
end architecture;
