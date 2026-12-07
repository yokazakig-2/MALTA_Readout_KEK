----------------------------------------------------------------------------------
-- IPBus Top
-- Updated by Fuat Kerem IŞIK, 2025:
-- - Ethernet interface migrated to RGMII (UltraScale) version of TEMAC wrapper.
-- - Comments & layout simplified for readability
----------------------------------------------------------------------------------

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
library unisim;
use unisim.vcomponents.all;
use work.ipbus.all;

-- ============================================================================
-- Entity
-- ============================================================================
entity ipbus_top is
  generic(
    NSLV: positive
   );
  port( 
    ---------------------------------------------------------------------------
    -- Control / Clocks
    ---------------------------------------------------------------------------
    i_sys_rst       : in  std_logic;  -- global hard reset (async, synced inside)
    i_clk125        : in  std_logic;  -- 125 MHz free-running (MAC/user)
    i_clk333        : in  std_logic;  -- 333 MHz for IDELAYCTRL (ETH wrapper)
    i_ipb_clk       : in  std_logic;  -- IPBus domain clock (~31 MHz, external)

    o_clk1hz        : out std_logic;  -- 1 Hz heartbeat from clock_div
    o_clk_locked    : out std_logic;  -- '1' when global reset deasserted (see clocks)
    o_eth_locked    : out std_logic;  -- in-band link status from ETH wrapper
    ---------------------------------------------------------------------------
    -- IPBus fabric
    ---------------------------------------------------------------------------
    ipb_to_slaves   : out ipb_wbus_array(NSLV-1 downto 0);
    ipb_from_slaves : in  ipb_rbus_array(NSLV-1 downto 0);
    o_ipb_tx_led    : out std_logic;
    o_ipb_rx_led    : out std_logic;
    ---------------------------------------------------------------------------
    -- RGMII pins / PHY control / board LED
    ---------------------------------------------------------------------------
    o_rgmii_txd     : out std_logic_vector(3 downto 0);
    o_rgmii_tx_ctl  : out std_logic;
    o_rgmii_txc     : out std_logic;
    i_rgmii_rxd     : in  std_logic_vector(3 downto 0);
    i_rgmii_rx_ctl  : in  std_logic;
    i_rgmii_rxc     : in  std_logic;
    o_phy_resetn    : out std_logic;
    o_led_control   : out std_logic;

    i_addrSwi       : in std_logic_vector(2 downto 0) -- will be required when using dip switch
  );
  
end ipbus_top;

-- ============================================================================
-- Architecture
-- ============================================================================
architecture rtl of ipbus_top is

  -- IPBus master wires
  signal m_ipb_master_w : ipb_wbus;
  signal m_ipb_master_r : ipb_rbus;
  -- Clocks / resets / status
  signal m_clk125_eth   : std_logic;
  signal m_ipb_clk      : std_logic;
  signal m_clk_locked   : std_logic;  -- from clocks_7s_serdes: not rst
  signal m_rst_125      : std_logic;
  signal m_rst_ipb      : std_logic;
  signal m_rst_eth      : std_logic;
  signal m_link_status  : std_logic;  -- in-band link from ETH wrapper
  signal m_eth_locked   : std_logic;
  -- AXIS between ipbus_ctrl and ETH wrapper
  signal m_pkt_rx       : std_logic;
  signal m_pkt_tx       : std_logic;
  signal m_mac_tx_data  : std_logic_vector(7 downto 0);
  signal m_mac_tx_valid : std_logic;
  signal m_mac_tx_last  : std_logic;
  signal m_mac_tx_error : std_logic;
  signal m_mac_tx_ready : std_logic;
  signal m_mac_rx_data  : std_logic_vector(7 downto 0);
  signal m_mac_rx_valid : std_logic;
  signal m_mac_rx_last  : std_logic;
  signal m_mac_rx_error : std_logic;
  -- Network configuration (single fixed address)
  signal m_mac_addr   : std_logic_vector(47 downto 0) := X"020DDBA11603";
  signal m_ip_addr    : std_logic_vector(31 downto 0) := X"C0A8C80D"; -- 192.168.200.13

begin

