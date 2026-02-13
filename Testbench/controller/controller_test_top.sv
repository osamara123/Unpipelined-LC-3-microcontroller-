module controller_test_top;
	
// declaring clock as reg
reg  Clock;

// instantiating controller interface
controller_io top_io(Clock);

// instantiating controller_test
controller_test test(top_io);
	 

Controller_Pipeline_Top DUT(
    .clock(top_io.clock), 
    .complete_instr(top_io.complete_instr),
    .reset(top_io.reset), 
    .complete_data(top_io.complete_data),
    .IR(top_io.IR),
    .psr(top_io.psr),
    .NZP(top_io.NZP),
    .enable_fetch(top_io.enable_fetch),
    .enable_decode(top_io.enable_decode),
    .enable_execute(top_io.enable_execute),
    .enable_writeback(top_io.enable_writeback),
    .enable_updatePC(top_io.enable_updatePC),
    .mem_state(top_io.mem_state),
    .br_taken(top_io.br_taken)              
);
	

// generate clock
initial begin
    Clock = 0;
    forever begin
        #5;
        Clock = ~Clock;
    end
end

endmodule
