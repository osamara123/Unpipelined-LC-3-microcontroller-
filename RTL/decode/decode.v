`timescale 1ns / 1ps

module decode(
    input clock, 
    input reset,
    input enable_decode,
    input [15:0] instr_dout,
    input [15:0] npc_in,
    // input [2:0] psr, // ignore  

    output reg [1:0] W_Control, // writeback control
    output reg [6:0] Mem_Control, // Mem operations
    output [5:0] E_Control, // execute control
    output reg [15:0] IR,
    output reg [15:0] npc_out
);

reg [1:0] alu_control;
reg [1:0] pcselect1;
reg pcselect2;
reg op2select;
wire [3:0] opcode = instr_dout [15:12];

assign E_Control = {alu_control, pcselect1, pcselect2, op2select};

always @(posedge clock) begin
    if (reset) begin
        IR <= 'b0;
        npc_out <= 'b0;
    end
    else if (enable_decode) begin
        IR <= instr_dout;
        npc_out <= npc_in;
    end 
    else begin
        IR <= IR;
        npc_out <= npc_out;
    end
end

always @(posedge clock) begin
    if (reset)
        W_Control <= 2'b00;
    else begin
        if (enable_decode) begin
            case(opcode)
                // alu operations
                4'b0001: W_Control <= 2'b00;
                4'b0101: W_Control <= 2'b00;
                4'b1001: W_Control <= 2'b00;
                // memory operations -LEA-
                4'b1110: W_Control <= 2'b10;
                default: W_Control <= 2'b00;
            endcase
        end
    end
end

always @(posedge clock) begin
    if (reset) begin
        alu_control <= 2'b00;
        pcselect1 <= 2'b00;
        pcselect2 <= 1'b0;
        op2select <= 1'b0;
    end
    else if (enable_decode) begin
        case({opcode[1:0]})
        2'b01: begin // ADD, AND, NOT -ALU operations-
            pcselect1 <= 2'd0;
            pcselect2 <= 1'd0;
            case(opcode[3:2])
                2'b00: begin
                    alu_control <= 2'd0;
                    op2select <= ~instr_dout[5];
                end
                2'b01: begin
                    alu_control <= 2'd1;
                    op2select <= ~instr_dout[5];
                end
                2'b10: begin
                    alu_control <= 2'd2;
                    op2select <= 1'd0;
                end
                default: begin
                    alu_control <= 2'd0;
                    op2select <= 1'd0;
                end 
            endcase
        end
        2'b00: begin // BR JMP instructions only
            alu_control <= 2'd0;
            op2select <= 1'd0;
            case(opcode[3:2])
                2'b00: begin // BR     
                    pcselect1 <= 2'd1;
                    pcselect2 <= 1'd1;
                end
                2'b11: begin // JMP
                    pcselect1 <= 2'd0;
                    pcselect2 <= 1'd0;
                end
                default: begin
                    pcselect1 <= 2'd0;
                    pcselect2 <= 1'd0;
                end
            endcase 
        end
        2'b10: begin // LD LDR LDI LEA
            alu_control <= 2'd0;
            op2select <= 1'd0;
            case(opcode[3:2])
                2'b00: begin // LD     
                    pcselect1 <= 2'd1;
                    pcselect2 <= 1'd1;
                end
                2'b01: begin // LDR
                    pcselect1 <= 2'd2;
                    pcselect2 <= 1'd0;
                end
                2'b10: begin // LDI     
                    pcselect1 <= 2'd1;
                    pcselect2 <= 1'd1;
                end
                2'b11: begin // LEA
                    pcselect1 <= 2'd1;
                    pcselect2 <= 1'd1;
                end
            endcase
        end 
        2'b11: begin // ST STR STI
            alu_control <= 2'd0;
            op2select <= 1'd0;
            case(opcode[3:2])
                2'b00: begin // ST     
                    pcselect1 <= 2'd1;
                    pcselect2 <= 1'd1;
                end
                2'b01: begin // STR
                    pcselect1 <= 2'd2;
                    pcselect2 <= 1'd0;
                end
                2'b10: begin // STI     
                    pcselect1 <= 2'd1;
                    pcselect2 <= 1'd1;
                end
                default: begin
                    pcselect1 <= 2'd0;
                    pcselect2 <= 1'd0;
                end
            endcase
        end     
        endcase
    end
end

endmodule