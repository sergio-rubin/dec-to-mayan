library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

use work.dec_to_mayan_pkg.all;

entity keypad_diagnostic_top is
  generic (
    G_CLK_HZ          : positive := 27_000_000;
    G_KEYPAD_FRAME_HZ : positive := 250;
    G_DEBOUNCE_FRAMES : positive := 5;
    G_POR_CYCLES      : positive := 65_535
  );
  port (
    clk_27m       : in  std_logic;
    keypad_rows_n : out std_logic_vector(3 downto 0);
    keypad_cols_n : in  std_logic_vector(3 downto 0);
    lower_bars : out std_logic_vector(2 downto 0);
    lower_dots : out std_logic_vector(3 downto 0);
    lower_zero : out std_logic;
    upper_bars : out std_logic_vector(2 downto 0);
    upper_dots : out std_logic_vector(3 downto 0);
    upper_zero : out std_logic;
    top_400    : out std_logic
  );
end entity;

architecture rtl of keypad_diagnostic_top is
  constant C_POR_BITS : positive := clog2(G_POR_CYCLES + 1);
  signal por_count : unsigned(C_POR_BITS - 1 downto 0) := (others => '0');
  signal por_reset : std_logic;
  signal key_valid : std_logic;
  signal key_code : key_code_t;
  signal position : std_logic_vector(1 downto 0);
  signal red_state : std_logic := '0';
begin
  process (clk_27m)
  begin
    if rising_edge(clk_27m) then
      if por_count < to_unsigned(G_POR_CYCLES, por_count'length) then
        por_count <= por_count + 1;
      end if;
      if por_reset = '1' then
        red_state <= '0';
      elsif key_valid = '1' then
        red_state <= not red_state;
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
      hundreds_o => open,
      tens_o => open,
      units_o => open,
      position_o => position,
      complete_o => open,
      error_pulse_o => open
    );

  lower_bars <= (others => '0');
  lower_dots <= (others => '0');
  lower_zero <= '0';
  upper_bars <= (others => '0');
  upper_dots(2 downto 0) <= (others => '0');

  -- Los tres pines también controlan el RGB integrado, que es activo en bajo.
  -- En reposo quedan a 0 para apagar los drivers externos activos en alto.
  upper_dots(3) <= red_state;
  upper_zero <= position(0);
  top_400 <= position(1);
end architecture;
