`timescale 1ns / 1ps
module fetch_test_top;
	
// declare clock as reg
reg clock;

// instantiate fetch interface
fetch_io fetch_if(clock);	

// instantiate fetch_test
fetch_test test(fetch_if); 

// instantiate Fetch_Top module
Fetch_Top top (
    .clock (fetch_if.clock),
    .reset (fetch_if.reset),
    .enable_updatePC (fetch_if.enable_updatePC),
    .enable_fetch (fetch_if.enable_fetch),
    .br_taken (fetch_if.br_taken),
    .taddr (fetch_if.taddr),

    .instrmem_rd (fetch_if.instrmem_rd),
    .pc (fetch_if.pc),
    .npc (fetch_if.npc)
);	

// begin initial block
initial begin
    clock = 0;
    forever begin
        #5;
        clock = ~clock;
    end
end	 
// end initial block

endmodule
