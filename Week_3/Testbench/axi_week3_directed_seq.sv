`timescale 1ns/1ps

package axi_week3_directed_seq_pkg;
    import uvm_pkg::*;
    import axi_week3_base_seq_pkg::*;
    import axi_lite_plan_pkg::*;
    `include "uvm_macros.svh"

    class axi_week3_directed_seq extends axi_week3_base_seq;
        `uvm_object_utils(axi_week3_directed_seq)

        function new(string name = "axi_week3_directed_seq");
            super.new(name);
        endfunction

        task order_and_response_stall();
            axi_lite_plan p;
            for (int order = 0; order < 3; order++) begin
                for (int stalled = 0; stalled < 2; stalled++) begin
                    p = new_plan($sformatf("arrival_%0d_stall_%0d", order, stalled));
                    p.b_hold = (stalled != 0) ? 12 : 0;
                    p.add_write(8'h04, 32'haacc_5544, 4'hf,
                                order == 1 ? 3 : 0, order == 0 ? 3 : 0);
                    send_plan(p);
                end
            end
            p = new_plan("stalled_read");
            p.r_hold = 6;
            p.add_read(8'h04);
            send_plan(p);
        endtask

        task masks_and_errors();
            axi_lite_plan p;
            for (int mask = 0; mask < 16; mask++) begin
                p = new_plan($sformatf("byte_mask_%0h", mask));
                p.add_write(8'h0c, 32'h1122_3344, 4'hf);
                p.add_write(8'h0c, 32'heedd_ccbb, 4'(mask));
                send_plan(p);
                p = new_plan("mask_readback");
                p.add_read(8'h0c);
                send_plan(p);
            end
            p = new_plan("mixed_response_order");
            p.b_hold = 13;
            p.add_write(8'h08, 32'h8765_4321, 4'hf);
            p.add_write(8'h10, 32'hffff_ffff, 4'hf);
            p.add_write(8'h02, 32'hffff_ffff, 4'hf);
            p.add_write(8'h04, 32'hfeed_abcd, 4'hf);
            send_plan(p);
            read_registers(1);
        endtask

        task reset_scenarios();
            axi_lite_plan p = new_plan("reset_with_only_aw");
            p.add_write(8'h00, 32'hdead_beef, 4'hf, 0, 20);
            p.abort_at = 4;
            send_plan(p);
            read_registers();

            p = new_plan("reset_with_only_w");
            p.add_write(8'h00, 32'hdead_beef, 4'hf, 20, 0);
            p.abort_at = 4;
            send_plan(p);
            read_registers();

            p = new_plan("reset_with_pending_b_and_r");
            p.add_write(8'h04, 32'h0bad_cafe, 4'hf);
            p.add_read(8'h00);
            p.b_hold = 20;
            p.r_hold = 20;
            p.abort_at = 4;
            send_plan(p);
            run_smoke();
        endtask

        task buffered_scenarios();
            axi_lite_plan p;
            for (int aw_first = 0; aw_first < 2; aw_first++) begin
                p = new_plan((aw_first != 0) ? "two_aw_first" : "two_w_first");
                p.add_write(8'h00, 32'h00ab_c001, 4'hf, (aw_first != 0) ? 0 : 5, (aw_first != 0) ? 5 : 0);
                p.add_write(8'h04, 32'h00ab_c002, 4'hf, (aw_first != 0) ? 1 : 6, (aw_first != 0) ? 6 : 1);
                send_plan(p);
                read_registers();
            end
            for (int reset_full = 0; reset_full < 2; reset_full++) begin
                p = new_plan((reset_full != 0) ? "reset_saturated" : "saturate_and_drain");
                p.b_hold = 22;
                if (reset_full != 0) p.abort_at = 10;
                p.add_write(8'h00, 32'h1234_abcd, 4'hf);
                p.add_write(8'h02, 32'h0000_abcd, 4'hf);
                p.add_write(8'h04, 32'h2233_abcd, 4'hf);
                p.add_write(8'h10, 32'h0000_abcd, 4'hf);
                p.add_write(8'h08, 32'habcd_0001, 4'hf);
                send_plan(p);
                read_registers();
            end
        endtask

        task body();
            axi_lite_plan p;
            run_smoke();
            order_and_response_stall();
            masks_and_errors();
            p = new_plan("read_on_write_commit");
            p.add_write(8'h00, 32'hcafe_f00d, 4'hf);
            p.add_read(8'h00, 1);
            send_plan(p);
            read_registers();
            reset_scenarios();
            if (buffered) buffered_scenarios();

            p = new_plan("overlapping_writes");
            for (int i = 0; i < 24; i++)
                p.add_write({4'b0, i[1:0], 2'b00}, 32'h0100_0000 + i, 4'hf);
            send_plan(p);
            read_registers();
        endtask
    endclass
endpackage
