# ECE 506 AXI4-Lite area and timing comparison.
# Run through Scripts/run_dc.sh from the Week_4 package.
# Set DC_VARIANT, DC_TARGET_DB, DC_CLOCK_PERIOD, DC_OUTPUT_LOAD, DC_RUN_TAG.
# Timing and load values use the target library's time and capacitance units.

proc required_env {name} {
    if {![info exists ::env($name)] || [string trim $::env($name)] eq ""} {
        error "Set $name before starting Design Compiler."
    }
    return $::env($name)
}

proc positive_value {name} {
    set value [required_env $name]
    if {![regexp {^[0-9]+([.][0-9]+)?$} $value] ||
        [scan $value %f number] != 1 || $number <= 0.0} {
        error "$name must be a positive decimal value."
    }
    return $number
}

proc run_synthesis {} {
    set variant [required_env DC_VARIANT]
    if {$variant ni {baseline buffered}} {
        error "Set DC_VARIANT to baseline or buffered."
    }

    set target_db [file normalize [required_env DC_TARGET_DB]]
    if {[file extension $target_db] ne ".db" ||
        ![file isfile $target_db] || ![file readable $target_db]} {
        error "DC_TARGET_DB must name a readable standard-cell .db file."
    }

    set period [positive_value DC_CLOCK_PERIOD]
    set output_load [positive_value DC_OUTPUT_LOAD]
    set run_tag [required_env DC_RUN_TAG]
    if {![regexp {^[A-Za-z0-9][A-Za-z0-9_.-]*$} $run_tag]} {
        error "DC_RUN_TAG must start with a letter or number and contain only letters, numbers, dots, underscores or hyphens."
    }

    set root [required_env WEEK4_ROOT]
    set rtl_dir [file join $root RTL]
    set top axi_lite_${variant}
    set rtl_files [list [file join $rtl_dir "${top}.sv"]]
    if {$variant eq "buffered"} {
        set rtl_files [linsert $rtl_files 0 [file join $rtl_dir fifo2.sv]]
    }
    foreach source_file $rtl_files {
        if {![file isfile $source_file]} {
            error "Missing RTL file $source_file. Keep the original Week_4 folder structure."
        }
    }

    set out_dir [file join $root Results DC $run_tag $variant]
    set work_dir [file join $out_dir WORK]
    if {[file exists $work_dir]} {
        error "A synthesis run already exists at $out_dir. Choose a fresh DC_RUN_TAG."
    }
    file mkdir $work_dir

    set_app_var target_library [list $target_db]
    set_app_var link_library [list * $target_db]
    define_design_lib WORK -path $work_dir

    if {![analyze -format sverilog -library WORK $rtl_files]} {
        error "SystemVerilog analysis failed for $top."
    }
    elaborate $top -library WORK
    if {[sizeof_collection [get_designs -quiet $top]] != 1} {
        error "SystemVerilog elaboration failed for $top."
    }
    current_design $top
    if {![link]} {
        error "Link failed for $top."
    }
    redirect -file [file join $out_dir check_design.rpt] {
        set design_ok [check_design]
    }
    if {!$design_ok} {
        error "Design checking failed. See [file join $out_dir check_design.rpt]."
    }

    # Fixed comparison assumptions. Use the same settings for both variants.
    set io_budget [expr {0.10 * $period}]
    set input_slew [expr {0.01 * $period}]
    set setup_uncertainty [expr {0.02 * $period}]
    set clock_port [get_ports aclk]
    set reset_port [get_ports aresetn]
    set data_inputs [remove_from_collection [all_inputs] [get_ports {aclk aresetn}]]
    set data_outputs [all_outputs]

    create_clock -name aclk -period $period $clock_port
    set bus_clock [get_clocks aclk]
    set_clock_uncertainty -setup $setup_uncertainty $bus_clock
    set_input_transition $input_slew $data_inputs
    set_input_delay -clock $bus_clock -max $io_budget $data_inputs
    set_input_delay -clock $bus_clock -min 0 $data_inputs
    set_output_delay -clock $bus_clock -max $io_budget $data_outputs
    set_output_delay -clock $bus_clock -min 0 $data_outputs
    set_load $output_load $data_outputs
    # Datapath timing comparison. Reset release timing is out of scope.
    set_false_path -from $reset_port

    if {![compile]} {
        error "Technology mapping failed for $top. Review the DC session log."
    }

    redirect -file [file join $out_dir setup.rpt] {
        puts "DUT: $top"
        puts "Target DB: $target_db"
        puts "Compile command: compile"
        puts "Clock period: $period"
        puts "Maximum input/output delays: $io_budget"
        puts "Minimum input/output delays: 0"
        puts "Input transition: $input_slew"
        puts "Setup uncertainty: $setup_uncertainty"
        puts "Output load: $output_load"
        puts "Timing and load values use target library units."
        puts "Reset input is excluded from normal-operation timing."
        list_libs
        report_design
        report_clock
    }
    redirect -file [file join $out_dir check_timing.rpt] {check_timing}
    redirect -file [file join $out_dir area.rpt] {report_area -hierarchy}
    redirect -file [file join $out_dir cell.rpt] {report_cell}
    redirect -file [file join $out_dir timing_setup.rpt] {
        report_timing -delay_type max -max_paths 10 -significant_digits 4
    }
    redirect -file [file join $out_dir qor.rpt] {report_qor}

    change_names -rules verilog -hierarchy
    write_file -format verilog -hierarchy -output [file join $out_dir "${top}_mapped.v"]
    write_sdc [file join $out_dir "${top}_mapped.sdc"]
    foreach expected_file [list setup.rpt check_timing.rpt area.rpt cell.rpt timing_setup.rpt \
                               qor.rpt "${top}_mapped.v" "${top}_mapped.sdc"] {
        set expected_path [file join $out_dir $expected_file]
        if {![file isfile $expected_path] || [file size $expected_path] == 0} {
            error "Output missing or empty: $expected_path"
        }
    }

    # The course flow also requests power. Default activity gives an estimate.
    set power_failed [catch {
        redirect -file [file join $out_dir power.rpt] {
            puts "Estimated power using the tool's default switching activity."
            set power_result [report_power]
        }
        if {$power_result eq "0"} {
            error "report_power returned a failure status."
        }
    } power_message]
    if {$power_failed} {
        set note [open [file join $out_dir power_status.txt] w]
        puts $note "Power estimate unavailable: $power_message"
        close $note
        puts stderr "WEEK4_DC_POWER_UNAVAILABLE $power_message"
    }

    puts "WEEK4_DC_COMPLETE $variant $out_dir"
}

if {[catch {run_synthesis} message]} {
    puts stderr "WEEK4_DC_ERROR $message"
    exit 1
}
exit 0
