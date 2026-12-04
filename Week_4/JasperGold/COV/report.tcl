# Run after coverage measurement. This can also be sourced in a completed GUI run.
jg_write_report {report -summary -force -result -file formal_results.rpt}

# These are gap reports. The GUI coverage summary displays the measured metrics.
foreach coverage_report {
    {check_cov -report -type unreachable -task {<embedded>}}
    {check_cov -report -type bounded}
} {
    if {[catch {{*}$coverage_report} message]} {
        puts stderr "Optional COV gap report unavailable ([lindex $coverage_report 3]): $message"
    }
}

jg_done COV
