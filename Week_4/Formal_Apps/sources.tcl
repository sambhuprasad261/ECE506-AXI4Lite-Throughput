# Shared project paths. Launch through Formal_Apps/run.sh.
set week4_root $::env(WEEK4_ROOT)
set variant $::env(WEEK4_VARIANT)
if {$variant ni {baseline buffered}} {error "Use baseline or buffered"}
set dut_top axi_lite_$variant

proc source_paths {root relative_paths} {
    set paths {}
    foreach path $relative_paths {
        set source_path [file join $root $path]
        if {![file isfile $source_path]} {error "Missing source file $source_path"}
        lappend paths $source_path
    }
    return $paths
}

set dut_paths [list RTL/$dut_top.sv]
if {$variant eq "buffered"} {set dut_paths [linsert $dut_paths 0 RTL/fifo2.sv]}
set dut_sources [source_paths $week4_root $dut_paths]

set formal_sources [source_paths $week4_root {
    RTL/fifo2.sv RTL/axi_lite_baseline.sv RTL/axi_lite_buffered.sv
    Assertions/axi_lite_dut.sv Assertions/axi_lite_protocol_sva.sv
    Assertions/axi_lite_fifo_sva.sv Formal_Apps/axi_lite_reference.sv Formal_Apps/axi_lite_fpv.sv
}]
set model_sources [source_paths $week4_root {Formal_Apps/axi_lite_reference.sv}]
set formal_defines {}
if {$variant eq "buffered"} {lappend formal_defines +define+AXI_FPV_BUFFERED}

proc write_sv_filelist {name sources {defines {}}} {
    set output [open $name w]
    foreach define $defines {puts $output $define}
    foreach source_file $sources {puts $output [format {"%s"} $source_file]}
    close $output
}

