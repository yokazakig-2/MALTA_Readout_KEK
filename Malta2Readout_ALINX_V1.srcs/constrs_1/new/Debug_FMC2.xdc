########################################################################################################################
#FMC2 MONITORING #######################################################################################################

###### Abhi's FMC
## LEDs
#LA33_N,#LA33_P,   .....  #LA22_P
#For alinx used FMC1 LPC
set_property PACKAGE_PIN AD28 [get_ports {o_FMC2_LED[0]}]
set_property PACKAGE_PIN AC28 [get_ports {o_FMC2_LED[1]}]
set_property PACKAGE_PIN AE30 [get_ports {o_FMC2_LED[2]}]
set_property PACKAGE_PIN AD29 [get_ports {o_FMC2_LED[3]}]
set_property PACKAGE_PIN AD33 [get_ports {o_FMC2_LED[4]}]
set_property PACKAGE_PIN AC33 [get_ports {o_FMC2_LED[5]}]
set_property PACKAGE_PIN AF32 [get_ports {o_FMC2_LED[6]}]
set_property PACKAGE_PIN AE32 [get_ports {o_FMC2_LED[7]}]
set_property PACKAGE_PIN AG34 [get_ports {o_FMC2_LED[8]}]
set_property PACKAGE_PIN AF33 [get_ports {o_FMC2_LED[9]}]
set_property IOSTANDARD LVCMOS18 [get_ports {o_FMC2_LED[9]}]
set_property IOSTANDARD LVCMOS18 [get_ports {o_FMC2_LED[8]}]
set_property IOSTANDARD LVCMOS18 [get_ports {o_FMC2_LED[7]}]
set_property IOSTANDARD LVCMOS18 [get_ports {o_FMC2_LED[6]}]
set_property IOSTANDARD LVCMOS18 [get_ports {o_FMC2_LED[5]}]
set_property IOSTANDARD LVCMOS18 [get_ports {o_FMC2_LED[4]}]
set_property IOSTANDARD LVCMOS18 [get_ports {o_FMC2_LED[3]}]
set_property IOSTANDARD LVCMOS18 [get_ports {o_FMC2_LED[2]}]
set_property IOSTANDARD LVCMOS18 [get_ports {o_FMC2_LED[1]}]
set_property IOSTANDARD LVCMOS18 [get_ports {o_FMC2_LED[0]}]


## SMAs
# first N then P
# LA02, LA06, LA18_CC, LA00_CC, LA01_CC
#set_property PACKAGE_PIN AB21 [get_ports {o_FMC2_SMA[0]}]
#set_property PACKAGE_PIN AC21 [get_ports {o_FMC2_SMA[1]}]
#set_property PACKAGE_PIN AA32 [get_ports {o_FMC2_SMA[2]}]
#set_property PACKAGE_PIN AB32 [get_ports {o_FMC2_SMA[3]}]
#set_property PACKAGE_PIN AA24 [get_ports {o_FMC2_SMA[4]}]
#set_property PACKAGE_PIN AA25 [get_ports {o_FMC2_SMA[5]}]

#set_property PACKAGE_PIN AB24 [get_ports {o_FMC2_SMA[6]}]
#set_property PACKAGE_PIN AC24 [get_ports {o_FMC2_SMA[7]}]
#set_property PACKAGE_PIN W23 [get_ports {o_FMC2_SMA[8]}]
#set_property PACKAGE_PIN W24 [get_ports {o_FMC2_SMA[9]}]
#set_property IOSTANDARD LVCMOS18 [get_ports {o_FMC2_SMA[0]}]
#set_property IOSTANDARD LVCMOS18 [get_ports {o_FMC2_SMA[1]}]
#set_property IOSTANDARD LVCMOS25 [get_ports {o_FMC2_SMA[2]}]
#set_property IOSTANDARD LVCMOS25 [get_ports {o_FMC2_SMA[3]}]
#set_property IOSTANDARD LVCMOS25 [get_ports {o_FMC2_SMA[4]}]
#set_property IOSTANDARD LVCMOS25 [get_ports {o_FMC2_SMA[5]}]
#set_property IOSTANDARD LVCMOS25 [get_ports {o_FMC2_SMA[6]}]
#set_property IOSTANDARD LVCMOS25 [get_ports {o_FMC2_SMA[7]}]
#set_property IOSTANDARD LVCMOS25 [get_ports {o_FMC2_SMA[8]}]
#set_property IOSTANDARD LVCMOS25 [get_ports {o_FMC2_SMA[9]}]
#set_property IOSTANDARD LVCMOS18 [get_ports {o_FMC2_SMA[2]}]
#set_property IOSTANDARD LVCMOS18 [get_ports {o_FMC2_SMA[3]}]
#set_property IOSTANDARD LVCMOS18 [get_ports {o_FMC2_SMA[4]}]
#set_property IOSTANDARD LVCMOS18 [get_ports {o_FMC2_SMA[5]}]
#set_property IOSTANDARD LVCMOS18 [get_ports {o_FMC2_SMA[6]}]
#set_property IOSTANDARD LVCMOS18 [get_ports {o_FMC2_SMA[7]}]
#set_property IOSTANDARD LVCMOS18 [get_ports {o_FMC2_SMA[8]}]
#set_property IOSTANDARD LVCMOS18 [get_ports {o_FMC2_SMA[9]}]

