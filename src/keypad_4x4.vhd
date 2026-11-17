library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.dec_to_mayan_pkg.all;

entity keypad_4x4 is
  generic (
    G_CLK_HZ          : positive := 27_000_000;
    G_FRAME_HZ        : positive := 250;
    G_DEBOUNCE_FRAMES : positive := 5
  );
  port (
    clk_i          : in  std_logic;
    rst_i          : in  std_logic;
    row_drive_n_o  : out std_logic_vector(3 downto 0);
    col_sense_n_i  : in  std_logic_vector(3 downto 0);
    key_valid_o    : out std_logic;
    key_code_o     : out key_code_t
  );
end entity;

architecture rtl of keypad_4x4 is
  constant C_ROW_TICKS : positive := G_CLK_HZ / (G_FRAME_HZ * 4);
  constant C_ROW_COUNTER_BITS : positive := clog2(C_ROW_TICKS);
  constant C_STABLE_BITS : positive := clog2(G_DEBOUNCE_FRAMES + 1);

  signal row_tick_count : unsigned(C_ROW_COUNTER_BITS - 1 downto 0) := (others => '0');
  signal row_index      : matrix_index_t := "00";

  signal col_meta : std_logic_vector(3 downto 0) := (others => '1');
  signal col_sync : std_logic_vector(3 downto 0) := (others => '1');

  signal frame_has_key  : std_logic := '0';
  signal frame_multiple : std_logic := '0';
  signal frame_code     : key_code_t := KEY_0;

  signal candidate_valid : std_logic := '0';
  signal candidate_code  : key_code_t := KEY_0;
  signal stable_frames   : unsigned(C_STABLE_BITS - 1 downto 0) := (others => '0');
  signal key_held        : std_logic := '0';

  signal key_valid_reg : std_logic := '0';
  signal key_code_reg  : key_code_t := KEY_0;

  function has_one_active_column(columns_n : std_logic_vector(3 downto 0))
    return boolean is
  begin
    return columns_n = "1110" or columns_n = "1101" or
           columns_n = "1011" or columns_n = "0111";
  end function;

  function active_column(columns_n : std_logic_vector(3 downto 0))
    return matrix_index_t is
  begin
    case columns_n is
      when "1110" => return "00";
      when "1101" => return "01";
      when "1011" => return "10";
      when "0111" => return "11";
      when others => return "00";
    end case;
  end function;
begin
  assert G_CLK_HZ >= G_FRAME_HZ * 4
    report "G_CLK_HZ debe ser al menos cuatro veces G_FRAME_HZ"
    severity failure;

  process (rst_i, row_index)
  begin
    if rst_i = '1' then
      row_drive_n_o <= "1111";
    else
      case row_index is
        when "00" => row_drive_n_o <= "1110";
        when "01" => row_drive_n_o <= "1101";
        when "10" => row_drive_n_o <= "1011";
        when "11" => row_drive_n_o <= "0111";
        when others => row_drive_n_o <= "1111";
      end case;
    end if;
  end process;

  key_valid_o <= key_valid_reg;
  key_code_o <= key_code_reg;

  process (clk_i)
    variable selected_column  : matrix_index_t;
    variable sampled_code     : key_code_t;
    variable next_frame_valid : std_logic;
    variable next_multiple    : std_logic;
    variable next_frame_code  : key_code_t;
  begin
    if rising_edge(clk_i) then
      col_meta <= col_sense_n_i;
      col_sync <= col_meta;
      key_valid_reg <= '0';

      if rst_i = '1' then
        row_tick_count <= (others => '0');
        row_index <= "00";
        frame_has_key <= '0';
        frame_multiple <= '0';
        frame_code <= KEY_0;
        candidate_valid <= '0';
        candidate_code <= KEY_0;
        stable_frames <= (others => '0');
        key_held <= '0';
        key_code_reg <= KEY_0;
      elsif row_tick_count = to_unsigned(C_ROW_TICKS - 1, row_tick_count'length) then
        row_tick_count <= (others => '0');

        next_frame_valid := frame_has_key;
        next_multiple := frame_multiple;
        next_frame_code := frame_code;
        selected_column := active_column(col_sync);

        if has_one_active_column(col_sync) then
          sampled_code := matrix_key(row_index, selected_column);
          if next_frame_valid = '0' then
            next_frame_valid := '1';
            next_frame_code := sampled_code;
          else
            next_multiple := '1';
          end if;
        end if;

        if row_index = "11" then
          row_index <= "00";
          frame_has_key <= '0';
          frame_multiple <= '0';
          frame_code <= KEY_0;

          if next_frame_valid = '1' and next_multiple = '0' then
            if candidate_valid = '1' and candidate_code = next_frame_code then
              if stable_frames < to_unsigned(G_DEBOUNCE_FRAMES, stable_frames'length) then
                stable_frames <= stable_frames + 1;
              end if;

              if stable_frames = to_unsigned(G_DEBOUNCE_FRAMES - 1, stable_frames'length) and
                 key_held = '0' then
                key_valid_reg <= '1';
                key_code_reg <= next_frame_code;
                key_held <= '1';
              end if;
            else
              candidate_valid <= '1';
              candidate_code <= next_frame_code;
              stable_frames <= to_unsigned(1, stable_frames'length);

              if G_DEBOUNCE_FRAMES = 1 and key_held = '0' then
                key_valid_reg <= '1';
                key_code_reg <= next_frame_code;
                key_held <= '1';
              end if;
            end if;
          else
            candidate_valid <= '0';
            stable_frames <= (others => '0');
            key_held <= '0';
          end if;
        else
          row_index <= row_index + 1;
          frame_has_key <= next_frame_valid;
          frame_multiple <= next_multiple;
          frame_code <= next_frame_code;
        end if;
      else
        row_tick_count <= row_tick_count + 1;
      end if;
    end if;
  end process;
end architecture;
