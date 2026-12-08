source [file join $::env(FINAL_PROJECT_ROOT) JasperGold Scripts common.tcl]

set wrapper [file join $project_root JasperGold SEC Model axi_lite_sec.sv]
# Analyze the same interface wrapper separately for spec and implementation.
check_sec -analyze -spec -sv {*}$formal_defines +define+AXI_SEC_SPEC \
    {*}$model_sources $wrapper
check_sec -analyze -imp -sv {*}$formal_defines {*}$dut_sources $wrapper
check_sec -elaborate -spec -top axi_lite_sec
check_sec -elaborate -imp -top axi_lite_sec

check_sec -setup -exclude_undriven_mapping
clock -clear
clock -infer
reset -expression ~aresetn ~axi_lite_sec_imp.aresetn
check_sec -interface -task {<embedded>}

check_sec -prove -bg
wait -all

jg_write_report {check_sec -summary -task {<embedded>} -outfile formal_results.rpt}
jg_done SEC
