interface execute_io(input bit clock);
// declare all execute signals as logic

logic clock;
logic reset;

logic enable_execute;
logic [5:0] E_Control;

logic [15:0] IR;
logic [15:0] npc_in;
logic [6:0] Mem_Control_in; // ignore
logic [1:0] W_Control_in;

logic [15:0] VSR1;
logic [15:0] VSR2;

logic [15:0] aluout;
logic [1:0] W_Control_out;
logic [6:0] Mem_Control_out; 
logic [15:0] M_Data;

logic [2:0] dr;
logic [2:0] sr1;
logic [2:0] sr2;
logic [15:0] pcout;
logic [2:0] NZP;
 

// clocking block
clocking cb @(posedge clock);
default input #1 output #1;

inout enable_execute;
output E_Control;
inout IR;
output npc_in;
output W_Control_in;
output Mem_Control_in;
output VSR1;
output VSR2;

input NZP;
input aluout;
input W_Control_out;
input Mem_Control_out;
input dr, sr1, sr2;
input pcout;
input M_Data;
endclocking

// declare modport
modport TB(clocking cb, output reset);

endinterface
 
