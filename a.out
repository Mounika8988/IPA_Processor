module tb_slt64;

    reg  [63:0] diff;
    reg  overflow;
    wire [63:0] out;

    slt64 uut(
        .diff(diff),
        .overflow(overflow),
        .out(out)
    );

    initial begin
        diff=64'h8000000000000000; overflow=0; #10;
        diff=64'h7FFFFFFFFFFFFFFF; overflow=1; #10;
        diff=64'h0000000000000000; overflow=0; #10;
        diff=64'hFFFFFFFFFFFFFFFF; overflow=0; #10;
        $finish;
    end

endmodule
