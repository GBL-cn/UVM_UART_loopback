`include "uvm_macros.svh"
import uvm_pkg::*;				//引入UVM

class my_env extends uvm_env;
	my_agent 			i_agt;
	my_agent 			o_agt; 
	my_model 			mdl;
	my_scoreboard 	 scd;
	`uvm_component_utils(my_env)

	uvm_tlm_analysis_fifo #(my_transaction) agt_mdl_fifo;//agent到model的FIFO
	uvm_tlm_analysis_fifo #(my_transaction) mdl_scd_fifo;//model到scoreboard的FIFO
	uvm_tlm_analysis_fifo #(my_transaction) agt_scd_fifo;//agent到scoreboard的FIFO

	function new(string name = "my_env",uvm_component parent);
		super.new(name,parent);
	endfunction 

	virtual function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		i_agt = my_agent::type_id::create("i_agt",this);	//例化
		o_agt = my_agent::type_id::create("o_agt",this);
		mdl 	= my_model::type_id::create("mdl",this);
		scd 	= my_scoreboard::type_id::create("scd",this);
		agt_mdl_fifo = new("agt_mdl_fifo",this);
		mdl_scd_fifo = new("mdl_scd_fifo",this);
		agt_scd_fifo = new("agt_scd_fifo",this);
		i_agt.is_active = UVM_ACTIVE;											//设置工作模式
		o_agt.is_active = UVM_PASSIVE;
		//使用default_sequence启动sequence
		uvm_config_db#(uvm_object_wrapper)::set(this,"i_agt.sqr.main_phase","default_sequence",my_sequence::type_id::get());
	endfunction

//收发包连接到fifo
	function void connect_phase(uvm_phase phase);
		super.connect_phase(phase);
		//agent到model
		i_agt.ap.connect(agt_mdl_fifo.analysis_export);
		mdl.port.connect(agt_mdl_fifo.blocking_get_export);
		//model到scoreboard
		mdl.ap.connect(mdl_scd_fifo.analysis_export);
		scd.exp_port.connect(mdl_scd_fifo.blocking_get_export);
		//agent到scoreboard
		o_agt.ap.connect(agt_scd_fifo.analysis_export);
		scd.act_port.connect(agt_scd_fifo.blocking_get_export);
	endfunction
	
	//启用sequence
	task main_phase(uvm_phase phase);
		
		// my_sequence seq;
		// phase.raise_objection(this);
		// seq = my_sequence::type_id::create("seq");
		// seq.start(i_agt.sqr);		//将产生的数据包交给sequencer
		// phase.drop_objection(this);
	
	endtask
	
endclass
