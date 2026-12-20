/******************************************************************
 * File:   apb_env_pkg.sv
 * Author: Abdelrahman Yassien
 * Email:  Abdelrahman.Yassien11@gmail.com
 * Date:   01/10/2025
 * Description: This File is the test package file, where environment 
 *              files are being included
 * 
 * Copyright (c) [2025] Abdelrahman Yassien. All Rights Reserved.
 * This file is part of the verification of AMBA APB Project.
  ******************************************************************/


`ifndef AY_ENV_PKG
`define AY_ENV_PKG
    `include "uvm_macros.svh"
    package env_pkg;

        import uvm_pkg::*;
        import apb_agt_pkg::*;
        import md_agt_pkg::*;

        `include "env_config.sv"
        `include "base_sequencer.sv"
        `include "base_sequence.sv"
        `include "one_random_sequence.sv"
        `include "write_read_sequence.sv"

        `include "env.sv"
    endpackage : env_pkg

`endif