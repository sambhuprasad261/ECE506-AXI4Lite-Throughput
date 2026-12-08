source [file join $::env(FINAL_PROJECT_ROOT) Tools Formal sources.tcl]

proc vcf_application {mode} {
    set_fml_appmode $mode
    set_fml_var fml_max_time $::env(VCF_PROOF_LIMIT)
}

proc save_single_reset {reset} {
    create_clock aclk -period 10
    create_reset $reset -sense low
    sim_run -stable
    sim_save_reset
}
