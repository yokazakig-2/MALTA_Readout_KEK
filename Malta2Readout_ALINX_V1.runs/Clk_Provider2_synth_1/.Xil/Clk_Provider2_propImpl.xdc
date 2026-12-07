set_property SRC_FILE_INFO {cfile:c:/Users/yokazaki/Desktop/AXKU040/Malta2Readout_ALINX_2025Nov/Malta2Readout_ALINX_V1.srcs/sources_1/ip/Clk_Provider2/Clk_Provider2/Clk_Provider2.xdc rfile:../../../Malta2Readout_ALINX_V1.srcs/sources_1/ip/Clk_Provider2/Clk_Provider2/Clk_Provider2.xdc id:1 order:EARLY scoped_inst:inst} [current_design]
current_instance inst
set_property src_info {type:SCOPED_XDC file:1 line:57 export:INPUT save:INPUT read:READ} [current_design]
set_input_jitter [get_clocks -of_objects [get_ports clk_in1]] 0.050
