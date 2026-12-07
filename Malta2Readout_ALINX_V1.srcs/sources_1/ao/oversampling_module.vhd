----------------------------------------------
-- Oversampling Module
--
-- Valerio.Dao@cern.ch
-- LLuis.Simon.Argemi@cern.ch
-- Fernando.Carrio.Argos@cern.ch
-- Carlos.Solans@cern.ch
-- 12 December 2017
----------------------------------------------

library IEEE;
use IEEE.STD_LOGIC_1164.ALL;
use IEEE.NUMERIC_STD.ALL;
library UNISIM;
use UNISIM.VComponents.all;


entity oversampling_module is
 Generic (
  N_TAP_0 : natural range 0 to 31 := 2;  --its not using
  N_TAP_5 : natural range 0 to 31 := 0   --its not using
 );
  Port (
  -- control
  i_control :          in std_logic_vector (31 downto 0) := (others => '0');
  o_status :           out std_logic_vector (31 downto 0) := (others => '0');
  
  -- clocks
  i_clock_640MHz      : in std_logic; 
  i_clock_320MHz      : in std_logic; 
  -- i_clock_200MHz      : in std_logic; 
  -- i_clock_500MHz      : in std_logic; --320Mhz
  -- i_clock_500MHz_90   : in std_logic; --dont need for serdese3
  -- i_clock_500MHz_180  : in std_logic; --dont need for serdese3
  -- i_clock_500MHz_270  : in std_logic; --dont need for serdese3
  -- i_clock_160MHz      : in std_logic; --maybe it will use for clk_div, now its not using
     
  --MALTA FMC inputs
  i_FMC_P :            in std_logic;
  i_FMC_N :            in std_logic;
     
  -- individual oversampled signals
  o_sampled_bits:      out std_logic_vector (7 downto 0);
  -- OR of oversampled signals
  o_sigOR       :      out std_logic;
     
  --signals after IDELAYE2 (for debugging)
  o_delayed0       :            out std_logic;
  o_delayed5       :            out std_logic;
  o_sampled_bits_p :            out std_logic_vector (7 downto 0);
  o_sampled_bits_n :            out std_logic_vector (7 downto 0)
 );
end oversampling_module;

architecture diff_in of oversampling_module is

 --Kerem started
 signal m_sampled_bits_p : STD_LOGIC_VECTOR (7 downto 0);
 signal m_sampled_bits_n : STD_LOGIC_VECTOR (7 downto 0);
 signal m_count          : std_logic_vector (31 downto 0) := (others => '0');
 signal m_status         : std_logic_vector (31 downto 0) := (others => '0');

--Kerem finished

 signal m_FMC_P , m_FMC_N    : std_logic;
 signal m_idelIn_0 : std_logic;
 signal m_idelIn_5 : std_logic;
 signal m_IDELAY_0, m_IDELAY_5 : std_logic;
  
 signal m_OR_0 : std_logic := '0';
 signal m_OR_5 : std_logic := '0';
 signal m_tmpOR_0, m_tmpOR_1, m_tmpOR_2, m_tmpOR_3, m_tmpOR_4, m_tmpOR_5 : std_logic := '0';
   
 signal m_sampled_bits : std_logic_vector (7 downto 0);
 signal m_tmpBits      : std_logic_vector (7 downto 0);
 signal m_tmpBits_0, m_tmpBits_1, m_tmpBits_2, m_tmpBits_3, m_tmpBits_4, m_tmpBits_5 : std_logic_vector (7 downto 0) := (others => '0');

 signal interlv_raw : std_logic_vector(7 downto 0);
 signal m_sampled_bits_r : std_logic_vector(7 downto 0);
 constant INV_MASK  : std_logic_vector(7 downto 0) := "01010101"; -- Not for xor P

 signal m_clk_160MHz : std_logic;

    
 attribute ASYNC_REG : string;
 attribute ASYNC_REG of m_tmpOR_0: signal is "TRUE";
 attribute ASYNC_REG of m_tmpOR_1: signal is "TRUE";
 attribute ASYNC_REG of m_tmpOR_2: signal is "TRUE";
 attribute ASYNC_REG of m_tmpOR_3: signal is "TRUE";
 attribute ASYNC_REG of m_tmpOR_4: signal is "TRUE";
 attribute ASYNC_REG of m_tmpOR_5: signal is "TRUE";
 attribute ASYNC_REG of m_tmpBits_0: signal is "TRUE";
 attribute ASYNC_REG of m_tmpBits_1: signal is "TRUE";
 attribute ASYNC_REG of m_tmpBits_2: signal is "TRUE";
 attribute ASYNC_REG of m_tmpBits_3: signal is "TRUE";
 attribute ASYNC_REG of m_tmpBits_4: signal is "TRUE";
 attribute ASYNC_REG of m_tmpBits_5: signal is "TRUE";
 
