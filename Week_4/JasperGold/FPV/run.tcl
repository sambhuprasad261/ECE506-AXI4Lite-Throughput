source [file join $::env(WEEK4_ROOT) JasperGold common.tcl]

jg_load_fpv
set_prove_time_limit $::env(JASPER_PROOF_LIMIT)
prove -bg -all
wait -all

jg_write_report {report -summary -force -result -file formal_results.rpt}
jg_done FPV
