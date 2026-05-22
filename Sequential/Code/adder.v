module fa_1(input a, input b, input cin, output sum, output cout);
  wire axb, t1, t2, t3, t4;
  xor (axb, a, b);
  xor (sum, axb, cin);

  and (t1, a, b);
  and (t2, a, cin);
  and (t3, b, cin);
  or  (t4, t1, t2);
  or  (cout, t4, t3);
endmodule

module add64_ripple(
  input  [63:0] x,
  input  [63:0] y,
  input         cin,
  output [63:0] s,
  output        cout,
  output        c_in_msb,
  output        c_out_msb
);
  wire [64:0] c;
  assign c[0] = cin;

  genvar i;
  generate
    for (i=0; i<64; i=i+1) begin : A
      fa_1 fa(.a(x[i]), .b(y[i]), .cin(c[i]), .sum(s[i]), .cout(c[i+1]));
    end
  endgenerate

  assign cout      = c[64];
  assign c_in_msb  = c[63];
  assign c_out_msb = c[64];
endmodule

module not64(input [63:0] a, output [63:0] y);
  genvar i;
  generate
    for (i=0; i<64; i=i+1) begin : N
      not (y[i], a[i]);
    end
  endgenerate
endmodule

module op_add(
  input  [63:0] a,
  input  [63:0] b,
  output [63:0] y,
  output        carry,
  output        overflow
);
  wire c_in_msb, c_out_msb;

  add64_ripple U(.x(a), .y(b), .cin(1'b0),
                 .s(y), .cout(carry),
                 .c_in_msb(c_in_msb), .c_out_msb(c_out_msb));

  xor (overflow, c_in_msb, c_out_msb);
endmodule

module op_sub(
  input  [63:0] a,
  input  [63:0] b,
  output [63:0] y,
  output        carry,
  output        overflow
);
  wire [63:0] nb;
  wire c_in_msb, c_out_msb;

  not64 N(.a(b), .y(nb));

  add64_ripple U(.x(a), .y(nb), .cin(1'b1),
                 .s(y), .cout(carry),
                 .c_in_msb(c_in_msb), .c_out_msb(c_out_msb));

  xor (overflow, c_in_msb, c_out_msb);
endmodule
