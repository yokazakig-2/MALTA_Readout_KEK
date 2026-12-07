#Pushbutton i didnt change the name just pins but that means that key1=i_GPIO_SW_N and key2=i_GPIO_SW_S
set_property PACKAGE_PIN K21 [get_ports i_GPIO_SW_N]
set_property PACKAGE_PIN K22 [get_ports i_GPIO_SW_S]
set_property IOSTANDARD LVCMOS18 [get_ports i_GPIO_SW_N]
set_property IOSTANDARD LVCMOS18 [get_ports i_GPIO_SW_S]

#SMA cables
#Kerem
# Assign SMA RX and TX pins
#set_property PACKAGE_PIN AB2 [get_ports SMA_RX_P]
#set_property PACKAGE_PIN AC4 [get_ports SMA_TX_P]


#Switches i will command to switch we will try 1 ip for now
#set_property PACKAGE_PIN J26 [get_ports {i_swi[0]}]
#set_property PACKAGE_PIN L22 [get_ports {i_swi[1]}]
#set_property PACKAGE_PIN L23 [get_ports {i_swi[2]}]
#set_property PACKAGE_PIN W23 [get_ports {i_swi[0]}]
#set_property PACKAGE_PIN W24 [get_ports {i_swi[1]}]
#set_property PACKAGE_PIN AA25 [get_ports {i_swi[2]}]
set_property PACKAGE_PIN AF10 [get_ports {i_swi[0]}]
set_property PACKAGE_PIN AG10 [get_ports {i_swi[1]}]
set_property PACKAGE_PIN AH11 [get_ports {i_swi[2]}]
set_property IOSTANDARD LVCMOS18 [get_ports {i_swi[0]}]
set_property IOSTANDARD LVCMOS18 [get_ports {i_swi[1]}]
set_property IOSTANDARD LVCMOS18 [get_ports {i_swi[2]}]

set_property PULLDOWN true [get_ports {i_swi[0]}]
set_property PULLDOWN true [get_ports {i_swi[1]}]
set_property PULLDOWN true [get_ports {i_swi[2]}]




#set_property PACKAGE_PIN BA32 [get_ports {i_swi[3]}]
#set_property PACKAGE_PIN AW30 [get_ports {i_swi[4]}]
#set_property PACKAGE_PIN AY30 [get_ports {i_swi[5]}]
#set_property PACKAGE_PIN BA30 [get_ports {i_swi[6]}]
#set_property PACKAGE_PIN BB31 [get_ports {i_swi[7]}]
#set_property IOSTANDARD LVCMOS18 [get_ports {i_swi[3]}]
#set_property IOSTANDARD LVCMOS18 [get_ports {i_swi[4]}]
#set_property IOSTANDARD LVCMOS18 [get_ports {i_swi[5]}]
#set_property IOSTANDARD LVCMOS18 [get_ports {i_swi[6]}]
#set_property IOSTANDARD LVCMOS18 [get_ports {i_swi[7]}]

#LED
set_property PACKAGE_PIN L20 [get_ports {o_LED[0]}]
set_property PACKAGE_PIN M20 [get_ports {o_LED[1]}]
set_property PACKAGE_PIN M21 [get_ports {o_LED[2]}]
set_property PACKAGE_PIN N21 [get_ports {o_LED[3]}]

set_property IOSTANDARD LVCMOS18 [get_ports {o_LED[0]}]
set_property IOSTANDARD LVCMOS18 [get_ports {o_LED[1]}]
set_property IOSTANDARD LVCMOS18 [get_ports {o_LED[2]}]
set_property IOSTANDARD LVCMOS18 [get_ports {o_LED[3]}]

#set_property PACKAGE_PIN AE26 [get_ports {o_LED[4]}]
#set_property PACKAGE_PIN G19 [get_ports {o_LED[5]}]
#set_property PACKAGE_PIN E18 [get_ports {o_LED[6]}]
#set_property PACKAGE_PIN F16 [get_ports {o_LED[7]}]
#set_property IOSTANDARD LVCMOS25 [get_ports {o_LED[4]}]
#set_property IOSTANDARD LVCMOS18 [get_ports {o_LED[5]}]
#set_property IOSTANDARD LVCMOS18 [get_ports {o_LED[6]}]
#set_property IOSTANDARD LVCMOS18 [get_ports {o_LED[7]}]


##set_property PACKAGE_PIN AB30    [get_ports o_VREF]

