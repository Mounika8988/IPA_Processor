module eq4(input [3:0] x, input [3:0] k, output eq);
  wire b0,b1,b2,b3;
  wire t0,t1;
  xnor (b0, x[0], k[0]);
  xnor (b1, x[1], k[1]);
  xnor (b2, x[2], k[2]);
  xnor (b3, x[3], k[3]);
  and  (t0, b0, b1);
  and  (t1, b2, b3);
  and  (eq, t0, t1);
endmodule

module slt_signed(input [63:0] a, input [63:0] b, output [63:0] y);
  wire [63:0] diff;
  wire c, ov;
  op_sub S(.a(a), .b(b), .y(diff), .carry(c), .overflow(ov));

  wire lt;
  xor (lt, diff[63], ov);

  genvar i;
  generate
    for (i=1; i<64; i=i+1) begin : Z
      assign y[i] = 1'b0;
    end
  endgenerate
  assign y[0] = lt;
endmodule

module slt_unsigned(input [63:0] a, input [63:0] b, output [63:0] y);
  wire [63:0] diff;
  wire c, ov;
  op_sub S(.a(a), .b(b), .y(diff), .carry(c), .overflow(ov));

  wire ltu;
  not (ltu, c);

  genvar i;
  generate
    for (i=1; i<64; i=i+1) begin : Z
      assign y[i] = 1'b0;
    end
  endgenerate
  assign y[0] = ltu;
endmodule
