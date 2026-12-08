`timescale 1ns/1ps

// Shift-register reference queue. The DUT FIFOs use circular pointers.
module axi_fpv_queue #(parameter int WIDTH = 8) (
    input logic clk, reset_n, push, pop,
    input logic [WIDTH-1:0] payload,
    output logic [WIDTH-1:0] front,
    output logic [1:0] count
);
    logic [WIDTH-1:0] second;
    always_ff @(posedge clk or negedge reset_n) begin
        if (!reset_n) begin
            front  <= '0;
            second <= '0;
            count  <= '0;
        end else begin
            case ({push, pop})
                2'b10: begin
                    if (count == 0) front <= payload;
                    else second <= payload;
                    count <= count + 2'd1;
                end
                2'b01: begin
                    front <= second;
                    count <= count - 2'd1;
                end
                2'b11: begin
                    if (count == 1) front <= payload;
                    else begin
                        front <= second;
                        second <= payload;
                    end
                end
                default: ;
            endcase
        end
    end
endmodule

module axi_lite_fpv_pin_model (
    input logic aclk, boot_resetn, warm_resetn,
    input logic [7:0] awaddr, araddr,
    input logic [2:0] awprot, arprot,
    input logic [31:0] wdata,
    input logic [3:0] wstrb,
    input logic awvalid, wvalid, arvalid, bready, rready
);
`ifdef AXI_FPV_BUFFERED
    localparam bit USE_BUFFERED = 1;
