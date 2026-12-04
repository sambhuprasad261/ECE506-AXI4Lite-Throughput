`timescale 1ns/1ps

package axi_lite_plan_pkg;
    import uvm_pkg::*;
    import axi_lite_write_item_pkg::*;
    import axi_lite_read_item_pkg::*;
    `include "uvm_macros.svh"

    class axi_lite_plan extends uvm_sequence_item;
        `uvm_object_utils(axi_lite_plan)

        axi_lite_write_item writes[$];
        axi_lite_read_item reads[$];
        int unsigned b_hold = 0, r_hold = 0;
        int unsigned b_period = 0, b_low = 0, b_phase = 0;
        int unsigned r_period = 0, r_low = 0, r_phase = 0;
        int abort_at = -1;

        function new(string name = "axi_lite_plan");
            super.new(name);
        endfunction

        function void add_write(bit [7:0] addr, bit [31:0] data, bit [3:0] strobe,
                                int unsigned aw_at = 0, int unsigned w_at = 0);
            axi_lite_write_item request = axi_lite_write_item::type_id::create("write_req");
            request.addr = addr;
            request.data = data;
            request.strobe = strobe;
            request.aw_at = aw_at;
            request.w_at = w_at;
            writes.push_back(request);
        endfunction

        function void add_read(bit [7:0] addr, int unsigned ar_at = 0);
            axi_lite_read_item request = axi_lite_read_item::type_id::create("read_req");
            request.addr = addr;
            request.ar_at = ar_at;
            reads.push_back(request);
        endfunction
    endclass
endpackage
