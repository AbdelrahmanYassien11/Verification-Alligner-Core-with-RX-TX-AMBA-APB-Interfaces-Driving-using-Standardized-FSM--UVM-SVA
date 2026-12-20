/******************************************************************
 * File:   rx_md_if.sv
 * Author: Abdelrahman Yassien
 * Email:  Abdelrahman.Yassien11@gmail.com
 * Date:   01/10/2025
 * Description: This file is the md interface, where md
 *              signals are defined as well as their width
 * 
 * Copyright (c) [2025] Abdelrahman Yassien. All Rights Reserved.
 * This file is part of the verification of AMBA md Project.
  ******************************************************************/
`ifndef AY_md_if
`define AY_md_if

    `include "md_defines.svh"
    `include "md_types.sv"
    interface md_if#(int unsigned DATA_WIDTH = 32)(input clk);

      //Width of the offset signal
      localparam OFFSET_WIDTH = $clog2(DATA_WIDTH/8) < 1 ? 1 : $clog2(DATA_WIDTH/8);
      
      //Width of the size signal
      localparam SIZE_WIDTH = $clog2(DATA_WIDTH/8) + 1;

        logic preset_n;

        // MD structure
        typedef struct packed {

        logic md_valid;

        logic[OFFSET_WIDTH-1:0] md_offset;

        logic[SIZE_WIDTH-1:0]   md_size;

        logic[DATA_WIDTH-1:0]   md_data;

        logic md_ready;

        logic md_err;

        logic md_irq;
        } md_transfer_t;

        md_transfer_t tx;
        md_transfer_t rx; 


    // ============================================
    // ENUMS TO VIEW VALUES IN WAVEFORM
    // ============================================
        reset_e         RX_reset_view;
        md_valid_e      RX_valid_view;
        md_size_e       RX_size_view;
        md_err_e        RX_error_view;
        md_ready_e      RX_ready_view;

        assign  RX_reset_view     = reset_e'(preset_n);
        assign  RX_valid_view     = md_valid_e'(rx.md_valid);
        assign  RX_size_view      = md_size_e'(rx.md_size);
        assign  RX_err_view       = md_err_e'(rx.md_err);
        assign  RX_ready_view     = md_ready_e'(rx.md_ready);

        reset_e         TX_reset_view;
        md_valid_e      TX_valid_view;
        md_size_e       TX_size_view;
        md_err_e        TX_error_view;
        md_ready_e      TX_ready_view;

        assign  TX_reset_view     = reset_e'(preset_n);
        assign  TX_valid_view     = md_valid_e'(tx.md_valid);
        assign  TX_size_view      = md_size_e'(tx.md_size);
        assign  TX_err_view       = md_err_e'(tx.md_err);
        assign  TX_ready_view     = md_ready_e'(tx.md_ready);



        //  if its set to 1, the assertions work, otherwise they're turned off.
        bit has_checks;
        int hang_threshold;
        initial begin
            has_checks = 1;
        end

    // ============================================
    // CLOCKING BLOCKS
    // ============================================
        
        // Driver Clocking Block (Master Side)
        // Used by driver to drive inputs to DUT
        clocking master_driver_cb @(posedge clk);
            default input #1step output #1ns;  // Setup/hold timing
            
            output md_valid  = rx.md_valid;
            output md_data   = rx.md_data;
            output md_offset = rx.md_offset;
            output md_size   = rx.md_size;

        endclocking
        
        // Monitor Clocking Block (Master Side)
        // Used by monitor to sample all signals
        clocking master_monitor_cb @(posedge clk);
            default input #1step;  // Sample just before clock edge

            input   md_ready   =  rx.md_ready;
            input   md_err     =  rx.md_err;            
            input   md_valid   =  rx.md_valid;
            input   md_data    =  rx.md_data;
            input   md_offset  =  rx.md_offset;
            input   md_size    =  rx.md_size;

        endclocking

         // Driver Clocking Block (Slave Side)
        // Used by driver to drive inputs to DUT
        clocking slave_driver_cb @(posedge clk);
            default input #1step output #1ns;  // Setup/hold timing

            output  md_ready = tx.md_ready;
            output  md_err   = tx.md_err;            
        endclocking

        // Monitor Clocking Block (Slave Side)
        // Used by monitor to sample all signals
        clocking slave_monitor_cb @(posedge clk);
            default input #1step;  // Sample just before clock edge

            input  md_valid   = tx.md_valid;
            input  md_data    = tx.md_data;
            input  md_offset  = tx.md_offset;
            input  md_size    = tx.md_size;
            input  md_ready   = tx.md_ready;
            input  md_err     = tx.md_err;            

        endclocking


    endinterface : md_if
    
`endif