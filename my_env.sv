`include "uvm_macros.svh"
import uvm_pkg::*;				//引入UVM

class my_env extends uvm_env;
	my_agent i_agt;
	my_agent o_agt; 
	my_model mdl;

	uvm_tlm_analysis_fifo #(my_transaction) agt_mdl_fifo;//定义一个fifo

	function new(string name = "my_env",uvm_component parent);
		super.new(name,parent);
	endfunction 

	virtual function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		i_agt = my_agent::type_id::create("i_agt",this);	//例化
		o_agt = my_agent::type_id::create("o_agt",this);
		mdl = my_model::type_id::create("mdl",this);
		agt_mdl_fifo = new("agt_mdl_fifo",this);
		i_agt.is_active = UVM_ACTIVE;				//设置工作模式
		o_agt.is_active = UVM_PASSIVE;
	endfunction

	`uvm_component_utils(my_env)

	function void connect_phase(uvm_phase phase);
		super.connect_phase(phase);
		//收发包连接到fifo
		i_agt.ap.connect(agt_mdl_fifo.analysis_export);
		mdl.port.connect(agt_mdl_fifo.blocking_get_export);
	endfunction
	
endclass
