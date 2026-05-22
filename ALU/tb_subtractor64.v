module tb_subtractor64;

    reg  [63:0] a,b;
    wire [63:0] diff;
    wire carry;

    subtractor64 uut(
        .a(a),
        .b(b),
        .diff(diff),
        .carry(carry)
    );

    initial begin
        a=64'd20; b=64'd10; #10;
        a=64'd10; b=64'd20; #10;
        a=64'd0;  b=64'd0;  #10;
        a=64'h0;  b=64'h1;  #10;
        $finish;
    end

endmodule
