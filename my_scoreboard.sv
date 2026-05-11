`include "uvm_macros.svh"
import uvm_pkg::*;				//引入UVM

class my_scoreboard extends uvm_scoreboard;
	my_transaction expect_queue[$];										//包队列
	uvm_blocking_get_port #(my_transaction) exp_port;	//接收model，期望包
	uvm_blocking_get_port #(my_transaction) act_port;	//接收monitor，实际包
	`uvm_component_utils(my_scoreboard)
	
	extern function new(string name,uvm_component parent = null);
	extern virtual function void build_phase(uvm_phase phase);
	extern virtual task main_phase(uvm_phase phase); 
	
endclass

function my_scoreboard::new(string name,uvm_component parent = null);
	super.new(name,parent);
endfunction

function void my_scoreboard::build_phase(uvm_phase phase);
	super.build_phase(phase);
	exp_port = new("exp_port",this);
	act_port = new("act_port",this);
endfunction

task my_scoreboard::main_phase(uvm_phase phase); 
	my_transaction get_expect,get_actual,tmp_tran;
	bit result;
	super.main_phase(phase);
	
	fork
	while(1)begin			
		exp_port.get(get_expect); 					//从exp_port收包，放到get_expect
		expect_queue.push_back(get_expect);	//放入队列
	end
	while(1)begin
		act_port.get(get_actual);
		if(expect_queue.size() > 0)begin	 	//队列有数据，从model中收到包了
			tmp_tran = expect_queue.pop_front();
			result = get_actual.my_compare(tmp_tran);	//包对比
			if(result)begin
				`uvm_info("my_scoreboard","Compare SUCCESSFULLY",UVM_LOW);	//对比成功
			end
			else begin
				`uvm_error("my_scoreboard","Compare FAllED");		//对比失败
				$display("the expect pkt is");
				tmp_tran.my_print();
				$display("the actual pkt is");
				get_actual.my_print();
			end
		end
		else begin		//队列无数据，model中收不到包
			`uvm_error("my_scoreboard","Received form DUT,while Ecpect Queue is empty");
			$display("the actual pkt is");
			get_actual.my_print();
		end
	end	
	join
endtask

