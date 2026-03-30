library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

-- 8-word, 4-bit RAM
entity ram_8x4 is port (
        clk   : in  std_logic;						-- clock
        we    : in  std_logic;                      -- write enable
        addr  : in  unsigned(2 downto 0);           -- 3-bit address
        din   : in  std_logic_vector(3 downto 0);   -- data input
        dout  : out std_logic_vector(3 downto 0)    -- data output
    );
end ram_8x4;

architecture rtl of ram_8x4 is
	-- RAM initialization
    type ram_type is array (0 to 7) of std_logic_vector(3 downto 0);
    signal ram : ram_type := (
        0 => "1111",
        1 => "1110",
        2 => "1101",
        3 => "1100",
        4 => "1011",
        5 => "1010",
        6 => "1001",
        7 => "1000"
    );
begin
    -- Synchronous read/write
    process(clk) begin
        if rising_edge(clk) then
            if we = '1' then
                ram(to_integer(addr)) <= din; -- write
            end if;
            dout <= ram(to_integer(addr)); -- read
        end if;
    end process;
end rtl;