#this voltage come from FMC_HPC_LA30_N so i choose same in ALINX
set_property PACKAGE_PIN K8 [get_ports o_VREF]
#i changed 2.5V to 1.8V because other signals 1.8V
set_property IOSTANDARD LVCMOS18 [get_ports o_VREF]

set_property CFGBVS GND [current_design]
set_property CONFIG_VOLTAGE 1.8 [current_design]


















#### below froim Virtex
##Pushbutton
#set_property PACKAGE_PIN AR40 [get_ports i_GPIO_SW_N]
#set_property PACKAGE_PIN AP40 [get_ports i_GPIO_SW_S]
#set_property IOSTANDARD LVCMOS18 [get_ports i_GPIO_SW_N]
#set_property IOSTANDARD LVCMOS18 [get_ports i_GPIO_SW_S]

##Switches
#set_property PACKAGE_PIN AV30 [get_ports {i_swi[0]}]
#set_property PACKAGE_PIN AY33 [get_ports {i_swi[1]}]
#set_property PACKAGE_PIN BA31 [get_ports {i_swi[2]}]
##set_property PACKAGE_PIN BA32 [get_ports {i_swi[3]}]
##set_property PACKAGE_PIN AW30 [get_ports {i_swi[4]}]
##set_property PACKAGE_PIN AY30 [get_ports {i_swi[5]}]
##set_property PACKAGE_PIN BA30 [get_ports {i_swi[6]}]
##set_property PACKAGE_PIN BB31 [get_ports {i_swi[7]}]
#set_property IOSTANDARD LVCMOS18 [get_ports {i_swi[0]}]
#set_property IOSTANDARD LVCMOS18 [get_ports {i_swi[1]}]
#set_property IOSTANDARD LVCMOS18 [get_ports {i_swi[2]}]
##set_property IOSTANDARD LVCMOS18 [get_ports {i_swi[3]}]
##set_property IOSTANDARD LVCMOS18 [get_ports {i_swi[4]}]
##set_property IOSTANDARD LVCMOS18 [get_ports {i_swi[5]}]
##set_property IOSTANDARD LVCMOS18 [get_ports {i_swi[6]}]
##set_property IOSTANDARD LVCMOS18 [get_ports {i_swi[7]}]

##LED
#set_property PACKAGE_PIN AM39 [get_ports {o_LED[0]}]
#set_property PACKAGE_PIN AN39 [get_ports {o_LED[1]}]
#set_property PACKAGE_PIN AR37 [get_ports {o_LED[2]}]
#set_property PACKAGE_PIN AT37 [get_ports {o_LED[3]}]
#set_property PACKAGE_PIN AR35 [get_ports {o_LED[4]}]
#set_property PACKAGE_PIN AP41 [get_ports {o_LED[5]}]
#set_property PACKAGE_PIN AP42 [get_ports {o_LED[6]}]
#set_property PACKAGE_PIN AU39 [get_ports {o_LED[7]}]
#set_property IOSTANDARD LVCMOS18 [get_ports {o_LED[0]}]
#set_property IOSTANDARD LVCMOS18 [get_ports {o_LED[1]}]
#set_property IOSTANDARD LVCMOS18 [get_ports {o_LED[2]}]
#set_property IOSTANDARD LVCMOS18 [get_ports {o_LED[3]}]
#set_property IOSTANDARD LVCMOS18 [get_ports {o_LED[4]}]
#set_property IOSTANDARD LVCMOS18 [get_ports {o_LED[5]}]
#set_property IOSTANDARD LVCMOS18 [get_ports {o_LED[6]}]
#set_property IOSTANDARD LVCMOS18 [get_ports {o_LED[7]}]

##SMA cables
#set_property PACKAGE_PIN AN31 [get_ports i_SMA_user_P]
#set_property PACKAGE_PIN AP31 [get_ports o_SMA_user_N]
##set_property IOSTANDARD LVCMOS18 [get_ports i_SMA_user_P]
##set_property IOSTANDARD LVCMOS18 [get_ports o_SMA_user_N]
#set_property IOSTANDARD LVCMOS18 [get_ports i_SMA_user_P]
#set_property IOSTANDARD LVCMOS18 [get_ports o_SMA_user_N]

#set_property PACKAGE_PIN R32      [get_ports o_VREF]
#set_property IOSTANDARD  LVCMOS18 [get_ports o_VREF]



















