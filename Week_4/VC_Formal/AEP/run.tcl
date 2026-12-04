source [file join $::env(WEEK4_ROOT) VC_Formal common.tcl]
vcf_application AEP
set_fml_var fml_aep_unique_name true
write_sv_filelist dut_sources.f $dut_sources
read_file -top $dut_top -format sverilog -aep all -vcs {-f dut_sources.f}
save_single_reset aresetn

check_fv -block
redirect -file aep_results.rpt {report_fv -list}
redirect -file aep_details.rpt {report_fv -verbose}
puts "WEEK4_FORMAL_REPORTS_READY AEP $variant"
