source [file join $::env(FINAL_PROJECT_ROOT) VC_Formal Scripts common.tcl]
vcf_application SEQ
set spec_top axi_lite_reference
set spec_sources $model_sources
set spec_defines $formal_defines
set impl_sources $dut_sources
set impl_options {-f impl_sources.f}
if {[info exists ::env(SEQ_NETLIST)] && $::env(SEQ_NETLIST) ne ""} {
    # Compare the selected RTL with its newly generated DC netlist.
    set spec_top $dut_top
    set spec_sources $dut_sources
    set spec_defines {}
    set impl_sources [source_paths $project_root [list $::env(SEQ_CELLS) $::env(SEQ_NETLIST)]]
    set impl_options {+nospecify -f impl_sources.f}
}
write_sv_filelist spec_sources.f $spec_sources $spec_defines
write_sv_filelist impl_sources.f $impl_sources
analyze -format sverilog -library spec -vcs {-f spec_sources.f}
analyze -format sverilog -library impl -vcs $impl_options
elaborate_seq -spectop $spec_top -impltop $dut_top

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
formal_done SEQ
