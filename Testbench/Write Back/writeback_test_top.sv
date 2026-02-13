module writeback_test_top;
	
// declare clock as reg
reg clock;

// instantiate writeback interface
writeback_io vif(clock);	

// instantiate writeback_test
writeback_test test(vif);
	 

// instantiate Writeback_Top module
Writeback_Top DUT(
    .clock (vif.clock),
    .reset (vif.reset),

    .enable_writeback (vif.enable_writeback),
    .aluout (vif.aluout),
    .W_Control (vif.W_Control),
    
    .pcout (vif.pcout), // LEA
    .memout (vif.memout), // ignore
    .npc (vif.npc),

    .dr (vif.dr),
    .sr1 (vif.sr1),
    .sr2 (vif.sr2),
    
    .VSR1 (vif.VSR1),
    .VSR2 (vif.VSR2),

    .psr (vif.psr)
);	

// begin initial block
initial begin	
    // generate clock
    clock = 0;
    forever begin
        #5;
        clock = ~clock;
    end
end 

endmodule
