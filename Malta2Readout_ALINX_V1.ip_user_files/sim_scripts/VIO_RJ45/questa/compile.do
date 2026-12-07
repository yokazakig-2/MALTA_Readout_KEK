vlib questa_lib/work
vlib questa_lib/msim

vlib questa_lib/msim/xpm
vlib questa_lib/msim/xil_defaultlib

vmap xpm questa_lib/msim/xpm
vmap xil_defaultlib questa_lib/msim/xil_defaultlib

vlog -work xpm  -incr -mfcu -sv "+incdir+../../../../Malta2Readout_ALINX_V1.gen/sources_1/ip/VIO_RJ45/hdl/verilog" "+incdir+../../../../Malta2Readout_ALINX_V1.gen/sources_1/ip/VIO_RJ45/hdl" \
"C:/Xilinx/Vivado/2021.1/data/ip/xpm/xpm_cdc/hdl/xpm_cdc.sv" \
"C:/Xilinx/Vivado/2021.1/data/ip/xpm/xpm_memory/hdl/xpm_memory.sv" \

vcom -work xpm  -93 \
"C:/Xilinx/Vivado/2021.1/data/ip/xpm/xpm_VCOMP.vhd" \

vcom -work xil_defaultlib  -93 \
"../../../../Malta2Readout_ALINX_V1.gen/sources_1/ip/VIO_RJ45/sim/VIO_RJ45.vhd" \

vlog -work xil_defaultlib \
"glbl.v"