begin

 IBUFDS_DIFF_OUT_inst: IBUFDS_DIFF_OUT
 port map(
  O=>m_FMC_P, 
  OB=>m_FMC_N, 
  I =>i_FMC_P,
  IB=>i_FMC_N
 );
 
 ----configurarion for Malta
-- m_idelIn_0 <= m_FMC_P;
-- m_idelIn_5 <= m_FMC_N;


-- IBUFDS_DIFF_OUT_inst: IBUFDS_DIFF_OUT
-- generic map( DIFF_TERM=>TRUE, IBUF_LOW_PWR=>TRUE, IOSTANDARD=>"BLVDS_25" ) --DEFAULT
-- port map(
--  O=>m_FMC_P , I =>i_FMC_P,
--  OB=>m_FMC_N, IB=>i_FMC_N
-- );



   m_count(8 downto 4)   <= i_control(4 downto 0);
   m_count(17 downto 13) <= i_control(9 downto 5);
-- ----configuratrion for emulator  
---- m_idelIn_0 <= m_FMC_P;
---- m_idelIn_5 <= not m_FMC_N;
 
 Inst_IDELAY_CFG_P: entity work.IDELAY_CFG
 generic map(k_delay =>"000000000") -- 9bit
 port map(
     i_clk320 => i_clock_320MHz, 
     i_reset => '0',
     i_enable => i_control(31),
     i_data => m_FMC_P,--FMC_P_not,--m_FMC_P,
     i_count => m_count(8 downto 0),
     o_data_dly => m_IDELAY_0,
     o_countRBK => m_status(8 downto 0)
 );
 
 Inst_IDELAY_CFG_N: entity work.IDELAY_CFG
 generic map(k_delay =>"000110000") -- 9bit
 port map(
     i_clk320 => i_clock_320MHz, 
     i_reset => '0',
     i_enable => i_control(31),
     i_data => m_FMC_N,
     i_count => m_count(17 downto 9), -- 9bits
     o_data_dly => m_IDELAY_5,
     o_countRBK => m_status(17 downto 9) -- 9bits
  ); 
 
 -- o_delayed0 <= m_idelIn_0;
--  o_delayed0 <= not m_FMC_P;
--  o_delayed5 <= m_FMC_N;

-- process(i_clock_320MHz)
-- begin
--   if rising_edge(i_clock_320MHz) then 
--     o_status(4 downto 0)    <= m_status(8 downto 4);
--     o_status(9 downto 5)    <= m_status(17 downto 13);
--     o_status(31 downto 10)  <= (others => '0');
--   end if; 
-- end process;

    o_status(4 downto 0)    <= m_status(8 downto 4);
    o_status(9 downto 5)    <= m_status(17 downto 13);
    o_status(31 downto 10)  <= (others => '0');



  o_delayed0 <= m_IDELAY_0;
  o_delayed5 <= m_IDELAY_5;
  
  o_sampled_bits_p <= m_sampled_bits_p;
  o_sampled_bits_n <= m_sampled_bits_n; 

--Kerem 07/03/2025
serdes_0 : ISERDESE3
generic map (
  DATA_WIDTH => 4,  
  FIFO_ENABLE => "FALSE",
  FIFO_SYNC_MODE => "FALSE",
  IS_CLK_B_INVERTED => '1', 
  IS_CLK_INVERTED => '0',
  IS_RST_INVERTED => '0',
  SIM_DEVICE => "ULTRASCALE"
)
port map (
  FIFO_EMPTY => open, -- no fifo
  INTERNAL_DIVCLK => open,
  Q => m_sampled_bits_p,
  CLK => i_clock_640MHz, --i_clock_500MHz, 
  CLKDIV => i_clock_320MHz,  
  CLK_B => i_clock_640MHz, --i_clock_500MHz, 
  D => m_IDELAY_0, -- data in
  FIFO_RD_CLK => '0', 
  FIFO_RD_EN => '0',
  RST => '0'
);

serdes_5 : ISERDESE3
generic map (
  DATA_WIDTH => 4,
  FIFO_ENABLE => "FALSE",
  FIFO_SYNC_MODE => "FALSE",
  IS_CLK_B_INVERTED => '1',
  IS_CLK_INVERTED => '0',
  IS_RST_INVERTED => '0',
  SIM_DEVICE => "ULTRASCALE"
)
port map (
  FIFO_EMPTY => open, 
  INTERNAL_DIVCLK => open,
  Q => m_sampled_bits_n,
  CLK => i_clock_640MHz, --i_clock_500MHz,  
  CLKDIV => i_clock_320MHz,  
  CLK_B => i_clock_640MHz, --i_clock_500MHz,  
  D => m_IDELAY_5, 
  FIFO_RD_CLK => '0', 
  FIFO_RD_EN => '0',
  RST => '0'
);




