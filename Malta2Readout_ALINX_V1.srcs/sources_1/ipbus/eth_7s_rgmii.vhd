-- ============================================================================
--  Module : eth_7s_rgmii  (UltraScale, RGMII, Shared Logic In Example Design)
--  Brief  : TEMAC RGMII wrapper. IDELAYCTRL @ refclk≈333 MHz, PHY resetn (~10 ms),
--           RX FIFO for CDC. No PCS/PMA, no GTP (RGMII path).
--  Origin : Adapted from IPBus 1000Base-X design (Dave Newbold 2011, Carlos 2017).
--  Updated: by Fuat Kerem IŞIK, 2025 – rewritten for RGMII + UltraScale.
-- ============================================================================

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

library unisim;
use unisim.vcomponents.all;

entity eth_7s_rgmii is
  port(
    -- Clocks
    clk125             : in  std_logic;          -- 125 MHz to MAC (gtx_clk)
    refclk             : in  std_logic;          -- ~333 MHz for IDELAYCTRL
    -- RGMII pins (to external PHY)
    rgmii_txd          : out std_logic_vector(3 downto 0);
    rgmii_tx_ctl       : out std_logic;
    rgmii_txc          : out std_logic;
    rgmii_rxd          : in  std_logic_vector(3 downto 0);
    rgmii_rx_ctl       : in  std_logic;
    rgmii_rxc          : in  std_logic;
    -- Reset & status
    rsti               : in  std_logic;          -- active-high system reset
    locked             : out std_logic;          -- simple "ready" (reset deasserted)
    -- AXI-Stream TX (user -> MAC)
    tx_data            : in  std_logic_vector(7 downto 0);
    tx_valid           : in  std_logic;
    tx_last            : in  std_logic;
    tx_error           : in  std_logic;          -- mapped to TUSER(0)
    tx_ready           : out std_logic;
    -- AXI-Stream RX (MAC -> user)
    rx_data            : out std_logic_vector(7 downto 0);
    rx_valid           : out std_logic;
    rx_last            : out std_logic;
    rx_error           : out std_logic;
    -- In-band status (from TEMAC)
    inband_link_status : out std_logic;
    -- External PHY reset (active-low)
    phy_resetn         : out std_logic
  );
end eth_7s_rgmii;

