library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity decimal_to_mayan is
  port (
    hundreds_i   : in  std_logic_vector(3 downto 0);
    tens_i       : in  std_logic_vector(3 downto 0);
    units_i      : in  std_logic_vector(3 downto 0);
    upper_value_o : out unsigned(4 downto 0);
    lower_value_o : out unsigned(4 downto 0);
    is_400_o      : out std_logic
  );
end entity;

architecture rtl of decimal_to_mayan is
begin
  process (hundreds_i, tens_i, units_i)
    variable hundreds_value : unsigned(3 downto 0);
    variable tens_value     : unsigned(3 downto 0);
    variable units_value    : unsigned(3 downto 0);
    variable upper_value    : unsigned(4 downto 0);
    variable lower_value    : unsigned(4 downto 0);
    variable hundreds_wide  : unsigned(4 downto 0);
  begin
    hundreds_value := unsigned(hundreds_i);
    tens_value := unsigned(tens_i);
    units_value := unsigned(units_i);

    upper_value := (others => '0');
    lower_value := (others => '0');
    hundreds_wide := resize(hundreds_value, hundreds_wide'length);
    is_400_o <= '0';

    if hundreds_value = to_unsigned(4, 4) and
       tens_value = to_unsigned(0, 4) and
       units_value = to_unsigned(0, 4) then
      is_400_o <= '1';
    elsif hundreds_value <= to_unsigned(3, 4) and
          tens_value <= to_unsigned(9, 4) and
          units_value <= to_unsigned(9, 4) then
      -- N = 100H + 10T + U
      -- piso(N/20) = 5H + piso(T/2)
      -- N mod 20 = U + 10*(T mod 2)
      upper_value := hundreds_wide + shift_left(hundreds_wide, 2) +
                     resize(tens_value(3 downto 1), upper_value'length);
      if tens_value(0) = '0' then
        lower_value := resize(units_value, lower_value'length);
      else
        lower_value := resize(units_value, lower_value'length) +
                       to_unsigned(10, lower_value'length);
      end if;
    end if;

    upper_value_o <= upper_value;
    lower_value_o <= lower_value;
  end process;
end architecture;
