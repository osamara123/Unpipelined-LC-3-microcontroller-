module Decode_Top( // declare all ports
    input clock, 
    input reset,
    input enable_decode,
    input [15:0] instr_dout,
    input [15:0] npc_in,
    // input [2:0] psr, // ignore  

    output [1:0] W_Control, // writeback control
    output [6:0] Mem_Control, // Mem operations
    output [5:0] E_Control, // execute control
    output [15:0] IR,
    output [15:0] npc_out
);

// instantiate Decode module(duv) and map all ports
decode DUT(
    .clock (clock), 
    .reset (reset),
    .enable_decode (enable_decode),
    .instr_dout (instr_dout),
    .npc_in (npc_in),
    // .psr (psr), // ignore  

    .W_Control (W_Control), // writeback control
    .Mem_Control (Mem_Control), // Mem operations
    .E_Control (E_Control), // execute control
    .IR (IR),
    .npc_out (npc_out)
);

endmodule
