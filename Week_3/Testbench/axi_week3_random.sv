`timescale 1ns/1ps

package axi_week3_random_pkg;
    import uvm_pkg::*;
    import axi_week3_base_test_pkg::*;
    import axi_week3_base_seq_pkg::*;
    import axi_week3_random_seq_pkg::*;
    `include "uvm_macros.svh"

    class axi_week3_random extends axi_week3_base_test;
        `uvm_component_utils(axi_week3_random)

        function new(string name, uvm_component parent);
            super.new(name, parent);
        endfunction

        function axi_week3_base_seq make_sequence();
            return axi_week3_random_seq::type_id::create("seq");
        endfunction
    endclass
endpackage
