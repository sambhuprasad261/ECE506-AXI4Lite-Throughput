source [file join $::env(WEEK4_ROOT) VC_Formal common.tcl]
vcf_application SEQ
write_sv_filelist spec_sources.f $model_sources $formal_defines
write_sv_filelist impl_sources.f $dut_sources
analyze -format sverilog -library spec -vcs {-f spec_sources.f}
analyze -format sverilog -library impl -vcs {-f impl_sources.f}
elaborate_seq -spectop axi_lite_reference -impltop $dut_top

# Use identical stimulus but compare output payload only when AXI marks it valid.
map_by_name -input
create_clock spec.aclk -period 10
create_clock impl.aclk -period 10
create_reset spec.aresetn -sense low
create_reset impl.aresetn -sense low

fvassert seq_write_ready -expr {@(posedge impl.aclk)
    disable iff (!spec.aresetn || !impl.aresetn)
    {spec.awready, spec.wready} == {impl.awready, impl.wready}}
fvassert seq_read_ready -expr {@(posedge impl.aclk)
    disable iff (!spec.aresetn || !impl.aresetn)
    spec.arready == impl.arready}
fvassert seq_response_valid -expr {@(posedge impl.aclk)
    disable iff (!spec.aresetn || !impl.aresetn)
    {spec.bvalid, spec.rvalid} == {impl.bvalid, impl.rvalid}}
fvassert seq_write_response -expr {@(posedge impl.aclk)
    disable iff (!spec.aresetn || !impl.aresetn)
    spec.bvalid |-> impl.bvalid && spec.bresp == impl.bresp}
fvassert seq_read_response -expr {@(posedge impl.aclk)
    disable iff (!spec.aresetn || !impl.aresetn)
    spec.rvalid |-> impl.rvalid && {spec.rresp, spec.rdata} == {impl.rresp, impl.rdata}}

sim_run -stable
sim_save_reset
redirect -file seq_mappings.rpt {report_seq_mappings}
check_fv -block
redirect -file seq_results.rpt {report_fv -list -type assert}
redirect -file seq_details.rpt {report_fv -verbose}
puts "WEEK4_FORMAL_REPORTS_READY SEQ $variant"
