module Writeback_Top(
    input clock,
    input reset,

    input enable_writeback,
    input [15:0] aluout,
    input [1:0] W_Control,
    
    input [15:0] pcout, 
    input [15:0] memout, 
    input [15:0] npc,

    input [2:0] dr,
    input [2:0] sr1,
    input [2:0] sr2,
    
    output [15:0] VSR1,
    output [15:0] VSR2,

    output [2:0] psr 
);

// instantiate Writeback module(duv) and map all ports
Writeback DUT(
    .clock (clock),
    .reset (reset),

    .enable_writeback (enable_writeback),
    .aluout (aluout),
    .W_Control (W_Control),
    
    .pcout (pcout), // LEA
    .memout (memout), // ignore
    .npc (npc),

    .dr (dr),
    .sr1 (sr1),
    .sr2 (sr2),
    
    .VSR1 (VSR1),
    .VSR2 (VSR2),

    .psr (psr)
);

endmodule
