----------------------------------------------------------------------------------
-- Company: 	IFIC - UV
-- Engineer: 	Fernando Carrio
-- Contact:		fernando.carrio@cern.ch
-- Create Date:    16:59:34 11/24/2017 
-- Design Name: 
-- Module Name:    IDELAY_CFG - Behavioral 
-- Project Name: 
-- Target Devices: 
-- Tool versions: 
-- Description: 
--
-- Dependencies: 
--
-- Revision: 
-- Revision 0.01 - File Created
-- Additional Comments: 
--
----------------------------------------------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.numeric_std.ALL;
library UNISIM;
use UNISIM.VCOMPONENTS.all;



--Kerem 10/03/2025 idelaye2 -> idelaye3 5 bits to 9 bits

entity IDELAY_CFG is
    generic (
      k_delay 			: std_logic_vector(8 downto 0):= "000100000"); 
			--k_delay 			: std_logic_vector(4 downto 0):= "00010");
	 port (
			i_clk320		: in std_logic;     
			i_reset			: in std_logic;
			i_enable		: in std_logic;
			i_data			: in std_logic;
      i_count			: in std_logic_vector(8 downto 0);
			--i_count			: in std_logic_vector(4 downto 0);
			o_data_dly		: out std_logic;
      o_countRBK		: out std_logic_vector(8 downto 0));
			--o_countRBK		: out std_logic_vector(4 downto 0));
end IDELAY_CFG;

architecture behavioral of IDELAY_CFG  is

signal m_count		: std_logic_vector(8 downto 0):=k_delay;
signal m_count_d	: std_logic_vector(8 downto 0):=k_delay;
--signal m_count		: std_logic_vector(4 downto 0):=k_delay;
--signal m_count_d	: std_logic_vector(4 downto 0):=k_delay;
signal m_enable	    : std_logic := '0';
signal m_enable_f	: std_logic := '0';
signal m_enable_d	: std_logic := '0';
signal pipe         : std_logic_vector(5 downto 0) := (others => '0'); -- 6-stage token
signal s_load       : std_logic := '0';                                -- IDELAY LOAD puls

attribute ASYNC_REG : string;
attribute ASYNC_REG of m_enable, m_enable_f: signal is "TRUE";

begin

    --m_enable <= i_enable;
process(i_clk320)
begin
    if rising_edge(i_clk320) then
        m_enable <= i_enable;
        m_enable_f <= m_enable;
    end if;
end process;


process(i_clk320)
begin
	if rising_edge(i_clk320) then
		if i_reset ='1' then
			m_count 		<= k_delay;
			m_enable_d 	<= '0';
		else
			m_enable_d <= m_enable_f;
			if m_enable_d = '0' and m_enable_f = '1' then
				m_count 	<= i_count;
			else
				m_count 	<= m_count;
			end if;
		end if;
	end if;
end process;


-- process(i_clk320)
-- begin
--   if rising_edge(i_clk320) then
--     s_load <= '0';  -- default

--     if i_reset = '1' then
--       m_count    <= k_delay;
--       m_enable_d <= '0';
--       pipe       <= (others => '0');

--     else
--       -- i_enable senkronizasyonu (sende zaten vardı)
--       m_enable_d <= m_enable_f;

--       -- sadece PIPE boşken yeni istek al: i_enable 0->1
--       if pipe = "000000" then
--         if (m_enable_d = '0' and m_enable_f = '1') then
--           m_count <= i_count;    -- t0: CNTVALUEIN bus'a hedef tap
--           pipe(0) <= '1';        -- token başlat
--         else
--           pipe(0) <= '0';
--         end if;
--       else
--         pipe(0) <= '0';
--       end if;

--       -- token’ı senin m_tmpBits tarzında kaydır
--       pipe(1) <= pipe(0);  -- t1: LOAD
--       pipe(2) <= pipe(1);  -- t2
--       pipe(3) <= pipe(2);  -- t3
--       pipe(4) <= pipe(3);  -- t4
--       pipe(5) <= pipe(4);  -- t5

--       -- tam 1 clock LOAD
--       if pipe(1) = '1' then
--         s_load <= '1';
--       end if;
--     end if;
--   end if;
-- end process;

IDELAYE3_inst : IDELAYE3
generic map (
    CASCADE          => "NONE",      -- Cascade setting (MASTER, NONE, SLAVE_END, SLAVE_MIDDLE)
    DELAY_FORMAT     => "COUNT",     -- Units of the DELAY_VALUE (COUNT, TIME)
    DELAY_SRC        => "IDATAIN",   -- Delay input source (DATAIN, IDATAIN)
    DELAY_TYPE       => "VAR_LOAD",  -- Type of delay (FIXED, VARIABLE, VAR_LOAD)
    DELAY_VALUE      => 0,           -- Initial delay value
    IS_CLK_INVERTED  => '0',         -- Optional clock inversion
    IS_RST_INVERTED  => '0',         -- Optional reset inversion
    REFCLK_FREQUENCY => 320.0,       -- Reference clock frequency in MHz (200.0-800.0)
    SIM_DEVICE       => "ULTRASCALE",-- Target device type (ULTRASCALE, ULTRASCALE_PLUS, etc.)
    UPDATE_MODE      => "ASYNC"      -- Determines when updates take effect (ASYNC, MANUAL, SYNC)
)
port map (
    CASC_RETURN => '0',           -- 1-bit input: Cascade delay return (not used)
    CASC_IN     => '0',           -- 1-bit input: Cascade delay input (not used)
    CASC_OUT    => open,          -- 1-bit output: Cascade delay output (not used)
    CNTVALUEOUT => o_countRBK,    -- 9-bit output: Delay counter value
    DATAOUT     => o_data_dly,    -- 1-bit output: Delayed data
    CE          => '0',           -- 1-bit input: Active-High enable for increment/decrement
    CLK         => i_clk320,      -- 1-bit input: Clock signal
    CNTVALUEIN  => m_count,       -- 9-bit input: Counter value input
    DATAIN      => '0',           -- 1-bit input: Data from logic (not used)
    EN_VTC      => '0',           -- 1-bit input: Keep delay constant over voltage/temperature
    IDATAIN     => i_data,        -- 1-bit input: Data input from IOBUF
    INC         => '0',           -- 1-bit input: Increment/Decrement tap delay
    LOAD        => '1',           -- 1-bit input: Load the DELAY_VALUE
    RST         => '0'            -- 1-bit input: Asynchronous Reset
);

end  behavioral;