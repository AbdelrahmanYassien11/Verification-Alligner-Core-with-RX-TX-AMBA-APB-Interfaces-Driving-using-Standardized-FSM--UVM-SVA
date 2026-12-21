/******************************************************************
 * File:   apb_test_pkg.sv
 * Author: Abdelrahman Yassien
 * Email:  Abdelrahman.Yassien11@gmail.com
 * Date:   01/10/2025
 * Description: This File is the test package file, where test 
 *              files are being included
 * 
 * Copyright (c) [2025] Abdelrahman Yassien. All Rights Reserved.
 * This file is part of the verification of AMBA APB Project.
  ******************************************************************/

`ifndef AY_TEST_PKG
`define AY_TEST_PKG

    `include "uvm_macros.svh"

    package test_pkg;

        import uvm_pkg::*;
        import base_classes_pkg::*;
        import apb_agt_pkg::*;
        import env_pkg::*;

        `include "test_config.sv"
        `include "base_test.sv"
        `include "one_random_test.sv"
        `include "write_read_test.sv"

    endpackage : test_pkg
`endif