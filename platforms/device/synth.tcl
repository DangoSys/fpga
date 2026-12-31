# vivado -mode batch -source synth.tcl -tclargs RTL_DIR PART OUT_DIR ?PERIOD_NS? ?rtl|synth?
if {$argc < 3 || $argc > 5} { error "expected RTL_DIR PART OUT_DIR ?PERIOD_NS? ?rtl|synth?" }
lassign $argv rtl part out period action
if {$period eq ""} { set period 10.0 }
if {$action eq ""} { set action synth }
if {$action ni {rtl synth} || ![string is double -strict $period] || !($period > 0)} {
    error "invalid mode or clock period"
}
set rtl [file normalize $rtl]
set out [file normalize $out]
set files {}
set fp [open [file join $rtl filelist.f] r]
while {[gets $fp line] >= 0} {
    set name [string trim $line]
    if {$name eq ""} { continue }
    set path [file normalize [file join $rtl $name]]
    if {[file dirname $path] ne $rtl || [file extension $path] ni {.v .sv} || ![file isfile $path]} {
        error "unsupported or missing file in filelist.f: $name"
    }
    lappend files $path
}
close $fp
if {[file join $rtl FpgaTop.sv] ni $files || [file join $rtl BBSimHarness.sv] in $files} {
    error "expected an FPGA build of FpgaTop"
}

file mkdir $out
create_project -in_memory -part $part
set_property include_dirs [list $rtl] [current_fileset]
set_property verilog_define {SYNTHESIS BUCKYBALL_DISABLE_DPI} [current_fileset]
read_verilog -sv $files
set opts [list -top FpgaTop -part $part -mode out_of_context]
if {$action eq "rtl"} {
    synth_design -rtl {*}$opts
} else {
    set xdc [file join $out clock.xdc]
    set fp [open $xdc w]
    puts $fp [format {create_clock -name core -period %g [get_ports clock]} $period]
    close $fp
    read_xdc $xdc
    synth_design -flatten_hierarchy rebuilt {*}$opts
    report_utilization -file [file join $out utilization.rpt]
    report_utilization -hierarchical -file [file join $out hierarchy.rpt]
    report_timing_summary -file [file join $out timing.rpt]
}
# Vivado labels empty, input-only simulation observers as black boxes in -rtl.
# Never exempt functional outputs or post-synthesis black boxes.
set observers {AntTraceDPI CTraceDPI ITraceDPI MTraceDPI PMCTraceDPI TrapReport}
set empty {}
foreach cell [get_cells -quiet -hierarchical -filter {IS_BLACKBOX == 1}] {
    set ref [get_property REF_NAME $cell]
    if {$action ne "rtl" || $ref ni $observers ||
        [llength [get_pins -quiet -of_objects $cell -filter {DIRECTION != IN}]]} {
        error "unresolved cell: $cell ($ref)"
    }
    lappend empty $ref
}
if {[llength $empty]} { puts "Empty input-only observers: [lsort -unique $empty]" }
if {$action eq "synth"} { write_checkpoint -force [file join $out FpgaTop.dcp] }
puts "PASS FpgaTop $action $part ([llength $files] sources)"
