module sltu64(
    input carry,
    output [63:0] out
);

assign out={63'b0, ~carry};

endmodule
