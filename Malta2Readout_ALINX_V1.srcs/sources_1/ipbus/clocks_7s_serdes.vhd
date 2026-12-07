----------------------------------------------------------------------------------
-- clocks_7s_serdes (simplified, RGMII-friendly)
--
-- Inputs:
--   - clki_125 : free-running 125 MHz (Ethernet domain)
--   - clki_ipb : external IPBus clock (~31 MHz)
--   - eth_locked : PHY/MAC ready
--   - nuke : async hard reset (synchronized inside)
--
-- Outputs:
--   - rsto_125 : reset for 125 MHz domain (held until eth_locked=1)
--   - rsto_ipb : reset for IPBus domain (sync to clki_ipb)
--   - rsto_eth : Ethernet startup reset (sync to 125 MHz)
--   - rsto_fr  : generic fan-out reset
--   - onehz    : 1 Hz heartbeat
--   - locked   : '1' when global reset is deasserted (MMCM removed)
--
-- Note: Former MMCM/BUFG clock generation (ipb/p40/200 MHz) was removed.
--       Any 333 MHz / IDELAYCTRL needs are handled in the Ethernet wrapper/top.
--
-- Original: Dave Newbold (2011) | Cleanup: Fuat Kerem IŞIK (2025)
----------------------------------------------------------------------------------

library ieee;
use ieee.std_logic_1164.all;

library unisim;
use unisim.VComponents.all;

entity clocks_7s_serdes is
	port(
		    -- clocks / status
    	clki_125   : in  std_logic;  -- Ethernet domain 125 MHz
    	clki_ipb   : in  std_logic;  -- IPBus domain clock (31.25 MHz)
    	eth_locked : in  std_logic;  -- link ready
		    -- state / control
    	locked     : out std_logic;  -- '1' when global reset is deasserted
    	nuke       : in  std_logic;  -- async hard reset
		-- resets / utility
		rsto_125   : out std_logic;
		rsto_ipb   : out std_logic;
		rsto_eth   : out std_logic;
		rsto_fr    : out std_logic;
		onehz      : out std_logic
	);

end clocks_7s_serdes;

architecture rtl of clocks_7s_serdes is

	-- clocks
	signal sysclk    : std_logic;  -- = clki_125
	signal clk_ipb_i : std_logic;  -- = clki_ipb
	-- heartbeat / ~1 ms tick from clock_div
	signal d17, d17_d : std_logic;
	-- reset pipeline (~1 ms delay to allow last packet out)
	signal nuke_i, nuke_d, nuke_d2 : std_logic := '0';
	-- synchronous resets
	signal rst, rst_ipb, rst_125, rst_eth : std_logic := '1';
	
begin
	
  -- wiring
  sysclk    <= clki_125;
  clk_ipb_i <= clki_ipb;

    -- heartbeat & ~1 ms base
  clkdiv : entity work.clock_div
    port map(
      clk  => sysclk,
      d17  => d17,
      d28  => onehz
    );
	
  -- global reset generator (125 MHz domain)
  process(sysclk)
  begin
    if rising_edge(sysclk) then
      d17_d <= d17;
      if (d17 = '1' and d17_d = '0') then
        rst     <= nuke_d2;
        nuke_d  <= nuke_i; -- ~1ms time bomb (allows return packet to be sent)
        nuke_d2 <= nuke_d;
      end if;
    end if;
  end process;

  -- system considered "locked" when global reset is low
  locked <= not rst;
  -- (Optional alternative: locked <= (not rst) and eth_locked;)

  -- IPBus-domain reset sync
  process(clk_ipb_i)
  begin
    if rising_edge(clk_ipb_i) then
      rst_ipb <= rst;
      nuke_i  <= nuke;  -- sync async 'nuke' into design
    end if;
  end process;

  rsto_ipb <= rst_ipb;

  -- 125 MHz domain reset: hold until Ethernet link is ready
  process(sysclk)
  begin
    if rising_edge(sysclk) then
      rst_125 <= rst or (not eth_locked);
    end if;
  end process;

  rsto_125 <= rst_125;
	
  -- Ethernet startup reset (125 MHz domain)
  process(sysclk)
  begin
    if rising_edge(sysclk) then
      rst_eth <= rst;
    end if;
  end process;

  rsto_eth <= rst_eth;

  -- generic fan-out reset
  rsto_fr <= rst;
		
end rtl;

