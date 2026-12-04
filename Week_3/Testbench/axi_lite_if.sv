`timescale 1ns/1ps

interface axi_lite_if(input logic aclk);
    logic aresetn = 0;
    logic [7:0] awaddr, araddr;
    logic [2:0] awprot, arprot;
    logic [31:0] wdata, rdata;
    logic [3:0] wstrb;
    logic [1:0] bresp, rresp;
    logic awvalid, awready, wvalid, wready, bvalid, bready;
    logic arvalid, arready, rvalid, rready;

    // Drive half a cycle before the handshake edge.
    clocking drv @(negedge aclk);
        default output #0;
        output aresetn, awaddr, awprot, awvalid, wdata, wstrb, wvalid;
        output bready, araddr, arprot, arvalid, rready;
    endclocking

    // Sample values that participate in the rising-edge handshake.
    clocking mon @(posedge aclk);
        default input #1step;
        input aresetn, awaddr, awprot, awvalid, awready, wdata, wstrb;
        input wvalid, wready, bresp, bvalid, bready;
        input araddr, arprot, arvalid, arready, rdata, rresp, rvalid, rready;
    endclocking
endinterface