`else
    localparam bit USE_BUFFERED = 0;
`endif

    localparam logic [1:0] DEPTH = USE_BUFFERED ? 2'd2 : 2'd1;
    localparam logic [1:0] OKAY = 2'b00, SLVERR = 2'b10;

    // VC Formal initializes boot_resetn. warm_resetn remains a free input.
    logic aresetn;
    assign aresetn = boot_resetn && warm_resetn;
    logic awready, wready, arready, bvalid, rvalid;
    logic [1:0] bresp, rresp;
    logic [31:0] rdata;

    axi_lite_dut #(.USE_BUFFERED(USE_BUFFERED)) dut (.*);
    axi_lite_protocol_sva #(.FORMAL_MODE(1)) protocol_checks (.*);

    logic [1:0] aw_count, w_count, b_count;
    logic [7:0] aw_front;
    logic [31:0] w_front;
    logic [3:0] mask_front;
    logic [1:0] expected_bresp, new_bresp;
    logic [31:0] model_regs [0:3], expected_rdata;
    logic [1:0] expected_rresp;
    logic expected_rvalid, expected_awready, expected_wready, request_space;
    logic aw_fire, w_fire, ar_fire, b_fire, r_fire, write_commit;

    function automatic logic valid_addr(input logic [7:0] addr);
        case (addr)
            8'h00, 8'h04, 8'h08, 8'h0c: return 1'b1;
            default: return 1'b0;
        endcase
    endfunction

    function automatic logic [31:0] masked_write(
        input logic [31:0] old_word, new_word, input logic [3:0] mask
    );
        logic [31:0] result;
        result = old_word;
        for (int i = 0; i < 4; i++)
            if (mask[i]) result[8*i +: 8] = new_word[8*i +: 8];
        return result;
    endfunction

    // Predict the registered queue admission rules. Record only interface handshakes.
    assign request_space = USE_BUFFERED || b_count == 0;
    assign expected_awready = request_space && aw_count < DEPTH;
    assign expected_wready  = request_space && w_count < DEPTH;
    assign aw_fire = aresetn && awvalid && awready;
    assign w_fire  = aresetn && wvalid  && wready;
    assign ar_fire = aresetn && arvalid && arready;
    assign b_fire  = aresetn && bvalid  && bready;
    assign r_fire  = aresetn && rvalid  && rready;
    assign write_commit = aresetn && aw_count != 0 && w_count != 0 && b_count < DEPTH;
    assign new_bresp = valid_addr(aw_front) ? OKAY : SLVERR;

    axi_fpv_queue #(.WIDTH(8)) q_aw (
        .clk(aclk), .reset_n(aresetn), .push(aw_fire), .pop(write_commit),
        .payload(awaddr), .front(aw_front), .count(aw_count)
    );
    axi_fpv_queue #(.WIDTH(36)) q_w (
        .clk(aclk), .reset_n(aresetn), .push(w_fire), .pop(write_commit),
        .payload({wdata, wstrb}), .front({w_front, mask_front}), .count(w_count)
    );
    axi_fpv_queue #(.WIDTH(2)) q_b (
        .clk(aclk), .reset_n(aresetn), .push(write_commit), .pop(b_fire && b_count != 0),
        .payload(new_bresp), .front(expected_bresp), .count(b_count)
    );

    always_ff @(posedge aclk or negedge aresetn) begin
        if (!aresetn) begin
            for (int idx = 0; idx < 4; idx++) model_regs[idx] <= '0;
            expected_rvalid <= 0;
            expected_rresp <= OKAY;
            expected_rdata <= '0;
        end else begin
            if (r_fire) expected_rvalid <= 0;
            if (ar_fire) begin
                expected_rvalid <= 1;
                expected_rresp <= valid_addr(araddr) ? OKAY : SLVERR;
                expected_rdata <= valid_addr(araddr) ? model_regs[araddr[3:2]] : '0;
            end
            if (write_commit && valid_addr(aw_front))
                model_regs[aw_front[3:2]] <= masked_write(
                    model_regs[aw_front[3:2]], w_front, mask_front);
        end
    end

    // Valid and payload are separate so a missing response cannot hide a payload check.
    a_write_admission: assert property (@(posedge aclk) disable iff (!aresetn)
        {awready, wready} == {expected_awready, expected_wready});
    a_write_accounting: assert property (@(posedge aclk) disable iff (!aresetn)
        bvalid == (b_count != 0));
    a_write_response_order: assert property (@(posedge aclk) disable iff (!aresetn)
        b_count != 0 |-> bvalid && bresp == expected_bresp);

    a_read_admission: assert property (@(posedge aclk) disable iff (!aresetn)
        arready == !expected_rvalid);
    a_read_accounting: assert property (@(posedge aclk) disable iff (!aresetn)
        rvalid == expected_rvalid);
    a_read_value: assert property (@(posedge aclk) disable iff (!aresetn)
        expected_rvalid |-> rvalid && {rresp, rdata} == {expected_rresp, expected_rdata});

    c_aw_first: cover property (@(posedge aclk) disable iff (!aresetn)
        aw_count != 0 && w_count == 0 && w_fire);
    c_w_first: cover property (@(posedge aclk) disable iff (!aresetn)
        w_count != 0 && aw_count == 0 && aw_fire);
    c_together: cover property (@(posedge aclk) disable iff (!aresetn)
        aw_fire && w_fire);
    c_b_stall_release: cover property (@(posedge aclk) disable iff (!aresetn)
        (bvalid && !bready) ##1 b_fire);
    c_r_stall_release: cover property (@(posedge aclk) disable iff (!aresetn)
        (rvalid && !rready) ##1 r_fire);
    c_collision: cover property (@(posedge aclk) disable iff (!aresetn)
        ar_fire && write_commit && valid_addr(aw_front) &&
        araddr == aw_front && mask_front != 0);
    c_invalid_write: cover property (@(posedge aclk) disable iff (!aresetn)
        b_fire && bresp == SLVERR);
    c_invalid_read: cover property (@(posedge aclk) disable iff (!aresetn)
        r_fire && rresp == SLVERR);
    c_reset_busy: cover property (@(posedge aclk)
        (aresetn && (aw_count != 0 || w_count != 0 || bvalid || rvalid))
        ##1 (boot_resetn && !warm_resetn) ##1 aresetn);

    if (USE_BUFFERED) begin : g_buffered_covers
        c_two_aw_first: cover property (@(posedge aclk) disable iff (!aresetn)
            aw_count == 2 && w_count == 0);
        c_two_w_first: cover property (@(posedge aclk) disable iff (!aresetn)
            w_count == 2 && aw_count == 0);
        c_pipeline: cover property (@(posedge aclk) disable iff (!aresetn)
            aw_fire && w_fire && write_commit && b_fire);
        c_full: cover property (@(posedge aclk) disable iff (!aresetn)
            aw_count == 2 && w_count == 2 && b_count == 2 &&
            awvalid && wvalid && !awready && !wready && !bready);
        c_reset_full: cover property (@(posedge aclk)
            (aresetn && aw_count == 2 && w_count == 2 && b_count == 2)
            ##1 (boot_resetn && !warm_resetn) ##1 aresetn);
    end
endmodule
