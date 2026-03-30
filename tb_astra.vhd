library ieee;
use ieee.std_logic_1164.all;

entity tb_astra is
end tb_astra;

architecture sim of tb_astra is
    signal clk   : std_logic := '0';
    signal reset : std_logic := '1';
begin
    DUT : entity work.astra port map (clk => clk, reset => reset);
	
	clk <= not clk after 5 ns; -- T = 10 ns

    -- Stimulus process
    process begin
        reset <= '1'; wait for 20 ns; -- reset
        reset <= '0'; -- release reset / start BIST       
		
        wait for 2000 ns; -- time for C- march execution

        assert false report "Simulation completed"
            severity failure;
    end process;
end sim;
