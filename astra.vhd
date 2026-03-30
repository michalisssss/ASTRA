library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity astra is port (
        clk   : in std_logic;
        reset : in std_logic
    );
end astra;

architecture structural of astra is
    signal dout, din : std_logic_vector(3 downto 0); -- data input/output
    signal we        : std_logic; 					 -- write enable
    signal addr      : unsigned(2 downto 0); 		 -- 3-bit address
    signal acc_val   : std_logic_vector(3 downto 0); -- accumulator value
    signal add_en, sub_en : std_logic;				 -- addition/substraction enable
begin
    RAM : entity work.ram_8x4 port map (clk, we, addr, din, dout);
    ACC : entity work.accumulator port map (clk, reset, add_en, sub_en, dout, acc_val);
    BIST : entity work.bist_controller port map (clk, reset, dout, din, we, addr, add_en, sub_en, open);
end structural;

