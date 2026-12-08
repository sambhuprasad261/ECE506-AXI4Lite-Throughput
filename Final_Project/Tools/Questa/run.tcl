# Shared Questa entry point for the three verification flows.
proc axi_option {name env_name fallback} {
    if {[info exists ::env($env_name)]} {return $::env($env_name)}
    if {[info exists ::$name]} {return [set ::$name]}
    return $fallback
}

proc axi_questa {root flow} {
    set batch [expr {[axi_option axi_batch AXI_BATCH 0] eq "1"}]
    # Questa requires the design to be unloaded before changing directories.
    # Leave the GUI in the run directory so its waveforms stay available.
    set failed [catch {axi_run $root $flow $batch} message options]
    if {$failed} {
        puts stderr $message
        if {$batch} {quit -f -code 1}
        return -options $options $message
    }
    if {$batch} {quit -f -code 0}
}

proc axi_run {root flow batch} {
    set variant [axi_option axi_variant AXI_VARIANT buffered]
    if {$flow eq "Smoke_Test"} {set variant baseline}
    if {$variant ni {baseline buffered}} {error "Select baseline or buffered."}
    set use_buffered [expr {$variant eq "buffered"}]

    set tag [axi_option axi_run_tag AXI_RUN_TAG "[clock format [clock seconds] -format %Y%m%d_%H%M%S]_[pid]_[clock clicks]"]
    if {![regexp {^[A-Za-z0-9][A-Za-z0-9_.-]*$} $tag]} {error "Invalid run tag."}
    set out [file join $root $flow Results $variant $tag]
    if {$flow eq "UVM"} {
        set test [axi_option axi_test AXI_TEST directed]
        set seed [axi_option axi_seed AXI_SEED 1]
        if {$test ni {smoke directed random}} {error "Select smoke, directed, or random."}
        if {![regexp {^[1-9][0-9]*$} $seed] || $seed > 2147483647} {
            error "Use a seed from 1 to 2147483647."
        }
        set out [file join $out ${test}_$seed]
    }
    if {[file exists [file join $out work]]} {error "Choose a fresh run tag. Output exists in $out"}

    catch {quit -sim}
    file mkdir $out
    cd $out
    transcript file [file join $out transcript.log]
    transcript on
    puts "Starting $flow / $variant"
    puts "Results: $out"
    if {![file isfile modelsim.ini]} {vmap -c}
    vlib work
    vmap work [file join $out work]

    set rtl {}
    foreach source {fifo2.sv axi_lite_baseline.sv axi_lite_buffered.sv} {
        lappend rtl [file join $root RTL $source]
    }
    set wlf [file join $out simulation.wlf]
    switch -exact -- $flow {
        Smoke_Test {
            set top tb_smoke
            set pass_signal test_passed
            vlog -sv -work work [file join $root RTL axi_lite_baseline.sv] \
                [file join $root $flow Testbench $top.sv]
            vsim -voptargs=+acc -wlf $wlf work.$top +TRACE_ALL
        }
        Directed_Comparison {
            set top tb_directed_comparison
            set pass_signal test_passed
            vlog -sv -work work {*}$rtl [file join $root $flow Testbench $top.sv]
            vsim -voptargs=+acc -gUSE_BUFFERED=$use_buffered -wlf $wlf work.$top +TRACE_ALL
        }
        UVM {
            set top tb_axi_uvm
            set pass_signal uvm_passed
            set fifo_sva [file join $root Assertions axi_lite_fifo_sva.sv]
            set filelist [open [file join $root UVM Testbench questa_sources.f] r]
            set files [split [read $filelist] "\n"]
            close $filelist
            set tb_sources {}
            foreach line $files {
                set path [string trim $line]
                if {$path eq ""} {continue}
                set source [file join $root $path]
                if {![file isfile $source]} {error "Missing testbench source $source"}
                if {$source ne $fifo_sva} {lappend tb_sources $source}
            }
            set includes {}
            if {[info exists ::env(UVM_HOME)]} {
                set include_dir [file join $::env(UVM_HOME) src]
                if {![file isfile [file join $include_dir uvm_macros.svh]]} {
                    error "UVM_HOME must contain src/uvm_macros.svh."
                }
                lappend includes +incdir+$include_dir
            }
            vlog -sv -work work +cover=bcesft {*}$rtl
            vlog -sv -sfcu -work work -L mtiUvm {*}$includes {*}$tb_sources
            set tops [list work.$top]
            if {$use_buffered} {
                vlog -sv -mfcu -cuname axi_fifo_bind -work work $fifo_sva
                lappend tops work.axi_fifo_bind
            }
            vsim -coverage -voptargs=+acc -L mtiUvm -gUSE_BUFFERED=$use_buffered \
                 -sv_seed $seed -wlf $wlf {*}$tops +UVM_TESTNAME=axi_uvm_$test
            if {$use_buffered} {
                set fifo_checks [find instances -recursive -bydu axi_lite_fifo_sva]
                if {[llength $fifo_checks] != 3} {
                    error "Expected three bound FIFO assertion instances. Found $fifo_checks"
                }
                puts "FIFO_CHECKS_ELABORATED [llength $fifo_checks]"
            }
        }
        default {error "Unknown simulation flow $flow"}
    }
    onfinish stop
    onbreak {resume}
    if {$flow eq "UVM"} {
        set signals [list sim:/$top/bus/* sim:/$top/$pass_signal]
    } else {
        set signals [list sim:/$top/*]
        vcd file [file join $out simulation.vcd]
        vcd add -r {*}$signals
        vcd on
    }
    log -r {*}$signals
    if {!$batch} {
        view wave
        add wave -r {*}$signals
    }

    run -all
    if {$flow ne "UVM"} {vcd flush}
    set passed [string trim [examine -radix binary sim:/$top/$pass_signal]]
    if {$passed ni {1 1'b1}} {error "Simulation ended without a pass. See $out/transcript.log"}
    if {$flow eq "UVM"} {
        coverage save -testname "${variant}_${test}_$seed" [file join $out coverage.ucdb]
    }
    puts "AXI_SIM_COMPLETE $flow $variant"
    puts "Results: $out"
    if {!$batch} {wave zoom full}
}
