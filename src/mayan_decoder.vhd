library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity mayan_decoder is
  port (
    enable_i : in  std_logic;
    value_i  : in  unsigned(4 downto 0);
    bars_o   : out std_logic_vector(2 downto 0);
    dots_o   : out std_logic_vector(3 downto 0);
    zero_o   : out std_logic
  );
end entity;

architecture rtl of mayan_decoder is
begin
  process (enable_i, value_i)
  begin
    bars_o <= "000";
    dots_o <= "0000";
    zero_o <= '0';

    if enable_i = '1' and value_i <= to_unsigned(19, value_i'length) then
      if value_i >= to_unsigned(15, value_i'length) then
        bars_o <= "111";
      elsif value_i >= to_unsigned(10, value_i'length) then
        bars_o <= "011";
      elsif value_i >= to_unsigned(5, value_i'length) then
        bars_o <= "001";
      end if;

      case value_i is
        when "00001" | "00110" | "01011" | "10000" => dots_o <= "0001";
        when "00010" | "00111" | "01100" | "10001" => dots_o <= "0011";
        when "00011" | "01000" | "01101" | "10010" => dots_o <= "0111";
        when "00100" | "01001" | "01110" | "10011" => dots_o <= "1111";
        when others => dots_o <= "0000";
      end case;

      if value_i = to_unsigned(0, value_i'length) then
        zero_o <= '1';
      end if;
    end if;
  end process;
end architecture;
