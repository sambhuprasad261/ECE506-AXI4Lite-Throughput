clear -all

# The launcher exports the absolute Week_4 path before entering the run directory.
# Jasper GUI top-level commands can execute with no Tcl script context.
if {![info exists ::env(WEEK4_VARIANT)]} {set ::env(WEEK4_VARIANT) buffered}
if {![info exists ::env(JASPER_PROOF_LIMIT)]} {set ::env(JASPER_PROOF_LIMIT) 5m}
if {![info exists ::env(JASPER_COV_LIMIT)]} {set ::env(JASPER_COV_LIMIT) 120s}
source [file join $::env(WEEK4_ROOT) Formal_Apps sources.tcl]

proc jg_load_fpv {args} {
    set sources $::formal_sources
    if {$::variant eq "baseline"} {
        set fifo_bind [file join $::week4_root Assertions axi_lite_fifo_sva.sv]
        set sources [lsearch -all -inline -not -exact $sources $fifo_bind]
    }
    analyze -sv12 {*}$::formal_defines {*}$sources
    elaborate -top axi_lite_fpv {*}$args
    clock aclk
    # Initialize through boot reset. Warm reset remains a formal input.
    reset -expression {~boot_resetn}
}

proc jg_analyze_rtl {} {
    analyze -sv12 {*}$::dut_sources
}

proc jg_dut_clock_reset {} {
    clock aclk
    reset -expression {~aresetn}
}

proc jg_write_report {command} {
    if {[catch {{*}$command} message]} {
        set note [open report_export.error.txt w]
        puts $note $message
        close $note
        puts stderr "Jasper report export failed. Check run.log and report_export.error.txt."
        report
    }
}

proc jg_done {app} {
    puts "WEEK4_FORMAL_REPORTS_READY $app $::variant"
}
