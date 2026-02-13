module MemAccess(
    input [1:0] mem_state,
    input M_Control,
    input [15:0] M_Data,
    input [15:0] M_Addr,
    input [15:0] DMem_dout, // Data obtained in previous cycle (indirct address)

    output reg [15:0] DMem_addr,
    output reg DMem_rd,
    output reg [15:0] DMem_din, // to Data Memory
    output [15:0] memout // to writeback block
);

assign memout = DMem_dout;

always @(*) begin
    case (mem_state)
        2'd0: begin // read memory
            if (!M_Control)
                DMem_addr = M_Addr;
            else
                DMem_addr = DMem_dout;
            DMem_rd = 1'b1;
            DMem_din = 16'h0;       
        end
        2'd1: begin // Indirect address read
            DMem_addr = M_Addr;
            DMem_din = 16'h0; // Don't care, Not writing
            DMem_rd = 1'b1;
        end
        2'd2: begin // Write Memory
            if (!M_Control)
                DMem_addr = M_Addr;
            else
                DMem_addr = DMem_dout;
            
            DMem_din = M_Data; 
            DMem_rd = 1'b0;
        end
        default: begin 
            DMem_addr = 16'hz;
            DMem_din = 16'hz; 
            DMem_rd = 1'bz;
        end 
    endcase
end

endmodule