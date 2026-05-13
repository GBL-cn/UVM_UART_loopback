//教学使用以太网
`include "uvm_macros.svh"
import uvm_pkg::*;
class my_transaction extends uvm_sequence_item;
	rand bit[47:0] 	dmac;					//以太网目的地址
	rand bit[47:0] 	smac;					//以太网源地址
	rand bit[15:0] 	enther_type;	//以太网类型
	rand byte 			pload[];			//携带数据大小
	rand bit[31:0] 	crc;					//校验值

	constraint pload_cons{
		pload.size >= 46;
		pload.size <= 200;	//加快仿真速度换成200，之前是1500
}
	function bit[31:0] calc_crc();		//空函数占位
		return 32'h0;
	endfunction
	function void post_randomize();		//随机化后自动执行
		crc = calc_crc;
	endfunction
	//`uvm_object_utils(my_transaction)	//factory注册
	function new(string name = "my_transaction");
		super.new(name);
	endfunction
	//factory注册
	//field_automation机制，使用uvm_field提供copy,compare,print,pack,unpack
	`uvm_object_utils_begin(my_transaction)
		`uvm_field_int(dmac,UVM_ALL_ON)
		`uvm_field_int(smac,UVM_ALL_ON)
		`uvm_field_int(enther_type,UVM_ALL_ON)
		`uvm_field_array_int(pload,UVM_ALL_ON)
		`uvm_field_int(crc,UVM_ALL_ON)
	`uvm_object_utils_end
/*
	function void my_print();									//数据打印
		$display("dmac = %0h",dmac);
		$display("smac = %0h",smac);
		$display("enther_type = %0h",enther_type);
		for(int i=0;i<pload.size;i++)begin
			$display("pload[%0d] = %0h",i,pload[i]);
		end
		$display("crc = %0h",crc);
	endfunction

	function void my_copy(my_transaction tr);  //tr复制给this
		if(tr == null)
			`uvm_fatal("my_transation","tr is null!!!")
		dmac = tr.dmac;
		smac = tr.smac;
		enther_type = tr.enther_type;
		for(int i=0;i<pload.size();i++)begin
			pload[i] = tr.pload[i];
		end
		crc = tr.crc;
	endfunction

	function bit my_compare(my_transaction tr);	//tr和this比较
		bit result;
		if(tr == null)
			`uvm_fatal("my_transaction","tr is null");
		result = ((dmac == tr.dmac) && 
							(smac == tr.smac) &&
							(enther_type == tr.enther_type) &&
							(crc == tr.crc));
		if(pload.size() != tr.pload.size())
			result = 0;
		else 
			for(int i = 0;i<pload.size();i++)begin
				if(pload[i] != tr.pload[i])begin
					result = 0;
					break;
				end
			end
		return result;
	endfunction
*/
endclass
