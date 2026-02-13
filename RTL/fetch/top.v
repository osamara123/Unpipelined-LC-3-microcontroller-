`timescale 1ns / 1ps
module Fetch_Top (
    input clock,
    input reset,
    input enable_updatePC,
    input enable_fetch,
    input br_taken,
    input [15:0] taddr,

    output instrmem_rd,
    output [15:0] pc,
    output [15:0] npc
);

// instantiate Fetch module(duv) and map all ports
fetch DUT (
    .clock (clock),
    .reset (reset),

    .enable_updatePC (enable_updatePC),
    .enable_fetch (enable_fetch),
    .br_taken (br_taken),
    .taddr (taddr),

    .instrmem_rd (instrmem_rd),
    .pc (pc),
    .npc (npc)
);

endmodule
