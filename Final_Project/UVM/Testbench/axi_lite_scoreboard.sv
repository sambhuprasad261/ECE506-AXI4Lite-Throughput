`timescale 1ns/1ps

package axi_lite_scoreboard_pkg;
    import uvm_pkg::*;
    import axi_lite_types_pkg::*;
    `include "uvm_macros.svh"

    class axi_lite_scoreboard extends uvm_scoreboard;
        `uvm_component_utils(axi_lite_scoreboard)

        uvm_analysis_imp #(sample_t, axi_lite_scoreboard) samples;
        uvm_analysis_port #(coverage_sample_t) coverage_events;
        bit buffered;
        int slot_limit;
        addr_sample_t addresses[$];
        data_sample_t data_beats[$];
        write_expected_t responses_b[$];
        read_expected_t responses_r[$];
        logic [31:0] registers [4];
        int unsigned cycle = 0, checked_b = 0, checked_r = 0, resets = 0;
        bit in_reset, b_stalled, r_stalled;
        bit saw_aw_only, saw_w_only, saw_pending_response, saw_collision;
        bit saw_aw_depth, saw_w_depth, saw_full_stall, saw_full_reset;

        function new(string name, uvm_component parent);
            super.new(name, parent);
            samples = new("samples", this);
            coverage_events = new("coverage_events", this);
        endfunction

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            if (!uvm_config_db#(bit)::get(this, "", "buffered", buffered))
                `uvm_fatal("CONFIG", "Scoreboard requires the DUT variant")
            slot_limit = buffered ? 2 : 1;
        endfunction

        function bit queues_full();
            return addresses.size() == 2 && data_beats.size() == 2 && responses_b.size() == 2;
        endfunction

        function void publish_scenario(event_e scenario);
            coverage_sample_t measurement = '0;
            measurement.kind = COV_SCENARIO;
            measurement.scenario = scenario;
            coverage_events.write(measurement);
        endfunction

        function void publish_fifos(bit aw_swap, bit w_swap, bit b_swap, bit aw_depth,
                                   bit w_depth, bit full_stall, bit full_reset);
            coverage_sample_t measurement = '0;
            measurement.kind = COV_FIFO;
            measurement.aw_count = addresses.size();
            measurement.w_count = data_beats.size();
            measurement.b_count = responses_b.size();
            measurement.aw_swap = aw_swap;
            measurement.w_swap = w_swap;
            measurement.b_swap = b_swap;
            measurement.aw_depth = aw_depth;
            measurement.w_depth = w_depth;
            measurement.full_stall = full_stall;
            measurement.full_reset = full_reset;
            coverage_events.write(measurement);
        endfunction

        function void handle_reset(sample_t s);
            bit aw_only, w_only, pending_response, full_reset;
            if (in_reset &&
                {s.awready, s.wready, s.arready, s.bvalid, s.rvalid} !== 5'b00000)
                `uvm_error("RESET", "A READY or response VALID is high during reset")
            if (!in_reset) begin
                resets++;
                aw_only = addresses.size() != 0 && data_beats.size() == 0;
                w_only = data_beats.size() != 0 && addresses.size() == 0;
                pending_response = responses_b.size() != 0 || responses_r.size() != 0;
                full_reset = buffered && queues_full();
                if (aw_only) publish_scenario(RESET_AW_ONLY);
                if (w_only) publish_scenario(RESET_W_ONLY);
                if (pending_response) publish_scenario(RESET_RESPONSE);
                if (addresses.size() == 0 && data_beats.size() == 0 && !pending_response)
                    publish_scenario(RESET_IDLE);
                if (full_reset) publish_fifos(0, 0, 0, 0, 0, 0, 1);
                saw_aw_only |= aw_only;
                saw_w_only |= w_only;
                saw_pending_response |= pending_response;
                saw_full_reset |= full_reset;
            end
            in_reset = 1;
            addresses.delete();
            data_beats.delete();
            responses_b.delete();
            responses_r.delete();
            foreach (registers[i]) registers[i] = '0;
            b_stalled = 0;
            r_stalled = 0;
        endfunction

        function void check_control(sample_t s);
            bit req_space, exp_awready, exp_wready, exp_arready, exp_bvalid, exp_rvalid;
            req_space = buffered || responses_b.size() == 0;
            exp_awready = req_space && addresses.size() < slot_limit;
            exp_wready  = req_space && data_beats.size() < slot_limit;
            exp_arready = responses_r.size() == 0;
            exp_bvalid  = responses_b.size() != 0;
            exp_rvalid  = responses_r.size() != 0;

            if ({s.awready, s.wready, s.arready, s.bvalid, s.rvalid} !==
                {exp_awready, exp_wready, exp_arready, exp_bvalid, exp_rvalid})
                `uvm_error("CONTROL", $sformatf(
                    "Cycle %0d AW/W/AR READY and B/R VALID expected %b got %b",
                    cycle, {exp_awready, exp_wready, exp_arready, exp_bvalid, exp_rvalid},
                    {s.awready, s.wready, s.arready, s.bvalid, s.rvalid}))
        endfunction

        function void check_responses(sample_t s);
            write_expected_t wb;
            read_expected_t rr;
            coverage_sample_t measurement;
            if (s.bvalid && responses_b.size() != 0) begin
                wb = responses_b[0];
                if (s.bresp !== wb.resp)
                    `uvm_error("BRESP", $sformatf(
                        "Cycle %0d addr %02h expected %b got %b", cycle, wb.addr, wb.resp, s.bresp))
                if (s.bready) begin
                    wb = responses_b.pop_front();
                    measurement = '0;
                    measurement.kind = COV_WRITE;
                    measurement.addr = wb.addr;
                    measurement.strobe = wb.strobe;
                    measurement.resp = s.bresp;
                    measurement.arrival = wb.arrival;
                    measurement.stalled = b_stalled;
                    coverage_events.write(measurement);
                    b_stalled = 0;
                    checked_b++;
                end else b_stalled = 1;
            end
            if (s.rvalid && responses_r.size() != 0) begin
                rr = responses_r[0];
                if ({s.rresp, s.rdata} !== {rr.resp, rr.data})
                    `uvm_error("READ", $sformatf(
                        "Cycle %0d addr %02h expected %b/%08h got %b/%08h",
                        cycle, rr.addr, rr.resp, rr.data, s.rresp, s.rdata))
                if (s.rready) begin
                    rr = responses_r.pop_front();
                    measurement = '0;
                    measurement.kind = COV_READ;
                    measurement.addr = rr.addr;
                    measurement.resp = s.rresp;
                    measurement.stalled = r_stalled;
                    coverage_events.write(measurement);
                    r_stalled = 0;
                    checked_r++;
                end else r_stalled = 1;
            end
        endfunction

        function void write(sample_t s);
            bit take_aw, take_w, take_ar, take_b, commit, mapped_write;
            bit aw_depth, w_depth, full_stall;
            addr_sample_t aw;
            data_sample_t w;
            write_expected_t wb;
            read_expected_t rr;

            cycle++;
            if (s.aresetn === 1'b0) begin
                handle_reset(s);
                return;
            end
            if (s.aresetn !== 1'b1) begin
                `uvm_error("RESET", "ARESETn is unknown")
                return;
            end
            in_reset = 0;
            check_control(s);

            take_aw = s.awvalid && s.awready;
            take_w  = s.wvalid && s.wready;
            take_ar = s.arvalid && s.arready;
            take_b  = s.bvalid && s.bready;
            // The commit decision uses pre-edge occupancy and no DUT internal signals.
            commit = addresses.size() != 0 && data_beats.size() != 0 &&
                     responses_b.size() < slot_limit;
            if (buffered) begin
                aw_depth = addresses.size() == 2 && data_beats.size() == 0;
                w_depth = data_beats.size() == 2 && addresses.size() == 0;
                full_stall = queues_full() && s.awvalid && s.wvalid && !s.awready && !s.wready &&
                             s.bvalid && !s.bready;
                saw_aw_depth |= aw_depth;
                saw_w_depth |= w_depth;
                saw_full_stall |= full_stall;
                publish_fifos(take_aw && commit, take_w && commit, take_b && commit,
                              aw_depth, w_depth, full_stall, 0);
            end

            check_responses(s);
            // Reads sample the previous register value, even on a write commit edge.
            if (take_ar) begin
                rr.addr = s.araddr;
                rr.resp = classify(s.araddr) == MAPPED ? OKAY : SLVERR;
                rr.data = rr.resp == OKAY ? registers[s.araddr[3:2]] : '0;
                responses_r.push_back(rr);
            end
            if (commit) begin
                aw = addresses.pop_front();
                w = data_beats.pop_front();
                mapped_write = classify(aw.addr) == MAPPED;
                wb.addr = aw.addr;
                wb.strobe = w.strobe;
                wb.resp = mapped_write ? OKAY : SLVERR;
                wb.arrival = TOGETHER;
                if (aw.cycle < w.cycle) wb.arrival = AW_FIRST;
                if (w.cycle < aw.cycle) wb.arrival = W_FIRST;
                responses_b.push_back(wb);

                if (mapped_write) begin
                    if (take_ar && s.araddr == aw.addr && w.strobe != 0) begin
                        saw_collision = 1;
                        publish_scenario(READ_WRITE_COLLISION);
                    end
                    for (int lane = 0; lane < 4; lane++)
                        if (w.strobe[lane])
                            registers[aw.addr[3:2]][8*lane +: 8] = w.data[8*lane +: 8];
                end
            end
            if (take_aw) begin
                aw = '{s.awaddr, cycle};
                addresses.push_back(aw);
            end
            if (take_w) begin
                w = '{s.wdata, s.wstrb, cycle};
                data_beats.push_back(w);
            end
        endfunction

        function void check_phase(uvm_phase phase);
            super.check_phase(phase);
            if (addresses.size() != 0 || data_beats.size() != 0 ||
                responses_b.size() != 0 || responses_r.size() != 0)
                `uvm_error("DRAIN", "Unconsumed requests or responses remain at end of test")
            if (checked_b == 0 || checked_r == 0)
                `uvm_error("EMPTY_TEST", "No write or read response was checked")
        endfunction

        function void report_phase(uvm_phase phase);
            super.report_phase(phase);
            `uvm_info("SCOREBOARD", $sformatf("Checked B=%0d R=%0d resets=%0d",
                                               checked_b, checked_r, resets), UVM_LOW)
        endfunction
    endclass
endpackage
