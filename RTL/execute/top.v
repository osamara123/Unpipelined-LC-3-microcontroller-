module Execute_Top( //declare all ports
    input clock,
    input reset,

    input enable_execute,
    input [5:0] E_Control,

    input [15:0] IR,
    input [15:0] npc_in,
    input [6:0] Mem_Control_in, 
    input [1:0] W_Control_in,

    input [15:0] VSR1,
    input [15:0] VSR2,

    output [15:0] aluout,
    output [1:0] W_Control_out,
    output [6:0] Mem_Control_out,
    output [15:0] M_Data,

    output [2:0] dr,
    output [2:0] sr1,
    output [2:0] sr2,
    output [15:0] pcout,
    output [2:0] NZP 
);

// instantiate Execute module(duv) and map all ports
execute DUT (
    .clock (clock),
    .reset (reset),

    .enable_execute (enable_execute),
    .E_Control (E_Control),

    .IR (IR),
    .npc_in (npc_in),
    .Mem_Control_in (Mem_Control_in), 
    .W_Control_in (W_Control_in),

    .VSR1 (VSR1),
    .VSR2 (VSR2),

    .aluout (aluout),
    .W_Control_out (W_Control_out),
    .Mem_Control_out (Mem_Control_out), 


    .dr (dr),
    .sr1 (sr1),
    .sr2 (sr2),
    .pcout (pcout)
);

endmodule
