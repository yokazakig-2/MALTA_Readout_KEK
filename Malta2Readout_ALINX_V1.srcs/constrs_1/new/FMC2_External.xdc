#SMA cables
#1
set_property PACKAGE_PIN AN13 [get_ports SMA_RX_P]
#2
set_property PACKAGE_PIN AP13 [get_ports SMA_TX_P]
#set_property PACKAGE_PIN AH13 [get_ports CMOS_OUT_0]
#set_property PACKAGE_PIN AJ13 [get_ports CMOS_OUT_1]
#set_property PACKAGE_PIN AK12 [get_ports CMOS_OUT_2]
#set_property PACKAGE_PIN AL12 [get_ports CMOS_OUT_3]
set_property PACKAGE_PIN M26 [get_ports HITOR_2]
set_property PACKAGE_PIN K23 [get_ports BUSY_2]

set_property IOSTANDARD LVCMOS18 [get_ports SMA_RX_P]
set_property IOSTANDARD LVCMOS18 [get_ports SMA_TX_P]
#set_property IOSTANDARD LVCMOS18 [get_ports CMOS_OUT_0]
#set_property IOSTANDARD LVCMOS18 [get_ports CMOS_OUT_1]
#set_property IOSTANDARD SUB_LVDS [get_ports CMOS_OUT_0]
#set_property IOSTANDARD SUB_LVDS [get_ports CMOS_OUT_1]
#set_property IOSTANDARD LVCMOS18 [get_ports CMOS_OUT_2]
#set_property IOSTANDARD LVCMOS18 [get_ports CMOS_OUT_3]
set_property IOSTANDARD LVCMOS18 [get_ports HITOR_2]
set_property IOSTANDARD LVCMOS18 [get_ports BUSY_2]

#set_property PACKAGE_PIN N24 [get_ports i_trig_signal_P]
#set_property IOSTANDARD SUB_LVDS [get_ports i_trig_signal_P]

set_property PACKAGE_PIN N24 [get_ports i_trig_signal]
set_property IOSTANDARD LVCMOS18 [get_ports i_trig_signal]


