source [file join $::env(FINAL_PROJECT_ROOT) VC_Formal Scripts common.tcl]
source [file join $::env(FINAL_PROJECT_ROOT) VC_Formal FPV Scripts reporting.tcl]

vcf_application FPV
set top axi_lite_fpv
if {[info exists ::env(FPV_HARNESS)] && $::env(FPV_HARNESS) eq "pin_model"} {
    set top axi_lite_fpv_pin_model
    set legacy_sources [source_paths $project_root [concat $assertion_paths {
        VC_Formal/FPV/Harness/axi_lite_fpv_pin_model.sv
    }]]
    set formal_sources [concat $dut_sources $legacy_sources]
}
write_sv_filelist fpv_sources.f $formal_sources $formal_defines
read_file -top $top -format sverilog -sva -vcs {-f fpv_sources.f}
save_single_reset boot_resetn
fpv_review_setup

check_fv -block
redirect -file assertions.rpt {report_fv -list -type assert}
redirect -file reachability.rpt {report_fv -list -type cover}
redirect -file proof_details.rpt {report_fv -verbose}

fpv_export_coverage $top $variant
formal_done FPV
