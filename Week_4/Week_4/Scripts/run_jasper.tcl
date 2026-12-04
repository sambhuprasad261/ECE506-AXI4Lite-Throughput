# Invoke with Scripts/run_formal.sh jasper in a separate directory per design.
clear -all
source [file join $::env(WEEK4_ROOT) Scripts formal_sources.tcl]
analyze -sv12 {*}$formal_defines {*}$formal_sources
elaborate -top axi_lite_fpv
clock aclk
reset -expression {!boot_resetn}

set_prove_time_limit $::env(JASPER_PROOF_LIMIT)
prove -all
report -results -file formal_results.rpt
report -summary
puts "WEEK4_FPV_REPORTS_READY jasper $variant"
