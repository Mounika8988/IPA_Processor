module alu_control(
input[1:0] ALUOp,
input funct7_5,
input[2:0] funct3,
output reg[3:0] ALUControl
);

localparam[3:0] ALU_ADD=4'b0000,ALU_SLL=4'b0001,ALU_SLT=4'b0010,
ALU_SLTU=4'b0011,ALU_XOR=4'b0100,ALU_SRL=4'b0101,
ALU_OR=4'b0110,ALU_AND=4'b0111,ALU_SUB=4'b1000,
ALU_SRA=4'b1101;

always@(*)begin
case(ALUOp)

2'b00:ALUControl=ALU_ADD;

2'b01:ALUControl=ALU_SUB;

2'b10:begin
case(funct3)
3'b000:ALUControl=(funct7_5)?ALU_SUB:ALU_ADD;
3'b001:ALUControl=ALU_SLL;
3'b010:ALUControl=ALU_SLT;
3'b011:ALUControl=ALU_SLTU;
3'b100:ALUControl=ALU_XOR;
3'b101:ALUControl=(funct7_5)?ALU_SRA:ALU_SRL;
3'b110:ALUControl=ALU_OR;
3'b111:ALUControl=ALU_AND;
default:ALUControl=ALU_ADD;
endcase
end

2'b11:begin
case(funct3)
3'b000:ALUControl=ALU_ADD;
3'b001:ALUControl=ALU_SLL;
3'b010:ALUControl=ALU_SLT;
3'b011:ALUControl=ALU_SLTU;
3'b100:ALUControl=ALU_XOR;
3'b101:ALUControl=(funct7_5)?ALU_SRA:ALU_SRL;
3'b110:ALUControl=ALU_OR;
3'b111:ALUControl=ALU_AND;
default:ALUControl=ALU_ADD;
endcase
end

default:ALUControl=ALU_ADD;

endcase
end

endmodule