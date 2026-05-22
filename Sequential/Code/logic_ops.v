module and64(input [63:0] a, input [63:0] b, output [63:0] y);
  genvar i;
  generate
    for (i=0; i<64; i=i+1) begin : G
      and (y[i], a[i], b[i]);
    end
  endgenerate
endmodule

module or64(input [63:0] a, input [63:0] b, output [63:0] y);
  genvar i;
  generate
    for (i=0; i<64; i=i+1) begin : G
      or (y[i], a[i], b[i]);
    end
  endgenerate
endmodule

module xor64(input [63:0] a, input [63:0] b, output [63:0] y);
  genvar i;
  generate
    for (i=0; i<64; i=i+1) begin : G
      xor (y[i], a[i], b[i]);
    end
  endgenerate
endmodule
