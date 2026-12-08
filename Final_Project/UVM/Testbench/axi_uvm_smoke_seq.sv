`timescale 1ns/1ps

package axi_uvm_smoke_seq_pkg;
    import uvm_pkg::*;
    import axi_uvm_base_seq_pkg::*;
    `include "uvm_macros.svh"

    class axi_uvm_smoke_seq extends axi_uvm_base_seq;
        `uvm_object_utils(axi_uvm_smoke_seq)

        function new(string name = "axi_uvm_smoke_seq");
            super.new(name);
        endfunction

        task body();
            run_smoke();
        endtask
    endclass
endpackage
