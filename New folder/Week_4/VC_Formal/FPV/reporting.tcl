# Source this file in an already loaded FPV session to review or retry reports.
# Optional reports never replace proof and cover results.
proc fpv_report_diagnostic {report message} {
    set path [file rootname $report].error.txt
    set output [open $path w]
    puts $output $message
    close $output
    puts "WARNING: $report unavailable. See [file normalize $path]"
}

proc fpv_redirect_report {report command} {
    set temporary [file normalize ".[file tail $report].[pid].tmp"]
    set status [catch {redirect -file $temporary $command} result options]
    if {$status != 0} {
        file delete -force $temporary
        return -options $options $result
    }
    if {![file isfile $temporary] || [file size $temporary] == 0} {
        file delete -force $temporary
        error "VC Formal returned an empty report."
    }
    file rename -force $temporary $report
    file delete -force [file rootname $report].error.txt
}

proc fpv_review_setup {} {
    if {[catch {
        check_fv_setup -block
        fpv_redirect_report setup.rpt {report_fv_setup -list}
    } message]} {
        fpv_report_diagnostic setup.rpt $message
    } else {
        puts "Review reset and clock diagnostics in [file normalize setup.rpt]"
    }
}

proc fpv_export_coi {variant} {
    if {$variant ni {baseline buffered}} {error "Use baseline or buffered"}
    set instance axi_lite_fpv.dut.g_${variant}.impl
    set attempts [list \
        "axi_lite_${variant}:$instance" \
        "axi_lite_fpv"]
    set failures {}
    foreach scope $attempts {
        set command [list report_assertion_density -top $scope -structural -list_uncovered]
        if {[catch {fpv_redirect_report coi.rpt $command} message]} {
            lappend failures "$scope: $message"
            continue
        }
        set note [open coi_scope.txt w]
        puts $note "Structural COI scope: $scope"
        if {$scope eq "axi_lite_fpv"} {
            puts $note "This report covers the full FPV harness, including the reference model."
        }
        close $note
        puts "Structural COI scope: $scope"
        return
    }
    fpv_report_diagnostic coi.rpt [join $failures "\n"]
}

proc fpv_export_coverage {variant} {
    fpv_export_coi $variant
    if {[catch {
        set proven [get_props -usage assert -status proven]
        if {$proven eq ""} {error "No proven assertions are available for proof-core analysis."}
        compute_formal_core -property $proven -block
        fpv_redirect_report proof_core.rpt \
            [list report_formal_core -property $proven -union -comb -verbose]
    } message]} {
        fpv_report_diagnostic proof_core.rpt $message
    }
}
