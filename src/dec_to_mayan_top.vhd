library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.dec_to_mayan_pkg.all;

entity dec_to_mayan_top is
  generic (
    G_CLK_HZ          : positive := 27_000_000;
    G_KEYPAD_FRAME_HZ : positive := 250;
    G_DEBOUNCE_FRAMES : positive := 5;
    G_POR_CYCLES      : positive := 65_535
  );
  port (
    clk_27m : in std_logic;

    keypad_rows_n : out std_logic_vector(3 downto 0);
    keypad_cols_n : in  std_logic_vector(3 downto 0);

    lower_bars : out std_logic_vector(2 downto 0);
    lower_dots : out std_logic_vector(3 downto 0);
    lower_zero : out std_logic;

    upper_bars : out std_logic_vector(2 downto 0);
    upper_dots : out std_logic_vector(3 downto 0);
    upper_zero : out std_logic;

    top_400 : out std_logic
  );
end entity;

architecture rtl of dec_to_mayan_top is
  constant C_POR_COUNT_BITS : positive := clog2(G_POR_CYCLES + 1);
  signal por_count : unsigned(C_POR_COUNT_BITS - 1 downto 0) := (others => '0');
  signal por_reset : std_logic;

  signal key_valid : std_logic := '0';
  signal key_code  : key_code_t := KEY_0;

  signal hundreds : std_logic_vector(3 downto 0) := (others => '0');
  signal tens     : std_logic_vector(3 downto 0) := (others => '0');
  signal units_bcd : std_logic_vector(3 downto 0) := (others => '0');
  signal position : std_logic_vector(1 downto 0) := (others => '0');
  signal complete : std_logic := '0';
  signal entry_error : std_logic := '0';

  signal upper_value : unsigned(4 downto 0) := (others => '0');
  signal lower_value : unsigned(4 downto 0) := (others => '0');
  signal is_400      : std_logic := '0';
  signal disks_enable : std_logic := '0';
begin
  process (clk_27m)
  begin
    if rising_edge(clk_27m) then
      if por_count < to_unsigned(G_POR_CYCLES, por_count'length) then
        por_count <= por_count + 1;
      end if;
    end if;
  end process;

  por_reset <= '1' when por_count < to_unsigned(G_POR_CYCLES, por_count'length) else '0';

  keypad_inst : entity work.keypad_4x4
    generic map (
      G_CLK_HZ => G_CLK_HZ,
      G_FRAME_HZ => G_KEYPAD_FRAME_HZ,
      G_DEBOUNCE_FRAMES => G_DEBOUNCE_FRAMES
    )
    port map (
      clk_i => clk_27m,
      rst_i => por_reset,
      row_drive_n_o => keypad_rows_n,
      col_sense_n_i => keypad_cols_n,
      key_valid_o => key_valid,
      key_code_o => key_code
    );

  entry_inst : entity work.decimal_entry
    port map (
      clk_i => clk_27m,
      rst_i => por_reset,
      key_valid_i => key_valid,
      key_code_i => key_code,
      hundreds_o => hundreds,
      tens_o => tens,
      units_o => units_bcd,
      position_o => position,
      complete_o => complete,
      error_pulse_o => entry_error
    );

  converter_inst : entity work.decimal_to_mayan
    port map (
      hundreds_i => hundreds,
      tens_i => tens,
      units_i => units_bcd,
      upper_value_o => upper_value,
      lower_value_o => lower_value,
      is_400_o => is_400
    );

  disks_enable <= complete and not is_400;

  upper_decoder_inst : entity work.mayan_decoder
    port map (
      enable_i => disks_enable,
      value_i => upper_value,
      bars_o => upper_bars,
      dots_o => upper_dots,
      zero_o => upper_zero
    );

  lower_decoder_inst : entity work.mayan_decoder
    port map (
      enable_i => disks_enable,
      value_i => lower_value,
      bars_o => lower_bars,
      dots_o => lower_dots,
      zero_o => lower_zero
    );

  top_400 <= complete and is_400;
end architecture;
