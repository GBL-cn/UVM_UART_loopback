`include "uvm_macros.svh"
import uvm_pkg::*;				//引入UVM

class my_model extends uvm_component;
	//通信接口类
	uvm_blocking_get_port #(my_transaction) port;	//收包类
	uvm_analysis_port #(my_transaction) ap;				//发包类
	
	extern function new(string name,uvm_component parent);
	extern virtual function void build_phase(uvm_phase phase);
	extern virtual task main_phase(uvm_phase phase); 

	`uvm_component_utils(my_model)
	
endclass

function my_model::new(string name,uvm_component parent);
	super.new(name,parent);
endfunction

function void my_model::build_phase(uvm_phase phase);
	super.build_phase(phase);
	port = new("port",this);
	ap = new("ap",this);
endfunction

task my_model::main_phase(uvm_phase phase); 
	my_transaction tr;
	my_transaction new_tr;
	super.main_phase(phase);
	while(1)begin			//收包之后复制一份，再把复制的发出去
		port.get(tr);		//收包
		new_tr = new("new_tr");
		new_tr.copy(tr);
		`uvm_info("my_model","get one transaction,copy and print it:",UVM_LOW);
		new_tr.print();
		ap.write(new_tr); //发包
	end
endtask

