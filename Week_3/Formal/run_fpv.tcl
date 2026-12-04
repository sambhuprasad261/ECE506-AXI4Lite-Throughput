# Invoked by Scripts/run_formal.sh with a separate working directory per design.
set root $::env(WEEK3_ROOT)
set variant $::env(WEEK3_VARIANT)
if {$variant ni {baseline buffered}} {error "Use baseline or buffered"}
set design axi_lite_$variant

set filelist [open week3_sources.f w]
if {$variant eq "buffered"} {puts $filelist "+define+AXI_FPV_BUFFERED"}
foreach path {RTL/fifo2.sv RTL/axi_lite_baseline.sv RTL/axi_lite_buffered.sv
              Assertions/axi_lite_dut.sv Assertions/axi_lite_protocol_sva.sv
              Assertions/axi_lite_fifo_sva.sv Formal/axi_lite_fpv.sv} {
    set source_file [file join $root $path]
    if {![file isfile $source_file]} {
        close $filelist
        error "Missing source file: $source_file"
    }
    puts $filelist [format {"%s"} $source_file]
}
close $filelist

set_fml_appmode FPV
set_fml_var fml_max_time $::env(WEEK3_FORMAL_LIMIT)
read_file -top axi_lite_fpv -format sverilog -sva -vcs {-f week3_sources.f}
create_clock aclk -period 10
create_reset boot_resetn -low
sim_run -stable
sim_save_reset

redirect -file coi.rpt {report_assertion_density -top $design -structural -list_uncovered}
check_fv -block
redirect -file assertions.rpt {report_fv -list -type assert}
redirect -file reachability.rpt {report_fv -list -type cover}
redirect -file proof_details.rpt {report_fv -verbose}

set proven [get_props -usage assert -status proven]
if {[sizeof_collection $proven] > 0} {
    compute_formal_core -property $proven -block
    redirect -file proof_core.rpt {report_formal_core -union -comb -verbose}
} else {
    set note [open proof_core.rpt w]
    puts $note "No proven assertions available for proof-core analysis."
    close $note
}

puts "WEEK3_FPV_REPORTS_READY"
