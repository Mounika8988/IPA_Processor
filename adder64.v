module slt64(
    input [63:0] diff,
    input overflow,
    output [63:0] out
);

assign out={63'b0, diff[63]^overflow};

endmodule
