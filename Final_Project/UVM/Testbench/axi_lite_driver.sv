`timescale 1ns/1ps

package axi_lite_driver_pkg;
    import uvm_pkg::*;
    import axi_lite_plan_pkg::*;
    `include "uvm_macros.svh"

    class axi_lite_driver extends uvm_driver #(axi_lite_plan);
        `uvm_component_utils(axi_lite_driver)
        virtual axi_lite_if vif;

        function new(string name, uvm_component parent);
            super.new(name, parent);
        endfunction

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            if (!uvm_config_db#(virtual axi_lite_if)::get(this, "", "vif", vif))
                `uvm_fatal("CONFIG", "Driver requires axi_lite_if")
        endfunction

        task drive_idle();
            vif.drv.awaddr  <= '0;
            vif.drv.awprot  <= '0;
            vif.drv.awvalid <= 0;
            vif.drv.wdata   <= '0;
            vif.drv.wstrb   <= '0;
            vif.drv.wvalid  <= 0;
            vif.drv.bready  <= 0;
            vif.drv.araddr  <= '0;
            vif.drv.arprot  <= '0;
            vif.drv.arvalid <= 0;
            vif.drv.rready  <= 0;
        endtask

        // Enter at a driver edge, sample two reset edges, then release.
        task apply_reset();
            drive_idle();
            vif.drv.aresetn <= 0;
            repeat (2) @(vif.mon);
            @(vif.drv);
            vif.drv.aresetn <= 1;
        endtask

        function bit response_ready(int unsigned cycle, int unsigned hold_cycles,
                                    int unsigned period, int unsigned low_cycles,
                                    int unsigned offset);
            if (cycle < hold_cycles) return 0;
            if (period == 0) return 1;
            return ((cycle + offset) % period) >= low_cycles;
        endfunction

        task drive_plan(axi_lite_plan plan);
            int unsigned aw_index = 0;
            int unsigned w_index = 0;
            int unsigned ar_index = 0;
            int unsigned completed_b = 0;
            int unsigned completed_r = 0;
            bit offer_aw, offer_w, offer_ar;

            for (int cycle = 0; cycle < 3000; cycle++) begin
                @(vif.drv);
                if (cycle == plan.abort_at) begin
                    apply_reset();
                    return;
                end

                offer_aw = 0;
                offer_w = 0;
                offer_ar = 0;
                if (aw_index < plan.writes.size()) begin
                    offer_aw = cycle >= int'(plan.writes[aw_index].aw_at);
                    vif.drv.awaddr <= plan.writes[aw_index].addr;
                end
                if (w_index < plan.writes.size()) begin
                    offer_w = cycle >= int'(plan.writes[w_index].w_at);
                    vif.drv.wdata <= plan.writes[w_index].data;
                    vif.drv.wstrb <= plan.writes[w_index].strobe;
                end
                if (ar_index < plan.reads.size()) begin
                    offer_ar = cycle >= int'(plan.reads[ar_index].ar_at);
                    vif.drv.araddr <= plan.reads[ar_index].addr;
                end

                // Each channel advances only at its own handshake.
                vif.drv.awvalid <= offer_aw;
                vif.drv.wvalid <= offer_w;
                vif.drv.arvalid <= offer_ar;
                vif.drv.bready <= response_ready(cycle, plan.b_hold, plan.b_period,
                                                 plan.b_low, plan.b_phase);
                vif.drv.rready <= response_ready(cycle, plan.r_hold, plan.r_period,
                                                 plan.r_low, plan.r_phase);

                @(vif.mon);
                if (vif.mon.awvalid && vif.mon.awready) aw_index++;
                if (vif.mon.wvalid && vif.mon.wready) w_index++;
                if (vif.mon.arvalid && vif.mon.arready) ar_index++;
                if (vif.mon.bvalid && vif.mon.bready) completed_b++;
                if (vif.mon.rvalid && vif.mon.rready) completed_r++;

                if (plan.abort_at < 0 &&
                    aw_index == plan.writes.size() && w_index == plan.writes.size() &&
                    ar_index == plan.reads.size() && completed_b == plan.writes.size() &&
                    completed_r == plan.reads.size()) begin
                    @(vif.drv);
                    drive_idle();
                    return;
                end
            end
            `uvm_fatal("PLAN_TIMEOUT", {"Timed out in ", plan.get_name()})
        endtask

        task run_phase(uvm_phase phase);
            axi_lite_plan plan;
            @(vif.drv);
            apply_reset();
            forever begin
                seq_item_port.get_next_item(plan);
                drive_plan(plan);
                seq_item_port.item_done();
            end
        endtask
    endclass
endpackage
