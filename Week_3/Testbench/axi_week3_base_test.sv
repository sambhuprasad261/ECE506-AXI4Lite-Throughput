`timescale 1ns/1ps

package axi_week3_base_test_pkg;
    import uvm_pkg::*;
    import axi_lite_env_pkg::*;
    import axi_week3_base_seq_pkg::*;
    `include "uvm_macros.svh"

    virtual class axi_week3_base_test extends uvm_test;
        axi_week3_env env;
        bit buffered;

        function new(string name, uvm_component parent);
            super.new(name, parent);
        endfunction

        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            if (!uvm_config_db#(bit)::get(this, "", "buffered", buffered))
                `uvm_fatal("CONFIG", "Test requires the DUT variant")
            env = axi_week3_env::type_id::create("env", this);
        endfunction

        pure virtual function axi_week3_base_seq make_sequence();

        task run_phase(uvm_phase phase);
            axi_week3_base_seq seq;
            if (env.agent.get_is_active() != UVM_ACTIVE)
                `uvm_fatal("CONFIG", "A stimulus test requires an active agent")
            phase.raise_objection(this);
            seq = make_sequence();
            seq.buffered = buffered;
            seq.start(env.agent.sequencer);
            phase.drop_objection(this);
        endtask
    endclass
endpackage
