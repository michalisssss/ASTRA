library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity accumulator is
    port (
        clk     : in  std_logic;                     -- system clock
        reset   : in  std_logic;                     -- synchronous reset
        add_en  : in  std_logic;                     -- addition enable (ra, rac)
        sub_en  : in  std_logic;                     -- complemented read enable ((ra)c)
        din     : in  std_logic_vector(3 downto 0);  -- data input from memory
        acc_out : out std_logic_vector(3 downto 0)   -- accumulator output
    );
end accumulator;

architecture rtl of accumulator is
    signal acc : unsigned(3 downto 0);  -- accumulator register
    constant ALL_ONES : unsigned(3 downto 0) := "1111"; -- 2^n - 1
begin
    process(clk)
        variable temp : unsigned(4 downto 0); -- extended sum -> carry
    begin
        if rising_edge(clk) then           
            if reset = '1' then acc <= (others => '0'); -- accumulator reset before starting BIST
            
			-- One’s-complement addition for normal reads (ra, rac)
			elsif add_en = '1' then             			
                temp := ('0' & acc) + ('0' & unsigned(din));
				if temp(4) = '1' then
					acc <= temp(3 downto 0) + 1; -- end-around carry addition 
				else
					acc <= temp(3 downto 0);
				end if; 
            
			-- One’s-complement addition with complemented data ((ra)c)
			elsif sub_en = '1' then							
                temp := ('0' & acc) + ('0' & (ALL_ONES - unsigned(din)));
				if temp(4) = '1' then
					acc <= temp(3 downto 0) + 1; -- end-around carry addition
				else
					acc <= temp(3 downto 0);
				end if;
            end if;
        end if;
    end process;
    acc_out <= std_logic_vector(acc);
end rtl;
