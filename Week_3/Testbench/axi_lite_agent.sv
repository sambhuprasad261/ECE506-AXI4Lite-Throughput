`timescale 1ns/1ps

package axi_lite_agent_pkg;
    import uvm_pkg::*;
    import axi_lite_sequencer_pkg::*;
    import axi_lite_driver_pkg::*;
    import axi_lite_monitor_pkg::*;
    `include "uvm_macros.svh"

    class axi_lite_agent extends uvm_agent;
        `uvm_component_utils(axi_lite_agent)

        axi_lite_sequencer sequencer;
        axi_lite_driver driver;
        axi_lite_monitor monitor;

        function new(string name, uvm_component parent);
            super.new(name, parent);
        endfunction

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            if (get_is_active() == UVM_ACTIVE) begin
                sequencer = axi_lite_sequencer::type_id::create("sequencer", this);
                driver = axi_lite_driver::type_id::create("driver", this);
            end
            monitor = axi_lite_monitor::type_id::create("monitor", this);
        endfunction

        function void connect_phase(uvm_phase phase);
            super.connect_phase(phase);
            if (get_is_active() == UVM_ACTIVE)
                driver.seq_item_port.connect(sequencer.seq_item_export);
        endfunction
    endclass
endpackage
