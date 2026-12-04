source [file join $::env(WEEK4_ROOT) VC_Formal common.tcl]
vcf_application COV
write_sv_filelist dut_sources.f $dut_sources
read_file -top $dut_top -format sverilog -cov line+cond \
    -vcs {-cm_cond allops -f dut_sources.f}
save_single_reset aresetn

check_fv -block
redirect -file cov_reachability.rpt {report_fv -list}
redirect -file cov_details.rpt {report_fv -verbose}
puts "WEEK4_FORMAL_REPORTS_READY COV $variant"
