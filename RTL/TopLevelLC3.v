module TopLevel(
	input	clock, reset,
	input	complete_instr, complete_data,
	output	[15:0] 	pc, DMem_addr,
	input	[15:0]	instr_dout, DMem_dout,
	
	output	instrmem_rd, DMem_rd,
	output	[15:0] DMem_din,
	output	D_macc, I_macc
);

wire enable_fetch, enable_decode, enable_execute,
enable_writeback, enable_updatePC;

wire br_taken;
wire [15:0] npc_in;

wire [1:0] W_Control;
wire [6:0] Mem_Control;
wire [5:0] E_Control;
wire [15:0] IR, npc_out;

wire [15:0] VSR1, VSR2;
wire [15:0] aluout;
wire [1:0] W_Control_out;
wire [6:0] Mem_Control_out;
wire [2:0] dr, sr1, sr2;
wire [15:0] pcout;

wire [15:0] memout;
wire [2:0] psr;
wire [1:0] mem_state;
wire M_Control;

wire [15:0] M_Data;
wire [2:0] NZP;

assign 	I_macc = enable_fetch;
// assign D_macc = (mem_state != 2'b00);  // Active during memory access states

fetch fetch(
    .clock (clock), .reset (reset),

    .enable_updatePC (enable_updatePC), .enable_fetch (enable_fetch),
    .br_taken (br_taken), .taddr (pcout),

    .instrmem_rd (instrmem_rd), .pc (pc), .npc (npc_in)
);

decode decode(
    .clock (clock), .reset (reset),
    .enable_decode (enable_decode), .instr_dout (instr_dout),
    .npc_in (npc_in),
 

    .W_Control (W_Control), .Mem_Control (Mem_Control), 
    .E_Control (E_Control), .IR (IR), .npc_out (npc_out)
);

execute execute(
    .clock (clock), .reset (reset),

    .enable_execute (enable_execute), .E_Control (E_Control),

    .IR (IR), .npc_in (npc_in), .Mem_Control_in (Mem_Control), 
    .W_Control_in (W_Control),

    .VSR1 (VSR1), .VSR2 (VSR2),

    .aluout (aluout), .W_Control_out (W_Control_out),
    .Mem_Control_out (Mem_Control_out), .M_Data (M_Data),

    .dr (dr), .sr1 (sr1), .sr2 (sr2), .pcout (pcout), .NZP (NZP)
);

Writeback Writeback(
    .clock (clock), .reset (reset),

    .enable_writeback (enable_writeback), .aluout (aluout),
    .W_Control (W_Control_out),
    
    .pcout (pcout), .memout (memout), .npc (npc_out),

    .dr (dr), .sr1 (sr1),
    .sr2 (sr2),
    
    .VSR1 (VSR1),.VSR2 (VSR2),

    .psr (psr) 
);

MemAccess MemAccess(
    .mem_state (mem_state), .M_Control (Mem_Control_out),
    .M_Data (M_Data), .M_Addr (pcout),
    .DMem_dout (DMem_dout), .DMem_addr (DMem_addr),
    .DMem_rd (DMem_rd),.DMem_din (DMem_din), 
    .memout (memout) 
);

controller controller(
    .complete_data (complete_data), .complete_instr (complete_instr), 
    
    .clock (clock), .reset (reset),

    .IR (IR), .psr (psr), .NZP (NZP),

    .enable_updatePC (enable_updatePC), .enable_fetch (enable_fetch),
    .enable_decode (enable_decode), .enable_execute (enable_execute),
    .enable_writeback (enable_writeback), .br_taken (br_taken), 
    .mem_state (mem_state)
);

endmodule