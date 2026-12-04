`timescale 1ns/1ps

package axi_lite_env_pkg;
    import uvm_pkg::*;
    import axi_lite_agent_pkg::*;
    import axi_lite_scoreboard_pkg::*;
    import axi_lite_coverage_pkg::*;
    `include "uvm_macros.svh"

    class axi_week3_env extends uvm_env;
        `uvm_component_utils(axi_week3_env)

        axi_lite_agent agent;
        axi_lite_scoreboard scoreboard;
        axi_lite_coverage coverage;

        function new(string name, uvm_component parent);
            super.new(name, parent);
        endfunction

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            agent = axi_lite_agent::type_id::create("agent", this);
            scoreboard = axi_lite_scoreboard::type_id::create("scoreboard", this);
            coverage = axi_lite_coverage::type_id::create("coverage", this);
        endfunction

        function void connect_phase(uvm_phase phase);
            super.connect_phase(phase);
            agent.monitor.samples.connect(scoreboard.samples);
            scoreboard.coverage_events.connect(coverage.analysis_export);
        endfunction
    endclass
endpackage
