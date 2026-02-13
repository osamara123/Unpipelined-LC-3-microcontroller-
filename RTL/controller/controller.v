module controller(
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
    output reg br_taken, 
    output reg [1:0] mem_state 
);

// ALU-LEA FSM
parameter IDLE = 3'b000, fetch = 3'b001, decode = 3'b010,
    execute = 3'b011, writeback = 3'b100, UpdatePC = 3'b101;

reg [2:0] state_reg, state_next;

// Memory FSM
parameter init_state = 2'b00, ReadMemory = 2'b01, IndirectAddressRead = 2'b10,
    WriteMemory = 2'b11;

reg [1:0] state_reg_mem, state_next_mem;

reg [4:0] enables;
assign {enable_updatePC, enable_fetch, enable_decode,
enable_execute, enable_writeback} = enables;

wire stall_pipe, deassert_enable_writeback;


always @(posedge clock) begin
    if (reset)
        state_reg <= IDLE;
    else if (!stall_pipe)
        state_reg <= state_next;
end

// Moore state machine
always @(*) begin
    case(state_reg)
        IDLE: begin 
            enables = 'b0;
            if (IR[15:12] != 4'b1101 && IR[15:12] != 4'b1000 &&
            IR[15:12] != 4'b0100 && IR[15:12] != 4'b1111) begin
                state_next = fetch;
            end
            else
                state_next = IDLE;
        end
        fetch: begin
            enables = 5'b01000;
            if (complete_instr)
                state_next = decode;
            else
                state_next = fetch;
        end
        decode: begin
            enables = 5'b00100;
            state_next = execute;
        end
        execute: begin
            enables= 5'b00010;
            if (deassert_enable_writeback)
                state_next = UpdatePC;
            else
                state_next = writeback;
        end
        writeback: begin
            enables = 5'b00001;
            state_next = UpdatePC;
        end
        UpdatePC: begin
            enables = 5'b10000;
            state_next = fetch;
        end
        default: begin
            enables = 5'b00000;
            state_next = IDLE;
        end
    endcase
end

always @(*) begin
    if (|(NZP & psr) && (state_reg == writeback))
        br_taken = 1'b1;
    else
        br_taken = 1'b0;
end

// Memory FSM
always @(posedge clock) begin
    if (reset)
        state_reg_mem <= init_state;
    else
        state_reg_mem <= state_next_mem;
end

// Moore state machine
always @(*) begin
    case(state_reg_mem)
        init_state: begin
            mem_state = 2'd3;
            if (state_reg == execute) begin
                case(IR[13:12])
                    2'b10: begin
                        if (IR[15:14] == 2'b00 || IR[15:14] == 2'b01) // LD, LDR
                            state_next_mem = ReadMemory;
                        else if (IR[15:14] == 2'b10) // LDI
                            state_next_mem = IndirectAddressRead;
                        else
                            state_next_mem = init_state;
                    end
                    2'b11: begin
                        if (IR[15:14] == 2'b00 || IR[15:14] == 2'b01) // ST, STR
                            state_next_mem = WriteMemory;
                        else if (IR[15:14] == 2'b10) // STI
                            state_next_mem = IndirectAddressRead;
                        else
                            state_next_mem = init_state;
                    end
                    default: state_next_mem = init_state;
                endcase
            end
            else
                state_next_mem = init_state;
        end
        ReadMemory: begin
            mem_state = 2'd0;
            if (complete_data)
                state_next_mem = init_state;
            else
                state_next_mem = ReadMemory;
        end
        IndirectAddressRead: begin
            mem_state = 2'd1;
            if (complete_data) begin
                if (IR[15:12] == 4'b1010) // LDI
                    state_next_mem = ReadMemory;
                else if(IR[15:12] == 4'b1011) // STI
                    state_next_mem = WriteMemory;
                else
                    state_next_mem = init_state;
            end
            else 
                state_next_mem = IndirectAddressRead;
        end
        WriteMemory: begin
            mem_state = 2'd2;
            if (complete_data)
                state_next_mem = init_state;
            else
                state_next_mem = WriteMemory;
        end
    endcase
end

// stall main fsm while memory fsm is working 
assign stall_pipe = ((mem_state == 2'd0) && (complete_data == 1'b0)) || // memory operations
((mem_state == 2'd2) && (complete_data == 1'b0)) || (mem_state == 2'd1) || 
((mem_state == 2'd3) && enable_execute && (((IR[13:12] == 2'b10) || (IR[13:12] == 2'b11)) &&
(IR[15:14] != 2'b11))); // transition to memory states

// conrol instructions (BR, JMP)
assign deassert_enable_writeback = ((IR[15:12] == 4'b0000) || (IR[15:12] == 4'b1100))
 ? 1 : 0;

endmodule