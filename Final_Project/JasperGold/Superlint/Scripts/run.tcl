source [file join $::env(FINAL_PROJECT_ROOT) JasperGold Scripts common.tcl]

check_superlint -init
jg_analyze_rtl
config_rtlds -rule -enable -category {
    SIM_SYNTH
    SYNTHESIS
    AUTO_FORMAL_OVERFLOW
    AUTO_FORMAL_BUS
    AUTO_FORMAL_CASE
    AUTO_FORMAL_COMBO_LOOP
    AUTO_FORMAL_X_ASSIGNMENT
    AUTO_FORMAL_ASSERTION_CODING
}
elaborate -top $dut_top
jg_dut_clock_reset

check_superlint -extract
check_superlint -prove

jg_write_report {report -summary -force -result -file formal_results.rpt}
jg_done Superlint
