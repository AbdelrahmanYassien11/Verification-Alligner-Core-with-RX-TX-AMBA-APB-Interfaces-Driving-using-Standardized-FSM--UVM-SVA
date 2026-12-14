/******************************************************************
 * File:   md_agt.sv
 * Author: Abdelrahman Yassien
 * Email:  Abdelrahman.Yassien11@gmail.com
 * Date:   01/10/2025
 * Description: This file is the md agt, where the md
 *              agt's logic is implemented as well as needed 
 *              TLM connections.
 * 
 * Copyright (c) [2025] Abdelrahman Yassien. All Rights Reserved.
 * This file is part of the verification of AMBA md Project.
  ******************************************************************/
`ifndef AY_MD_AGT
`define AY_MD_AGT

    class md_agent#(int unsigned DATA_WIDTH = 32) extends uvm_agent implements reset_handler;
    `uvm_component_utils(md_agent)

    md_agent_config md_agt_cfg;

    // uvm_analysis_port

    //------------------------------------------
    // Constructor for the agtironment component
    //------------------------------------------
        function new(string name = "md_agent", uvm_component parent);
            super.new(name, parent);
        endfunction : new

    //-------------------------------------------------------------
    // Build phase for component creation, initialization & Setters
    //-------------------------------------------------------------
        function void build_phase(uvm_phase phase);
            md_vif vif;
            super.build_phase(phase);

             //Creating Agent Config File Instance
            md_agt_cfg = md_agent_config::type_id::create("md_agt_cfg", this);
            
            // //Getting Virtual Interface Instance
            // if(!uvm_config_db#(virtual md_if)::get(this, "", "vif", vif)) begin
            //     `uvm_fatal(get_type_name(), $sformatf("Could not get from the database the md virtual interface using name"))
            // end
            // else begin
            //     md_agt_cfg.set_config(vif);
            // end           
        endfunction : build_phase

    //---------------------------------------------------------
    // Connect Phase to connect the agtiornment TLM Components
    //---------------------------------------------------------
        function void connect_phase(uvm_phase phase);            
            super.connect_phase(phase);
        endfunction : connect_phase


    //Task for waiting the reset to start
    protected virtual task wait_reset_start();
      md_agt_cfg.wait_reset_start();
    endtask
         
    //Task for waiting the reset to be finished
    protected virtual task wait_reset_end();
      md_agt_cfg.wait_reset_end();
    endtask
    
    //Function to handle the reset
    virtual function void handle_reset(uvm_phase phase);
      uvm_component children[$];
      
      get_children(children);
      
      foreach(children[idx]) begin
        md_reset_handler reset_handler;
        
        if($cast(reset_handler, children[idx])) begin
          reset_handler.handle_reset(phase);
        end
      end
    endfunction
    
    virtual task run_phase(uvm_phase phase);
      forever begin
        wait_reset_start();
        handle_reset(phase);
        wait_reset_end();
      end
    endtask

    endclass : md_agent

`endif