-- P SIDE: NOT (INIT = X"1")
LUT_P0_INV : LUT1 generic map(INIT => X"1") port map(I0 => m_sampled_bits_p(0), O => interlv_raw(0));
LUT_P1_INV : LUT1 generic map(INIT => X"1") port map(I0 => m_sampled_bits_p(1), O => interlv_raw(2));
LUT_P2_INV : LUT1 generic map(INIT => X"1") port map(I0 => m_sampled_bits_p(2), O => interlv_raw(4));
LUT_P3_INV : LUT1 generic map(INIT => X"1") port map(I0 => m_sampled_bits_p(3), O => interlv_raw(6));

-- N SIDE: BUF (INIT = X"2")
LUT_N0_BUF : LUT1 generic map(INIT => X"2") port map(I0 => m_sampled_bits_n(0), O => interlv_raw(1));
LUT_N1_BUF : LUT1 generic map(INIT => X"2") port map(I0 => m_sampled_bits_n(1), O => interlv_raw(3));
LUT_N2_BUF : LUT1 generic map(INIT => X"2") port map(I0 => m_sampled_bits_n(2), O => interlv_raw(5));
LUT_N3_BUF : LUT1 generic map(INIT => X"2") port map(I0 => m_sampled_bits_n(3), O => interlv_raw(7));

   process(i_clock_320MHz)
begin
  if rising_edge(i_clock_320MHz) then
    m_sampled_bits <= interlv_raw;
  end if;
end process;



--    process(i_clock_320MHz)
-- begin
--   if rising_edge(i_clock_320MHz) then
  --  m_sampled_bits(0)  <= not m_sampled_bits_p(0);
  --  m_sampled_bits(1)  <= m_sampled_bits_n(0);
  --  m_sampled_bits(2)  <= not m_sampled_bits_p(1);
  --  m_sampled_bits(3)  <= m_sampled_bits_n(1);
  --  m_sampled_bits(4)  <= not m_sampled_bits_p(2);
  --  m_sampled_bits(5)  <= m_sampled_bits_n(2);
  --  m_sampled_bits(6)  <= not m_sampled_bits_p(3);
  --  m_sampled_bits(7)  <= m_sampled_bits_n(3);
--   end if;
-- end process;

  --interlv_raw <=
  --  m_sampled_bits_p(3) & m_sampled_bits_n(3) &
  --  m_sampled_bits_p(2) & m_sampled_bits_n(2) &
  --  m_sampled_bits_p(1) & m_sampled_bits_n(1) &
  --  m_sampled_bits_p(0) & m_sampled_bits_n(0);
  --  m_sampled_bits_r <= interlv_raw xor INV_MASK;

--    process(i_clock_320MHz)
-- begin
--   if rising_edge(i_clock_320MHz) then
--     m_sampled_bits <= interlv_raw xor INV_MASK;  -- 1 clk latency, ama temiz
--   end if;
-- end process;


 process(i_clock_320MHz)  --i_clock_500MHz
 begin
  if rising_edge(i_clock_320MHz) then  --i_clock_500MHz

   m_OR_0 <= ( m_sampled_bits(0) or  m_sampled_bits(2) or  m_sampled_bits(4)  or  m_sampled_bits(6) );
   m_OR_5 <= ( m_sampled_bits(1) or  m_sampled_bits(3) or  m_sampled_bits(5)  or  m_sampled_bits(7) );
   m_tmpOR_0 <= m_OR_0 or m_OR_5;
   m_tmpOR_1 <= m_tmpOR_0;
   m_tmpOR_2 <= m_tmpOR_1;
   m_tmpOR_3 <= m_tmpOR_2;
--   m_tmpOR_4 <= m_tmpOR_3;
--   m_tmpOR_5 <= m_tmpOR_4;
   o_sigOR   <= m_tmpOR_3;
     
   m_tmpBits      <= m_sampled_bits;
   m_tmpBits_0    <= m_tmpBits;
   m_tmpBits_1    <= m_tmpBits_0;
   m_tmpBits_2    <= m_tmpBits_1;
   m_tmpBits_3    <= m_tmpBits_2;
--   m_tmpBits_4    <= m_tmpBits_3;
--   m_tmpBits_5    <= m_tmpBits_4;
   o_sampled_bits <= m_tmpBits_3;
  end if;
 end process;  
   
end diff_in;
