module tb_adder64;

    reg  [63:0] a,b;
    wire [63:0] sum;
    wire carry;

    adder64 uut(
        .a(a),
        .b(b),
        .sum(sum),
        .carry(carry)
    );

    initial begin
        a=64'd10; b=64'd20; #10;
        a=64'd0;  b=64'd0;  #10;
        a=64'hFFFFFFFFFFFFFFFF; b=64'd1; #10;
        a=64'h8000000000000000; b=64'h8000000000000000; #10;
        $finish;
    end

endmodule
