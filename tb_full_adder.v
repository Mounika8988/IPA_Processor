`include "full_adder.v"
`include "adder64.v"
`include "subtractor64.v"
`include "and64.v"
`include "or64.v"
`include "xor64.v"
`include "sll64.v"
`include "srl64.v"
`include "sra64.v"
`include "slt64.v"
`include "sltu64.v"

module alu_64_bit(
    input  [63:0] a,
    input  [63:0] b,
    input  [3:0]  opcode,
    output reg [63:0] result,
    output cout,
    output carry_flag,
    output overflow_flag,
    output zero_flag
);

    wire [63:0] add_out, sub_out;
    wire [63:0] and_out, or_out, xor_out;
    wire [63:0] sll_out, srl_out, sra_out;
    wire [63:0] slt_out, sltu_out;

    wire add_carry, sub_carry;
    wire add_ovf, sub_ovf;

    adder64 U_ADD(
        .a(a),
        .b(b),
        .sum(add_out),
        .carry(add_carry)
    );

    subtractor64 U_SUB(
        .a(a),
        .b(b),
        .diff(sub_out),
        .carry(sub_carry)
    );

    and64 U_AND(a, b, and_out);
    or64  U_OR (a, b, or_out);
    xor64 U_XOR(a, b, xor_out);

    sll64 U_SLL(a, b[5:0], sll_out);
    srl64 U_SRL(a, b[5:0], srl_out);
    sra64 U_SRA(a, b[5:0], sra_out);

    assign add_ovf = (~(a[63]^b[63])) & (a[63]^add_out[63]);
    assign sub_ovf = ( (a[63]^b[63])) & (a[63]^sub_out[63]);

    slt64  U_SLT (sub_out, sub_ovf, slt_out);
    sltu64 U_SLTU(sub_carry, sltu_out);
  
    always @(*) begin
        case(opcode)
            4'b0000: result = add_out;   // ADD
            4'b0001: result = sll_out;   // SLL
            4'b0010: result = slt_out;   // SLT
            4'b0011: result = sltu_out;  // SLTU
            4'b0100: result = xor_out;   // XOR
            4'b0101: result = srl_out;   // SRL
            4'b0110: result = or_out;    // OR
            4'b0111: result = and_out;   // AND
            4'b1000: result = sub_out;   // SUB
            4'b1101: result = sra_out;   // SRA
            default: result = 64'b0;
        endcase
    end

    assign cout= (opcode==4'b0000)?add_carry:(opcode==4'b1000)?sub_carry:1'b0;

    assign carry_flag= cout;

    assign overflow_flag= (opcode==4'b0000)?add_ovf:(opcode==4'b1000)?sub_ovf:1'b0;

    assign zero_flag= ~(|result);

endmodule
