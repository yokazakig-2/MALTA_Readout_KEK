#magic 3
# KSZ9031 PHY already adds ~2ns internal TX_CLK delay,
# so we set TEMAC ODELAYE3 to 0. Default was 1000 (~2ns);
# reset to avoid double delay.
set_property DELAY_VALUE 0 [get_cells -hier -filter {REF_NAME==ODELAYE3 && NAME =~ *delay_rgmii_tx_clk*}]

# set_property DONT_TOUCH true [get_cells -hier -filter {NAME =~ *LUT_P*_INV || NAME =~ *LUT_N*_BUF}]

set_property KEEP_HIERARCHY TRUE [get_cells -hier *SD_PACK[*].oversampling*]
#set_property DONT_TOUCH     TRUE [get_cells -hier *SD_PACK[*].oversampling*]

