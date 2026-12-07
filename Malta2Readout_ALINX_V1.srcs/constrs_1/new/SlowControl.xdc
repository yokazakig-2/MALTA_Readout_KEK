# ## --- SINGLE-ENDED (SE) OUTPUTS ---
# # RESET (SE)
# set_property PACKAGE_PIN E16 [get_ports o_RST_TOMALTA]
# set_property IOSTANDARD LVCMOS18 [get_ports o_RST_TOMALTA]
# set_property DRIVE 4 [get_ports o_RST_TOMALTA]
# set_property SLEW SLOW [get_ports o_RST_TOMALTA]

# # TRIGGER (SE)
# set_property PACKAGE_PIN F8 [get_ports o_TRIG_TOMALTA_P]
# set_property IOSTANDARD LVCMOS18 [get_ports o_TRIG_TOMALTA_P]
# set_property DRIVE 8 [get_ports o_TRIG_TOMALTA_P]
# set_property SLEW FAST [get_ports o_TRIG_TOMALTA_P]

# # VPULSE (SE)
# set_property PACKAGE_PIN E11 [get_ports o_VPULSE_TOMALTA_P]
# set_property IOSTANDARD LVCMOS18 [get_ports o_VPULSE_TOMALTA_P]
# set_property DRIVE 4 [get_ports o_VPULSE_TOMALTA_P]
# set_property SLEW FAST [get_ports o_VPULSE_TOMALTA_P]

# # SC CLOCK (SE)
# set_property PACKAGE_PIN H11 [get_ports o_SC_CLK_P]
# set_property IOSTANDARD LVCMOS18 [get_ports o_SC_CLK_P]
# set_property DRIVE 8 [get_ports o_SC_CLK_P]
# set_property SLEW FAST [get_ports o_SC_CLK_P]

# # SC CMD/DATA (SE)
# set_property PACKAGE_PIN J13 [get_ports o_SC_TOMALTA_P]
# set_property IOSTANDARD LVCMOS18 [get_ports o_SC_TOMALTA_P]
# set_property DRIVE 8 [get_ports o_SC_TOMALTA_P]
# set_property SLEW FAST [get_ports o_SC_TOMALTA_P]

# # LOAD (SE)
# set_property PACKAGE_PIN D19 [get_ports o_SC_LOAD]
# set_property IOSTANDARD LVCMOS18 [get_ports o_SC_LOAD]
# set_property DRIVE 4 [get_ports o_SC_LOAD]
# set_property SLEW SLOW [get_ports o_SC_LOAD]

# ## --- SINGLE-ENDED (SE) INPUTS ---

# # # Malta -> FPGA SC input (SE?)
# # set_property PACKAGE_PIN L12 [get_ports i_SC_FROMMALTA_P]
# # set_property IOSTANDARD LVCMOS18 [get_ports i_SC_FROMMALTA_P]

# # Malta -> FPGA SC input (SE?)
# set_property PACKAGE_PIN L12 [get_ports i_SC_FROMMALTA_P]
# set_property PACKAGE_PIN K12 [get_ports i_SC_FROMMALTA_N]
# set_property IOSTANDARD LVDS [get_ports i_SC_FROMMALTA_P]
# set_property IOSTANDARD LVDS [get_ports i_SC_FROMMALTA_N]
# set_property DIFF_TERM_ADV TERM_100 [get_ports i_SC_FROMMALTA_P]
# set_property DIFF_TERM_ADV TERM_100 [get_ports i_SC_FROMMALTA_N]


set_property PACKAGE_PIN L12 [get_ports i_SC_FROMMALTA_P]
set_property PACKAGE_PIN K12 [get_ports i_SC_FROMMALTA_N]
set_property IOSTANDARD LVDS [get_ports i_SC_FROMMALTA_P]
set_property IOSTANDARD LVDS [get_ports i_SC_FROMMALTA_N]
set_property DIFF_TERM_ADV TERM_100 [get_ports i_SC_FROMMALTA_N]
set_property DIFF_TERM_ADV TERM_100 [get_ports i_SC_FROMMALTA_P]

set_property PACKAGE_PIN E16 [get_ports o_RST_TOMALTA]
set_property IOSTANDARD LVCMOS18 [get_ports o_RST_TOMALTA]
set_property DRIVE 12 [get_ports o_RST_TOMALTA]
set_property SLEW FAST [get_ports o_RST_TOMALTA]

set_property PACKAGE_PIN D19 [get_ports o_SC_LOAD]
set_property IOSTANDARD LVCMOS18 [get_ports o_SC_LOAD]
set_property DRIVE 12 [get_ports o_SC_LOAD]
set_property SLEW FAST [get_ports o_SC_LOAD]

set_property PACKAGE_PIN F8 [get_ports o_TRIG_TOMALTA_P]
set_property PACKAGE_PIN E8 [get_ports o_TRIG_TOMALTA_N]
set_property IOSTANDARD LVDS [get_ports o_TRIG_TOMALTA_P]
set_property IOSTANDARD LVDS [get_ports o_TRIG_TOMALTA_N]

set_property PACKAGE_PIN E11 [get_ports o_VPULSE_TOMALTA_P]
set_property PACKAGE_PIN D11 [get_ports o_VPULSE_TOMALTA_N]
set_property IOSTANDARD LVDS [get_ports o_VPULSE_TOMALTA_P]
set_property IOSTANDARD LVDS [get_ports o_VPULSE_TOMALTA_N]

set_property PACKAGE_PIN J13 [get_ports o_SC_TOMALTA_P]
set_property PACKAGE_PIN H13 [get_ports o_SC_TOMALTA_N]
set_property IOSTANDARD LVDS [get_ports o_SC_TOMALTA_P]
set_property IOSTANDARD LVDS [get_ports o_SC_TOMALTA_N]

set_property PACKAGE_PIN H11 [get_ports o_SC_CLK_P]
set_property PACKAGE_PIN G11 [get_ports o_SC_CLK_N]
set_property IOSTANDARD LVDS [get_ports o_SC_CLK_P]
set_property IOSTANDARD LVDS [get_ports o_SC_CLK_N]











