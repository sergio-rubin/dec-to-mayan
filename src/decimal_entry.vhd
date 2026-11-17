library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.dec_to_mayan_pkg.all;

entity decimal_entry is
  port (
    clk_i         : in  std_logic;
    rst_i         : in  std_logic;
    key_valid_i   : in  std_logic;
    key_code_i    : in  key_code_t;
    hundreds_o    : out std_logic_vector(3 downto 0);
    tens_o        : out std_logic_vector(3 downto 0);
    units_o       : out std_logic_vector(3 downto 0);
    position_o    : out std_logic_vector(1 downto 0);
    complete_o    : out std_logic;
    error_pulse_o : out std_logic
  );
end entity;

architecture rtl of decimal_entry is
  signal hundreds_reg : std_logic_vector(3 downto 0) := (others => '0');
  signal tens_reg     : std_logic_vector(3 downto 0) := (others => '0');
  signal units_reg    : std_logic_vector(3 downto 0) := (others => '0');
  signal position_reg : unsigned(1 downto 0) := "00";
  signal error_reg    : std_logic := '0';
begin
  hundreds_o <= hundreds_reg;
  tens_o <= tens_reg;
  units_o <= units_reg;
  position_o <= std_logic_vector(position_reg);
  complete_o <= '1' when position_reg = "11" else '0';
  error_pulse_o <= error_reg;

  process (clk_i)
  begin
    if rising_edge(clk_i) then
      error_reg <= '0';

      if rst_i = '1' or (key_valid_i = '1' and key_code_i = KEY_STAR) then
        hundreds_reg <= (others => '0');
        tens_reg <= (others => '0');
        units_reg <= (others => '0');
        position_reg <= "00";
      elsif key_valid_i = '1' and is_decimal_key(key_code_i) then
        case position_reg is
          when "00" =>
            if unsigned(key_code_i) <= to_unsigned(4, key_code_i'length) then
              hundreds_reg <= key_code_i;
              position_reg <= "01";
            else
              error_reg <= '1';
            end if;

          when "01" =>
            if hundreds_reg = KEY_4 and key_code_i /= KEY_0 then
              error_reg <= '1';
            else
              tens_reg <= key_code_i;
              position_reg <= "10";
            end if;

          when "10" =>
            if hundreds_reg = KEY_4 and key_code_i /= KEY_0 then
              error_reg <= '1';
            else
              units_reg <= key_code_i;
              position_reg <= "11";
            end if;

          when others =>
            -- El número queda retenido hasta que se presione '*'.
            error_reg <= '1';
        end case;
      end if;
    end if;
  end process;
end architecture;
