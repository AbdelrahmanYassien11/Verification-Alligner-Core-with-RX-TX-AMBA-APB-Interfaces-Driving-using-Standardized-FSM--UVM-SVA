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
`ifndef AY_MD_TYPES
`define AY_MD_TYPES

  typedef virtual md_if md_vif;

  // CONTROL
  typedef enum logic       {RESETING = 0, WORKING = 1}                                          reset_e;
  typedef enum logic       {VALID = 1, INVALID = 0}                                             md_valid_e;
  typedef enum logic       {OK = 0, ERROR = 1}                                                  md_err_e;
  typedef enum logic       {NREADY = 0, READY = 1}                                              md_ready_e;
  typedef enum logic [2:0] {ILLEGAL = 0, BYTE = 1, HALF_WORD = 2, THREE_BYTES = 3, WORD = 4}    md_size_e;

`endif