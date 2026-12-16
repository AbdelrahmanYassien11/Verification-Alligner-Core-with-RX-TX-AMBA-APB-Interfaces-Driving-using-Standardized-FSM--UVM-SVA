/******************************************************************
 * File:   md_if.sv
 * Author: Abdelrahman Yassien
 * Email:  Abdelrahman.Yassien11@gmail.com
 * Date:   01/10/2025
 * Description: This file is the md interface, where md
 *              signals are defined as well as their width
 * 
 * Copyright (c) [2025] Abdelrahman Yassien. All Rights Reserved.
 * This file is part of the verification of AMBA md Project.
  ******************************************************************/
`ifndef AY_MD_IF
`define AY_MD_IF

    `include "md_defines.svh"
    `include "md_types.sv"
    interface md_if#(int unsigned DATA_WIDTH = 32)(input clk);


        //Width of the offset signal
        localparam OFFSET_WIDTH = $clog2(DATA_WIDTH/8) < 1 ? 1 : $clog2(DATA_WIDTH/8);
        
        //Width of the size signal
        localparam SIZE_WIDTH = $clog2(DATA_WIDTH/8) + 1;

        logic preset_n;

        logic md_valid;

        logic[OFFSET_WIDTH-1:0] md_offset;

        logic[SIZE_WIDTH-1:0]   md_size;

        logic[DATA_WIDTH-1:0]   md_data;

        logic md_ready;

        logic md_err;

        logic md_irq;


    // ============================================
    // ENUMS TO VIEW VALUES IN WAVEFORM
    // ============================================
        reset_e         reset_view;
        md_valid_e      valid_view;
        md_size_e       size_view;
        md_err_e        error_view;
        md_ready_e      ready_view;

        assign  reset_view     = reset_e'(preset_n);
        assign  valid_view     = md_valid_e'(md_valid);
        assign  size_view      = md_size_e'(md_size);
        assign  err_view       = md_err_e'(md_err);
        assign  ready_view     = md_ready_e'(md_ready);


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
            
            output md_valid;
            output md_data;
            output md_offset;
            output md_size;
            input  md_ready;
            input  md_err;

        endclocking
        
        // Monitor Clocking Block (Master Side)
        // Used by monitor to sample all signals
        clocking master_monitor_cb @(posedge clk);
            default input #1step;  // Sample just before clock edge

            output  md_ready;
            output  md_err;            
            input   md_valid;
            input   md_data;
            input   md_offset;
            input   md_size;

        endclocking
        
        // Driver Clocking Block (Slave Side)
        // Used by driver to drive inputs to DUT
        clocking slave_driver_cb @(posedge clk);
            default input #1step output #1ns;  // Setup/hold timing

            output  md_ready;
            output  md_err;            
            input   md_valid;
            input   md_data;
            input   md_offset;
            input   md_size;


        endclocking
        
        // Monitor Clocking Block (Slave Side)
        // Used by monitor to sample all signals
        clocking slave_monitor_cb @(posedge clk);
            default input #1step;  // Sample just before clock edge

            output md_valid;
            output md_data;
            output md_offset;
            output md_size;
            input  md_ready;
            input  md_err;            

        endclocking

    // ============================================
    // MODPORTS
    // ============================================
        
        // // Driver modport - connects to UVM driver
        // modport driver_mp (
        //     clocking driver_cb,
        //     input clk,
        //     input preset_n
        // );
        
        // // Monitor modport - connects to UVM monitor
        // modport monitor_mp (
        //     clocking monitor_cb,
        //     input clk,
        //     input preset_n
        // );
        
        // // Passive modport - Assertions
        // modport passive_mp (
        //     input paddr,
        //     input valid,
        //     input psel,
        //     input offset,
        //     input pwdata,
        //     input ready,
        //     input prdata,
        //     input err,
        //     input clk,
        //     input preset_n
        // );


    endinterface : md_if
    
`endif