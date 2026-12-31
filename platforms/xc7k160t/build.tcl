# Device-only K7 preset. No pins, MIG or bitstream.
if {$argc < 2 || $argc > 4} { error "expected RTL_DIR OUT_DIR ?PERIOD_NS? ?rtl|synth?" }
set argv [linsert $argv 1 xc7k160tffg676-2]
set argc [llength $argv]
source [file join [file dirname [info script]] .. device synth.tcl]
