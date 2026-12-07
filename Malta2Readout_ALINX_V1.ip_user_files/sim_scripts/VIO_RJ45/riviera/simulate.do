onbreak {quit -force}
onerror {quit -force}

asim +access +r +m+VIO_RJ45 -L xpm -L xil_defaultlib -L unisims_ver -L unimacro_ver -L secureip -O5 xil_defaultlib.VIO_RJ45 xil_defaultlib.glbl

set NumericStdNoWarnings 1
set StdArithNoWarnings 1

do {wave.do}

view wave
view structure

do {VIO_RJ45.udo}

run -all

endsim

quit -force
