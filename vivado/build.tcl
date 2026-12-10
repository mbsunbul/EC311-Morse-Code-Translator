# Run in Vivado batch mode. A fresh in-memory project is built on every run.
set root [file dirname [file dirname [info script]]]
set output [file join $root build implementation]
file mkdir $output
create_project -in_memory -part xc7a100tcsg324-1
read_verilog [lsort [glob -directory [file join $root src] *.v]]
read_xdc [file join $root constraints morse_nexys4.xdc]
set_property top morse_nexys4_top [current_fileset]
synth_design -top morse_nexys4_top -part xc7a100tcsg324-1
opt_design
place_design
route_design
report_route_status -file [file join $output route_status.rpt]
report_utilization -file [file join $output utilization.rpt]
report_timing_summary -file [file join $output timing_summary.rpt]
report_drc -file [file join $output drc.rpt]
write_bitstream -force [file join $output morse_nexys4_top.bit]
