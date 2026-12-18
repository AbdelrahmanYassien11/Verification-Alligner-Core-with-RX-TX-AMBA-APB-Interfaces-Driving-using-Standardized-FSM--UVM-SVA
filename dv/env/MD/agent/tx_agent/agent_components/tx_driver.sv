/******************************************************************
 * File:   apb_driver.sv
 * Author: Abdelrahman Yassien
 * Email:  Abdelrahman.Yassien11@gmail.com
 * Date:   01/10/2025
 * Description: This file is the apb driver, where the apb
 *              driver's logic is implemented as well as needed 
 *              TLM connections.
 * 
 * Copyright (c) [2025] Abdelrahman Yassien. All Rights Reserved.
 * This file is part of the verification of AMBA APB Project.
  ******************************************************************/
`ifndef AY_TX_DRV
`define AY_TX_DRV

    class tx_driver extends uvm_driver#(tx_sequence_item_drv, tx_sequence_item_mon) implements reset_handler;
    `uvm_component_utils(tx_driver)

    local tx_vif vif;
    local uvm_event drive_done;
    tx_agent_config tx_agt_cfg;
    protected process process_drive_multiple_transaction;
    //------------------------------------------
    // Constructor for the driverironment component
    //------------------------------------------
        function new(string name = "", uvm_component parent);
            super.new(name, parent);
        endfunction : new

    //-------------------------------------------------------------
    // Build phase for component creation, initialization & Setters
    //-------------------------------------------------------------
        function void build_phase(uvm_phase phase);
            super.build_phase(phase);
            drive_done = new();
        endfunction : build_phase

    //---------------------------------------------------------
    // Connect Phase to connect the driveriornment TLM Components
    //---------------------------------------------------------
        function void connect_phase(uvm_phase phase);
            super.connect_phase(phase);
            //Getting Virtual Interface Instance

        endfunction : connect_phase


    local bit  [1:0] state, next_state;
    localparam IDLE = 2'b0, SETUP = 2'b01, ACCESS = 2'b10, RESPONSE = 2'b11;
    //---------------------------------------
    // Run phase
    //---------------------------------------
        task run_phase(uvm_phase phase);
            super.run_phase(phase);
            // if(!uvm_config_db#(virtual tx_if)::get(this, "", "vif", vif)) begin
            //     `uvm_fatal(get_type_name(), $sformatf("Could not get from the database the tx virtual interface using name"))
            // end

            // forever begin
            //     fork
            //         begin
            //             wait_reset_end();
            //             drive_multiple_transaction();
            //             disable fork;
            //         end
            //     join
            // end
        endtask : run_phase
    
    //Task for waiting the reset to be finished
        protected virtual task wait_reset_end();
            tx_agt_cfg.wait_reset_end();
        endtask

        protected virtual task drive_multiple_transaction;
            // fork
            //     begin
            //         process_drive_multiple_transaction = process::self();

            //             forever begin
            //                 seq_item_port.get_next_item(req);
            //                 `uvm_info(get_type_name(), req.convert2string(), UVM_LOW)
            //                 // @(vif.driver_cb);
            //                 forever begin
            //                     drive_transaction(req);
            //                     if(drive_done.is_on()) begin
            //                         drive_done.reset(0);
            //                         break;
            //                     end
            //                 end
            //                 seq_item_port.item_done();
            //             end
            //     end
            // join
        endtask : drive_multiple_transaction

        virtual function void handle_reset(uvm_phase phase);
            // tx_vif vif = tx_agt_cfg.get_vif();
            // if(process_drive_multiple_transaction != null) begin
            //     process_drive_multiple_transaction.kill();
            //     process_drive_multiple_transaction = null;
            // end
            // state                    = IDLE;
            // vif.driver_cb.psel      <= 0;
            // vif.driver_cb.penable   <= 0;
            // vif.driver_cb.pwrite    <= 0;
            // vif.driver_cb.paddr     <= 0;
            // vif.driver_cb.pwdata    <= 0;
        endfunction : handle_reset

        task drive_transaction(tx_sequence_item_drv req);
            // tx_sequence_item_mon rsp = tx_sequence_item_mon::type_id::create("rsp");
            // @(vif.driver_cb);
            // state_ctrl(req);
            // case (state)
            //     IDLE:   `uvm_warning(get_type_name(), "Shouldn't happen")
            //     SETUP:  begin
            //         for(int i = 0; i < req.pre_send_delay; i++) begin
            //             @(vif.driver_cb);
            //         end
            //         `uvm_info(get_type_name(), "SETUP" , UVM_LOW)
            //         vif.driver_cb.pwrite    <= int'(req.dir);
            //         vif.driver_cb.paddr     <= req.addr;
            //         vif.driver_cb.psel      <= 1;
            //         vif.driver_cb.penable   <= 0;
            //         if(req.dir == WRITE) begin
            //             vif.driver_cb.pwdata <= req.data;
            //         end
            //     end
            //     ACCESS: begin
            //         `uvm_info(get_type_name(), "ACCESS" , UVM_LOW)
            //         vif.driver_cb.penable <= 1'b1;
            //     end
            //     RESPONSE: begin
            //         `uvm_info(get_type_name(), "RESPONSE" , UVM_LOW)
            //         while (vif.monitor_cb.pready != 1'b1) begin 
            //             @(vif.driver_cb); 
            //         end
            //         rsp.data = vif.monitor_cb.prdata;
            //         rsp.pslverr = apb_pslverr'(vif.monitor_cb.pslverr);
            //         `uvm_info(get_type_name(), rsp.convert2string(), UVM_HIGH)

            //         state                    = IDLE;
            //         vif.driver_cb.psel      <= 0;
            //         vif.driver_cb.penable   <= 0;
            //         vif.driver_cb.pwrite    <= 0;
            //         vif.driver_cb.paddr     <= 0;
            //         vif.driver_cb.pwdata    <= 0;

            //         for(int i = 0; i < req.post_send_delay; i++) begin
            //             @(vif.driver_cb);
            //         end
            //         drive_done.trigger();                    
            //     end
            // endcase

        endtask : drive_transaction


        task state_ctrl(input tx_sequence_item_drv req);
        //     case (state)
        //         IDLE: begin 
        //             state = SETUP;
        //         end
        //         SETUP: begin
        //             state = ACCESS;
        //         end
        //         ACCESS: begin
        //             if(vif.monitor_cb.pready == NREADY && vif.monitor_cb.penable) begin 
        //                 state = ACCESS;
        //             end
        //             else if (vif.monitor_cb.pready == READY && vif.monitor_cb.penable) begin
        //                 state = RESPONSE;
        //             end
        //             else begin
        //                 `uvm_fatal(get_type_name(), "undefined state")
        //             end
        //         end
        //         RESPONSE: begin
        //             state = IDLE;
        //         end
        //         default: `uvm_fatal(get_type_name(), "undefined state")  
        //     endcase
        endtask : state_ctrl

    endclass : tx_driver

`endif