
module Instr_Memory (
	input clock,
	input read, write,

	input [15:0] address, data_in,

	output reg [15:0] instr_dout,
	output complete_instr
);

reg [15:0] ram[0:65535];
integer i;

initial begin
	for (i=0; i<65536; i=i+1) begin
		ram[i] = 16'h0;
	end

	$readmemh("C:/Users/Osama/Desktop/example/Digital Design _Verification/LC-3/mem_data_files/IMem_5.dat", ram);
end

assign complete_instr = 1;

always @(posedge clock) begin
	if (read)
		instr_dout <= ram[address];
	else if (write)
		ram[address] <= data_in;
end

endmodule

module Data_Memory (
	input clock,
	input [15:0] address, data_in,
	input read,
	
	output reg [15:0] DMem_dout,
	output complete_data
);

reg [15:0] ram[0:65535];
integer i;

initial begin
	for (i=0; i<65536; i=i+1) begin
		ram[i] = 16'h0;
	end

	$readmemh("C:/Users/Osama/Desktop/example/Digital Design _Verification/LC-3/mem_data_files/DMem_5.dat", ram);
end

assign complete_data = 1;

always @(posedge clock) begin
	if (read)
		DMem_dout <= ram[address];
	else
		ram[address] <= data_in;
end

endmodule


module TOP_WRAPPER();

reg clock;
reg reset;


wire [15:0] pc, instr_dout;
wire complete_data, complete_instr, DMem_rd;
wire [15:0] DMem_addr, DMem_din, DMem_dout;
wire I_macc, D_macc;


always
   	#5 clock=~clock;


// instantiating test modules(comment module instance from below in accordance to what needs to be tested)
// fetch_test_top ft();
// decode_test_top dt();
// execute_test_top et();
// controller_test_top ct();
// writeback_test_top wt();


// instantiating toplevel lc3
TopLevel TopLevel(
	.clock (clock), .reset (reset),
	.complete_instr (complete_instr), .complete_data (complete_data),
	.pc (pc), .DMem_addr (DMem_addr),
	.instr_dout (instr_dout), .DMem_dout (DMem_dout),
	
	.instrmem_rd (instrmem_rd), .DMem_rd (DMem_rd), 
	.DMem_din (DMem_din),
	.D_macc (D_macc), .I_macc (I_macc)
);


// instantiating Instr_Memory
Instr_Memory Instr_Memory(
	.clock (clock),
	.read (instrmem_rd), .write (1'h0),

	.address (pc), .data_in (16'h0),

	.instr_dout (instr_dout),
	.complete_instr (complete_instr)
);


// instantiating Data_Memory
Data_Memory Data_Memory (
	.clock (clock),
	.address (DMem_addr), .data_in (DMem_din),
	.read (DMem_rd),
	
	.DMem_dout (DMem_dout),
	.complete_data (complete_data)
);

// generating reset
initial begin
    clock=0;
    reset=1;
    repeat(3) @(posedge clock);
	reset=0;
	repeat(100) @(posedge clock);
    $finish;
end

endmodule