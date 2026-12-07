--------------------------------------------------------------------------------
-- File       : tri_mode_ethernet_mac_0_rgmii_v2_0_if.vhd
-- Author     : Xilinx Inc.
-- -----------------------------------------------------------------------------
-- (c) Copyright 2013 Xilinx, Inc. All rights reserved.
--
-- This file contains confidential and proprietary information
-- of Xilinx, Inc. and is protected under U.S. and
-- international copyright and other intellectual property
-- laws.
--
-- DISCLAIMER
-- This disclaimer is not a license and does not grant any
-- rights to the materials distributed herewith. Except as
-- otherwise provided in a valid license issued to you by
-- Xilinx, and to the maximum extent permitted by applicable
-- law: (1) THESE MATERIALS ARE MADE AVAILABLE "AS IS" AND
-- WITH ALL FAULTS, AND XILINX HEREBY DISCLAIMS ALL WARRANTIES
-- AND CONDITIONS, EXPRESS, IMPLIED, OR STATUTORY, INCLUDING
-- BUT NOT LIMITED TO WARRANTIES OF MERCHANTABILITY, NON-
-- INFRINGEMENT, OR FITNESS FOR ANY PARTICULAR PURPOSE; and
-- (2) Xilinx shall not be liable (whether in contract or tort,
-- including negligence, or under any other theory of
-- liability) for any loss or damage of any kind or nature
-- related to, arising under or in connection with these
-- materials, including for any direct, or any indirect,
-- special, incidental, or consequential loss or damage
-- (including loss of data, profits, goodwill, or any type of
-- loss or damage suffered as a result of any action brought
-- by a third party) even if such damage or loss was
-- reasonably foreseeable or Xilinx had been advised of the
-- possibility of the same.
--
-- CRITICAL APPLICATIONS
-- Xilinx products are not designed or intended to be fail-
-- safe, or for use in any application requiring fail-safe
-- performance, such as life-support or safety devices or
-- systems, Class III medical devices, nuclear facilities,
-- applications related to the deployment of airbags, or any
-- other applications that could lead to death, personal
-- injury, or severe property or environmental damage
-- (individually and collectively, "Critical
-- Applications"). Customer assumes the sole risk and
-- liability of any use of Xilinx products in Critical
-- Applications, subject only to applicable laws and
-- regulations governing limitations on product liability.
--
-- THIS COPYRIGHT NOTICE AND DISCLAIMER MUST BE RETAINED AS
-- PART OF THIS FILE AT ALL TIMES.
-- -----------------------------------------------------------------------------
-- Description:  This module creates a version 2.0 Reduced Gigabit Media
--               Independent Interface (RGMII v2.0) by instantiating
--               Input/Output buffers and Input/Output double data rate
--               (DDR) flip-flops as required.
--
--               This interface is used to connect the Ethernet MAC to
--               an external Ethernet PHY.
--               This module routes the rgmii_rxc from the phy chip
--               (via a bufg) onto the rx_clk line.
--------------------------------------------------------------------------------

library unisim;
use unisim.vcomponents.all;

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

--------------------------------------------------------------------------------
-- The entity declaration for the PHY IF design.
--------------------------------------------------------------------------------
entity tri_mode_ethernet_mac_0_rgmii_v2_0_if is
    port(
      -- Synchronous resets
      tx_reset                      : in  std_logic;
      rx_reset                      : in  std_logic;
      -- The following ports are the RGMII physical interface: these will be at
      -- pins on the FPGA
      rgmii_txd                     : out std_logic_vector(3 downto 0);
      rgmii_tx_ctl                  : out std_logic;
      rgmii_txc                     : out std_logic;
      rgmii_rxd                     : in  std_logic_vector(3 downto 0);
      rgmii_rx_ctl                  : in  std_logic;
      rgmii_rxc                     : in  std_logic;
      -- The following signals are in the RGMII in-band status signals
      link_status                   : out std_logic;
      clock_speed                   : out std_logic_vector(1 downto 0);
      duplex_status                 : out std_logic;
      -- The following ports are the internal GMII connections from IOB logic
      -- to the TEMAC core
      txd_from_mac                  : in  std_logic_vector(7 downto 0);
      tx_en_from_mac                : in  std_logic;
      tx_er_from_mac                : in  std_logic;
      tx_clk                        : in  std_logic;
      rxd_to_mac                    : out std_logic_vector(7 downto 0);
      rx_dv_to_mac                  : out std_logic;
      rx_er_to_mac                  : out std_logic;

      -- Receiver clock for the MAC and Client Logic
      rx_clk                        : out std_logic
      );

end tri_mode_ethernet_mac_0_rgmii_v2_0_if;


architecture PHY_IF of tri_mode_ethernet_mac_0_rgmii_v2_0_if is


  ------------------------------------------------------------------------------
  -- internal signals
  ------------------------------------------------------------------------------

  signal rgmii_txd_obuf                 : std_logic_vector(3 downto 0);
  signal rgmii_tx_ctl_obuf              : std_logic;
  signal rgmii_txc_obuf                 : std_logic;
  signal rgmii_rxd_ibuf                 : std_logic_vector(3 downto 0);
  signal rgmii_rx_ctl_ibuf              : std_logic;
  signal rgmii_rxc_ibuf                 : std_logic;
  signal gmii_txd_falling               : std_logic_vector(3 downto 0);     -- gmii_txd signal registered on the falling edge of tx_clk.
  signal delay_rgmii_tx_clk_casc_out    : std_logic;
  signal delay_rgmii_tx_clk_casc_return : std_logic;
  signal rgmii_txc_odelay               : std_logic;                        -- RGMII receiver clock ODDR output.
  signal rgmii_tx_ctl_odelay            : std_logic;                        -- RGMII control signal ODDR output.
  signal rgmii_txd_odelay               : std_logic_vector(3 downto 0);     -- RGMII data ODDR output.
  signal rgmii_tx_ctl_int               : std_logic;                        -- Internal RGMII transmit control signal.
  signal rgmii_rxd_delay                : std_logic_vector(3 downto 0);
  signal rgmii_rx_ctl_delay             : std_logic;
  signal rx_clk_int                     : std_logic;
  signal rx_clk_iddr                    : std_logic;
  signal rx_clk_iddr_n                  : std_logic;
  signal rgmii_rx_ctl_reg               : std_logic;                        -- Internal RGMII receiver control signal.
  signal gmii_rx_dv_reg                 : std_logic;                        -- gmii_rx_dv registered in IOBs.
  signal gmii_rx_er_reg                 : std_logic;                        -- gmii_rx_er registered in IOBs.
  signal gmii_rxd_reg                   : std_logic_vector(7 downto 0);     -- gmii_rxd registered in IOBs.
  signal inband_ce                      : std_logic;                        -- RGMII inband status registers clock enable

  -- Synthesis attributes for the BUFG on RX Clock path to prevent them from being optimized by the tools
  attribute DONT_TOUCH : string;
  attribute DONT_TOUCH of bufg_rgmii_rx_clk       : label is "TRUE";
  attribute DONT_TOUCH of bufg_rgmii_rx_clk_iddr  : label is "TRUE";

begin


   ------------------------------------------------------------------------------
   -- Input/Output Buffers
   ------------------------------------------------------------------------------

   -- RGMII
   ----------

   rgmii_txc_obuf_i : OBUF
   port map (
      I              => rgmii_txc_obuf,
      O              => rgmii_txc
   );

   rgmii_tx_ctl_obuf_i : OBUF
   port map (
      I              => rgmii_tx_ctl_obuf,
      O              => rgmii_tx_ctl
   );

   obuf_data: for LOOPA in 3 downto 0 generate
       rgmii_txd_obuf_i : OBUF
       port map (
          I              => rgmii_txd_obuf(LOOPA),
          O              => rgmii_txd(LOOPA)
       );
   end generate;

   rgmii_rxc_ibuf_i : IBUF
   port map (
      I              => rgmii_rxc,
      O              => rgmii_rxc_ibuf
   );

   rgmii_rx_ctl_ibuf_i : IBUF
   port map (
      I              => rgmii_rx_ctl,
      O              => rgmii_rx_ctl_ibuf
   );

   ibuf_data: for LOOPI in 3 downto 0 generate
       rgmii_rxd_ibuf_i : IBUF
       port map (
          I              => rgmii_rxd(LOOPI),
          O              => rgmii_rxd_ibuf(LOOPI)
       );
   end generate;

   -----------------------------------------------------------------------------
   -- Route internal signals to output ports :
   -----------------------------------------------------------------------------

   rxd_to_mac      <= gmii_rxd_reg;
   rx_dv_to_mac    <= gmii_rx_dv_reg;
   rx_er_to_mac    <= gmii_rx_er_reg;


   -- Delay the transmitter clock relative to the data.
   -- For 1 gig operation this delay is set to produce a 90 degree phase
   -- shifted clock w.r.t. gtx_clk_bufg so that the clock edges are
   -- centralised within the rgmii_txd[3:0] valid window.

   -- Instantiate the Output DDR primitive
   rgmii_txc_ddr : ODDRE1
   generic map (
       
       SRVAL         => '0'
   )
    port map (
       Q             => rgmii_txc_odelay,
       C             => tx_clk,
       D1            => '1',
       D2            => '0',
       SR            => tx_reset
    );


   -- Instantiate the Output Delay primitive (delay output by 2 ns).  In order to
   -- achieve 2ns, an ODELAY is cascaded with an IDELAY from the bitslice
   -- immediately below it.
   delay_rgmii_tx_clk : ODELAYE3
   generic map (
      DELAY_VALUE      => 1000,
      
      DELAY_TYPE       => "FIXED",
      CASCADE          => "MASTER",
      REFCLK_FREQUENCY => 333.333,
      SIM_DEVICE       => "ULTRASCALE"
      
   )
   port map (
      ODATAIN          => rgmii_txc_odelay,
      DATAOUT          => rgmii_txc_obuf,
      CLK              => '0',
      CE               => '0',
      INC              => '0',
      CNTVALUEIN       => "000000000",
      CNTVALUEOUT      => open,
      LOAD             => '0',
      RST              => '0',
      CASC_IN          => '0',
      CASC_RETURN      => delay_rgmii_tx_clk_casc_return,
      CASC_OUT         => delay_rgmii_tx_clk_casc_out,
      EN_VTC           => '1'
   );

 delay_rgmii_tx_clk_casc: IDELAYE3
   generic map (
      DELAY_VALUE      => 0,
      DELAY_TYPE       => "FIXED",
      CASCADE          => "SLAVE_END",
      REFCLK_FREQUENCY => 333.333,
      SIM_DEVICE    => "ULTRASCALE"
      
   )
   port map (
      IDATAIN          => '0',
      DATAOUT          => delay_rgmii_tx_clk_casc_return,
      DATAIN           => '0',
      CLK              => '0',
      CE               => '0',
      INC              => '0',
      CNTVALUEIN       => "000000000",
      CNTVALUEOUT      => open,
      LOAD             => '0',
      RST              => '0',
      CASC_IN          => delay_rgmii_tx_clk_casc_out,
      CASC_RETURN      => '0',
      CASC_OUT         => open,
      EN_VTC           => '1'
   );


   -----------------------------------------------------------------------------
   -- RGMII Transmitter Logic :
   -- drive TX signals through IOBs onto RGMII interface
   -----------------------------------------------------------------------------

   -- Encode rgmii ctl signal
   rgmii_tx_ctl_int <= tx_en_from_mac xor tx_er_from_mac;


   -- Instantiate Double Data Rate Output components.  Then
   -- put data and control signals through ODELAY components to
   -- provide similiar net delays to those seen on the clk signal.

   gmii_txd_falling     <= txd_from_mac(7 downto 4);

   txdata_out_bus: for I in 3 downto 0 generate
   -- DDR_CLK_EDGE attribute specifies expected input data alignment to ODDR.
   begin
      rgmii_txd_out : ODDRE1
      generic map (
       
         SRVAL          => '0'
      )
      port map (
         Q              => rgmii_txd_odelay(I),
         C              => tx_clk,
         D1             => txd_from_mac(I),
         D2             => gmii_txd_falling(I),
         SR             => tx_reset
      );


      delay_rgmii_txd : ODELAYE3
      generic map (
         DELAY_VALUE      => 0,
         DELAY_TYPE       => "FIXED",
         REFCLK_FREQUENCY => 333.333,
         SIM_DEVICE       => "ULTRASCALE"
      
      )
      port map (
         ODATAIN        => rgmii_txd_odelay(I),
         DATAOUT        => rgmii_txd_obuf(I),
         CLK            => '0',
         CE             => '0',
         INC            => '0',
         CNTVALUEIN     => "000000000",
         CNTVALUEOUT    => open,
         LOAD           => '0',
         RST            => '0',
         CASC_IN        => '0',
         CASC_RETURN    => '0',
         CASC_OUT       => open,
         EN_VTC         => '1'

      );
   
   end generate;


   rgmii_tx_ctl_out : ODDRE1
   generic map (
       
      SRVAL             => '0'
   )
   port map (
      Q                 => rgmii_tx_ctl_odelay,
      C                 => tx_clk,
      D1                => tx_en_from_mac,
      D2                => rgmii_tx_ctl_int,
      SR                => tx_reset
   );


   delay_rgmii_tx_ctl : ODELAYE3
   generic map (
      DELAY_VALUE       => 0,
      DELAY_TYPE        => "FIXED",
      REFCLK_FREQUENCY  => 333.333,
      SIM_DEVICE        => "ULTRASCALE"
      
   )
   port map (
      ODATAIN           => rgmii_tx_ctl_odelay,
      DATAOUT           => rgmii_tx_ctl_obuf,
      CLK               => '0',
      CE                => '0',
      INC               => '0',
      CNTVALUEIN        => "000000000",
      CNTVALUEOUT       => open,
      LOAD              => '0',
      RST               => '0',
      CASC_IN           => '0',
      CASC_RETURN       => '0',
      CASC_OUT          => open,
      EN_VTC            => '1'
   );



   -----------------------------------------------------------------------------
   -- RGMII Receiver Clock Logic
   -----------------------------------------------------------------------------

   -- Route rgmii_rxc through a BUFG and onto clock routing
   bufg_rgmii_rx_clk  : BUFG
   port map (
      I              => rgmii_rxc_ibuf,
      O              => rx_clk_int
   );

   -- Route rgmii_rxc through a BUFG for connecting to IDDR components
   bufg_rgmii_rx_clk_iddr  : BUFG
   port map (
      I              => rgmii_rxc_ibuf,
      O              => rx_clk_iddr
   );


   -- Assign the internal clock signal to the output port
   rx_clk <= rx_clk_int;


   -----------------------------------------------------------------------------
   -- RGMII Receiver Logic : receive signals through IOBs from RGMII interface
   -----------------------------------------------------------------------------


   -- Drive input RGMII Rx signals from PADS through IODELAYS.

   -- Please modify the IODELAY_VALUE according to your design.
   -- For more information on IDELAYCTRL and IODELAY, please refer to
   -- the User Guide.

   delay_rgmii_rx_ctl : IDELAYE3
   generic map (
      DELAY_TYPE        => "FIXED",
      REFCLK_FREQUENCY  => 333.333,
      SIM_DEVICE        => "ULTRASCALE"
      
   )
   port map (
      IDATAIN        => rgmii_rx_ctl_ibuf,
      DATAOUT        => rgmii_rx_ctl_delay,
      DATAIN         => '0',
      CLK            => '0',
      CE             => '0',
      INC            => '0',
      CNTVALUEIN     => "000000000",
      CNTVALUEOUT    => open,
      LOAD           => '0',
      RST            => '0',
      CASC_IN        => '0',
      CASC_RETURN    => '0',
      CASC_OUT       => open,
      EN_VTC         => '1'
   );

   rxdata_bus: for I in 3 downto 0 generate
      delay_rgmii_rxd : IDELAYE3
      generic map (
         DELAY_TYPE       => "FIXED",
         REFCLK_FREQUENCY => 333.333,
          SIM_DEVICE      => "ULTRASCALE"
      
      )
      port map (
         IDATAIN        => rgmii_rxd_ibuf(I),
         DATAOUT        => rgmii_rxd_delay(I),
         DATAIN         => '0',
         CLK            => '0',
         CE             => '0',
         INC            => '0',
         CNTVALUEIN     => "000000000",
         CNTVALUEOUT    => open,
         LOAD           => '0',
         RST            => '0',
         CASC_IN        => '0',
         CASC_RETURN    => '0',
         CASC_OUT       => open,
         EN_VTC         => '1'
      );

   end generate;


   -- Instantiate Double Data Rate Input flip-flops.
   rx_clk_iddr_n <= not rx_clk_iddr;

   rxdata_in_bus: for I in 3 downto 0 generate
   -- DDR_CLK_EDGE attribute specifies output data alignment from IDDR component
   begin
      rgmii_rx_data_in : IDDRE1
      generic map (
         DDR_CLK_EDGE   => "SAME_EDGE_PIPELINED"
      )
      port map (
         Q1             => gmii_rxd_reg(I),
         Q2             => gmii_rxd_reg(I+4),
         C              => rx_clk_iddr,
         CB             => rx_clk_iddr_n,
         D              => rgmii_rxd_delay(I),
         R              => '0'
      );
   end generate;


   rgmii_rx_ctl_in : IDDRE1
   generic map (
      DDR_CLK_EDGE      => "SAME_EDGE_PIPELINED"
   )
   port map (
      Q1                => gmii_rx_dv_reg,
      Q2                => rgmii_rx_ctl_reg,
      C                 => rx_clk_iddr,
      CB                => rx_clk_iddr_n,
      D                 => rgmii_rx_ctl_delay,
      R                 => '0'
   );


   -- Decode gmii_rx_er signal
   gmii_rx_er_reg <= gmii_rx_dv_reg xor rgmii_rx_ctl_reg;


   -----------------------------------------------------------------------------
   -- RGMII Inband Status Registers :
   -- extract the inband status from received rgmii data
   -----------------------------------------------------------------------------

   -- Enable inband status registers during Interframe Gap
   inband_ce <= gmii_rx_dv_reg nor gmii_rx_er_reg;


   reg_inband_status : process(rx_clk_int)
   begin
      if rx_clk_int'event and rx_clk_int ='1' then
         if rx_reset = '1' then
            link_status                <= '0';
            clock_speed(1 downto 0)    <= "00";
            duplex_status              <= '0';
         elsif inband_ce = '1' then
            link_status             <= gmii_rxd_reg(0);
            clock_speed(1 downto 0) <= gmii_rxd_reg(2 downto 1);
            duplex_status           <= gmii_rxd_reg(3);
         end if;
      end if;
   end process reg_inband_status;



end PHY_IF;
