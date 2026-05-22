`include "adder.v"

module alu_64_bit(
  input  [63:0] a,
  input  [63:0] b,
  input  [3:0]  opcode,
  output reg [63:0] result,
  output        cout,
  output reg    carry_flag,
  output reg    overflow_flag,
  output        zero_flag
);

localparam ADD=4'b0000, SUB=4'b1000,
           ORR=4'b0110, ANDD=4'b0111;

wire [63:0] r_add, r_sub, r_and, r_or;
wire c_add, ov_add, c_sub, ov_sub;

op_add ADD0(.a(a), .b(b), .y(r_add), .carry(c_add), .overflow(ov_add));
op_sub SUB0(.a(a), .b(b), .y(r_sub), .carry(c_sub), .overflow(ov_sub));

assign r_and = a & b;
assign r_or  = a | b;

always @(*) begin
  result = 0;
  carry_flag = 0;
  overflow_flag = 0;

  case(opcode)
    ADD: begin result=r_add; carry_flag=c_add; overflow_flag=ov_add; end
    SUB: begin result=r_sub; carry_flag=c_sub; overflow_flag=ov_sub; end
    ANDD: result=r_and;
    ORR:  result=r_or;
    default: result=r_add;
  endcase
end

assign cout = carry_flag;
assign zero_flag = (result==0);

endmodule