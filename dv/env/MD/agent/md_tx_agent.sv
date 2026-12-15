/******************************************************************
 * File:   tx_agt.sv
 * Author: Abdelrahman Yassien
 * Email:  Abdelrahman.Yassien11@gmail.com
 * Date:   01/10/2025
 * Description: This file is the tx agt, where the tx
 *              agt's logic is implemented as well as needed 
 *              TLM connections.
 * 
 * Copyright (c) [2025] Abdelrahman Yassien. All Rights Reserved.
 * This file is part of the verification of AMBA tx Project.
  ******************************************************************/
`ifndef AY_TX_AGT
`define AY_TX_AGT

    class tx_agent extends uvm_agent implements reset_handler;
    `uvm_component_utils(tx_agent)

    // tx_driver      drv;
    // tx_monitor     mon;
    // tx_sequencer   seqr;
    // tx_coverage    coverage;

    // tx_agent_config tx_agt_cfg;

    uvm_analysis_port#(base_sequence_item_mon) mon2agt;
    // uvm_analysis_port

    //------------------------------------------
    // Constructor for the agtironment component
    //------------------------------------------
        function new(string name = "tx_agent", uvm_component parent);
            super.new(name, parent);
        endfunction : new

    //-------------------------------------------------------------
    // Build phase for component creation, initialization & Setters
    //-------------------------------------------------------------
        function void build_phase(uvm_phase phase);
            tx_vif vif;
            super.build_phase(phase);

             //Creating Agent Config File Instance
            // tx_agt_cfg = tx_agent_config::type_id::create("tx_agt_cfg", this);
            
            //Getting Virtual Interface Instance
            if(!uvm_config_db#(virtual tx_if)::get(this, "", "vif", vif)) begin
                `uvm_fatal(get_type_name(), $sformatf("Could not get from the database the tx virtual interface using name"))
            end
            else begin
                // tx_agt_cfg.set_config(vif);
            end           
        
            // //Creating Agent Components
            // if(tx_agt_cfg.get_is_active() == UVM_ACTIVE) begin
            //     drv         = tx_driver::type_id::create("drv", this);
            //     seqr        = tx_sequencer::type_id::create("seqr", this);
            // end
            // mon         = tx_monitor::type_id::create("mon", this);
            
            // if(tx_agt_cfg.get_has_coverage()) begin
            //     coverage    = tx_coverage::type_id::create("coverage", this);
            //     coverage.tx_agt_cfg = tx_agt_cfg;
            // end

            // // Setting vif to agent components
            // if(tx_agt_cfg.get_is_active() == UVM_ACTIVE) begin
            //     uvm_config_db#(tx_vif)::set(this,"drv", "vif", tx_agt_cfg.get_vif());
            // end
            // uvm_config_db#(tx_vif)::set(this,"mon", "vif", tx_agt_cfg.get_vif());

            //Creating Agent's TLM Connections
            mon2agt     = new("mon2agt", this);
        endfunction : build_phase

    //---------------------------------------------------------
    // Connect Phase to connect the agtiornment TLM Components
    //---------------------------------------------------------
        function void connect_phase(uvm_phase phase);
            tx_vif vif;
            
            super.connect_phase(phase);

            // mon.tx_agt_cfg = tx_agt_cfg;

            //Connecting Sequencer to Driver
            // if(tx_agt_cfg.get_is_active() == UVM_ACTIVE) begin
            //     drv.seq_item_port.connect(seqr.seq_item_export);
            //     drv.tx_agt_cfg = tx_agt_cfg;
            // end

            // //connecting the monitor's analysis port to the agent's
            // mon.mon2agt.connect(mon2agt);
            // if(tx_agt_cfg.get_has_coverage()) begin
            //     mon2agt.connect(coverage.analysis_export_outputs);
            // end
        endfunction : connect_phase
    
        virtual task run_phase(uvm_phase phase);
            forever begin
                wait_reset_start();
                handle_reset(phase);
                wait_reset_end();
            end
        endtask

    endclass : tx_agent

`endif