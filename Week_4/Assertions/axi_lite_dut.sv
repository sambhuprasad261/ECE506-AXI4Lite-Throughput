`timescale 1ns/1ps

module axi_lite_dut #(parameter bit USE_BUFFERED = 1) (
    input  logic        aclk, aresetn,
    input  logic [7:0]  awaddr,
    input  logic [2:0]  awprot,
    input  logic        awvalid,
    output logic        awready,
    input  logic [31:0] wdata,
    input  logic [3:0]  wstrb,
    input  logic        wvalid,
    output logic        wready,
    output logic [1:0]  bresp,
    output logic        bvalid,
    input  logic        bready,
    input  logic [7:0]  araddr,
    input  logic [2:0]  arprot,
    input  logic        arvalid,
    output logic        arready,
    output logic [31:0] rdata,
    output logic [1:0]  rresp,
    output logic        rvalid,
    input  logic        rready
);
    if (USE_BUFFERED) begin : g_buffered
        axi_lite_buffered impl (.*);
    end else begin : g_baseline
        axi_lite_baseline impl (.*);
    end
endmodule
