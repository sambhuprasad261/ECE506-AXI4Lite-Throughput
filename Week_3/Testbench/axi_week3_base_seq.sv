`timescale 1ns/1ps

package axi_week3_base_seq_pkg;
    import uvm_pkg::*;
    import axi_lite_plan_pkg::*;
    `include "uvm_macros.svh"

    virtual class axi_week3_base_seq extends uvm_sequence #(axi_lite_plan);
        bit buffered;

        function new(string name = "axi_week3_base_seq");
            super.new(name);
        endfunction

        function axi_lite_plan new_plan(string name);
            return axi_lite_plan::type_id::create(name);
        endfunction

        task send_plan(axi_lite_plan plan);
            start_item(plan);
            finish_item(plan);
        endtask

        task read_registers(bit include_errors = 0);
            axi_lite_plan p = new_plan("register_readback");
            for (int addr = 0; addr < 16; addr += 4)
                p.add_read(8'(addr));
            if (include_errors) begin
                p.add_read(8'h10);
                p.add_read(8'h02);
            end
            send_plan(p);
        endtask

        task run_smoke();
            axi_lite_plan p = new_plan("smoke_write");
            read_registers();
            p.add_write(8'h00, 32'h1234_5678, 4'hf);
            send_plan(p);
            p = new_plan("smoke_read");
            p.add_read(8'h00);
            send_plan(p);
        endtask
    endclass
endpackage
