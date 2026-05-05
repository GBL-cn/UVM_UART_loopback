//`timescale 1ns/1ps
`include "uvm_macros.svh"
import uvm_pkg::*;
//`include "my_driver.sv"

module top_tb;
	reg clk;
	reg rst_n;
//	reg [7:0]rxd;
//	reg rxd_dv;
//	wire [7:0]txd;
//	wire txd_en;

my_if input_if(clk,rst_n);
my_if output_if(clk,rst_n);
//interface没办法直接观察到波形，这样的方法来观察
wire [7:0] rxd = input_if.data;
wire       rxd_dv = input_if.valid;
wire [7:0] txd = output_if.data;
wire       txd_en = output_if.valid;
//使用接口例化
dut my_dut(
	.clk(clk),
	.rst_n(rst_n),
	.rxd(input_if.data),
	.rxd_dv(input_if.valid),
	.txd(output_if.data),
	.txd_en(output_if.valid)
);
/*//dut例化
dut my_dut(
	.clk(clk),
	.rst_n(rst_n),
	.rxd(rxd),
	.rxd_dv(rxd_dv),
	.txd(txd),
	.txd_en(txd_en)
);
*/
//用于生成波形
initial begin
  $dumpfile("wave.vcd");
  $dumpvars(0, top_tb);
//	$dumpvars(0, top_tb.input_if);
//	$dumpvars(0, top_tb.output_if);
end

/*//实例化类
initial begin 
	my_driver drv;
	drv = new("drv",null);
	drv.main_phase(null);
	$finish();
end
*/
/*//factory机制，实例化并自动执行
initial begin
	run_test("my_driver");	//实例名字是uvm_test_top
end 
*/
//config_db机制set寄信操作
initial begin
	//把input_if发送给uvm_test_top
	uvm_config_db#(virtual my_if)::set(null,"uvm_test_top","vif",input_if);
//	uvm_config_db#(virtual my_if)::set(null,"uvm_test_top","vif2",output_if);
	//必须先寄信再实例化，不能并行
	run_test("my_driver");	//实例名字是uvm_test_top
end
//时钟
initial begin
	clk = 0;
	forever begin
		#100 clk = ~clk;
	end
end
//复位
initial begin
	rst_n = 1'b0;
	#1000
	rst_n = 1'b1;
end

endmodule 
