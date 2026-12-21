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

`ifndef AY_APB_SEQ_ITEM_BASE
`define AY_APB_SEQ_ITEM_BASE
    class apb_base_sequence_item extends base_sequence_item;


        rand apb_addr        addr;
        rand apb_dir         dir;
        rand apb_data        data;

        `uvm_object_utils_begin(apb_base_sequence_item)
            // APB Inputs
            `uvm_field_int(addr, UVM_ALL_ON | UVM_HEX)
            `uvm_field_int(data, UVM_ALL_ON | UVM_HEX)
            `uvm_field_enum(apb_dir, dir, UVM_ALL_ON)
        `uvm_object_utils_end


    constraint data_distribution_c {
        data dist {
            'h0 := 1,
            (2**`AY_APB_MAX_DATA_WIDTH) - 1 := 1,
            ['h01 : ((2**`AY_APB_MAX_DATA_WIDTH) - 2)] := 1
        };
    }

    // // Address distribution
    // constraint address_distribution_c {
    //     addr dist {
    //         'h0 := 1,
    //         (2**`AY_APB_MAX_ADDR_WIDTH) - 1 := 1,
    //         ['h01 : ((2**`AY_APB_MAX_ADDR_WIDTH) - 1)] := 1,
    //     };
    // }

    // // Word alignment (32-bit access)
    // constraint word_alignment_c {
    //     addr[1:0] == 2'b00;
    // }

    //------------------------------------------
    // Constructor for the Environment Object
    //------------------------------------------
        function new(string name = "");
            super.new(name);
        endfunction : new

        function string convert2string();
            string s = $sformatf("DATA: x%0h, ADDR:x%0h, DIR:%0s", data, addr, dir.name());
            return s;
        endfunction : convert2string

    endclass : apb_base_sequence_item
`endif