#set_property PACKAGE_PIN AA20 [get_ports {o_FMC2_RJ45_1_P}]
#set_property PACKAGE_PIN AB20 [get_ports {o_FMC2_RJ45_1_N}]
#set_property PACKAGE_PIN Y26 [get_ports {i_FMC2_RJ45_2_P}]
#set_property PACKAGE_PIN Y27 [get_ports {i_FMC2_RJ45_2_N}]
#set_property PACKAGE_PIN AD25 [get_ports {o_FMC2_RJ45_3_P}]
#set_property PACKAGE_PIN AD26 [get_ports {o_FMC2_RJ45_3_N}]
#set_property PACKAGE_PIN AC22 [get_ports {i_FMC2_RJ45_4_P}]
#set_property PACKAGE_PIN AC23 [get_ports {i_FMC2_RJ45_4_N}]
#set_property IOSTANDARD SUB_LVDS [get_ports {o_FMC2_RJ45_1_P}]
#set_property IOSTANDARD SUB_LVDS [get_ports {o_FMC2_RJ45_1_N}]
#set_property IOSTANDARD SUB_LVDS [get_ports {o_FMC2_RJ45_2_P}]
#set_property IOSTANDARD SUB_LVDS [get_ports {o_FMC2_RJ45_2_N}]
#set_property IOSTANDARD SUB_LVDS [get_ports {o_FMC2_RJ45_3_P}]
#set_property IOSTANDARD SUB_LVDS [get_ports {o_FMC2_RJ45_3_N}]
#set_property IOSTANDARD SUB_LVDS [get_ports {i_FMC2_RJ45_4_P}]
#set_property IOSTANDARD SUB_LVDS [get_ports {i_FMC2_RJ45_4_N}]
#set_property DIFF_TERM_ADV TERM_100 [get_ports {i_FMC2_RJ45_4_P}]
#set_property DIFF_TERM_ADV TERM_100 [get_ports {i_FMC2_RJ45_4_N}]
set_property PACKAGE_PIN AE13 [get_ports {o_FMC2_RJ45_1_P}]
set_property PACKAGE_PIN AF13 [get_ports {o_FMC2_RJ45_1_N}]
set_property PACKAGE_PIN AE12 [get_ports {i_FMC2_RJ45_2_P}]
set_property PACKAGE_PIN AF12 [get_ports {i_FMC2_RJ45_2_N}]
set_property PACKAGE_PIN AM12 [get_ports {o_FMC2_RJ45_3_P}]
set_property PACKAGE_PIN AN12 [get_ports {o_FMC2_RJ45_3_N}]
set_property PACKAGE_PIN AK13 [get_ports {i_FMC2_RJ45_4_P}]
set_property PACKAGE_PIN AL13 [get_ports {i_FMC2_RJ45_4_N}]
set_property IOSTANDARD SUB_LVDS [get_ports {o_FMC2_RJ45_1_P}]
set_property IOSTANDARD SUB_LVDS [get_ports {o_FMC2_RJ45_1_N}]
set_property IOSTANDARD SUB_LVDS [get_ports {o_FMC2_RJ45_2_P}]
set_property IOSTANDARD SUB_LVDS [get_ports {o_FMC2_RJ45_2_N}]
set_property IOSTANDARD SUB_LVDS [get_ports {o_FMC2_RJ45_3_P}]
set_property IOSTANDARD SUB_LVDS [get_ports {o_FMC2_RJ45_3_N}]
set_property IOSTANDARD SUB_LVDS [get_ports {i_FMC2_RJ45_4_P}]
set_property IOSTANDARD SUB_LVDS [get_ports {i_FMC2_RJ45_4_N}]
set_property DIFF_TERM_ADV TERM_100 [get_ports {i_FMC2_RJ45_4_P}]
set_property DIFF_TERM_ADV TERM_100 [get_ports {i_FMC2_RJ45_4_N}]








