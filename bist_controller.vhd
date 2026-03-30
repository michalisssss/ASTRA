library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

entity bist_controller is port (
        clk, reset : in std_logic;

        ram_dout : in  std_logic_vector(3 downto 0);
        ram_din  : out std_logic_vector(3 downto 0);
        ram_we   : out std_logic;
        ram_addr : out unsigned(2 downto 0);

        acc_add  : out std_logic;
        acc_sub  : out std_logic;

        bist_done : out std_logic
    );
end bist_controller;

architecture rtl of bist_controller is
    type state_type is (M0, M1, M2, M3, M4, M5, DONE); -- march elements
    type phase_type is (READ, WRITE);	 			   -- phase seperation	
    signal state : state_type := M0;	 
    signal phase : phase_type := READ;
    signal addr  : unsigned(2 downto 0) := (others => '0');
begin
    ram_addr <= addr;

    -- state, phase and address control
    process(clk)
    begin
        if rising_edge(clk) then
            if reset = '1' then
                state <= M0;
                phase <= READ;
                addr  <= (others => '0');
            else
                case state is
                    when M0 | M5 => -- Single-read march elements (ascending)
                        if addr = 7 then
                            addr <= (others => '0');
                            state <= state_type'succ(state);
                        else
                            addr <= addr + 1;
                        end if;

                    when M1 | M2 =>  -- Two-phase march elements (ascending)
                        if phase = READ then
                            phase <= WRITE;
                        else
                            phase <= READ;
                            if addr = 7 then
                                addr <= (others => '0');
                                state <= state_type'succ(state);
                            else
                                addr <= addr + 1;
                            end if;
                        end if;

                    when M3 | M4 => -- Two-phase march elements (descending)
                        if phase = READ then
                            phase <= WRITE;
                        else
                            phase <= READ;
                            if addr = 0 then
                                addr <= "111";
                                state <= state_type'succ(state);
                            else
                                addr <= addr - 1;
                            end if;
                        end if;

                    when DONE => null;
                end case;
            end if;
        end if;
    end process;

    -- Output logic
    process(state, phase, ram_dout) begin
		-- default outputs
        ram_we   <= '0';
        acc_add <= '0';
        acc_sub <= '0';
        ram_din <= ram_dout;
        bist_done <= '0';

        case state is
            when M0 => -- M0: ((ra)c)
				acc_sub <= '1'; 

            when M1 | M3 => --M1, M3: (ra, wac)
                if phase = READ then
                    acc_add <= '1'; -- ra
                else
                    ram_we  <= '1'; -- wac
                    ram_din <= not ram_dout;
                end if;

            when M2 | M4 => --M2, M4: (rac, wa)
                if phase = READ then
                    acc_add <= '1'; -- rac
                else
                    ram_we <= '1';  -- wa
                end if;

            when M5 => acc_add <= '1'; -- M5: (ra)

            when DONE => bist_done <= '1';
        end case;
    end process;
end rtl;
