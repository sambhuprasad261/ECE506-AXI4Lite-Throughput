source [file join $::env(WEEK4_ROOT) JasperGold common.tcl]

check_cov -init
jg_load_fpv -create_related_covers {precondition witness}
set_prove_time_limit $::env(JASPER_PROOF_LIMIT)
# Run in the foreground so coverage starts after proof finishes.
prove -all

# These types select measurements. Text gap reports use different types.
set coverage_types {coi stimuli proof bound}
check_cov -measure -type $coverage_types -time_limit $::env(JASPER_COV_LIMIT)
source [file join $week4_root JasperGold COV report.tcl]
