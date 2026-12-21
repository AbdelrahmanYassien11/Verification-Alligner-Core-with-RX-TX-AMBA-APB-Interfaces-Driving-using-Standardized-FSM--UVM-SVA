/******************************************************************
 * File:   apb_tb_top.sv
 * Author: Abdelrahman Yassien
 * Email:  Abdelrahman.Yassien11@gmail.com
 * Date:   01/10/2025
 * Description: This file is the apb interfac, where apb
 *              signals are defined as well as their width
 * 
 * Copyright (c) [2025] Abdelrahman Yassien. All Rights Reserved.
 * This file is part of the verification of AMBA APB Project.
  ******************************************************************/

// Drawing a rose, a natural movement to your hand
// You said I could speak hyrogliphs and you'd understand
// but what if my mouth is shut, no words come around
// a dead language that doesn't have a sound...

//that night when we sang stranger's in the night
// a feeling of serenity, glassenheit

`include "uvm_macros.svh"

    module tb_top();
    
    import uvm_pkg::*;
    import test_pkg::*;

    bit clk;

    always #5ns clk = ~clk;

    apb_if apb_inf(.clk(clk));
    // md_if #(.IS_TX(0), .DATA_WIDTH(32)) rx_inf(.clk(clk));
    // md_if #(.IS_TX(1), .DATA_WIDTH(32)) tx_inf(.clk(clk));

    md_if rx_inf(.clk(clk));
    md_if tx_inf(.clk(clk));

    // Instantiate the DUT
    cfs_aligner dut(
        .clk            (clk),
        .reset_n        (apb_inf.preset_n),
        
        .paddr          (apb_inf.paddr),
        .pwrite         (apb_inf.pwrite),
        .psel           (apb_inf.psel),
        .penable        (apb_inf.penable),
        .pwdata         (apb_inf.pwdata),
        .pready         (apb_inf.pready),
        .prdata         (apb_inf.prdata),
        .pslverr        (apb_inf.pslverr),

        .md_rx_valid    (rx_inf.rx.md_valid),
        .md_rx_data     (rx_inf.rx.md_data),
        .md_rx_offset   (rx_inf.rx.md_offset),    
        .md_rx_size     (rx_inf.rx.md_size),
        .md_rx_ready    (rx_inf.rx.md_ready),    
        .md_rx_err      (rx_inf.rx.md_err),

        .md_tx_valid    (tx_inf.tx.md_valid),  
        .md_tx_data     (tx_inf.tx.md_data),
        .md_tx_offset   (tx_inf.tx.md_offset),    
        .md_tx_size     (tx_inf.tx.md_size),
        .md_tx_ready    (tx_inf.tx.md_ready),    
        .md_tx_err      (tx_inf.tx.md_err)
    );

    initial begin
        apb_inf.preset_n = 1;
        #2ns;
        apb_inf.preset_n = 0;
        #20ns;
        apb_inf.preset_n = 1;
        #120ns;
        apb_inf.preset_n = 0;
        #40ns;
        apb_inf.preset_n = 1;
        #120ns;
        apb_inf.preset_n = 0;
        #40ns;
        apb_inf.preset_n = 1;
    end
    
    initial begin
        $dumpfile("dump.vcd");
        $dumpvars;
        uvm_config_db#(virtual apb_if)::set(null, "uvm_test_top.env_h.apb_agt", "vif", apb_inf);
        // uvm_config_db#(virtual md_if)::set(null, "uvm_test_top.env.rx_agt", "vif", rx_inf);
        // uvm_config_db#(virtual md_if)::set(null, "uvm_test_top.env.tx_agt", "vif", tx_inf);

        run_test();
    end 

    endmodule : tb_top
