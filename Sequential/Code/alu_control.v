module alu_control(
  input  [1:0] ALUOp,
  input        funct7_5,
  input  [2:0] funct3,
  output reg [3:0] ALUControl
);

localparam [3:0]
  ALU_ADD = 4'b0000,
  ALU_SUB = 4'b1000,
  ALU_OR  = 4'b0110,
  ALU_AND = 4'b0111;

always @(*) begin
  case (ALUOp)

    2'b00: ALUControl = ALU_ADD;  // ld, sd, addi

    2'b01: ALUControl = ALU_SUB;  // beq

    2'b10: begin                  // R-type
      case (funct3)
        3'b000: ALUControl = (funct7_5) ? ALU_SUB : ALU_ADD;
        3'b110: ALUControl = ALU_OR;
        3'b111: ALUControl = ALU_AND;
        default: ALUControl = ALU_ADD;
      endcase
    end

    default: ALUControl = ALU_ADD;

  endcase
end

endmodule