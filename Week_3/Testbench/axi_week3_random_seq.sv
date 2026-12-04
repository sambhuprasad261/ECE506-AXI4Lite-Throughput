`timescale 1ns/1ps

package axi_week3_random_seq_pkg;
    import uvm_pkg::*;
    import axi_week3_base_seq_pkg::*;
    import axi_lite_plan_pkg::*;
    import axi_lite_write_item_pkg::*;
    import axi_lite_read_item_pkg::*;
    `include "uvm_macros.svh"

    class axi_week3_random_seq extends axi_week3_base_seq;
        `uvm_object_utils(axi_week3_random_seq)

        function new(string name = "axi_week3_random_seq");
            super.new(name);
        endfunction

        task body();
            axi_lite_plan p;
            int unsigned b_gap, r_gap;

            run_smoke();
            for (int batch_index = 0; batch_index < 12; batch_index++) begin
                p = new_plan($sformatf("random_batch_%0d", batch_index));
                if (std::randomize(b_gap, r_gap) with {
                        b_gap inside {[0:4]}; r_gap inside {[0:3]};
                    } == 0)
                    `uvm_fatal("RANDOMIZE", "Cannot randomize response stall lengths")
                p.b_period = 7;
                p.b_low = b_gap;
                p.b_phase = batch_index;
                p.r_period = 5;
                p.r_low = r_gap;
                p.r_phase = batch_index;
                for (int i = 0; i < 16; i++) begin
                    axi_lite_write_item req = axi_lite_write_item::type_id::create("random_write");
                    if (req.randomize() with {
                            addr dist {8'h00 := 5, 8'h04 := 5, 8'h08 := 5, 8'h0c := 5,
                                       8'h02 := 2, 8'h10 := 2};
                            aw_at inside {[0:3]};
                            w_at inside {[0:3]};
                        } == 0)
                        `uvm_fatal("RANDOMIZE", "Cannot randomize a write")
                    req.aw_at += 2*i;
                    req.w_at += 2*i;
                    p.writes.push_back(req);
                end
                for (int i = 0; i < 8; i++) begin
                    axi_lite_read_item req = axi_lite_read_item::type_id::create("random_read");
                    if (req.randomize() with {
                            addr inside {8'h00, 8'h04, 8'h08, 8'h0c, 8'h02, 8'h10};
                            ar_at inside {[0:3]};
                        } == 0)
                        `uvm_fatal("RANDOMIZE", "Cannot randomize a read")
                    req.ar_at += 4*i;
                    p.reads.push_back(req);
                end
                send_plan(p);
                read_registers(1);
            end
        endtask
    endclass
endpackage
