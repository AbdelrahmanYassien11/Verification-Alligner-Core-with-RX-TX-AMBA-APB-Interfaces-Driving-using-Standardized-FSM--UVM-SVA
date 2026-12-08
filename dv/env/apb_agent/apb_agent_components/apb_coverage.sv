//  covergroup pwdata_df_tog_cg(input apb_data position, input apb_sequence_item_mon cov);
//     option.per_instance = 1;
//     df: coverpoint (cov.data & position) != 0 ;
//  endgroup : pwdata_df_tog_cg

//  covergroup pwdata_dt_tog_cg(input apb_data position, input apb_sequence_item_mon cov);
//     option.per_instance = 1;    
//     dt: coverpoint (cov.data & position) != 0  {
//       bins tr[] = (0 => 1, 1 => 0);
//     }
//  endgroup : pwdata_dt_tog_cg

//   covergroup addr_cg_dt (input int i, input int k, input apb_sequence_item_mon cov);
//     option.name = $sformatf("%0h => %0h", reg_addrs[i], reg_addrs[k]);
//     coverpoint cov.addr {
//       // auto-generate all transitions dynamically
//       bins addr_dt[] = (reg_addrs[i] => reg_addrs[k]);
//     }
//   endgroup : addr_cg_dt

// covergroup pwrite_cg_df(input int i, input apb_sequence_item_mon cov);
// 	option.name = (i == WRITE) ? "WRITE" :
//                 (i == READ)  ? "READ" :
//                 "Invalid";
// 	option.per_instance = 1;
// 	df: coverpoint cov.dir {
// 		bins dir[] = {i};
// 	}
// endgroup : pwrite_cg_df

// covergroup pwrite_cg_dt(input int i, input int k, input apb_sequence_item_mon cov);
// 	option.name = ((i == WRITE) && (k == READ))  ? "WRITE => READ" :
//                 ((i == READ)  && (k == WRITE)) ? "READ  => WRITE":
//                 ((i == WRITE) && (k == WRITE)) ? "WRITE => WRITE":
//                 ((i == READ) && (k == READ))   ? "READ  => READ":
//                   "Invalid";
// 	option.per_instance = 1;
// 	df: coverpoint cov.dir {
// 		bins dir[] = (i => k);
// 	}
// endgroup : pwrite_cg_dt

// covergroup pready_cg_df(input int i, input apb_sequence_item_mon cov);
// 	option.name = (i == READY) ?  "READY" :
//                 (i == NREADY)? "NOT READY" :
//                 "Invalid";
// 	option.per_instance = 1;
// 	df: coverpoint cov.pready {
// 		bins dir[] = {i};
// 	}
// endgroup : pready_cg_df

// covergroup pready_cg_dt(input int i, input int k, input apb_sequence_item_mon cov);
// 	option.name = ((i == READY) && (k == NREADY))  ? "READY => NREADY" :
//                 ((i == NREADY)  && (k == READY)) ? "NREADY  => READY":
//                 ((i == READY) && (k == READY)) ?   "READY => READY":
//                 ((i == NREADY) && (k == NREADY)) ? "NREADY  => NREADY":
//                   "Invalid";
// 	option.per_instance = 1;
// 	df: coverpoint cov.pready {
// 		bins dir[] = (i => k);
// 	}
// endgroup : pready_cg_dt

// covergroup pslverr_cg_df(input int i, input apb_sequence_item_mon cov);
// 	option.name = (i == OK) ?  "OK" :
//                 (i == ERROR)? "ERROR" :
//                 "Invalid";
// 	option.per_instance = 1;
// 	df: coverpoint cov.pslverr {
// 		bins dir[] = {i};
// 	}
// endgroup : pslverr_cg_df

// covergroup pslverr_cg_dt(input int i, input int k, input apb_sequence_item_mon cov);
// 	option.name = ((i == OK) && (k == ERROR))  ? "OK => ERROR" :
//                 ((i == ERROR)  && (k == OK)) ? "ERROR  => OK":
//                 ((i == OK) && (k == OK)) ?   "OK => OK":
//                 ((i == ERROR) && (k == ERROR)) ? "ERROR  => ERROR":
//                   "Invalid";
// 	option.per_instance = 1;
// 	df: coverpoint cov.pslverr {
// 		bins dir[] = (i => k);
// 	}
// endgroup : pslverr_cg_dt

