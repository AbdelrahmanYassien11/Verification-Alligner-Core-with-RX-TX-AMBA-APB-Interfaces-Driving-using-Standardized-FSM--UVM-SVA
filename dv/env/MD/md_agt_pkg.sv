/******************************************************************
 * File:   apb_agt_pkg.sv
 * Author: Abdelrahman Yassien
 * Email:  Abdelrahman.Yassien11@gmail.com
 * Date:   01/10/2025
 * Description: This File is the test package file, where agent 
 *              files are being included
 * 
 * Copyright (c) [2025] Abdelrahman Yassien. All Rights Reserved.
 * This file is part of the verification of AMBA APB Project.
 ******************************************************************/

`ifndef AY_MD_AGT_PKG
`define AY_MD_AGT_PKG
    `include "uvm_macros.svh"

    package md_agt_pkg;

        import uvm_pkg::*;
        import base_classes_pkg::*;
        
        `include "md_defines.svh"
        `include "md_types.sv"
        `include "md_base_sequence_item.sv"
        `include "md_agent_config.sv"


        `include "md_agent.sv"
        `include "md_rx_agent.sv"
        `include "md_tx_agent.sv"

    endpackage : md_agt_pkg

`endif