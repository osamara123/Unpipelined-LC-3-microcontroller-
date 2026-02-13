interface decode_io(input bit clock);

// declare all decode signals as logic
logic clock;
logic reset;
logic enable_decode;
logic [15:0] instr_dout;
logic [15:0] npc_in;

logic [1:0] W_Control; 
logic [6:0] Mem_Control;
logic [5:0] E_Control;
logic [15:0] IR;
logic [15:0] npc_out;


// clocking block
clocking cb @(posedge clock);
default input #1 output #1;

inout enable_decode;
inout instr_dout;
inout npc_in;

input W_Control; 
input Mem_Control;
input E_Control;
input IR;
input npc_out;

endclocking
// endclocking

// declare modport
modport TB (clocking cb, output reset);

endinterface
 