architecture rtl of eth_7s_rgmii is

  -----------------------------------------------------------------------------
  -- TEMAC (Tri-Mode Ethernet MAC) component (RGMII mode)
  -----------------------------------------------------------------------------
  component tri_mode_ethernet_mac_0 is
    port(
      -- clocks & resets
      gtx_clk                 : in  std_logic;
      glbl_rstn               : in  std_logic;
      rx_axi_rstn             : in  std_logic;
      tx_axi_rstn             : in  std_logic;
      -- RX side
      rx_statistics_vector    : out std_logic_vector(27 downto 0);
      rx_statistics_valid     : out std_logic;
      rx_mac_aclk             : out std_logic;
      rx_reset                : out std_logic;
      rx_axis_mac_tdata       : out std_logic_vector(7 downto 0);
      rx_axis_mac_tvalid      : out std_logic;
      rx_axis_mac_tlast       : out std_logic;
      rx_axis_mac_tuser       : out std_logic;
      -- TX side
      tx_ifg_delay            : in  std_logic_vector(7 downto 0);
      tx_statistics_vector    : out std_logic_vector(31 downto 0);
      tx_statistics_valid     : out std_logic;
      tx_mac_aclk             : out std_logic;
      tx_reset                : out std_logic;
      tx_axis_mac_tdata       : in  std_logic_vector(7 downto 0);
      tx_axis_mac_tvalid      : in  std_logic;
      tx_axis_mac_tlast       : in  std_logic;
      tx_axis_mac_tuser       : in  std_logic_vector(0 downto 0);
      tx_axis_mac_tready      : out std_logic;
      -- Flow control
      pause_req               : in  std_logic;
      pause_val               : in  std_logic_vector(15 downto 0);
      -- Speed flags
      speedis100              : out std_logic;
      speedis10100            : out std_logic;
      -- RGMII pins
      rgmii_txd               : out std_logic_vector(3 downto 0);
      rgmii_tx_ctl            : out std_logic;
      rgmii_txc               : out std_logic;
      rgmii_rxd               : in  std_logic_vector(3 downto 0);
      rgmii_rx_ctl            : in  std_logic;
      rgmii_rxc               : in  std_logic;
      -- In-band status
      inband_link_status      : out std_logic;
      inband_clock_speed      : out std_logic_vector(1 downto 0);
      inband_duplex_status    : out std_logic;
      -- Configuration
      rx_configuration_vector : in  std_logic_vector(79 downto 0);
      tx_configuration_vector : in  std_logic_vector(79 downto 0)
    );
  end component;

  -----------------------------------------------------------------------------
  -- Simple AXIS RX FIFO for CDC (MAC RX -> user clk125)
  -----------------------------------------------------------------------------
  component fifo_generator_rx
    port(
      m_aclk        : in  std_logic;
      s_aclk        : in  std_logic;
      s_aresetn     : in  std_logic;
      s_axis_tvalid : in  std_logic;
      s_axis_tready : out std_logic;
      s_axis_tdata  : in  std_logic_vector(7 downto 0);
      s_axis_tlast  : in  std_logic;
      s_axis_tuser  : in  std_logic_vector(0 downto 0);
      m_axis_tvalid : out std_logic;
      m_axis_tready : in  std_logic;
      m_axis_tdata  : out std_logic_vector(7 downto 0);
      m_axis_tlast  : out std_logic;
      m_axis_tuser  : out std_logic_vector(0 downto 0)
    );
  end component;

  -----------------------------------------------------------------------------
  -- IDELAYCTRL (UltraScale) @ ~333 MHz
  -----------------------------------------------------------------------------
  signal m_clk_333MHz      : std_logic;
  signal idelay_reset_fast : std_logic := '1';
  signal reset_counter     : unsigned(7 downto 0) := (others => '0');
  constant RESET_CYCLES    : integer := 70;           -- ~0.2 µs @333 MHz

  -----------------------------------------------------------------------------
  -- Reset sync / PHY reset timer
  -----------------------------------------------------------------------------
  signal r1, r2            : std_logic := '1';        -- 2-stage sync for 'rsti'
  signal rstn              : std_logic;               -- active-low global for TEMAC

  constant PHY_RST_CYCLES  : natural := 1_250_000;    -- ~10 ms @125 MHz
  signal phy_cnt           : unsigned(20 downto 0) := (others => '0');
  signal phy_released      : std_logic := '0';

  -----------------------------------------------------------------------------
  -- RX AXIS wiring / FIFO IO
  -----------------------------------------------------------------------------
  signal rx_clk_e     : std_logic;
  signal rx_rst_e     : std_logic;
  signal rx_rst_en    : std_logic;
  signal rx_data_e    : std_logic_vector(7 downto 0);
  signal rx_valid_e   : std_logic;
  signal rx_last_e    : std_logic;
  signal rx_user_e    : std_logic;
  signal rx_user_ef   : std_logic_vector(0 downto 0);
  signal rx_user_f    : std_logic_vector(0 downto 0);
  signal rx_last_int  : std_logic;
  signal rx_last_i    : std_logic;
  signal rx_valid_int : std_logic;


  -- Minimal TEMAC config:
  -- RX: enable + jumbo + promiscuous; FCS stripped; no VLAN/flow
  -- TX: enable + jumbo; full-duplex; no flow control
  constant CFG_MIN_RX : std_logic_vector(79 downto 0) := X"0000_0000_0000_0000_0812";
  constant CFG_MIN_TX : std_logic_vector(79 downto 0) := X"0000_0000_0000_0000_0012";

