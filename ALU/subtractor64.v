module subtractor64(
    input [63:0] a,
    input [63:0] b,
    output [63:0] diff,
    output carry
);

wire [63:0] b_inv;
wire [64:0] c;

assign b_inv=~b;     
assign c[0]=1'b1;

genvar i;
generate
    for(i=0;i<64;i=i+1) begin: sub_loop
        full_adder fa(
            .a(a[i]),
            .b(b_inv[i]),
            .cin(c[i]),
            .sum(diff[i]),
            .cout(c[i+1])
        );
    end
endgenerate

assign carry=c[64];

endmodule
