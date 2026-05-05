`include "uvm_macros.svh"
import uvm_pkg::*;				//引入UVM

class my_driver extends uvm_driver;	//class
	`uvm_component_utils(my_driver)		//utils factory机制
	virtual my_if vif;								//虚拟端口	
	function new(string name = "my_driver", uvm_component parent = null);
		super.new(name,parent);					//new
		`uvm_info("my_driver","new is called",UVM_LOW);
	endfunction
	virtual function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		`uvm_info("my_driver","build_phase is called",UVM_LOW);	
		if(!uvm_config_db#(virtual my_if)::get(this,"","vif",vif))
			`uvm_fatal("my_driver","virtual interface must be set for vif!!!");//打印并结束仿真
//		if(!uvm_config_db#(virtual my_if)::get(this,"","vif2",vif2))
//			`uvm_fatal("my_driver","virtual interface must be set for vif!!!");//打印并结束仿真
	endfunction

	extern virtual task main_phase(uvm_phase phase);	//main_phase
endclass

task my_driver::main_phase(uvm_phase phase);
	phase.raise_objection(this);			//raise_objection
	`uvm_info("my_driver","main_phase is called",UVM_LOW);

//调试
	 `uvm_info("DEBUG", $sformatf("vif is %s", vif===null ? "NULL" : "GOOD"), UVM_LOW)
	 `uvm_info("DEBUG", $sformatf("vif.clk = %b", vif.clk), UVM_LOW)
   `uvm_info("DEBUG", $sformatf("vif.rst_n = %b", vif.rst_n), UVM_LOW)

	vif.data <= 8'd0;
	vif.valid <= 1'b0;
	while(!vif.rst_n)	begin
		`uvm_info("my_driver","vif.rst_n is low",UVM_LOW);
		@(posedge vif.clk);
	end
	`uvm_info("my_driver","vif.rst_n is high",UVM_LOW);
	for(int i=1;i<256;i++)begin
		@(posedge vif.clk);
		vif.data <= $urandom_range(0,255);
		vif.valid <= 1'b1;
//		`uvm_info("my_driver","data is drived",UVM_LOW)
	end
	@(posedge vif.clk);
	vif.valid <= 1'b0;
	phase.drop_objection(this);			//drop_objection
endtask
