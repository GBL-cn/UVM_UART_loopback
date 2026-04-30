//`timescale 1ns/1ps
`include "uvm_macros.svh"

import uvm_pkg::*;
//`include "my_driver.sv"

module top_tb;
	reg clk;
	reg rst_n;
	reg [7:0]rxd;
	reg rxd_dv;
	wire [7:0]txd;
	wire txd_en;

dut my_dut(
	.clk(clk),
	.rst_n(rst_n),
	.rxd(rxd),
	.rxd_dv(rxd_dv),
	.txd(txd),
	.txd_en(txd_en)
);

initial begin
  $dumpfile("wave.vcd");
  $dumpvars(0, top_tb);
end

/*
initial begin 
	my_driver drv;
	drv = new("drv",null);
	drv.main_phase(null);
	$finish();
end
*/
initial begin
	run_test("my_driver");
end 

initial begin
	clk = 0;
	forever begin
		#100 clk = ~clk;
	end
end

initial begin
	rst_n = 1'b0;
	#1000
	rst_n = 1'b1;
end

endmodule 
