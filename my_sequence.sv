`include "uvm_macros.svh"
import uvm_pkg::*;				//引入UVM

class my_sequence extends uvm_sequence#(my_transaction);	
	my_transaction m_trans;			
	
	function new(string name = "my_sequence");
		super.new(name);					
	endfunction
	`uvm_object_utils(my_sequence)		
	
	virtual task body();	//sequence 启动后自动执行
		// 通过方法重新获取phase句柄,版本bug,不能自动获取starting_phase
    	starting_phase = get_starting_phase();
		if(starting_phase != null)
			starting_phase.raise_objection(this);
		// $display("DEBUG: starting_phase = %0p", starting_phase);  // starting_phase测试
		repeat (10)begin	//10个包
			`uvm_do(m_trans)	//创建m_trans，随机化，交给sequencer，等待driver发完再继续下一步
			//`uvm_do_with(m_trans,{pload.size == 200;})
		end
		#1000;

		if(starting_phase != null)
			starting_phase.drop_objection(this);
	endtask

	
endclass


