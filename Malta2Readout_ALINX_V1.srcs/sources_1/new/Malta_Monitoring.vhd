----------------------------------------------------------------------------------
-- Company: 
-- Engineer: 
-- 
-- Create Date: 03/02/2018 10:46:51 AM
-- Design Name: 
-- Module Name: Malta_Monitoring - Behavioral
-- Project Name: 
-- Target Devices: 
-- Tool Versions: 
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
use IEEE.NUMERIC_STD.ALL;

library UNISIM;
use UNISIM.VComponents.all;

use work.ipbus.all;
use work.readout_constants.all;

entity Malta_Monitoring is
  Port ( 
-- connections from / to internal
    i_ClkToMalta          : in std_logic;
--    -- delay from  Florian
--    i_ClkLoadDelay        : in std_logic;
--    i_LoadDelay_Cmd       : in std_logic_vector(IPBUS_WIDTH-1 downto 0) := (others => '0');
--    --end delay from Florian
    i_RST_TOMALTA         : in std_logic;
    i_vpulse_toMalta      : in std_logic;
    i_TRIG_TOMALTA        : in std_logic;
    i_SC_toMalta          : in std_logic;
    i_LOAD_toMalta        : in std_logic;
    
-- connections from / to external
    o_CLK_TOMALTA_P       : out std_logic;
    o_CLK_TOMALTA_N       : out std_logic;                
    o_RST_TOMALTA         : out std_logic;
    o_VPULSE_TOMALTA_P    : out std_logic;
    o_VPULSE_TOMALTA_N    : out std_logic;
    o_TRIG_TOMALTA_P      : out std_logic;
    o_TRIG_TOMALTA_N      : out std_logic;
    o_SC_TOMALTA_P        : out std_logic;
    o_SC_TOMALTA_N        : out std_logic;
    o_LOAD_toMalta        : out std_logic
    
  );
end Malta_Monitoring;

architecture Behavioral of Malta_Monitoring is

 --signal m_Pixels_monitor : std_logic_vector(1 downto 0);
 signal m_TMPCLK  : std_logic;
 signal m_TMPLOAD : std_logic;
 -- delay from Florian
 signal m_LdDly_Cmd             : std_logic_vector(IPBUS_WIDTH-1 downto 0) := (others => '0');
 signal m_DelayValue            : natural range 0 to 63 := 0;
 signal m_DelayCounter          : natural range 0 to 63 := 0;
 signal m_busy                  : std_logic := '0';
 signal m_clock_counter         : natural range 0 to 63 := 0;
 --end delay from Florian
begin

--delay from Florian
--m_LdDly_Cmd <= i_LoadDelay_Cmd;
-- end delay from Florian
---------------------------------------------------------------------------------------------------------------------------- 
-- clkOut: ODDR
-- port map (
--    Q  => m_TMPCLK,
--    C  => i_ClkToMalta,
--    CE => '1', 
--    D1 => '1',
--    D2 => '0'
--    --.R(R),   // 1-bit reset
--    --.S(S)    // 1-bit set
-- ); 


-- -- SC CLOCK (SE)
-- SC_CLK_OBUF : OBUF
--   generic map (IOSTANDARD => "LVCMOS18", SLEW => "FAST", DRIVE => 8)
--   port map (O => o_CLK_TOMALTA_P, I => i_ClkToMalta);

-- -- VPULSE (SE)
-- VPULSE_OBUF : OBUF
--   generic map (IOSTANDARD => "LVCMOS18", SLEW => "SLOW", DRIVE => 8)
--   port map (O => o_VPULSE_TOMALTA_P, I => i_vpulse_toMalta);

-- -- TRIGGER (SE) — doküman ve şema SE gösteriyordu
-- TRIG_OBUF : OBUF
--   generic map (IOSTANDARD => "LVCMOS18", SLEW => "SLOW", DRIVE => 8)
--   port map (O => o_TRIG_TOMALTA_P, I => i_TRIG_TOMALTA);

-- -- SC CMD/DATA (SE)
-- SC_CMD_OBUF : OBUF
--   generic map (IOSTANDARD => "LVCMOS18", SLEW => "FAST", DRIVE => 8)
--   port map (O => o_SC_TOMALTA_P, I => i_SC_toMalta);

