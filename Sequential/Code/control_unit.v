module control_unit(
    input [6:0] opcode,
    output reg Branch,
    output reg MemRead,
    output reg MemtoReg,
    output reg [1:0] ALUOp,
    output reg MemWrite,
    output reg ALUSrc,
    output reg RegWrite
);

always @(*) begin
    case (opcode)

        7'b0110011: begin // R-type
            Branch   = 0;
            MemRead  = 0;
            MemtoReg = 0;
            ALUOp    = 2'b10;
            MemWrite = 0;
            ALUSrc   = 0;
            RegWrite = 1;
        end

        7'b0010011: begin // addi
            Branch   = 0;
            MemRead  = 0;
            MemtoReg = 0;
            ALUOp    = 2'b00;
            MemWrite = 0;
            ALUSrc   = 1;
            RegWrite = 1;
        end

        7'b0000011: begin // ld
            Branch   = 0;
            MemRead  = 1;
            MemtoReg = 1;
            ALUOp    = 2'b00;
            MemWrite = 0;
            ALUSrc   = 1;
            RegWrite = 1;
        end

        7'b0100011: begin // sd
            Branch   = 0;
            MemRead  = 0;
            MemtoReg = 0;
            ALUOp    = 2'b00;
            MemWrite = 1;
            ALUSrc   = 1;
            RegWrite = 0;
        end

        7'b1100011: begin // beq
            Branch   = 1;
            MemRead  = 0;
            MemtoReg = 0;
            ALUOp    = 2'b01;
            MemWrite = 0;
            ALUSrc   = 0;
            RegWrite = 0;
        end

        default: begin
            Branch   = 0;
            MemRead  = 0;
            MemtoReg = 0;
            ALUOp    = 2'b00;
            MemWrite = 0;
            ALUSrc   = 0;
            RegWrite = 0;
        end

    endcase
end

endmodule