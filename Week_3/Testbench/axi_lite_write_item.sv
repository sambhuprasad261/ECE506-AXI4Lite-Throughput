`timescale 1ns/1ps

package axi_lite_write_item_pkg;
    import uvm_pkg::*;
    `include "uvm_macros.svh"

    class axi_lite_write_item extends uvm_sequence_item;
        `uvm_object_utils(axi_lite_write_item)

        rand bit [7:0] addr;
        rand bit [31:0] data;
        rand bit [3:0] strobe;
        rand int unsigned aw_at, w_at;

        function new(string name = "axi_lite_write_item");
            super.new(name);
        endfunction
    endclass
endpackage
