//教学使用以太网
`include "uvm_macros.svh"
import uvm_pkg::*;
class my_transaction extends uvm_sequence_item;
	rand bit[47:0] damc;//以太网目的地址
	rand bit[47:0] samc;//以太网源地址
	rand bit[15:0] enther_type;//以太网类型
	rand byte pload[];//携带数据大小
	rand bit[31:0] crc;//校验值

	constraint pload_cons{
		pload.size >= 46;
		pload.size <= 1500;
}
	function bit[31:0] calc_crc();//空函数占位
		return 32'h0;
	endfunction
	function void post_rendomize();//随机化后自动执行
		crc = calc_crc;
	endfunction
	`uvm_object_utils(my_transaction)//factory注册
	function new(string name = "my_tranction");
		super.new(name);
	endfunction

endclass