begin

  -----------------------------------------------------------------------------
  -- IDELAYCTRL reference and short reset stretch
  -----------------------------------------------------------------------------
  m_clk_333MHz <= refclk;

  process(m_clk_333MHz)
  begin
    if rising_edge(m_clk_333MHz) then
      if reset_counter < RESET_CYCLES then
        reset_counter     <= reset_counter + 1;
        idelay_reset_fast <= '1';
      else
        idelay_reset_fast <= '0';
      end if;
    end if;
  end process;

  temac_idelayctrl_i : IDELAYCTRL
    generic map (
      SIM_DEVICE => "ULTRASCALE"
    )
    port map (
      RDY    => open,
      REFCLK => m_clk_333MHz,
      RST    => idelay_reset_fast
    );

  -----------------------------------------------------------------------------
  -- Reset synchronizer (clk125 domain)
  -----------------------------------------------------------------------------
  process(clk125, rsti)
  begin
    if rsti = '1' then
      r1 <= '1';
      r2 <= '1';
    elsif rising_edge(clk125) then
      r1 <= '0';
      r2 <= r1;
    end if;
  end process;

  rstn   <= not r2;   -- TEMAC active-low global reset
  locked <= not r2;   -- wrapper "ready": reset deasserted

  -----------------------------------------------------------------------------
  -- External PHY reset (~10 ms after global reset)
  -----------------------------------------------------------------------------
  process(clk125)
  begin
    if rising_edge(clk125) then
      if r2 = '1' then
        phy_cnt      <= (others => '0');
        phy_released <= '0';
      else
        if to_integer(phy_cnt) < PHY_RST_CYCLES then
          phy_cnt      <= phy_cnt + 1;
          phy_released <= '0';
        else
          phy_released <= '1';
        end if;
      end if;
    end if;
  end process;

  phy_resetn <= phy_released;


  -----------------------------------------------------------------------------
  -- TEMAC (RGMII)
  -----------------------------------------------------------------------------
  mac: tri_mode_ethernet_mac_0
    port map(
      -- clocks / resets
      gtx_clk                 => clk125,
      glbl_rstn               => rstn,
      rx_axi_rstn             => '1',
      tx_axi_rstn             => '1',
      -- RX (MAC -> FIFO)
      rx_statistics_vector    => open,
      rx_statistics_valid     => open,
      rx_mac_aclk             => rx_clk_e,
      rx_reset                => rx_rst_e,
      rx_axis_mac_tdata       => rx_data_e,
      rx_axis_mac_tvalid      => rx_valid_e,
      rx_axis_mac_tlast       => rx_last_e,
      rx_axis_mac_tuser       => rx_user_e,
      -- TX (user -> MAC)
      tx_ifg_delay            => x"00",
      tx_statistics_vector    => open,
      tx_statistics_valid     => open,
      tx_mac_aclk             => open,      
      tx_reset                => open,      
      tx_axis_mac_tdata       => tx_data,   
      tx_axis_mac_tvalid      => tx_valid,  
      tx_axis_mac_tlast       => tx_last,   
      tx_axis_mac_tuser(0)    => tx_error,  
      tx_axis_mac_tready      => tx_ready,  
      -- Flow control (disabled)
      pause_req               => '0',
      pause_val               => x"0000",
      -- RGMII pins
      rgmii_txd               => rgmii_txd,
      rgmii_tx_ctl            => rgmii_tx_ctl,
      rgmii_txc               => rgmii_txc,
      rgmii_rxd               => rgmii_rxd,
      rgmii_rx_ctl            => rgmii_rx_ctl,
      rgmii_rxc               => rgmii_rxc,
      -- In-band status
      inband_link_status      => inband_link_status,
      inband_clock_speed      => open,
      inband_duplex_status    => open,
      -- Minimal config
      rx_configuration_vector => CFG_MIN_RX,
      tx_configuration_vector => CFG_MIN_TX,
      -- Speed flags (unused)
      speedis100              => open,
      speedis10100            => open
    );

  -----------------------------------------------------------------------------
  -- RX AXIS width adapt + CDC FIFO (MAC RX clock -> user clk125)
  -----------------------------------------------------------------------------
  rx_user_ef(0) <= rx_user_e;
  rx_error <= rx_user_f(0);
  rx_rst_en <= not rx_rst_e;

  -- RX FIFO (MAC -> user @ clk125)
  fifo_generator_rx_inst: fifo_generator_rx
    port map(
      m_aclk        => clk125,       -- user side clk
      s_aclk        => rx_clk_e,     -- MAC RX clock
      s_aresetn     => rx_rst_en,

      s_axis_tvalid => rx_valid_e,
      s_axis_tready => open,
      s_axis_tdata  => rx_data_e,
      s_axis_tlast  => rx_last_e,
      s_axis_tuser  => rx_user_ef,

      m_axis_tvalid => rx_valid_int,
      m_axis_tready => '1',
      m_axis_tdata  => rx_data,
      m_axis_tlast  => rx_last_int,
      m_axis_tuser  => rx_user_f
    );

  -- simple end-of-frame qualify
  rx_last_i <= rx_last_int and rx_valid_int;
  rx_last <= rx_last_i;
  rx_valid <= rx_valid_int;
  
end rtl;
