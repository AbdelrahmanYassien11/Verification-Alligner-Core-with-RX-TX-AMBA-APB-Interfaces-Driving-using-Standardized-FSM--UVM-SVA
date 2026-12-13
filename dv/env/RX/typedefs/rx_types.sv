/******************************************************************
 * File:   rx_types.sv
 * Author: Abdelrahman Yassien
 * Email:  Abdelrahman.Yassien11@gmail.com
 * Date:   01/10/2025
 * Description: This file is the rx env, where rx env
 *              components are inestantiated, created and 
 *              connected.
 * 
 * Copyright (c) [2025] Abdelrahman Yassien. All Rights Reserved.
 * This file is part of the verification of AMBA rx Project.
  ******************************************************************/
`ifndef AY_RX_TYPES
`define AY_RX_TYPES

  typedef virtual rx_if rx_vif;

  // CONTROL
  typedef enum logic {RESETING = 0, WORKING = 1}   reset_n;
  typedef enum logic {VALID = 1, INVALID = 0}      rx_valid;
  typedef enum logic {OK = 0, ERROR = 1}           rx_err;
  typedef enum logic {NREADY = 0, READY = 1}       rx_ready;

`endif