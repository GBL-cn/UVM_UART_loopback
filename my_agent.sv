`include "uvm_macros.svh"
import uvm_pkg::*;				//引入UVM

class my_agent extends uvm_agent;
	my_driver drv;
	my_monitor mon;
	uvm_analysis_port #(my_transaction) ap;

	function new(string name = "my_agent",uvm_component parent);
		super.new(name,parent);
	endfunction 

	extern virtual function void build_phase(uvm_phase phase);
	extern virtual function void connect_phase(uvm_phase phase); 
	`uvm_component_utils(my_agent)
	
endclass
//创建driver和monitor
function void my_agent::build_phase(uvm_phase phase);
	super.build_phase(phase);
	if(is_active == UVM_ACTIVE)begin
		drv = my_driver::type_id::create("drv",this);
	end 
	mon = my_monitor::type_id::create("mon",this);
endfunction

function void my_agent::connect_phase(uvm_phase phase); 
	super.connect_phase(phase);
	ap = mon.ap;
endfunction
