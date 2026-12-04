`timescale 1ns/1ps

package axi_lite_coverage_pkg;
    import uvm_pkg::*;
    import axi_lite_types_pkg::*;
    `include "uvm_macros.svh"

    class axi_lite_coverage extends uvm_subscriber #(coverage_sample_t);
        `uvm_component_utils(axi_lite_coverage)
        bit buffered;

        covergroup writes with function sample(addr_class_e kind, bit [7:0] addr,
                                                bit [3:0] mask, logic [1:0] resp,
                                                arrival_e order, bit stalled);
            option.per_instance = 1;
            address_class: coverpoint kind;
            mapped_word: coverpoint addr iff (kind == MAPPED) {
                bins words[] = {8'h00, 8'h04, 8'h08, 8'h0c};
            }
            byte_mask: coverpoint mask { bins masks[] = {[0:15]}; }
            response: coverpoint resp {
                bins okay = {OKAY};
                bins error = {SLVERR};
            }
            arrival: coverpoint order;
            b_stall: coverpoint stalled;
            order_and_stall: cross arrival, b_stall;
            address_and_response: cross address_class, response {
                ignore_bins invalid_okay = binsof(address_class) intersect {MISALIGNED, UNMAPPED}
                                           && binsof(response.okay);
                ignore_bins mapped_error = binsof(address_class) intersect {MAPPED}
                                            && binsof(response.error);
            }
        endgroup

        covergroup reads with function sample(addr_class_e kind, bit [7:0] addr,
                                               logic [1:0] resp, bit stalled);
            option.per_instance = 1;
            address_class: coverpoint kind;
            mapped_word: coverpoint addr iff (kind == MAPPED) {
                bins words[] = {8'h00, 8'h04, 8'h08, 8'h0c};
            }
            response: coverpoint resp {
                bins okay = {OKAY};
                bins error = {SLVERR};
            }
            r_stall: coverpoint stalled;
        endgroup

        covergroup events with function sample(event_e event_kind);
            option.per_instance = 1;
            scenario: coverpoint event_kind;
        endgroup

        covergroup fifos with function sample(int aw_count, int w_count, int b_count,
                                                bit aw_swap, bit w_swap, bit b_swap,
                                                bit aw_pair_depth, bit w_pair_depth,
                                                bit full_stall, bit full_reset);
            option.per_instance = 1;
            aw_occupancy: coverpoint aw_count { bins levels[] = {[0:2]}; }
            w_occupancy: coverpoint w_count { bins levels[] = {[0:2]}; }
            b_occupancy: coverpoint b_count { bins levels[] = {[0:2]}; }
            aw_push_pop: coverpoint aw_swap { bins hit = {1}; }
            w_push_pop: coverpoint w_swap { bins hit = {1}; }
            b_push_pop: coverpoint b_swap { bins hit = {1}; }
            two_aw_before_w: coverpoint aw_pair_depth { bins hit = {1}; }
            two_w_before_aw: coverpoint w_pair_depth { bins hit = {1}; }
            saturated_stall: coverpoint full_stall { bins hit = {1}; }
            saturated_reset: coverpoint full_reset { bins hit = {1}; }
        endgroup

        function new(string name, uvm_component parent);
            super.new(name, parent);
            if (!uvm_config_db#(bit)::get(parent, name, "buffered", buffered))
                `uvm_fatal("CONFIG", "Coverage requires the DUT variant")
            writes = new;
            reads = new;
            events = new;
            if (buffered) fifos = new;
        endfunction

        function void write(coverage_sample_t t);
            case (t.kind)
                COV_WRITE: writes.sample(classify(t.addr), t.addr, t.strobe, t.resp,
                                         t.arrival, t.stalled);
                COV_READ: reads.sample(classify(t.addr), t.addr, t.resp, t.stalled);
                COV_SCENARIO: events.sample(t.scenario);
                COV_FIFO: if (buffered)
                    fifos.sample(t.aw_count, t.w_count, t.b_count, t.aw_swap, t.w_swap,
                                 t.b_swap, t.aw_depth, t.w_depth, t.full_stall, t.full_reset);
            endcase
        endfunction

        function void report_phase(uvm_phase phase);
            super.report_phase(phase);
            `uvm_info("FUNCTIONAL_COVERAGE", $sformatf(
                "Write %.2f%%  Read %.2f%%  Events %.2f%%",
                writes.get_inst_coverage(), reads.get_inst_coverage(),
                events.get_inst_coverage()), UVM_LOW)
            if (buffered)
                `uvm_info("FUNCTIONAL_COVERAGE", $sformatf(
                    "Buffered queues %.2f%%", fifos.get_inst_coverage()), UVM_LOW)
        endfunction
    endclass
endpackage
