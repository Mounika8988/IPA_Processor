module shl64_barrel(input [63:0] a, input [5:0] shamt, output [63:0] y);
  wire [63:0] s1, s2, s4, s8, s16, s32;
  genvar i;

  generate
    for (i=0; i<64; i=i+1) begin : L1
      wire b;
      if (i==0)  assign b = 1'b0;
      else       assign b = a[i-1];
      mux2_1 m(.a(a[i]), .b(b), .s(shamt[0]), .y(s1[i]));
    end
  endgenerate

  generate
    for (i=0; i<64; i=i+1) begin : L2
      wire b;
      if (i<2)   assign b = 1'b0;
      else       assign b = s1[i-2];
      mux2_1 m(.a(s1[i]), .b(b), .s(shamt[1]), .y(s2[i]));
    end
  endgenerate

  generate
    for (i=0; i<64; i=i+1) begin : L4
      wire b;
      if (i<4)   assign b = 1'b0;
      else       assign b = s2[i-4];
      mux2_1 m(.a(s2[i]), .b(b), .s(shamt[2]), .y(s4[i]));
    end
  endgenerate

  generate
    for (i=0; i<64; i=i+1) begin : L8
      wire b;
      if (i<8)   assign b = 1'b0;
      else       assign b = s4[i-8];
      mux2_1 m(.a(s4[i]), .b(b), .s(shamt[3]), .y(s8[i]));
    end
  endgenerate

  generate
    for (i=0; i<64; i=i+1) begin : L16
      wire b;
      if (i<16)  assign b = 1'b0;
      else       assign b = s8[i-16];
      mux2_1 m(.a(s8[i]), .b(b), .s(shamt[4]), .y(s16[i]));
    end
  endgenerate

  generate
    for (i=0; i<64; i=i+1) begin : L32
      wire b;
      if (i<32)  assign b = 1'b0;
      else       assign b = s16[i-32];
      mux2_1 m(.a(s16[i]), .b(b), .s(shamt[5]), .y(s32[i]));
    end
  endgenerate

  assign y = s32;
endmodule

module shr64_barrel(input [63:0] a, input [5:0] shamt, output [63:0] y);
  wire [63:0] s1, s2, s4, s8, s16, s32;
  genvar i;

  generate
    for (i=0; i<64; i=i+1) begin : R1
      wire b;
      if (i==63) assign b = 1'b0;
      else       assign b = a[i+1];
      mux2_1 m(.a(a[i]), .b(b), .s(shamt[0]), .y(s1[i]));
    end
  endgenerate

  generate
    for (i=0; i<64; i=i+1) begin : R2
      wire b;
      if (i>61)  assign b = 1'b0;
      else       assign b = s1[i+2];
      mux2_1 m(.a(s1[i]), .b(b), .s(shamt[1]), .y(s2[i]));
    end
  endgenerate

  generate
    for (i=0; i<64; i=i+1) begin : R4
      wire b;
      if (i>59)  assign b = 1'b0;
      else       assign b = s2[i+4];
      mux2_1 m(.a(s2[i]), .b(b), .s(shamt[2]), .y(s4[i]));
    end
  endgenerate

  generate
    for (i=0; i<64; i=i+1) begin : R8
      wire b;
      if (i>55)  assign b = 1'b0;
      else       assign b = s4[i+8];
      mux2_1 m(.a(s4[i]), .b(b), .s(shamt[3]), .y(s8[i]));
    end
  endgenerate

  generate
    for (i=0; i<64; i=i+1) begin : R16
      wire b;
      if (i>47)  assign b = 1'b0;
      else       assign b = s8[i+16];
      mux2_1 m(.a(s8[i]), .b(b), .s(shamt[4]), .y(s16[i]));
    end
  endgenerate

  generate
    for (i=0; i<64; i=i+1) begin : R32
      wire b;
      if (i>31)  assign b = 1'b0;
      else       assign b = s16[i+32];
      mux2_1 m(.a(s16[i]), .b(b), .s(shamt[5]), .y(s32[i]));
    end
  endgenerate

  assign y = s32;
endmodule

module sra64_barrel(input [63:0] a, input [5:0] shamt, output [63:0] y);
  wire sign;
  assign sign = a[63];

  wire [63:0] s1, s2, s4, s8, s16, s32;
  genvar i;

  generate
    for (i=0; i<64; i=i+1) begin : A1
      wire b;
      if (i==63) assign b = sign;
      else       assign b = a[i+1];
      mux2_1 m(.a(a[i]), .b(b), .s(shamt[0]), .y(s1[i]));
    end
  endgenerate

  generate
    for (i=0; i<64; i=i+1) begin : A2
      wire b;
      if (i>61)  assign b = sign;
      else       assign b = s1[i+2];
      mux2_1 m(.a(s1[i]), .b(b), .s(shamt[1]), .y(s2[i]));
    end
  endgenerate

  generate
    for (i=0; i<64; i=i+1) begin : A4
      wire b;
      if (i>59)  assign b = sign;
      else       assign b = s2[i+4];
      mux2_1 m(.a(s2[i]), .b(b), .s(shamt[2]), .y(s4[i]));
    end
  endgenerate

  generate
    for (i=0; i<64; i=i+1) begin : A8
      wire b;
      if (i>55)  assign b = sign;
      else       assign b = s4[i+8];
      mux2_1 m(.a(s4[i]), .b(b), .s(shamt[3]), .y(s8[i]));
    end
  endgenerate

  generate
    for (i=0; i<64; i=i+1) begin : A16
      wire b;
      if (i>47)  assign b = sign;
      else       assign b = s8[i+16];
      mux2_1 m(.a(s8[i]), .b(b), .s(shamt[4]), .y(s16[i]));
    end
  endgenerate

  generate
    for (i=0; i<64; i=i+1) begin : A32
      wire b;
      if (i>31)  assign b = sign;
      else       assign b = s16[i+32];
      mux2_1 m(.a(s16[i]), .b(b), .s(shamt[5]), .y(s32[i]));
    end
  endgenerate

  assign y = s32;
endmodule
