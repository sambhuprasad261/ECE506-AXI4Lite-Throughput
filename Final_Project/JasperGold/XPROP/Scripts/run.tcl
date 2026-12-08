source [file join $::env(FINAL_PROJECT_ROOT) JasperGold Scripts common.tcl]

jg_analyze_rtl
check_xprop -init
elaborate -top $dut_top
jg_dut_clock_reset

check_xprop -init_all_control true -init_all_data true -init_index true
task -create XPROP -set
set_xprop_use_internal_undriven on -task XPROP
set_xprop_use_reset_state on -task XPROP

check_xprop -create -clocks_and_resets -task XPROP
check_xprop -create -control -task XPROP -create_precondition_cover
check_xprop -create -data    -task XPROP -create_precondition_cover
check_xprop -create -index   -task XPROP -create_precondition_cover
check_xprop -create -outputs -task XPROP
check_xprop -create -flops_with_reset_pin -task XPROP -include_sync_resets

check_xprop -prove -task XPROP -bg
wait -all

jg_write_report {report -summary -force -result -file formal_results.rpt}
jg_done XPROP