--   OBUF_reset : OBUF
--   generic map (
--     IOSTANDARD => "LVCMOS18",
--     SLEW       => "SLOW",
--     DRIVE      => 4 )
--   port map (
--     O => o_RST_TOMALTA,
--     I => i_RST_TOMALTA
--   );

--   OBUF_load : OBUF
--   generic map (
--     IOSTANDARD => "LVCMOS18",
--     SLEW       => "SLOW",
--     DRIVE      => 4
--     )
--   port map (
--     O => o_LOAD_toMalta,
--     I => i_LOAD_toMalta
--   );


-- o_CLK_TOMALTA_N   <= '0';
-- o_VPULSE_TOMALTA_N<= '0';
-- o_TRIG_TOMALTA_N  <= '0';
-- o_SC_TOMALTA_N    <= '0';

  OBUFDS_clk : OBUFDS
  -- generic map (
  --   IOSTANDARD => "LVDS", 
  --   SLEW       => "FAST")    
  port map (
    O  => o_CLK_TOMALTA_P,
    OB => o_CLK_TOMALTA_N,
    I  => i_ClkToMalta --m_TMPCLK --i_ClkToMalta
  );  

---------------------------------------------------------------------------------------------------------------------------- 
  OBUF_reset : OBUF
  -- generic map (
  --   IOSTANDARD => "LVCMOS18",
  --   SLEW       => "SLOW",
  --   DRIVE      => 4 )
  port map (
    O => o_RST_TOMALTA,
    I => i_RST_TOMALTA
  );
 
---------------------------------------------------------------------------------------------------------------------------- 
  OBUFDS_VPulse : OBUFDS
  -- generic map (
  --   IOSTANDARD => "LVDS",
  --    SLEW       => "SLOW")
  port map (
    O  => o_VPULSE_TOMALTA_P,
    OB => o_VPULSE_TOMALTA_N,
    I  => i_vpulse_toMalta 
  );
   
-------------------------------------------------------------------------------------------------------------------------- 
  OBUFDS_Trigger : OBUFDS
  -- generic map (
  --   IOSTANDARD => "LVDS",  
  --   SLEW       => "SLOW")
  port map (
    O  => o_TRIG_TOMALTA_P,
    OB => o_TRIG_TOMALTA_N,
    I  => i_TRIG_TOMALTA
  );

--------------------------------------------------------------------------------------------------------------------------   
  OBUFDS_SC_OUT : OBUFDS
  -- generic map (
  --   IOSTANDARD => "LVDS", 
  --   SLEW       => "FAST")    
  port map (
    O  => o_SC_TOMALTA_P,
    OB => o_SC_TOMALTA_N,
    I  => i_SC_toMalta
  );     
  
---------------------------------------------------------------------------------------------------------------------------- 
---------------------------------------------------------------------------------------------------------------------------- 
  OBUF_load : OBUF
  -- generic map (
  --   IOSTANDARD => "LVCMOS18",
  --   SLEW       => "SLOW",
  --   DRIVE      => 4
  --   )
  port map (
    O => o_LOAD_toMalta,
    I => i_LOAD_toMalta
  );








  --m_TMPLOAD <= i_LOAD_toMalta; --and i_ClkToMalta;-- and (not i_ClkToMalta);
  --o_LOAD_toMalta      <= i_LOAD_toMalta; 



---------------------------------------------------------------------------------------------------------------------------- 
--- delay from Florian
--m_DelayValue                  <= to_integer(unsigned(m_LdDly_Cmd));

--process (i_ClkLoadDelay) is begin 
--  if (rising_edge(i_ClkLoadDelay)) then 
--    if i_LOAD_toMalta = '0' and m_busy = '0' then
--      m_DelayCounter                <= 0;
--      m_TMPLOAD                <= '0';
--      m_clock_counter               <= 0;
--    else
--      m_busy         <= '1';
--      if m_DelayCounter < m_DelayValue then
--        m_DelayCounter              <= m_DelayCounter + 1;
--      else
--        if m_clock_counter < 40 then
--          m_TMPLOAD          <= '1';
--          m_clock_counter         <= m_clock_counter + 1;
--        else
--          m_clock_counter         <= 0;
--          m_TMPLOAD          <= '0';
--          m_busy                  <= '0';
--          m_DelayCounter          <= 0;
--        end if;
--      end if;
--    end if;
--  end if; 
--end process;

-- end delay from Florian
end Behavioral;
