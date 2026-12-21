/******************************************************************
 * File:   base_classes_pkg.sv
 * Author: Abdelrahman Yassien
 * Email:  Abdelrahman.Yassien11@gmail.com
 * Date:   01/10/2025
 * Description: This File is the base classes package, where the base
 *              classes of most of the comoponents used in the 
 *              environment will be
 *
 * Copyright (c) [2025] Abdelrahman Yassien. All Rights Reserved.
 * This file is part of the verification of AMBA APB Project.
  ******************************************************************/


`ifndef AY_BASE_CLASSES_PKG
`define AY_BASE_CLASSES_PKG
    `include "uvm_macros.svh"
    package base_classes_pkg;

        import uvm_pkg::*;

        `include "reset_handler.sv"

        `include "base_sequence_item.sv"
        `include "base_sequencer.sv"
        `include "base_sequence.sv"
    
    endpackage : base_classes_pkg

`endif