`timescale 1ns / 1ps
interface fetch_io (input bit clock);

//declaring signals as logic
logic reset;
logic enable_updatePC, enable_fetch;
logic [15:0] taddr;
logic br_taken;
logic instrmem_rd;
logic [15:0] pc;
logic [15:0] npc;

//clocking block
clocking cb @(posedge clock);
default input #1 output #1;

inout enable_updatePC;
inout enable_fetch;
inout br_taken;
inout taddr;

input instrmem_rd;
input pc;
input npc;

endclocking

//modport
modport TEST(clocking cb, output reset);
endinterface
