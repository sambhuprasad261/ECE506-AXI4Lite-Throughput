`timescale 1ns/1ps

// An ordered shift queue independent of the DUT's circular-pointer FIFO.
module axi_ref_queue #(parameter int WIDTH = 8) (
    input logic aclk, aresetn, push, pop,
    input logic [WIDTH-1:0] push_data,
    output logic [WIDTH-1:0] first,
    output logic [1:0] occupancy
);
    logic [WIDTH-1:0] second;

    always_ff @(posedge aclk or negedge aresetn) begin
        if (!aresetn) begin
            first <= '0;
            second <= '0;
            occupancy <= '0;
        end else begin
            case ({push, pop})
                2'b10: begin
                    if (occupancy == 0) first <= push_data;
                    else second <= push_data;
                    occupancy <= occupancy + 2'd1;
                end
                2'b01: begin
                    first <= second;
                    occupancy <= occupancy - 2'd1;
                end
                2'b11: begin
                    if (occupancy == 1) first <= push_data;
                    else begin
                        first <= second;
                        second <= push_data;
                    end
                end
                default: ;
            endcase
        end
    end
endmodule

// Cycle-accurate register and transaction specification. Only its own predicted
// handshakes advance the model. No DUT READY, VALID, pointers, or state enter it.
module axi_lite_reference #(
`ifdef AXI_FPV_BUFFERED
    parameter bit USE_BUFFERED = 1'b1
`else
    parameter bit USE_BUFFERED = 1'b0
`endif
) (
    input logic aclk, aresetn,
    input logic [7:0] awaddr, araddr,
    input logic [2:0] awprot, arprot,
    input logic [31:0] wdata,
    input logic [3:0] wstrb,
    input logic awvalid, wvalid, arvalid, bready, rready,
    output logic awready, wready, arready, bvalid, rvalid,
    output logic [1:0] bresp, rresp,
    output logic [31:0] rdata,
    output logic [1:0] aw_count, w_count, b_count,
    output logic commit, commit_hit,
    output logic [7:0] commit_addr,
    output logic [31:0] commit_data,
    output logic [3:0] commit_strb,
    output logic read_hit,
    output logic [31:0] read_word
);
    localparam logic [1:0] DEPTH = USE_BUFFERED ? 2'd2 : 2'd1;
    localparam logic [1:0] OKAY = 2'b00, SLVERR = 2'b10;
    logic [31:0] words [0:3];
    logic [1:0] response_head;
    logic response_pending;
    logic accept_aw, accept_w, take_b, accept_ar, take_r;
    logic request_space;

    function automatic logic mapped(input logic [7:0] addr);
        case (addr)
            8'h00, 8'h04, 8'h08, 8'h0c: return 1'b1;
            default: return 1'b0;
        endcase
    endfunction

    function automatic logic [31:0] merge_bytes(
        input logic [31:0] old_word, new_word, input logic [3:0] mask
    );
        logic [31:0] result;
        result = old_word;
        for (int lane = 0; lane < 4; lane++)
            if (mask[lane]) result[8*lane +: 8] = new_word[8*lane +: 8];
        return result;
    endfunction

    // AWPROT and ARPROT intentionally have no effect on this peripheral.
    // One outstanding write is permitted on the baseline until B is accepted.
    assign request_space = USE_BUFFERED || b_count == 0;
    assign awready = aresetn && request_space && aw_count < DEPTH;
    assign wready  = aresetn && request_space && w_count < DEPTH;
    assign arready = aresetn && !response_pending;
    assign bvalid  = aresetn && b_count != 0;
    assign rvalid  = aresetn && response_pending;
    assign bresp   = response_head;

    assign accept_aw = awvalid && awready;
    assign accept_w  = wvalid && wready;
    assign take_b    = bvalid && bready;
    assign accept_ar = arvalid && arready;
    assign take_r    = rvalid && rready;

    assign commit = aresetn && aw_count != 0 && w_count != 0 && b_count < DEPTH;
    assign commit_hit = mapped(commit_addr);
    assign read_hit = mapped(araddr);
    assign read_word = read_hit ? words[araddr[3:2]] : 32'b0;

    axi_ref_queue #(.WIDTH(8)) address_order (
        .aclk, .aresetn, .push(accept_aw), .pop(commit),
        .push_data(awaddr), .first(commit_addr), .occupancy(aw_count)
    );
    axi_ref_queue #(.WIDTH(36)) data_order (
        .aclk, .aresetn, .push(accept_w), .pop(commit),
        .push_data({wdata, wstrb}), .first({commit_data, commit_strb}), .occupancy(w_count)
    );
    axi_ref_queue #(.WIDTH(2)) response_order (
        .aclk, .aresetn, .push(commit), .pop(take_b),
        .push_data(commit_hit ? OKAY : SLVERR), .first(response_head), .occupancy(b_count)
    );

    always_ff @(posedge aclk or negedge aresetn) begin
        if (!aresetn) begin
            for (int word_index = 0; word_index < 4; word_index++)
                words[word_index] <= '0;
            response_pending <= 1'b0;
            rresp <= OKAY;
            rdata <= '0;
        end else begin
            if (take_r) response_pending <= 1'b0;
            if (accept_ar) begin
                response_pending <= 1'b1;
                rresp <= read_hit ? OKAY : SLVERR;
                // Snapshot before any same-edge write changes the register.
                rdata <= read_word;
            end
            if (commit && commit_hit)
                words[commit_addr[3:2]] <= merge_bytes(
                    words[commit_addr[3:2]], commit_data, commit_strb);
        end
    end
endmodule
