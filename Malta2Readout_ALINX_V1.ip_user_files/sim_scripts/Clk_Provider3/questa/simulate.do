onbreak {quit -f}
onerror {quit -f}

vsim -lib xil_defaultlib Clk_Provider3_opt

set NumericStdNoWarnings 1
set StdArithNoWarnings 1

do {wave.do}

view wave
view structure
view signals

do {Clk_Provider3.udo}

run -all

quit -force
