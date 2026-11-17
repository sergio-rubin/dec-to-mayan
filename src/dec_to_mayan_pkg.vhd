library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

package dec_to_mayan_pkg is
  subtype key_code_t is std_logic_vector(3 downto 0);
  subtype matrix_index_t is unsigned(1 downto 0);

  constant KEY_0    : key_code_t := x"0";
  constant KEY_1    : key_code_t := x"1";
  constant KEY_2    : key_code_t := x"2";
  constant KEY_3    : key_code_t := x"3";
  constant KEY_4    : key_code_t := x"4";
  constant KEY_5    : key_code_t := x"5";
  constant KEY_6    : key_code_t := x"6";
  constant KEY_7    : key_code_t := x"7";
  constant KEY_8    : key_code_t := x"8";
  constant KEY_9    : key_code_t := x"9";
  constant KEY_A    : key_code_t := x"A";
  constant KEY_B    : key_code_t := x"B";
  constant KEY_C    : key_code_t := x"C";
  constant KEY_D    : key_code_t := x"D";
  constant KEY_STAR : key_code_t := x"E";
  constant KEY_HASH : key_code_t := x"F";

  function matrix_key(row_index : matrix_index_t; column_index : matrix_index_t)
    return key_code_t;
  function is_decimal_key(code : key_code_t) return boolean;
  function clog2(value : positive) return positive;
end package;

package body dec_to_mayan_pkg is
  function matrix_key(row_index : matrix_index_t; column_index : matrix_index_t)
    return key_code_t is
    variable key_index : std_logic_vector(3 downto 0);
  begin
    key_index := std_logic_vector(row_index & column_index);
    case key_index is
      when x"0" => return KEY_1;
      when x"1" => return KEY_2;
      when x"2" => return KEY_3;
      when x"3" => return KEY_A;
      when x"4" => return KEY_4;
      when x"5" => return KEY_5;
      when x"6" => return KEY_6;
      when x"7" => return KEY_B;
      when x"8" => return KEY_7;
      when x"9" => return KEY_8;
      when x"A" => return KEY_9;
      when x"B" => return KEY_C;
      when x"C" => return KEY_STAR;
      when x"D" => return KEY_0;
      when x"E" => return KEY_HASH;
      when x"F" => return KEY_D;
      when others => return KEY_HASH;
    end case;
  end function;

  function is_decimal_key(code : key_code_t) return boolean is
  begin
    return unsigned(code) <= to_unsigned(9, code'length);
  end function;

  function clog2(value : positive) return positive is
    variable remaining : natural := value - 1;
    variable result    : positive := 1;
  begin
    while remaining > 1 loop
      remaining := remaining / 2;
      result := result + 1;
    end loop;
    return result;
  end function;

end package body;
