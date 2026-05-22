module sra64(
    input [63:0] a,
    input [5:0] shamt,
    output [63:0] out
);

wire [63:0] s1,s2,s3,s4,s5;

assign s1=shamt[0]? {{1{a[63]}},a[63:1]}:a;
assign s2=shamt[1]? {{2{a[63]}},s1[63:2]}:s1;
assign s3=shamt[2]? {{4{a[63]}},s2[63:4]}:s2;
assign s4=shamt[3]? {{8{a[63]}},s3[63:8]}:s3;
assign s5=shamt[4]? {{16{a[63]}},s4[63:16]}:s4;
assign out=shamt[5]? {{32{a[63]}},s5[63:32]}:s5;

endmodule