class apb_tog_df_cov_cg#(type T = int, string type_name) extends uvm_component;
  `uvm_component_param_utils(apb_tog_df_cov_cg#(T, type_name))

    covergroup tog_cov with function sample(input T val, input int unsigned position);
      option.per_instance = 1;
      df: coverpoint (val & position) != 0;
    endgroup
    
    function new(string name, uvm_component parent);
      super.new(name, parent);
      tog_cov = new();
    endfunction
  
    //Function used to sample the information
    virtual function void sample(T val, int unsigned i);
    	tog_cov.set_inst_name($sformatf("%0s[%0d]", type_name, i));
      tog_cov.sample(val, 16'b1 << i);
    endfunction : sample

endclass : apb_tog_df_cov_cg


class apb_tog_dt_cov_cg#(type T = int, string type_name) extends uvm_component;
  `uvm_component_param_utils(apb_tog_dt_cov_cg#(T, type_name))

    covergroup dt_tog with function sample(input T val, input int unsigned position);
      option.per_instance = 1;
      dt: coverpoint (val & position) != 0 {
        bins dt[] = (0 => 1, 1 => 0);
      }
    endgroup
    
    function new(string name, uvm_component parent);
      super.new(name, parent);
      dt_tog = new();
    endfunction
  
    //Function used to sample the information
    virtual function void sample(T val, int unsigned i);
    	dt_tog.set_inst_name($sformatf("%0s[%0d]", type_name, i));
      dt_tog.sample(val, 16'b1 << i);
    endfunction : sample

endclass : apb_tog_dt_cov_cg


class apb_coverage extends uvm_component;

  //Wrapper over the toggle data frame and data transition coverage of different busses
  apb_tog_df_cov_cg#(apb_addr, "paddr_tog_df") paddr_tog_df[`AY_APB_MAX_ADDR_WIDTH];
  apb_tog_dt_cov_cg#(apb_addr, "paddr_tog_dt") paddr_tog_dt[`AY_APB_MAX_ADDR_WIDTH];

  apb_tog_df_cov_cg#(apb_data, "pwdata_tog_df") pwdata_tog_df[`AY_APB_MAX_DATA_WIDTH];
  apb_tog_dt_cov_cg#(apb_data, "pwdata_tog_dt") pwdata_tog_dt[`AY_APB_MAX_DATA_WIDTH];

  //uvm_component test_name;
  string test_name;

  apb_agent_config apb_agt_cfg;
  // rst_seq_item reset_seq_h;
  apb_sequence_item_mon output_cov_copied, input_cov_copied;
  apb_sequence_item_mon input_item, output_item;

  //---------------------------------------
  // Declare TLM component for reset
  //---------------------------------------
  // uvm_analysis_export #(rst_seq_item) reset_collected_export;

  // Analysis exports
  uvm_analysis_export #(apb_sequence_item_mon) analysis_export_inputs;
  uvm_analysis_export #(apb_sequence_item_mon) analysis_export_outputs;

  // TLM FIFOs
  // uvm_tlm_analysis_fifo #(rst_seq_item) reset_fifo;
  uvm_tlm_analysis_fifo #(apb_sequence_item_mon) inputs_fifo;
  uvm_tlm_analysis_fifo #(apb_sequence_item_mon) outputs_fifo;

  // Transaction counter
  int count_trans;

  pwdata_df_tog_cg pwdata_df_tog_cg_bits  [`AY_APB_MAX_DATA_WIDTH-1:0];
  pwdata_dt_tog_cg pwdata_dt_tog_cg_bits  [`AY_APB_MAX_DATA_WIDTH-1:0];

	pwrite_cg_df   pwrite_cg_df_vals   [2**1];
	pwrite_cg_dt   pwrite_cg_dt_vals   [2**1] [2**1];

  pslverr_cg_df   pslverr_cg_df_vals   [2**1];
	pslverr_cg_dt   pslverr_cg_dt_vals   [2**1] [2**1];

  pready_cg_df   pready_cg_df_vals   [2**1];
	pready_cg_dt   pready_cg_dt_vals   [2**1] [2**1];

  addr_cg_dt     addr_cg_dt_vals    [4] [4];

  // Register with factory
  `uvm_component_utils_begin(apb_coverage)
  `uvm_field_int(count_trans, UVM_DEFAULT)
  `uvm_component_utils_end

  bit has_coverage;

  covergroup cover_item with function sample(apb_sequence_item_mon item);
    option.per_instance = 1;

    direction : coverpoint item.dir {
      option.comment = "Direction of the APB Transfer";
    }

    response : coverpoint item.pslverr {
      option.comment = "Response of the APB to the Transfer";
    }

    length  : coverpoint item.transaction_length {
      bins le_2               = {2};
      bins le_3_to_10[8]      = {[3:10]};
      bins le_11_plus         = {[11:$]};
      illegal_bins sub_two    = {[$:1]};
      option.comment = "The length of the APB Transaction";
    }

    b4_item_delay : coverpoint item.cycles_b4_item {
      option.comment = "The delay before the next transaction is started";      
      bins back2back       = {0};
      bins delay__5[5]   = {[1:5]};
      bins delay_gt_5      = {[6:$]};
    }

    reg_address_access: coverpoint item.addr{
      option.comment = "Register Address Values";
      bins CTRL    = {CTRL_ADDR};
      bins STATUS  = {STATUS_ADDR};
      bins IRQEN   = {IRQEN_ADDR};
      bins IRQ     = {IRQ_ADDR};
    }

    direction_repittion: coverpoint item.dir{
      option.comment = "Direction repition across multiple transfers";
      bins dir_repeats[] = ([READ:WRITE] {* 5});
    }

    ready_repeat: coverpoint cov.dir  {
      option.comment = "PREADY repition across multiple transfers";
      bins READY_repeats[] = ([NREADY:READY] [* 5]);
    }

    error_repeat: coverpoint cov.dir  {
      option.comment = "Error response repition across multiple transfers";
      bins ERROR_repeats[] = ([OK:ERROR] [* 5]);
    }
    

    response_x_direction : cross response, direction;
  
    trans_direction : coverpoint item.dir {
      option.comment = "Transitions of APB direction";
      bins direction_trans[] = (READ, WRITE => READ, WRITE);
    }
      

  endgroup : cover_item

  //---------------------------------------
  // Constructor
  //---------------------------------------
  function new(string name, uvm_component parent);
    super.new(name, parent);
    // Initialize counters
    count_trans = 0;
		input_cov_copied = new();
		output_cov_copied = new();
		
    // if(!(uvm_config_db#(string)::get(this,"","test_name",test_name)))
    //   `uvm_fatal(get_full_name, "Couldn't get TEST_NAME")
      
      // `uvm_info(get_full_name(),$sformatf("TEST_NAME %s",test_name),UVM_LOW)
    // Create coverage groups 

      `uvm_info(get_type_name(), "Coverage for APB Agent is Turned On", UVM_LOW)      
      // foreach(pwdata_df_tog_cg_bits[i]) pwdata_df_tog_cg_bits[i] = new(1<<i,output_cov_copied);
      // foreach(pwdata_dt_tog_cg_bits[i]) pwdata_dt_tog_cg_bits[i] = new(1<<i,output_cov_copied);

      // foreach(addr_cg_dt_vals[i,j]) addr_cg_dt_vals[i][j] = new(i, j, output_cov_copied);

      // foreach(pwrite_cg_df_vals[i])     pwrite_cg_df_vals[i] 	  = new(i, output_cov_copied);
      // foreach(pwrite_cg_dt_vals[i,k])   pwrite_cg_dt_vals[i][k] = new(i, k, output_cov_copied);

      // foreach(pslverr_cg_df_vals[i])     pslverr_cg_df_vals[i] 	  = new(i, output_cov_copied);
      // foreach(pslverr_cg_dt_vals[i,k])   pslverr_cg_dt_vals[i][k] = new(i, k, output_cov_copied);

      // foreach(pready_cg_df_vals[i])     pready_cg_df_vals[i] 	  = new(i, output_cov_copied);
      // foreach(pready_cg_dt_vals[i,k])   pready_cg_dt_vals[i][k] = new(i, k, output_cov_copied);

      cover_item = new();
	    cover_item.set_inst_name($sformatf("%s_%s", get_full_name(), "cover_item"));
   
  endfunction : new

  //---------------------------------------
  // Build phase
  //---------------------------------------
  function void build_phase(uvm_phase phase);
    super.build_phase(phase);
    // Create analysis exports
    // reset_collected_export = new ("reset_collected_export",this);  
    analysis_export_inputs = new("analysis_export_inputs", this);
    analysis_export_outputs = new("analysis_export_outputs", this);


    // Create TLM FIFOs
    // reset_fifo = new("reset_fifo", this);
    inputs_fifo = new("inputs_fifo", this);
    outputs_fifo = new("outputs_fifo", this);

    // Class/Instance Based Covgrps Creation
    foreach(paddr_tog_df[i]) paddr_tog_df[i] = apb_tog_df_cov_cg#(apb_addr, "paddr_tog_df")::type_id::create($sformatf("padd_tog_df[%0d]", i-1), this);
    foreach(paddr_tog_dt[i]) paddr_tog_dt[i] = apb_tog_dt_cov_cg#(apb_addr, "paddr_tog_dt")::type_id::create($sformatf("padd_tog_dt[%0d]", i-1), this);
    
    foreach(pwdata_tog_df[i]) pwdata_tog_df[i] = apb_tog_df_cov_cg#(apb_data, "pwdata_tog_df")::type_id::create($sformatf("pwdata_tog_df[%0d]", i-1), this);
    foreach(pwdata_tog_dt[i]) pwdata_tog_dt[i] = apb_tog_df_cov_cg#(apb_data, "pwdata_tog_dt")::type_id::create($sformatf("pwdata_tog_dt[%0d]", i-1), this);

  endfunction: build_phase

  //---------------------------------------
  // Connect phase
  //---------------------------------------
  function void connect_phase(uvm_phase phase);
    super.connect_phase(phase);

    // Connect exports to FIFOs
    // reset_collected_export.connect(reset_fifo.analysis_export);
    analysis_export_inputs.connect(inputs_fifo.analysis_export);
    analysis_export_outputs.connect(outputs_fifo.analysis_export);
  endfunction: connect_phase

  //---------------------------------------
  // Run phase
  //---------------------------------------
  task run_phase(uvm_phase phase);
    has_coverage = apb_agt_cfg.get_has_coverage();
    forever begin
      fork
        // reset_fifo.get(reset_seq_h);
        get_and_sample();
      join_any
      disable fork;
    end
  endtask : run_phase

  //---------------------------------------
  // tasks definations
  //---------------------------------------

  task get_and_sample();

    forever begin
      fork
        // begin
        //   inputs_fifo.get(input_item);
        //   input_cov_copied.copy(input_item);
        // end
        begin
          outputs_fifo.get(output_item);
          output_cov_copied.copy(output_item);
        end
      join

      // Increment transaction counter
      count_trans++;

      foreach(paddr_tog_df[i]) paddr_tog_df[i].sample(output_cov_copied.addr, i);
      foreach(paddr_tog_dt[i]) paddr_tog_dt[i].sample(output_cov_copied.addr, i);

      foreach(pwdata_tog_df[i]) pwdata_tog_df[i].sample(output_cov_copied.data, i);
      foreach(pwdata_tog_dt[i]) pwdata_tog_dt[i].sample(output_cov_copied.data, i);
      
      foreach(pwdata_df_tog_cg_bits[i]) pwdata_df_tog_cg_bits[i].sample();
      // foreach(pwdata_dt_tog_cg_bits[i]) pwdata_dt_tog_cg_bits[i].sample();
      
      // foreach(addr_cg_dt_vals[i,j]) addr_cg_dt_vals[i][j].sample();

      // foreach(pwrite_cg_df_vals[i]) pwrite_cg_df_vals[i].sample();
      // foreach(pwrite_cg_dt_vals[i,j]) pwrite_cg_dt_vals[i][j].sample();

      // foreach(pslverr_cg_df_vals[i]) pslverr_cg_df_vals[i].sample();
      // foreach(pslverr_cg_dt_vals[i,j]) pslverr_cg_dt_vals[i][j].sample();

      // foreach(pready_cg_df_vals[i]) pready_cg_df_vals[i].sample();
      // foreach(pready_cg_dt_vals[i,j]) pready_cg_dt_vals[i][j].sample();

      cover_item.sample(output_cov_copied);


      // You could add output value checking here if needed

      // coverage_target();
    end
  endtask

  // task coverage_target();

  // endtask
  
  // ---------------------------------------
  // Report phase
  // ---------------------------------------
  function void report_phase(uvm_phase phase);
    `uvm_info(get_type_name(), $sformatf("Received transactions: %0d", count_trans), UVM_LOW)

    `uvm_info(get_type_name(), "\nCoverage Report:", UVM_LOW)
    `uvm_info(get_type_name(), $sformatf("TEST_NAME = %s", test_name), UVM_LOW)

    `uvm_info(get_type_name(), $sformatf("cover_item                            Coverage: %.2f%%", cover_item.get_inst_coverage()), UVM_LOW)
    `uvm_info(get_type_name(), $sformatf("Transfer Direction                    Coverage: %.2f%%", cover_item.direction.get_inst_coverage()), UVM_LOW)
    `uvm_info(get_type_name(), $sformatf("Transfer Response                     Coverage: %.2f%%", cover_item.response.get_inst_coverage()), UVM_LOW)
    `uvm_info(get_type_name(), $sformatf("Transfer Length                       Coverage: %.2f%%", cover_item.length.get_inst_coverage()), UVM_LOW)  
    `uvm_info(get_type_name(), $sformatf("Delay Before Transfer                 Coverage: %.2f%%", cover_item.b4_item_delay.get_inst_coverage()), UVM_LOW)  
    `uvm_info(get_type_name(), $sformatf("Register Access                       Coverage: %.2f%%", cover_item.reg_address_access.get_inst_coverage()), UVM_LOW)  
    `uvm_info(get_type_name(), $sformatf("Transfer Direction Repeition          Coverage: %.2f%%", cover_item.direction_repittion.get_inst_coverage()), UVM_LOW) 
    `uvm_info(get_type_name(), $sformatf("Ready Transfer Repetition             Coverage: %.2f%%", cover_item.ready_repeat.get_inst_coverage()), UVM_LOW)  
    `uvm_info(get_type_name(), $sformatf("Error Transfer Repetition             Coverage: %.2f%%", cover_item.error_repeat.get_inst_coverage()), UVM_LOW)  
    `uvm_info(get_type_name(), $sformatf("Transfer Direction                    Coverage: %.2f%%", cover_item.trans_direction.get_inst_coverage()), UVM_LOW)  
 
    `uvm_info(get_type_name(), $sformatf("pwrite Repetition                     Coverage: %.2f%%", cover_item.length.get_inst_coverage()), UVM_LOW)  
    `uvm_info(get_type_name(), $sformatf("pwrite Repetition                     Coverage: %.2f%%", dir_repe_cg.get_inst_coverage()), UVM_LOW)
    `uvm_info(get_type_name(), $sformatf("Time Before Transactions              Coverage: %.2f%%", time_b4_txn_cg.get_inst_coverage()), UVM_LOW)
    `uvm_info(get_type_name(), $sformatf("Transaction Length                    Coverage: %.2f%%", txn_len_cg.get_inst_coverage()), UVM_LOW)
    `uvm_info(get_type_name(), $sformatf("paddr df:                             Coverage: %.2f%%", addr_df_cg.get_inst_coverage()), UVM_LOW)

    `uvm_info(get_type_name(), $sformatf("Paddr bits toggle df:                 Coverage: %.2f%%", paddr_tog_df.get_coverage()), UVM_LOW)
    `uvm_info(get_type_name(), $sformatf("Paddr bits toggle dt:                 Coverage: %.2f%%", paddr_tog_dt.get_coverage()), UVM_LOW)
    `uvm_info(get_type_name(), $sformatf("PWdata bits toggle df:                Coverage: %.2f%%", pwdata_tog_df.get_coverage()), UVM_LOW)
    `uvm_info(get_type_name(), $sformatf("PWdata bits toggle dt:                Coverage: %.2f%%", pwdata_tog_dt.get_coverage()), UVM_LOW)

    // `uvm_info(get_type_name(), $sformatf("pwdata df:  Coverage: %.2f%%", pwdata_df_tog_cg_bits[0].get_coverage()), UVM_LOW)
    // `uvm_info(get_type_name(), $sformatf("pwdata dt:  Coverage: %.2f%%", pwdata_dt_tog_cg_bits[0].get_coverage()), UVM_LOW)
    // `uvm_info(get_type_name(), $sformatf("paddr dt:   Coverage: %.2f%%", addr_cg_dt_vals[0][0].get_coverage()), UVM_LOW)

    // `uvm_info(get_type_name(), $sformatf("pwrite df:  Coverage: %.2f%%", pwrite_cg_df_vals[0].get_coverage()), UVM_LOW)
    // `uvm_info(get_type_name(), $sformatf("pwrite dt:  Coverage: %.2f%%", pwrite_cg_dt_vals[0][0].get_coverage()), UVM_LOW)

    // `uvm_info(get_type_name(), $sformatf("pslverr df:  Coverage: %.2f%%", pslverr_cg_df_vals[0].get_coverage()), UVM_LOW)
    // `uvm_info(get_type_name(), $sformatf("pslverr dt:  Coverage: %.2f%%", pslverr_cg_dt_vals[0][0].get_coverage()), UVM_LOW)

    // `uvm_info(get_type_name(), $sformatf("pready df:  Coverage: %.2f%%", pready_cg_df_vals[0].get_coverage()), UVM_LOW)
    // `uvm_info(get_type_name(), $sformatf("pready dt:  Coverage: %.2f%%", pready_cg_dt_vals[0][0].get_coverage()), UVM_LOW)

    `uvm_info(get_type_name(), $sformatf("Total Coverage: %.2f%%", $get_coverage()), UVM_LOW)  
    
  endfunction : report_phase

endclass : apb_coverage