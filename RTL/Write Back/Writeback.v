module Writeback(
    input clock,
    input reset,

    input enable_writeback,
    input [15:0] aluout,
    input [1:0] W_Control,
    
    input [15:0] pcout, // LEA
    input [15:0] memout, // ignore
    input [15:0] npc,

    input [2:0] dr,
    input [2:0] sr1,
    input [2:0] sr2,
    
    output [15:0] VSR1,
    output [15:0] VSR2,

    output reg [2:0] psr // status register
);

reg [15:0] DR_in;

RegFile DUT(
    .clock (clock),

    .dr (dr),
    .sr1 (sr1),
    .sr2 (sr2),
    .DR_in (DR_in), // data_in
    .enable_writeback (enable_writeback),

    .VSR1 (VSR1),
    .VSR2 (VSR2)
);

// program status register
always @(posedge clock) begin
    if (reset)
        psr <= 'b0;
    else if (enable_writeback) begin
        if (DR_in[15])
            psr <= 3'b100; // negative
        else if (DR_in == 'b0)
            psr <= 3'b010; // zero
        else
            psr <= 3'b001; // positive
    end
end

always @(*) begin
    case(W_Control)
        2'b00: DR_in = aluout;
        2'b01: DR_in = memout;
        2'b10: DR_in = pcout;
        2'b11: DR_in = npc;
    endcase
end


endmodule

module RegFile(
    input clock,

    input [2:0] dr,
    input [2:0] sr1,
    input [2:0] sr2,
    input [15:0] DR_in, // data_in
    input enable_writeback,

    output [15:0] VSR1,
    output [15:0] VSR2
);

reg [15:0] ram [0:7];

assign VSR1 = ram [sr1];
assign VSR2 = ram [sr2];

// initialize ram to zeros
integer i;
initial begin
    for(i=0; i<8; i=i+1) begin
        ram[i] = 'b0;
    end
end

always @(posedge clock) begin
    if (enable_writeback)
        ram[dr] <= DR_in;
end

endmodule