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
		if(!uvm_config_db#(virtual my_if)::get(this,"","vif",vif))		//收信
			`uvm_fatal("my_driver","virtual interface must be set for vif!!!");//打印并结束仿真

	endfunction

	extern virtual task main_phase(uvm_phase phase);	//main_phase
	extern virtual task drive_one_pkt(my_transaction tr);	
endclass
//创建包，随机化并发送包
task my_driver::main_phase(uvm_phase phase);
	my_transaction tr;		//变量定义必须放在语法最前面
	phase.raise_objection(this);			//raise_objection
	
	//等待复位
	vif.data <= 0;
	vif.valid <= 0;
	while(!vif.rst_n)@(posedge vif.clk);

	for(int i=0;i<2;i++)begin
		tr = new("tr");
		assert(tr.randomize() with {pload.size == 200;});
		drive_one_pkt(tr);
	end
	#3000
	phase.drop_objection(this);			//drop_objection
endtask
//使用field_automation机制,拆包发送
task my_driver::drive_one_pkt(my_transaction tr);
	byte unsigned data_q[];
	int data_size;
	//拆包
	data_size = tr.pack_bytes(data_q)/8;
	`uvm_info("my_driver","begin to drive one pkt",UVM_LOW);
	repeat(3) @(posedge vif.clk);
	//发送数据
	for(int i=0;i<data_size;i++)begin
		@(posedge vif.clk);
		vif.valid <= 1'b1;
		vif.data <= data_q[i];
	end
	//发送结束
	@(posedge vif.clk);
	vif.valid <= 1'b0;
	`uvm_info("my_driver","end drive one pkt",UVM_LOW); 
endtask
/*
//发包
task my_driver::drive_one_pkt(my_transaction tr);
	bit [47:0] tmp_data;
	bit [7:0] data_q[$];
//数据放入队列
//push dmac to data_q
	tmp_data = tr.dmac;
	for(int i=0;i<6;i++)begin
		data_q.push_back(tmp_data[7:0]);
		tmp_data = (tmp_data >> 8);
	end 
//push smac to data_q

//push ether_type to data_q

//push payload to data_q

//push crc to data_q
	tmp_data = tr.crc;
	for(int i=0;i<4;i++)begin
		data_q.push_back(tmp_data[7:0]);
		tmp_data = (tmp_data >> 8);
	end 

	`uvm_info("my_driver","begin to drive one pkt",UVM_LOW);
	repeat(3) @(posedge vif.clk);
//数据发送
	while(data_q.size() > 0)begin
		@(posedge vif.clk);
		vif.valid <= 1'b1;
		vif.data <= data_q.pop_front();
	end
//发送结束
	@(posedge vif.clk);
	vif.valid <= 1'b0;
	`uvm_info("my_driver","end drive one pkt",UVM_LOW); 
endtask
*/
