`timescale 1ns/1ps

package axi_week3_directed_pkg;
    import uvm_pkg::*;
    import axi_week3_base_test_pkg::*;
    import axi_week3_base_seq_pkg::*;
    import axi_week3_directed_seq_pkg::*;
    import axi_lite_scoreboard_pkg::*;
    `include "uvm_macros.svh"

    class axi_week3_directed extends axi_week3_base_test;
        `uvm_component_utils(axi_week3_directed)

        function new(string name, uvm_component parent);
            super.new(name, parent);
        endfunction

        function axi_week3_base_seq make_sequence();
            return axi_week3_directed_seq::type_id::create("seq");
        endfunction

        function void check_phase(uvm_phase phase);
            axi_lite_scoreboard sb;
            super.check_phase(phase);
            sb = env.scoreboard;
            if (!sb.saw_aw_only || !sb.saw_w_only || !sb.saw_pending_response || !sb.saw_collision)
                `uvm_error("DIRECTED", "Required reset and collision scenarios were not observed")
            if (buffered && (!sb.saw_aw_depth || !sb.saw_w_depth || !sb.saw_full_stall || !sb.saw_full_reset))
                `uvm_error("DIRECTED", "Required buffered queue scenarios were not observed")
        endfunction
    endclass
endpackage
