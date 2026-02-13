module execute(
    input clock,
    input reset,

    input enable_execute,
    input [5:0] E_Control,

    input [15:0] IR,
    input [15:0] npc_in,
    input [6:0] Mem_Control_in, 
    input [1:0] W_Control_in,

    input [15:0] VSR1,
    input [15:0] VSR2,

    output reg [15:0] aluout,
    output reg [1:0] W_Control_out,
    output reg [6:0] Mem_Control_out, 
    output reg [15:0] M_Data, 

    output reg [2:0] dr,
    output [2:0] sr1,
    output reg [2:0] sr2,
    output reg [15:0] pcout,

    output reg [2:0] NZP 
);

// extension
wire [15:0] imm5 = {{11{IR[4]}}, IR[4:0]};
wire [15:0] offset6 = {{10{IR[5]}}, IR[5:0]};
wire [15:0] offset9 = {{7{IR[8]}}, IR[8:0]};
wire [15:0] offset11 = {{5{IR[10]}}, IR[10:0]};

wire [1:0] alu_control = E_Control[5:4];
wire [1:0] pcselect1 = E_Control[3:2];
wire pcselect2 = E_Control[1];
wire op2select = E_Control[0];

wire [3:0] opcode = IR[15:12];
assign sr1 = IR[8:6];

wire [15:0] pcout_internal;
assign pcout_internal = adder_in1 + adder_in2;

reg [15:0] adder_in1;
wire [15:0] adder_in2;
assign adder_in2 = pcselect2 ? npc_in : VSR1;

wire [15:0] aluin2, aluin1;
assign aluin1 = VSR1;
assign aluin2 = op2select ? VSR2 : imm5;

reg alucarry;

// muxes
always@(*) begin
    case(pcselect1)
        2'b00: adder_in1 = offset11;
        2'b01: adder_in1 = offset9;
        2'b10: adder_in1 = offset6;
        2'b11: adder_in1 = 'b0;
    endcase
end

always @(*) begin
    case(opcode[1:0])
        2'b01: sr2 = IR [2:0]; // ALU Operations
        2'b11: sr2 = IR[11:9]; // Store Instructions
        default: sr2 = 'b0;
    endcase
end

// outputs
always @(posedge clock) begin
    if (reset) begin
        W_Control_out <= 'b0;
        dr <= 'b0;
        pcout <= 'b0;
        Mem_Control_out <= 'b0;
        M_Data <= 'b0;
    end
    else if (enable_execute) begin
        W_Control_out <= W_Control_in;
        pcout <= pcout_internal;
        Mem_Control_out <= Mem_Control_in;
        M_Data <= VSR2;

        if (opcode[1:0] == 2'b01 || opcode[1:0] == 2'b10) // load-ALU operations
            dr <= IR[11:9];
        else
            dr <= 'b0;
    end
end

// NZP output
always @ (posedge clock) begin
	if (reset)
	   NZP <= 3'b000;
	else if (enable_execute) begin
        if (opcode[1:0] == 2'b00) begin
            if(opcode[3:2] == 2'b00) 	// CONTROL INSTRUCTIONS
                NZP <= IR[11:9]; 
            else if(IR[15:14] == 2'b11) // JMP INSTRUCTION
                NZP <= 3'b111;			
            else 
                NZP <= 3'b000;
        end
        else
            NZP <= 3'b000; 		
    end
    else 
        NZP <= 3'b000;
end

// alu
always @(posedge clock) begin
    if (reset) begin
        aluout <= 'b0;
        alucarry <= 'b0;
    end
    else if (enable_execute) begin
        case(alu_control)
            2'b00: begin // ADD
                {alucarry,aluout} <= aluin1 + aluin2;
            end
            2'b01: begin // AND
                aluout <= aluin1 & aluin2;
                alucarry <= 'b0;
            end
            2'b10: begin // NOT
                aluout <= ~aluin1;
                alucarry <= 'b0;
            end
            default: begin 
                aluout <= 'b0;
                alucarry <= 'b0;
            end 
        endcase
    end
end

endmodule