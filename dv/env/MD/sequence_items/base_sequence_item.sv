/******************************************************************
 * File:   apb_sequencer.sv
 * Author: Abdelrahman Yassien
 * Email:  Abdelrahman.Yassien11@gmail.com
 * Date:   01/10/2025
 * Description: This file is the apb sequencer, where the apb
 *              sequencer's logic is implemented as well as needed 
 *              TLM connections.
 * 
 * Copyright (c) [2025] Abdelrahman Yassien. All Rights Reserved.
 * This file is part of the verification of AMBA APB Project.
  ******************************************************************/

`ifndef AY_MD_TX_SEQ_ITEM_BASE
`define AY_MD_TX_SEQ_ITEM_BASE
    class md_tx_base_sequence_item extends uvm_sequence_item;


        `uvm_object_utils_begin(md_tx_base_sequence_item)
            // md Inputs
            // `uvm_field_enum(apb_dir, dir, UVM_ALL_ON)
        `uvm_object_utils_end

    //------------------------------------------
    // Constructor for the Environment Object
    //------------------------------------------
        function new(string name = "");
            super.new(name);
        endfunction : new

        // function string convert2string();
        //     string s = $sformatf("DATA: x%0h, ADDR:x%0h, DIR:%0s", data, addr, dir.name());
        //     return s;
        // endfunction : convert2string

    endclass : md_tx_base_sequence_item
`endif