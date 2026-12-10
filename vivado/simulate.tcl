# Run with Tcl 8.6+ and Vivado's xvlog, xelab and xsim on PATH.
set root [file dirname [file dirname [info script]]]
if {[file pathtype $root] eq "relative"} { set root [file join [pwd] $root] }
set output [file join $root build simulation]
file mkdir $output
set design [lsort [glob -directory [file join $root src] *.v]]
set benches [lsort [glob -directory [file join $root testbenches] *_tb.v]]
cd $output
proc run_tool {tool args} {
    exec {*}[auto_execok $tool] {*}$args >@ stdout 2>@ stderr
}
run_tool xvlog {*}$design {*}$benches
foreach file $benches {
    set top [file rootname [file tail $file]]
    run_tool xelab work.$top -s $top
    set log [file join $output ${top}.log]
    run_tool xsim $top -runall -log $log
    if {$top eq "morse_project_top_tb"} {
        set channel [open $log]
        set trace [read $channel]
        close $channel
        if {![string match {*PASS: Bidirectional UART*} $trace] || [string match {*FAIL:*} $trace]} {
            error "UART integration checks failed. See $log"
        }
    }
}
