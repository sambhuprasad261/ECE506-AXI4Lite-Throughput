source [file join $::env(WEEK4_ROOT) VC_Formal common.tcl]
vcf_application FXP
write_sv_filelist dut_sources.f $dut_sources
read_file -top $dut_top -format sverilog -vcs {-f dut_sources.f}
save_single_reset aresetn

fxp_generate -type {uninit xassign oba undef undriven}
fxp_assume -injectx -name idle_awaddr_x -condition {aresetn && !awvalid} awaddr
fxp_assume -injectx -name idle_wdata_x -condition {aresetn && !wvalid} wdata
fxp_assume -injectx -name idle_wstrb_x -condition {aresetn && !wvalid} wstrb
fxp_assume -injectx -name idle_araddr_x -condition {aresetn && !arvalid} araddr

foreach control {awready wready arready bvalid rvalid} {
    fxp_assert -name known_$control -condition {aresetn} $control
}
fxp_assert -name valid_bresp_known -condition {aresetn && bvalid} bresp
fxp_assert -name valid_rresp_known -condition {aresetn && rvalid} rresp
fxp_assert -name valid_rdata_known -condition {aresetn && rvalid} rdata

check_fv -block
redirect -file fxp_results.rpt {report_fv -list}
redirect -file fxp_details.rpt {report_fv -verbose}
puts "WEEK4_FORMAL_REPORTS_READY FXP $variant"
