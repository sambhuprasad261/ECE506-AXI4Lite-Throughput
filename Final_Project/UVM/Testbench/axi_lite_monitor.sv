`timescale 1ns/1ps

package axi_lite_monitor_pkg;
    import uvm_pkg::*;
    import axi_lite_types_pkg::*;
    `include "uvm_macros.svh"

    class axi_lite_monitor extends uvm_monitor;
        `uvm_component_utils(axi_lite_monitor)

        virtual axi_lite_if vif;
        uvm_analysis_port #(sample_t) samples;

        function new(string name, uvm_component parent);
            super.new(name, parent);
            samples = new("samples", this);
        endfunction

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            if (!uvm_config_db#(virtual axi_lite_if)::get(this, "", "vif", vif))
                `uvm_fatal("CONFIG", "Monitor requires axi_lite_if")
        endfunction

        task run_phase(uvm_phase phase);
            sample_t s;
            forever begin
                @(vif.mon);
                s = '{aresetn: vif.mon.aresetn,
                      awvalid: vif.mon.awvalid, awready: vif.mon.awready, awaddr: vif.mon.awaddr,
                      wvalid: vif.mon.wvalid, wready: vif.mon.wready, wdata: vif.mon.wdata,
                      wstrb: vif.mon.wstrb, bvalid: vif.mon.bvalid, bready: vif.mon.bready,
                      bresp: vif.mon.bresp, arvalid: vif.mon.arvalid, arready: vif.mon.arready,
                      araddr: vif.mon.araddr, rvalid: vif.mon.rvalid, rready: vif.mon.rready,
                      rdata: vif.mon.rdata, rresp: vif.mon.rresp};
                samples.write(s);
            end
        endtask
    endclass
endpackage
