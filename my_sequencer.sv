`include "uvm_macros.svh"
import uvm_pkg::*;				//引入UVM

class my_sequencer extends uvm_sequencer#(my_transaction);	
			
	function new(string name, uvm_component parent);
		super.new(name,parent);					
	endfunction
	`uvm_component_utils(my_sequencer)		

	extern  task  main_phase(uvm_phase phase);
endclass

task my_sequencer::main_phase(uvm_phase phase);
	//seq.starting_phase = phase;
	//seq.start(this);
endtask
