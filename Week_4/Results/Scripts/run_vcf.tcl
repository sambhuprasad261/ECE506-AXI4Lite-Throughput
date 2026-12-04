# Invoke with Scripts/run_formal.sh vcf in a separate directory per design.
source [file join $::env(WEEK4_ROOT) Scripts formal_sources.tcl]

set filelist [open week4_sources.f w]
foreach define $formal_defines {puts $filelist $define}
foreach source_file $formal_sources {puts $filelist [format {"%s"} $source_file]}
close $filelist

set_fml_appmode FPV
set_fml_var fml_max_time $::env(VCF_PROOF_LIMIT)
read_file -top axi_lite_fpv -format sverilog -sva -vcs {-f week4_sources.f}
create_clock aclk -period 10
create_reset boot_resetn -sense low
sim_run -stable
sim_save_reset

check_fv -block
redirect -file assertions.rpt {report_fv -list -type assert}
redirect -file reachability.rpt {report_fv -list -type cover}
redirect -file proof_details.rpt {report_fv -verbose}
redirect -file coi.rpt {
    report_assertion_density -top axi_lite_$variant -structural -list_uncovered
}
set proven [get_props -usage assert -status proven]
if {$proven ne ""} {
    compute_formal_core -property $proven -block
    redirect -file proof_core.rpt {
        report_formal_core -property $proven -union -comb -verbose
    }
} else {
    set note [open proof_core.rpt w]
    puts $note "No proven assertions available for proof-core analysis."
    close $note
}

puts "WEEK4_FPV_REPORTS_READY vcf $variant"
