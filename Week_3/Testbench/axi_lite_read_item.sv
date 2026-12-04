`timescale 1ns/1ps

package axi_lite_read_item_pkg;
    import uvm_pkg::*;
    `include "uvm_macros.svh"

    class axi_lite_read_item extends uvm_sequence_item;
        `uvm_object_utils(axi_lite_read_item)

        rand bit [7:0] addr;
        rand int unsigned ar_at;

        function new(string name = "axi_lite_read_item");
            super.new(name);
        endfunction
    endclass
endpackage