-- will be required when using dip switch
 process(i_addrSwi)
  begin
   case i_addrSwi is 
      when "000" =>
        m_mac_addr <= X"020ddba11599";
        m_ip_addr  <= X"c0a8c801"; -- 192.168.200.1
      when "001" =>
        m_mac_addr <= X"020ddba11600";
       m_ip_addr  <= X"c0a8c80a"; -- 192.168.200.10
      when "010" =>
        m_mac_addr <= X"020ddba11601";
       m_ip_addr  <= X"c0a8c80b"; -- 192.168.200.11
      when "011" =>
        m_mac_addr <= X"020ddba11602";
        m_ip_addr  <= X"c0a8c80c"; -- 192.168.200.12
      when "100" =>
        m_mac_addr <= X"020ddba11603";
        m_ip_addr  <= X"c0a8c80d"; -- 192.168.200.13
      when "101" =>
        m_mac_addr <= X"020ddba11604";
        m_ip_addr  <= X"c0a8c80e"; -- 192.168.200.14
      when "110" =>
        m_mac_addr <= X"020ddba11605";
        m_ip_addr  <= X"c0a8c80f"; -- 192.168.200.15
      when "111" =>
        m_mac_addr <= X"020ddba11606";
        m_ip_addr  <= X"c0a8c810"; -- 192.168.200.16
   end case;
 end process;


  ---------------------------------------------------------------------------
  -- Simple wiring
  ---------------------------------------------------------------------------
  m_ipb_clk    <= i_ipb_clk;
  m_clk125_eth <= i_clk125;

  o_clk_locked <= m_clk_locked;   -- '1' when global reset deasserted (clocks block)
  o_eth_locked <= m_link_status;  -- PHY/MAC in-band link status


  ---------------------------------------------------------------------------
  -- Clocking / reset generation
  ---------------------------------------------------------------------------
  clocks : entity work.clocks_7s_serdes
    port map (
      clki_125          => m_clk125_eth,
      clki_ipb          => m_ipb_clk,
      eth_locked        => m_link_status,
      locked            => m_clk_locked,
      nuke              => i_sys_rst,
      rsto_125          => m_rst_125,
      rsto_ipb          => m_rst_ipb,
      rsto_eth          => m_rst_eth,
      rsto_fr           => open,
      onehz             => o_clk1hz
    );


  ---------------------------------------------------------------------------
  -- IPBus control (UDP/IP + master to fabric)
  ---------------------------------------------------------------------------
  control : entity work.ipbus_ctrl
    port map (
      -- clocks / resets
      mac_clk           => m_clk125_eth,
      rst_macclk        => m_rst_125,
      ipb_clk           => m_ipb_clk,
      rst_ipb           => m_rst_ipb,
      -- AXIS RX (MAC -> user)
      mac_rx_data       => m_mac_rx_data,
      mac_rx_valid      => m_mac_rx_valid,
      mac_rx_last       => m_mac_rx_last,
      mac_rx_error      => m_mac_rx_error,
      -- AXIS TX (user -> MAC)
      mac_tx_data       => m_mac_tx_data,
      mac_tx_valid      => m_mac_tx_valid,
      mac_tx_last       => m_mac_tx_last,
      mac_tx_error      => m_mac_tx_error,
      mac_tx_ready      => m_mac_tx_ready,
      -- IPBus fabric master
      ipb_out           => m_ipb_master_w,
      ipb_in            => m_ipb_master_r,
      -- addressing
      mac_addr          => m_mac_addr,
      ip_addr           => m_ip_addr,
      -- LEDs / stats
      pkt_rx            => m_pkt_rx,
      pkt_tx            => m_pkt_tx,
      pkt_rx_led        => o_ipb_rx_led,
      pkt_tx_led        => o_ipb_tx_led,
      -- out-of-band (unused)
      oob_in            => open,
      oob_out           => open
    );


  ---------------------------------------------------------------------------
  -- IPBus fabric (crossbar)
  ---------------------------------------------------------------------------
  fabric : entity work.ipbus_fabric
    generic map (
      NSLV => NSLV
    )
    port map (
      ipb_in             => m_ipb_master_w,
      ipb_out            => m_ipb_master_r,
      ipb_to_slaves      => ipb_to_slaves,
      ipb_from_slaves    => ipb_from_slaves
    );


  ---------------------------------------------------------------------------
  -- Ethernet MAC wrapper (RGMII)
  ---------------------------------------------------------------------------
  eth : entity work.eth_7s_rgmii
    port map (
      -- clocks & reset
      refclk             => i_clk333,        -- 333 MHz for IDELAYCTRL
      clk125             => m_clk125_eth,    -- MAC clock domain
      rsti               => m_rst_eth,       -- async reset (active-high)
      locked             => m_eth_locked,    -- ready = reset left + IDELAYCTRL ok
      -- RGMII pins
      rgmii_txd          => o_rgmii_txd,
      rgmii_tx_ctl       => o_rgmii_tx_ctl,
      rgmii_txc          => o_rgmii_txc,
      rgmii_rxd          => i_rgmii_rxd,
      rgmii_rx_ctl       => i_rgmii_rx_ctl,
      rgmii_rxc          => i_rgmii_rxc,

      -- PHY control
      phy_resetn         => o_phy_resetn,

      -- AXIS TX (user -> MAC)
      tx_data            => m_mac_tx_data,
      tx_valid           => m_mac_tx_valid,
      tx_last            => m_mac_tx_last,
      tx_error           => m_mac_tx_error,  -- mapped to TUSER(0)
      tx_ready           => m_mac_tx_ready,

      -- AXIS RX (MAC -> user)
      rx_data            => m_mac_rx_data,
      rx_valid           => m_mac_rx_valid,
      rx_last            => m_mac_rx_last,
      rx_error           => m_mac_rx_error,

      -- in-band link status (exposed to top)
      inband_link_status => m_link_status
    );

  -- Board LED shows link state
  o_led_control <= m_link_status;
        
end rtl;
