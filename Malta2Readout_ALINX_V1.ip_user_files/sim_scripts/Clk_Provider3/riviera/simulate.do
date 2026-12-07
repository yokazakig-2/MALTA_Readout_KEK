onbreak {quit -force}
onerror {quit -force}

asim +access +r +m+Clk_Provider3 -L xpm -L xil_defaultlib -L unisims_ver -L unimacro_ver -L secureip -O5 xil_defaultlib.Clk_Provider3 xil_defaultlib.glbl

set NumericStdNoWarnings 1
set StdArithNoWarnings 1

do {wave.do}

view wave
view structure

do {Clk_Provider3.udo}

run -all

endsim

quit -force
