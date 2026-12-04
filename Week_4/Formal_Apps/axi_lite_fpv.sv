`timescale 1ns/1ps

module axi_lite_fpv (
    input logic aclk, boot_resetn, warm_resetn,
    input logic [7:0] awaddr, araddr,
    input logic [2:0] awprot, arprot,
    input logic [31:0] wdata,
    input logic [3:0] wstrb,
    input logic awvalid, wvalid, arvalid, bready, rready
);
`ifdef AXI_FPV_BUFFERED
    localparam bit USE_BUFFERED = 1'b1;
`else
    localparam bit USE_BUFFERED = 1'b0;
`endif
    localparam logic [2:0] MAX_OUTSTANDING = USE_BUFFERED ? 3'd4 : 3'd1;
    localparam logic [1:0] OKAY = 2'b00, SLVERR = 2'b10;

    logic aresetn, awready, wready, arready, bvalid, rvalid;
    logic [1:0] bresp, rresp;
    logic [31:0] rdata;
    logic ref_awready, ref_wready, ref_arready, ref_bvalid, ref_rvalid;
    logic [1:0] ref_bresp, ref_rresp;
    logic [31:0] ref_rdata, read_word, commit_data;
    logic [1:0] aw_count, w_count, b_count;
    logic commit, commit_hit, read_hit;
    logic [7:0] commit_addr;
    logic [3:0] commit_strb;
    logic aw_fire, w_fire, b_fire, ar_fire, r_fire;
    logic [2:0] outstanding_aw, outstanding_w;

    // Only boot reset is fixed by the tool. Warm reset remains symbolic.
    assign aresetn = boot_resetn && warm_resetn;
    axi_lite_dut #(.USE_BUFFERED(USE_BUFFERED)) dut (.*);
    axi_lite_protocol_sva #(.FORMAL_MODE(1)) protocol_checks (.*);
    axi_lite_reference #(.USE_BUFFERED(USE_BUFFERED)) model (
        .aclk, .aresetn, .awaddr, .araddr, .awprot, .arprot, .wdata, .wstrb,
        .awvalid, .wvalid, .arvalid, .bready, .rready,
        .awready(ref_awready), .wready(ref_wready), .arready(ref_arready),
        .bvalid(ref_bvalid), .rvalid(ref_rvalid), .bresp(ref_bresp),
        .rresp(ref_rresp), .rdata(ref_rdata), .aw_count, .w_count, .b_count,
        .commit, .commit_hit, .commit_addr, .commit_data, .commit_strb,
        .read_hit, .read_word
    );

    assign aw_fire = aresetn && awvalid && awready;
    assign w_fire  = aresetn && wvalid && wready;
    assign b_fire  = aresetn && bvalid && bready;
    assign ar_fire = aresetn && arvalid && arready;
    assign r_fire  = aresetn && rvalid && rready;

    // Independent accounting from observed bus handshakes.
    always_ff @(posedge aclk or negedge aresetn) begin
        if (!aresetn) begin
            outstanding_aw <= '0;
            outstanding_w <= '0;
        end else begin
            case ({aw_fire, b_fire})
                2'b10: outstanding_aw <= outstanding_aw + 3'd1;
                2'b01: outstanding_aw <= outstanding_aw - 3'd1;
                default: ;
            endcase
            case ({w_fire, b_fire})
                2'b10: outstanding_w <= outstanding_w + 3'd1;
                2'b01: outstanding_w <= outstanding_w - 3'd1;
                default: ;
            endcase
        end
    end

    a_write_admission: assert property (@(posedge aclk) disable iff (!aresetn)
        {awready, wready} == {ref_awready, ref_wready});
    a_write_accounting: assert property (@(posedge aclk) disable iff (!aresetn)
        bvalid == ref_bvalid);
    a_write_response_order: assert property (@(posedge aclk) disable iff (!aresetn)
        ref_bvalid |-> bvalid && bresp == ref_bresp);
    a_no_unpaired_b: assert property (@(posedge aclk) disable iff (!aresetn)
        bvalid |-> outstanding_aw != 0 && outstanding_w != 0);
    a_aw_conservation: assert property (@(posedge aclk) disable iff (!aresetn)
        outstanding_aw == ({1'b0, aw_count} + {1'b0, b_count}) &&
        outstanding_aw <= MAX_OUTSTANDING);
    a_w_conservation: assert property (@(posedge aclk) disable iff (!aresetn)
        outstanding_w == ({1'b0, w_count} + {1'b0, b_count}) &&
        outstanding_w <= MAX_OUTSTANDING);
    a_commit_has_b: assert property (@(posedge aclk) disable iff (!aresetn)
        commit |=> bvalid);

    a_read_admission: assert property (@(posedge aclk) disable iff (!aresetn)
        arready == ref_arready);
    a_read_accounting: assert property (@(posedge aclk) disable iff (!aresetn)
        rvalid == ref_rvalid);
    a_read_value: assert property (@(posedge aclk) disable iff (!aresetn)
        ref_rvalid |-> rvalid && {rresp, rdata} == {ref_rresp, ref_rdata});
    a_ar_has_r: assert property (@(posedge aclk) disable iff (!aresetn)
        ar_fire |=> rvalid);
    a_invalid_read: assert property (@(posedge aclk) disable iff (!aresetn)
        ar_fire && !read_hit |=> rvalid && rresp == SLVERR && rdata == '0);
    a_collision_old_value: assert property (@(posedge aclk) disable iff (!aresetn)
        ar_fire && commit && commit_hit && araddr == commit_addr
        |=> rvalid && rresp == OKAY && rdata == $past(read_word));

    c_aw_first: cover property (@(posedge aclk) disable iff (!aresetn)
        aw_count != 0 && w_count == 0 && w_fire);
    c_w_first: cover property (@(posedge aclk) disable iff (!aresetn)
        w_count != 0 && aw_count == 0 && aw_fire);
    c_together: cover property (@(posedge aclk) disable iff (!aresetn) aw_fire && w_fire);
    c_b_stall_release: cover property (@(posedge aclk) disable iff (!aresetn)
        (bvalid && !bready) ##1 b_fire);
    c_r_stall_release: cover property (@(posedge aclk) disable iff (!aresetn)
        (rvalid && !rready) ##1 r_fire);
    c_collision: cover property (@(posedge aclk) disable iff (!aresetn)
        ar_fire && commit && commit_hit && araddr == commit_addr && commit_strb != 0);
    c_invalid_write: cover property (@(posedge aclk) disable iff (!aresetn)
        b_fire && bresp == SLVERR);
    c_invalid_read: cover property (@(posedge aclk) disable iff (!aresetn)
        r_fire && rresp == SLVERR);
    c_reset_busy: cover property (@(posedge aclk)
        (aresetn && (aw_count != 0 || w_count != 0 || bvalid || rvalid))
        ##1 (boot_resetn && !warm_resetn) ##1 aresetn);

    for (genvar word_index = 0; word_index < 4; word_index++) begin : g_word
        localparam logic [7:0] ADDR = 8'(4 * word_index);
        // Capture the full write value and witness its subsequent R handshake.
        c_write_readback: cover property (@(posedge aclk) disable iff (!aresetn)
            (commit && commit_addr == ADDR && commit_strb == 4'hf && commit_data != '0)
            ##1 (ar_fire && araddr == ADDR)
            ##1 (r_fire && rresp == OKAY && rdata == $past(commit_data, 2)));
    end
    for (genvar mask_index = 0; mask_index < 16; mask_index++) begin : g_mask
        localparam logic [3:0] MASK = 4'(mask_index);
        c_strobe_commit: cover property (@(posedge aclk) disable iff (!aresetn)
            commit && commit_hit && commit_strb == MASK);
    end

    if (USE_BUFFERED) begin : g_buffered_covers
        c_two_aw_first: cover property (@(posedge aclk) disable iff (!aresetn)
            aw_count == 2 && w_count == 0);
        c_two_w_first: cover property (@(posedge aclk) disable iff (!aresetn)
            w_count == 2 && aw_count == 0);
        c_pipeline: cover property (@(posedge aclk) disable iff (!aresetn)
            aw_fire && w_fire && commit && b_fire);
        c_full: cover property (@(posedge aclk) disable iff (!aresetn)
            aw_count == 2 && w_count == 2 && b_count == 2 &&
            awvalid && wvalid && !awready && !wready && !bready);
        c_reset_full: cover property (@(posedge aclk)
            (aresetn && aw_count == 2 && w_count == 2 && b_count == 2)
            ##1 (boot_resetn && !warm_resetn) ##1 aresetn);
    end
endmodule
