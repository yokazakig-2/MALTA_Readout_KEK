onbreak {quit -f}
onerror {quit -f}

vsim -lib xil_defaultlib VIO_RJ45_opt

set NumericStdNoWarnings 1
set StdArithNoWarnings 1

do {wave.do}

view wave
view structure
view signals

do {VIO_RJ45.udo}

run -all

quit -force
