`timescale 1ns/1ps

module axi_lite_protocol_sva #(parameter bit FORMAL_MODE = 0) (
    input logic aclk, aresetn,
    input logic [7:0] awaddr, araddr,
    input logic [2:0] awprot, arprot,
    input logic [31:0] wdata, rdata,
    input logic [3:0] wstrb,
    input logic [1:0] bresp, rresp,
    input logic awvalid, awready, wvalid, wready, bvalid, bready,
    input logic arvalid, arready, rvalid, rready
);
    property p_aw_hold;
        @(posedge aclk) disable iff (!aresetn)
        awvalid && !awready |=> awvalid && $stable({awaddr, awprot});
    endproperty

    property p_w_hold;
        @(posedge aclk) disable iff (!aresetn)
        wvalid && !wready |=> wvalid && $stable({wdata, wstrb});
    endproperty

    property p_ar_hold;
        @(posedge aclk) disable iff (!aresetn)
        arvalid && !arready |=> arvalid && $stable({araddr, arprot});
    endproperty

    if (FORMAL_MODE) begin : g_assumptions
        m_aw_hold: assume property (p_aw_hold);
        m_w_hold:  assume property (p_w_hold);
        m_ar_hold: assume property (p_ar_hold);
    end else begin : g_driver_checks
        a_aw_hold: assert property (p_aw_hold)
            else $fatal(1, "AW changed while stalled");
        a_w_hold: assert property (p_w_hold)
            else $fatal(1, "W changed while stalled");
        a_ar_hold: assert property (p_ar_hold)
            else $fatal(1, "AR changed while stalled");
    end

    a_b_hold: assert property (@(posedge aclk) disable iff (!aresetn)
        bvalid && !bready |=> bvalid && $stable(bresp))
        else $fatal(1, "B changed while stalled");

    a_r_hold: assert property (@(posedge aclk) disable iff (!aresetn)
        rvalid && !rready |=> rvalid && $stable({rresp, rdata}))
        else $fatal(1, "R changed while stalled");

    a_reset_ready: assert property (@(posedge aclk)
        !aresetn |-> !(awready || wready || arready))
        else $fatal(1, "A request channel is ready during reset");

    a_reset_responses: assert property (@(posedge aclk)
        !aresetn |=> !(bvalid || rvalid))
        else $fatal(1, "A response survived reset");
endmodule
