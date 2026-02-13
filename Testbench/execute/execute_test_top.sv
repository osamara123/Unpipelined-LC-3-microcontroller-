module execute_test_top;
	
// declare clock as reg
reg clock;

// instantiate execute interface
execute_io vif(clock);	

// instantiate execute_test
execute_test test(vif);
	 
// instantiate Execute_Top module
Execute_Top DUT(
    .clock (vif.clock),
    .reset (vif.reset),

    .enable_execute (vif.enable_execute),
    .E_Control (vif.E_Control),

    .IR (vif.IR),
    .npc_in (vif.npc_in),
    .Mem_Control_in (vif.Mem_Control_in), // ignore
    .W_Control_in (vif.W_Control_in),

    .VSR1 (vif.VSR1),
    .VSR2 (vif.VSR2),

    .aluout (vif.aluout),
    .W_Control_out (vif.W_Control_out),
    .Mem_Control_out (vif.Mem_Control_out), // ignore

    .dr (vif.dr),
    .sr1 (vif.sr1),
    .sr2 (vif.sr2),
    .pcout (vif.pcout)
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
