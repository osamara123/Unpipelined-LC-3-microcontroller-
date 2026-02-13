module decode_test_top;
	
// declare clock as reg
reg clock;
	
// instantiate decode interface
decode_io vif(clock);

// instantiate decode_test
decode_test test(vif);
	 

// instantiate Decode_Top module
Decode_Top DUT( // declare all ports
    .clock(vif.clock), 
    .reset (vif.reset),
    .enable_decode (vif.enable_decode),
    .instr_dout (vif.instr_dout),
    .npc_in (vif.npc_in),
    //.psr (vif.psr), // ignore  

    .W_Control (vif.W_Control), // writeback control
    .Mem_Control (vif.Mem_Control), // Mem operations
    .E_Control (vif.E_Control), // execute control
    .IR (vif.IR),
    .npc_out (vif.npc_out)
);

// begin initial block
initial begin
    // generate clock
    clock = 0;
    forever begin
        #5;
        clock= ~clock;
    end 
end

endmodule
