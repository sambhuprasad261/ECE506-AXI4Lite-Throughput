source [file join $::env(WEEK4_ROOT) VC_Formal common.tcl]
source [file join $::env(WEEK4_ROOT) VC_Formal FPV reporting.tcl]

vcf_application FPV
write_sv_filelist fpv_sources.f $formal_sources $formal_defines
read_file -top axi_lite_fpv -format sverilog -sva -vcs {-f fpv_sources.f}
save_single_reset boot_resetn
fpv_review_setup

check_fv -block
redirect -file assertions.rpt {report_fv -list -type assert}
redirect -file reachability.rpt {report_fv -list -type cover}
redirect -file proof_details.rpt {report_fv -verbose}

fpv_export_coverage $variant
puts "WEEK4_FORMAL_REPORTS_READY FPV $variant"
