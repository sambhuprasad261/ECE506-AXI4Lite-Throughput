# Project inputs shared by VC Formal and JasperGold.
set project_root [file normalize $::env(FINAL_PROJECT_ROOT)]
set variant $::env(FINAL_VARIANT)
if {$variant ni {baseline buffered}} {error "Select baseline or buffered."}
set dut_top axi_lite_$variant

proc source_paths {root paths} {
    set sources {}
    foreach path $paths {
        set absolute [file join $root $path]
        if {![file isfile $absolute]} {error "Missing source $absolute"}
        lappend sources $absolute
    }
    return $sources
}

set dut_paths [list RTL/$dut_top.sv]
set formal_defines {}
set assertion_paths {Assertions/axi_lite_dut.sv Assertions/axi_lite_protocol_sva.sv}
if {$variant eq "buffered"} {
    set dut_paths [linsert $dut_paths 0 RTL/fifo2.sv]
    lappend assertion_paths Assertions/axi_lite_fifo_sva.sv
    lappend formal_defines +define+AXI_FPV_BUFFERED
}
set dut_sources [source_paths $project_root $dut_paths]
set model_sources [source_paths $project_root {Verification_Models/axi_lite_reference.sv}]
set fpv_sources [source_paths $project_root [concat $assertion_paths {Verification_Models/axi_lite_fpv.sv}]]
set formal_sources [concat $dut_sources $model_sources $fpv_sources]

proc write_sv_filelist {name sources {defines {}}} {
    set output [open $name w]
    foreach define $defines {puts $output $define}
    foreach source $sources {puts $output [format {"%s"} $source]}
    close $output
}

proc formal_done {app} {
    set marker "FORMAL_REPORTS_READY $app $::variant"
    set output [open [file join $::env(FORMAL_RUN_DIR) run.complete] w]
    puts $output $marker
    close $output
    puts $marker
}
