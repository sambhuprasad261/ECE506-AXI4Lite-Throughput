`timescale 1ns/1ps

module axi_lite_fifo_sva #(parameter integer WIDTH = 8) (
    input logic clk, reset_n, push, pop, empty, full,
    input logic [1:0] count,
    input logic [WIDTH-1:0] out_data
);
    a_occupancy: assert property (@(posedge clk) disable iff (!reset_n)
        count <= 2)
        else $fatal(1, "FIFO count is outside the two-entry capacity");

    a_flags: assert property (@(posedge clk) disable iff (!reset_n)
        (empty == (count == 0)) && (full == (count == 2)))
        else $fatal(1, "FIFO flags disagree with count");

    a_no_overflow: assert property (@(posedge clk) disable iff (!reset_n)
        push |-> !full)
        else $fatal(1, "Write path pushed a full FIFO");

    a_no_underflow: assert property (@(posedge clk) disable iff (!reset_n)
        pop |-> !empty)
        else $fatal(1, "Write path popped an empty FIFO");

    a_push_only: assert property (@(posedge clk) disable iff (!reset_n)
        push && !pop |=> count == ($past(count) + 2'd1))
        else $fatal(1, "Push did not increment the count");

    a_pop_only: assert property (@(posedge clk) disable iff (!reset_n)
        pop && !push |=> count == ($past(count) - 2'd1))
        else $fatal(1, "Pop did not decrement the count");

    a_count_hold: assert property (@(posedge clk) disable iff (!reset_n)
        push == pop |=> $stable(count))
        else $fatal(1, "Count changed without a net push or pop");

    a_head_hold: assert property (@(posedge clk) disable iff (!reset_n)
        !empty && !pop |=> $stable(out_data))
        else $fatal(1, "FIFO head changed without a pop");

    a_reset_empty: assert property (@(posedge clk)
        !reset_n |=> empty && count == 0)
        else $fatal(1, "FIFO did not clear during reset");
endmodule

bind fifo2 axi_lite_fifo_sva #(.WIDTH(WIDTH)) fifo_checks (
    .clk(clk), .reset_n(reset_n), .push(push), .pop(pop),
    .empty(empty), .full(full), .count(count), .out_data(out_data)
);
