# Run in Vivado batch mode with the intended board attached and powered.
set root [file dirname [file dirname [info script]]]
set bitstream [file join $root build implementation morse_nexys4_top.bit]
if {![file isfile $bitstream]} { error "Run build.tcl first: $bitstream" }
open_hw_manager
connect_hw_server
set targets [get_hw_targets -quiet]
if {[llength $targets] != 1} { error "Expected one connected hardware target, got: $targets" }
open_hw_target [lindex $targets 0]
set devices [get_hw_devices -quiet -filter {PART == xc7a100t}]
if {[llength $devices] != 1} { error "Expected one xc7a100t device, got: $devices" }
set device [lindex $devices 0]
current_hw_device $device
set_property PROGRAM.FILE $bitstream $device
program_hw_devices $device
close_hw_manager
