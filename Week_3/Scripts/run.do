# Usage in the Questa Transcript from Week_3: do Scripts/run.do
# Defaults: buffered, directed, seed 1. Set week3_variant, week3_test,
# or week3_seed in the Transcript to change that run.

proc week3_option {variable environment fallback} {
    if {[info exists ::env($environment)]} {return $::env($environment)}
    if {[info exists ::$variable]} {return [set ::$variable]}
    return $fallback
}

proc week3_run {batch} {
    set root [pwd]
    if {![file isfile [file join $root Testbench tb_week3.sv]]} {
        set root [file join $root Week_3]
    }
    if {![file isfile [file join $root Testbench tb_week3.sv]]} {
        error "Change Questa's directory to Week_3 and run: do Scripts/run.do"
    }

    set variant [week3_option week3_variant WEEK3_VARIANT buffered]
    set test [week3_option week3_test WEEK3_TEST directed]
    set seed [week3_option week3_seed WEEK3_SEED 1]
    if {$variant ni {baseline buffered}} {error "Use baseline or buffered"}
    if {$test ni {smoke directed random}} {error "Use smoke, directed, or random"}
    if {![regexp {^[1-9][0-9]*$} $seed] || $seed > 2147483647} {
        error "Use a seed in 1..2147483647"
    }
    set use_buffered [expr {$variant eq "buffered"}]
    set name "questa_${variant}_${test}_${seed}"
    if {!$batch} {append name "_gui"}
    set results [file join $root Results]
    set output [file join $results $name]
    set rtl [file join $root RTL]
    set tb_filelist [file join $root Testbench questa_sources.f]
    if {![file isfile $tb_filelist]} {error "Missing testbench file list: $tb_filelist"}
    set rtl_sources [list [file join $rtl fifo2.sv] \
                          [file join $rtl axi_lite_baseline.sv] \
                          [file join $rtl axi_lite_buffered.sv]]
    set files [open $tb_filelist r]
    set fifo_sva [file join $root Assertions axi_lite_fifo_sva.sv]
    set tb_sources {}
    foreach line [split [read $files] "\n"] {
        set path [string trim $line]
        if {$path ne ""} {
            set source [file join $root $path]
            if {$source ne $fifo_sva} {lappend tb_sources $source}
        }
    }
    close $files
    foreach source [concat $rtl_sources $tb_sources [list $fifo_sva]] {
        if {![file isfile $source]} {error "Missing source file: $source"}
    }

    catch {quit -sim}
    cd $root
    file mkdir $results
    if {![file exists modelsim.ini]} {vmap -c}
    if {![file isdirectory work]} {vlib work}
    vmap work [file join $root work]

    set includes {}
    if {[info exists ::env(UVM_HOME)] &&
        [file isfile [file join $::env(UVM_HOME) src uvm_macros.svh]]} {
        lappend includes +incdir+[file join $::env(UVM_HOME) src]
    }
    vlog -sv -work work +cover=bcesft {*}$rtl_sources
    vlog -sv -sfcu -work work -L mtiUvm {*}$includes {*}$tb_sources

    set tops {work.tb_week3}
    if {$use_buffered} {
        # Explicitly elaborate the $unit-scoped FIFO bind in Questa.
        vlog -sv -mfcu -cuname week3_fifo_bind -work work $fifo_sva
        lappend tops work.week3_fifo_bind
    }

    vsim -coverage -voptargs=+acc -L mtiUvm -gUSE_BUFFERED=$use_buffered \
        -sv_seed $seed -wlf $output.wlf {*}$tops +UVM_TESTNAME=axi_week3_$test
    onfinish stop
    onbreak {resume}
    transcript file $output.log
    transcript on
    puts "Week 3 $variant / $test / seed $seed"
    puts "Transcript: $output.log"

    if {$use_buffered} {
        set fifo_checks [find instances -recursive -bydu axi_lite_fifo_sva]
        if {[llength $fifo_checks] != 3} {
            error "Expected three FIFO assertion instances, found [llength $fifo_checks]: $fifo_checks"
        }
        puts "WEEK3_FIFO_CHECKS_ELABORATED [llength $fifo_checks]"
    }

    log -r sim:/tb_week3/bus/*
    log sim:/tb_week3/aclk sim:/tb_week3/week3_passed
    if {!$batch} {
        view wave
        add wave -r sim:/tb_week3/bus/*
        add wave sim:/tb_week3/week3_passed
    }
    run -all
    set passed [string trim [examine -radix binary sim:/tb_week3/week3_passed]]
    if {$passed ne "1" && $passed ne "1'b1"} {
        error "Week 3 did not pass. See $output.log"
    }
    coverage save -testname $name $output.ucdb
    puts "Saved UCDB: $output.ucdb"
    if {!$batch} {wave zoom full}
}

set week3_batch_mode [expr {[week3_option week3_batch WEEK3_BATCH 0] eq "1"}]
if {[catch {week3_run $week3_batch_mode} week3_error]} {
    puts stderr $week3_error
    if {$week3_batch_mode} {quit -f -code 1}
    error $week3_error
}
if {$week3_batch_mode} {quit -f -code 0}

