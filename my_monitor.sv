`include "uvm_macros.svh"
import uvm_pkg::*;				//引入UVM

class my_monitor extends uvm_monitor;
	virtual my_if vif;
	uvm_analysis_port #(my_transaction) ap;	//通信类
	`uvm_component_utils(my_monitor)

	function new(string name = "my_monitor",uvm_component parent = null);
		super.new(name,parent);
	endfunction 

	virtual function void build_phase(uvm_phase phase);
		super.build_phase(phase);
		ap = new("ap",this);
		if(!uvm_config_db#(virtual my_if)::get(this,"","vif",vif))	//收信
			`uvm_fatal("my_monitor","virtual interface must be set for vif!!!")
	endfunction

	extern task main_phase(uvm_phase phase);
	extern task collect_one_pkt(my_transaction tr);
endclass

task my_monitor::main_phase(uvm_phase phase);
	my_transaction tr;
	while(1)begin	
		tr = new("tr");
		collect_one_pkt(tr); //打包
		ap.write(tr); //发包
	end
endtask
//将接口的硬件信号打包
task my_monitor::collect_one_pkt(my_transaction tr);
	byte unsigned data_q[$];		//接口数据存放队列
	byte unsigned data_array[];	//打包用定长动态数组
	logic [7:0] data;
	logic valid = 0;
	int data_size;

	while(1)begin		//等待数据
		@(posedge vif.clk);
		if(vif.valid) break;
	end

		`uvm_info("my_monitor","begin to collect one pkt",UVM_LOW);
	while(vif.valid)begin		//数据存放
		data_q.push_back(vif.data);
		@(posedge vif.clk);
	end

	data_size = data_q.size();
	data_array = new[data_size];
	for(int i=0;i<data_size;i++)begin
		data_array[i] = data_q[i];
	end
	tr.pload = new[data_size - 18];//动态数组要提前知道大小才能打包
	data_size = tr.unpack_bytes(data_array)/8;
	`uvm_info("my_monitor","end collect one pkt,print it:",UVM_LOW);
	tr.print();
endtask

/*
//将接口的硬件信号打包
task my_monitor::collect_one_pkt(my_transaction tr);
	bit [7:0] data_q[$];
	int psize;
	while(1)begin		//等待数据
		@(posedge vif.clk);
		if(vif.valid) break;
	end

	`uvm_info("my_monitor","begin to collect one pkt",UVM_LOW);
	while(vif.valid)begin		//数据存放
		data_q.push_back(vif.data);
		@(posedge vif.clk);
	end
//数据处理
//pop dmac
	for(int i=0;i<6;i++)begin
		tr.dmac = {tr.dmac[39:0],data_q.pop_front()};
	end
//pop smac
//pop ether_type
//pop payload
//pop crc
	for(int i=0;i<4;i++)begin
		tr.crc = {tr.crc[23:0],data_q.pop_front()};
	end

	`uvm_info("my_monitor","end collect one pkt,print it:",UVM_LOW);
	tr.print();

endtask
*/
