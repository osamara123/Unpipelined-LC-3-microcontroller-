interface controller_io(input bit clock);

// declare all controller signals as logic
logic complete_data; 
logic complete_instr; 

logic clock;
logic reset;

logic [15:0] IR; 
logic [2:0] psr;
logic [2:0] NZP;

logic enable_updatePC;
logic enable_fetch;
logic enable_decode;
logic enable_execute;
logic enable_writeback;
logic br_taken; 
logic [1:0] mem_state;

// clocking block
clocking cb @(posedge clock);
default input #1 output #1;

output	 complete_instr, complete_data;	
output  IR;
output  psr, NZP;
input	enable_fetch, enable_decode, enable_execute, enable_writeback, enable_updatePC;
input  	mem_state;
input 	br_taken;
   
endclocking

//modport
modport TB(clocking cb, output reset);

endinterface
 
