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

    function real collect_coverage();
      return tog_cov.get_coverage();
    endfunction : collect_coverage

    //Function used to sample the information
    virtual function void sample(T val, int unsigned i, int unsigned shifted_val);
    	tog_cov.set_inst_name($sformatf("%0s[%0d]", type_name, i));
      tog_cov.sample(val, shifted_val << i);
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
  
    function real collect_coverage();
      return dt_tog.get_coverage();
    endfunction : collect_coverage

    //Function used to sample the information
    virtual function void sample(T val, int unsigned i, int unsigned shifted_val);
    	dt_tog.set_inst_name($sformatf("%0s[%0d]", type_name, i));
      dt_tog.sample(val, shifted_val << i);
    endfunction : sample

endclass : apb_tog_dt_cov_cg


class apb_coverage extends uvm_component implements apb_reset_handler;

  //Wrapper over the toggle data frame and data transition coverage of different busses
  apb_tog_df_cov_cg#(apb_addr, "paddr_tog_df") paddr_tog_df[`AY_APB_MAX_ADDR_WIDTH];
  apb_tog_dt_cov_cg#(apb_addr, "paddr_tog_dt") paddr_tog_dt[`AY_APB_MAX_ADDR_WIDTH];

  apb_tog_df_cov_cg#(apb_data, "pwdata_tog_df") pwdata_tog_df[`AY_APB_MAX_DATA_WIDTH];
  apb_tog_dt_cov_cg#(apb_data, "pwdata_tog_dt") pwdata_tog_dt[`AY_APB_MAX_DATA_WIDTH];

  //uvm_component test_name;
  string test_name;

  apb_agent_config apb_agt_cfg;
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

  // Register with factory
  `uvm_component_utils_begin(apb_coverage)
  `uvm_field_int(count_trans, UVM_DEFAULT)
  `uvm_component_utils_end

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
      bins dir_repeats[] = ([READ:WRITE] [* 5]);
    }

    ready_repeat: coverpoint item.pready  {
      option.comment = "PREADY repition across multiple transfers";
      bins READY_repeats[] = ([NREADY:READY] [* 5]);
    }

    error_repeat: coverpoint item.pslverr  {
      option.comment = "Error response repition across multiple transfers";
      bins ERROR_repeats[] = ([OK:ERROR] [* 5]);
    }
    

    response_x_direction : cross response, direction;
  
    direction_transition : coverpoint item.dir {
      option.comment = "Transitions of APB direction across different transfers";
      bins direction_transitions[] = (READ, WRITE => READ, WRITE);
    }

  endgroup : cover_item

  covergroup cover_reset with function sample(input bit psel, input bit preset_n);
    option.per_instance = 1;
    
    reset_assertion  : coverpoint (!preset_n) {
      option.comment = "Number of Reset Assertions per simulation";
      bins reset_more_than_3 = {[3:$]};
    } 

    transfer_ongoing : coverpoint psel {
      option.comment = "An APB access was ongoing at reset";
    }
  endgroup  

  //Function to handle the reset
  virtual function void handle_reset(uvm_phase phase);
    apb_vif vif = apb_agt_cfg.get_vif();
    
    cover_reset.sample(vif.psel, vif.preset_n);
  endfunction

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

      cover_reset = new();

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
    foreach(pwdata_tog_dt[i]) pwdata_tog_dt[i] = apb_tog_dt_cov_cg#(apb_data, "pwdata_tog_dt")::type_id::create($sformatf("pwdata_tog_dt[%0d]", i-1), this);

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

      foreach(paddr_tog_df[i]) paddr_tog_df[i].sample(output_cov_copied.addr, i, `AY_APB_MAX_ADDR_WIDTH'(1'b1));
      foreach(paddr_tog_dt[i]) paddr_tog_dt[i].sample(output_cov_copied.addr, i, `AY_APB_MAX_ADDR_WIDTH'(1'b1));

      foreach(pwdata_tog_df[i]) pwdata_tog_df[i].sample(output_cov_copied.data, i, `AY_APB_MAX_DATA_WIDTH'(1'b1));
      foreach(pwdata_tog_dt[i]) pwdata_tog_dt[i].sample(output_cov_copied.data, i, `AY_APB_MAX_DATA_WIDTH'(1'b1));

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
    `uvm_info(get_type_name(), $sformatf("Transfer Direction                    Coverage: %.2f%%", cover_item.direction_transition.get_inst_coverage()), UVM_LOW)  
 
    `uvm_info(get_type_name(), $sformatf("pwrite Repetition                     Coverage: %.2f%%", cover_item.length.get_inst_coverage()), UVM_LOW)  
    `uvm_info(get_type_name(), $sformatf("paddr df:                             Coverage: %.2f%%", cover_item.reg_address_access.get_inst_coverage()), UVM_LOW)

    `uvm_info(get_type_name(), $sformatf("Paddr bits toggle df:                 Coverage: %.2f%%", paddr_tog_df[0].collect_coverage()), UVM_LOW)
    `uvm_info(get_type_name(), $sformatf("Paddr bits toggle dt:                 Coverage: %.2f%%", paddr_tog_dt[0].collect_coverage()), UVM_LOW)
    `uvm_info(get_type_name(), $sformatf("PWdata bits toggle df:                Coverage: %.2f%%", pwdata_tog_df[0].collect_coverage()), UVM_LOW)
    `uvm_info(get_type_name(), $sformatf("PWdata bits toggle dt:                Coverage: %.2f%%", pwdata_tog_dt[0].collect_coverage()), UVM_LOW)

    `uvm_info(get_type_name(), $sformatf("Reset Number larger than 3:           Coverage: %.2f%%", cover_reset.reset_assertion.get_inst_coverage()), UVM_LOW)
    `uvm_info(get_type_name(), $sformatf("Reset during transfer:                Coverage: %.2f%%", cover_reset.transfer_ongoing.get_inst_coverage()), UVM_LOW)


    `uvm_info(get_type_name(), $sformatf("Total Coverage: %.2f%%", $get_coverage()), UVM_LOW)  
    
  endfunction : report_phase

endclass : apb_coverage