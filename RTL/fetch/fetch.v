`timescale 1ns / 1ps
module fetch(
    input clock,
    input reset,

    input enable_updatePC,
    input enable_fetch,
    input br_taken,
    input [15:0] taddr,

    output instrmem_rd,
    output reg [15:0] pc,
    output [15:0] npc
);

wire [15:0] muxout;
wire [15:0] npc_internal;

always @(posedge clock) begin
    if (reset)
        pc <= 16'h3000;
    else begin
        if (enable_updatePC) 
            pc <= muxout;
        else
            pc <= pc;
    end
end

assign npc_internal = pc + 1;
assign muxout = br_taken ? taddr : npc_internal;
assign instrmem_rd = enable_fetch ? 1'b1 : 1'bz;
assign npc = npc_internal;

endmodule