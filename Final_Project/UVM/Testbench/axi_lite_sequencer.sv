`timescale 1ns/1ps

package axi_lite_sequencer_pkg;
    import uvm_pkg::*;
    import axi_lite_plan_pkg::*;
    `include "uvm_macros.svh"

    class axi_lite_sequencer extends uvm_sequencer #(axi_lite_plan);
        `uvm_component_utils(axi_lite_sequencer)

        function new(string name, uvm_component parent);
            super.new(name, parent);
        endfunction
    endclass
endpackage
