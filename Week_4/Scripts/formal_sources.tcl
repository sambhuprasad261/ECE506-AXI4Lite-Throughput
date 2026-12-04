# Shared inputs and variant selection for both formal tools.
set week4_root $::env(WEEK4_ROOT)
set variant $::env(WEEK4_VARIANT)
if {$variant ni {baseline buffered}} {error "Use baseline or buffered"}
set formal_sources {}
foreach path {
    RTL/fifo2.sv
    RTL/axi_lite_baseline.sv
    RTL/axi_lite_buffered.sv
    Assertions/axi_lite_dut.sv
    Assertions/axi_lite_protocol_sva.sv
    Assertions/axi_lite_fifo_sva.sv
    Formal/axi_lite_fpv.sv
} {
    set source_path [file join $week4_root $path]
    if {![file isfile $source_path]} {error "Missing source file $source_path"}
    lappend formal_sources $source_path
}
set formal_defines {}
if {$variant eq "buffered"} {lappend formal_defines +define+AXI_FPV_BUFFERED}
