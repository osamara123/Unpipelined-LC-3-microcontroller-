module Controller_Pipeline_Top(    
    input complete_data, 
    input complete_instr, 
    
    input clock,
    input reset,

    input [15:0] IR, 
    input [2:0] psr,
    input [2:0] NZP,

    output enable_updatePC,
    output enable_fetch,
    output enable_decode,
    output enable_execute,
    output enable_writeback,
    output br_taken, 
    output [1:0] mem_state
);

// instantiating Controller_Pipeline module
controller DUT(.clock(clock), 
	.complete_instr(complete_instr),
	.reset(reset), 
	.complete_data(complete_data),
    .IR(IR),
    .psr(psr),
    .NZP(NZP),
    .enable_fetch(enable_fetch),
    .enable_decode(enable_decode),
    .enable_execute(enable_execute),
    .enable_writeback(enable_writeback),
    .enable_updatePC(enable_updatePC),
    .mem_state(mem_state),
    .br_taken(br_taken)
);

endmodule
