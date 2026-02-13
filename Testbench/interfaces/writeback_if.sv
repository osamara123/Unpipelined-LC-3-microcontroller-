interface writeback_io(input bit clock);
// declare all writeback signals as logic
logic clock;
logic reset;

logic enable_writeback;
logic [15:0] aluout;
logic [1:0] W_Control;

logic [15:0] pcout; // LEA
logic [15:0] memout; // ignore
logic [15:0] npc;

logic [2:0] dr;
logic [2:0] sr1;
logic [2:0] sr2;

logic [15:0] VSR1;
logic [15:0] VSR2;

logic [2:0] psr; // status register

// clocking block
clocking cb @(posedge clock);
default input #1 output #1;

inout enable_writeback;
output aluout;
inout W_Control;
output pcout; // LEA
output memout; // ignore
output npc;
output dr, sr1, sr2;

input VSR1;
input VSR2;
input psr; // status register
endclocking

// declare modport
modport TB(clocking cb, output reset);

endinterface
 
