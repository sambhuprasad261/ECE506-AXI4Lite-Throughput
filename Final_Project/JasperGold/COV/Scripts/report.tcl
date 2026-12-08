# The coverage GUI contains the measured COI, stimuli, proof, and bound views.
jg_write_report {report -summary -force -result -file formal_results.rpt}
if {[catch {check_cov -report -type bounded} message]} {
    puts stderr "Optional COV bounded report unavailable: $message"
}
jg_done COV
