module tb_xor64;

    reg  [63:0] a,b;
    wire [63:0] out;

    xor64 uut(
        .a(a),
        .b(b),
        .out(out)
    );

    initial begin
        a=64'hFFFF0000FFFF0000; b=64'h0000FFFF0000FFFF; #10;
        a=64'hFFFFFFFFFFFFFFFF; b=64'hFFFFFFFFFFFFFFFF; #10;
        a=64'hAAAAAAAAAAAAAAAA; b=64'h5555555555555555; #10;
        $finish;
    end

endmodule
